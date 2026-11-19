import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
}

class QuickAccessPage extends StatefulWidget {
  const QuickAccessPage({super.key});

  @override
  State<QuickAccessPage> createState() => _QuickAccessPageState();
}

class _QuickAccessPageState extends State<QuickAccessPage> {
  static const links = <QuickLink>[
    QuickLink('سایت چایسا', 'https://chaysa.up.railway.app/', Icons.language),
    QuickLink('پنل سفارش', 'https://chaysa.up.railway.app/bostani.html?utm_source=chatgpt.com', Icons.shopping_bag_outlined),
    QuickLink('ربات تلگرام', 'https://t.me/Chaysa113502026bot', Icons.send_outlined),
    QuickLink('ربات روبیکا', 'https://rubika.ir/Chaysa2026bot', Icons.chat_bubble_outline),
  ];

  Future<void> _open(QuickLink link) async {
    final uri = Uri.parse(link.url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('باز کردن پیوند ممکن نشد. اتصال اینترنت را بررسی کنید.')),
      );
    }
  }

  Future<void> _openAdmin() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AdminPage()),
    );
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
                child: Column(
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
                    for (final link in links) ...[
                      _QuickLinkButton(
                        link: link,
                        onTap: () => _open(link),
                      ),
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

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('مدیریت BTapp')),
        body: const ListView(
          padding: EdgeInsets.all(20),
          children: [
            ListTile(
              leading: Icon(Icons.admin_panel_settings_outlined),
              title: Text('پنل مدیریت'),
              subtitle: Text('این بخش بدون رمز عبور در دسترس است.'),
            ),
          ],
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
