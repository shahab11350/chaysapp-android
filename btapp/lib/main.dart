import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const BTapp());

abstract class PinStore {
  Future<String?> readPin();
  Future<void> writePin(String pin);
}

class SecurePinStore implements PinStore {
  const SecurePinStore();

  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> readPin() => _storage.read(key: 'btapp_admin_pin');

  @override
  Future<void> writePin(String pin) =>
      _storage.write(key: 'btapp_admin_pin', value: pin);
}

class BTapp extends StatelessWidget {
  const BTapp({super.key, this.pinStore = const SecurePinStore()});

  final PinStore pinStore;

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
      home: QuickAccessPage(pinStore: pinStore),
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
  const QuickAccessPage({super.key, required this.pinStore});

  final PinStore pinStore;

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

  bool _loading = true;
  String? _adminPin;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final pin = await widget.pinStore.readPin();
    if (!mounted) return;
    setState(() {
      _adminPin = pin;
      _loading = false;
    });
  }

  Future<void> _saveInitialPin(String pin) async {
    await widget.pinStore.writePin(pin);
    if (!mounted) return;
    setState(() => _adminPin = pin);
  }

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
    final entered = await _askPin(context, 'ورود به مدیریت', 'رمز چهاررقمی مدیر');
    if (!mounted || entered == null) return;
    if (entered != _adminPin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رمز عبور صحیح نیست.')),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminPage(pinStore: widget.pinStore),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_adminPin == null) {
      return PinSetupPage(onSave: _saveInitialPin);
    }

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
                        icon: const Icon(Icons.lock_outline),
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

class PinSetupPage extends StatefulWidget {
  const PinSetupPage({super.key, required this.onSave});

  final Future<void> Function(String pin) onSave;

  @override
  State<PinSetupPage> createState() => _PinSetupPageState();
}

class _PinSetupPageState extends State<PinSetupPage> {
  final _pin = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_pin.text.length != 4 || _confirm.text.length != 4) {
      setState(() => _error = 'رمز باید دقیقاً چهار رقم باشد.');
      return;
    }
    if (_pin.text != _confirm.text) {
      setState(() => _error = 'دو رمز واردشده یکسان نیستند.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    await widget.onSave(_pin.text);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.admin_panel_settings_outlined, size: 48, color: Color(0xFF174D38)),
                    const SizedBox(height: 16),
                    const Text('تعریف رمز مدیر', textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    const Text('برای محافظت از بخش مدیریت، یک رمز چهاررقمی تعیین کنید. این کار را خودتان پیش از تحویل برنامه به خانم بستانی انجام دهید.',
                      textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    _PinField(controller: _pin, label: 'رمز چهاررقمی جدید'),
                    const SizedBox(height: 12),
                    _PinField(controller: _confirm, label: 'تکرار رمز'),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(_error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _saving ? null : _submit,
                      child: Text(_saving ? 'در حال ذخیره...' : 'ثبت رمز و ورود به برنامه'),
                    ),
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
  const AdminPage({super.key, required this.pinStore});

  final PinStore pinStore;

  Future<void> _changePin(BuildContext context) async {
    final current = await _askPin(context, 'تغییر رمز مدیر', 'رمز فعلی');
    if (!context.mounted || current == null) return;
    if (current != await pinStore.readPin()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رمز فعلی صحیح نیست.')),
      );
      return;
    }
    final next = await _askPin(context, 'تعیین رمز جدید', 'رمز جدید چهاررقمی');
    if (!context.mounted || next == null) return;
    final confirm = await _askPin(context, 'تأیید رمز جدید', 'تکرار رمز جدید');
    if (!context.mounted || confirm == null) return;
    if (next != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('دو رمز جدید یکسان نیستند.')),
      );
      return;
    }
    await pinStore.writePin(next);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('رمز مدیر تغییر کرد.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('مدیریت BTapp')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const ListTile(
              leading: Icon(Icons.lock_outline),
              title: Text('بخش مدیریت با رمز محافظت می‌شود.'),
              subtitle: Text('چهار دکمه دسترسی سریع بدون رمز فعال می‌مانند.'),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.password),
              title: const Text('تغییر رمز مدیر'),
              subtitle: const Text('رمز جدید باید دقیقاً چهار رقم باشد.'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => _changePin(context),
            ),
          ],
        ),
      ),
    );
  }
}

Future<String?> _askPin(BuildContext context, String title, String label) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Text(title),
        content: _PinField(controller: controller, label: label),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.length == 4) {
                Navigator.pop(dialogContext, controller.text);
              }
            },
            child: const Text('تأیید'),
          ),
        ],
      ),
    ),
  ).whenComplete(controller.dispose);
}

class _PinField extends StatelessWidget {
  const _PinField({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: true,
      keyboardType: TextInputType.number,
      maxLength: 4,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
      ],
      textAlign: TextAlign.center,
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        border: const OutlineInputBorder(),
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
