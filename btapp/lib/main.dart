import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const BTapp());

class BTapp extends StatelessWidget {
  const BTapp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BTapp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F5EF),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF174D38)),
        fontFamily: 'sans-serif',
      ),
      home: const QuickAccessPage(),
    );
  }
}

class QuickLink {
  const QuickLink(this.title, this.url, this.icon);
  final String title;
  final String url;
  final IconData icon;

  QuickLink copyWith({String? title, String? url}) =>
      QuickLink(title ?? this.title, url ?? this.url, icon);
}

const defaultLinks = <QuickLink>[
  QuickLink('سایت چایسا', 'https://chaysa.up.railway.app/', Icons.language),
  QuickLink('پنل سفارش', 'https://chaysa.up.railway.app/bostani.html?utm_source=chatgpt.com', Icons.shopping_bag_outlined),
  QuickLink('ربات تلگرام', 'https://t.me/Chaysa113502026bot', Icons.send_outlined),
  QuickLink('ربات روبیکا', 'https://rubika.ir/Chaysa2026bot', Icons.chat_bubble_outline),
];

class QuickAccessPage extends StatefulWidget {
  const QuickAccessPage({super.key});

  @override
  State<QuickAccessPage> createState() => _QuickAccessPageState();
}

class _QuickAccessPageState extends State<QuickAccessPage> {
  List<QuickLink> _links = defaultLinks;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLinks();
  }

  Future<void> _loadLinks() async {
    final prefs = await SharedPreferences.getInstance();
    final loaded = List<QuickLink>.generate(defaultLinks.length, (index) {
      return defaultLinks[index].copyWith(
        title: prefs.getString('link_$index_title'),
        url: prefs.getString('link_$index_url'),
      );
    });
    if (!mounted) return;
    setState(() {
      _links = loaded;
      _loading = false;
    });
  }

  Future<void> _saveLinks(List<QuickLink> links) async {
    final prefs = await SharedPreferences.getInstance();
    for (var i = 0; i < links.length; i++) {
      await prefs.setString('link_${i}_title', links[i].title.trim());
      await prefs.setString('link_${i}_url', links[i].url.trim());
    }
    if (!mounted) return;
    setState(() => _links = links);
  }

  Future<void> _resetLinks() async {
    final prefs = await SharedPreferences.getInstance();
    for (var i = 0; i < defaultLinks.length; i++) {
      await prefs.remove('link_${i}_title');
      await prefs.remove('link_${i}_url');
    }
    if (!mounted) return;
    setState(() => _links = defaultLinks);
  }

  Future<void> _open(QuickLink link) async {
    final uri = Uri.tryParse(link.url);
    if (uri == null || !uri.hasScheme) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('باز کردن پیوند ممکن نشد. اتصال اینترنت را بررسی کنید.')),
      );
    }
  }

  Future<void> _openAdmin() async {
    final result = await Navigator.of(context).push<List<QuickLink>>(
      MaterialPageRoute(builder: (_) => AdminPage(links: _links)),
    );
    if (result != null) await _saveLinks(result);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: _loading
                    ? const CircularProgressIndicator()
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              tooltip: 'مدیریت',
                              onPressed: _openAdmin,
                              icon: const Icon(Icons.admin_panel_settings_outlined),
                            ),
                          ),
                          const Text(
                            'BTapp',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF174D38),
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'دسترسی سریع چایسا',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFF718078), fontSize: 14),
                          ),
                          const SizedBox(height: 30),
                          for (final link in _links) ...[
                            _QuickLinkButton(link: link, onTap: () => _open(link)),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminPage extends StatefulWidget {
  const AdminPage({super.key, required this.links});
  final List<QuickLink> links;

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  late final List<TextEditingController> _titles;
  late final List<TextEditingController> _urls;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _titles = widget.links.map((link) => TextEditingController(text: link.title)).toList();
    _urls = widget.links.map((link) => TextEditingController(text: link.url)).toList();
  }

  @override
  void dispose() {
    for (final controller in [..._titles, ..._urls]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final updated = List<QuickLink>.generate(
      widget.links.length,
      (index) => widget.links[index].copyWith(
        title: _titles[index].text.trim(),
        url: _urls[index].text.trim(),
      ),
    );
    Navigator.of(context).pop(updated);
  }

  String? _validateUrl(String? value) {
    final uri = Uri.tryParse((value ?? '').trim());
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http') || uri.host.isEmpty) {
      return 'نشانی معتبر با http یا https وارد کنید.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('پنل مدیریت BTapp')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'مدیریت چهار دکمه اصلی',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text('عنوان و نشانی هر دکمه را ویرایش کن. تغییرات فقط روی همین گوشی ذخیره می‌شوند.'),
              const SizedBox(height: 16),
              for (var i = 0; i < widget.links.length; i++) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('دکمه ${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _titles[i],
                          decoration: const InputDecoration(labelText: 'عنوان دکمه'),
                          validator: (value) => (value ?? '').trim().isEmpty ? 'عنوان را وارد کنید.' : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _urls[i],
                          keyboardType: TextInputType.url,
                          textDirection: TextDirection.ltr,
                          decoration: const InputDecoration(labelText: 'نشانی لینک'),
                          validator: _validateUrl,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: const Text('ذخیره تغییرات'),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(defaultLinks),
                icon: const Icon(Icons.restore),
                label: const Text('بازگردانی لینک‌های اولیه'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickLinkButton extends StatelessWidget {
  const _QuickLinkButton({required this.link, required this.onTap});
  final QuickLink link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 62,
      child: FilledButton.tonalIcon(
        onPressed: onTap,
        icon: Icon(link.icon),
        label: Text(link.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        style: FilledButton.styleFrom(
          foregroundColor: const Color(0xFF174D38),
          backgroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFE1E5DC)),
          ),
        ),
      ),
    );
  }
}
