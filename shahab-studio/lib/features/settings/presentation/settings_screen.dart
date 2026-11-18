import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        Text(
          'تنظیمات استودیو',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 12),
        ListTile(
          leading: Icon(Icons.lock_outline),
          title: Text('حریم خصوصی'),
          subtitle: Text('طراحی با اولویت پردازش و نگهداری محلی اطلاعات.'),
        ),
        Divider(),
        ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('درباره برنامه'),
          subtitle: Text('SHAHAB STUDIO — مکمل شخصی CHAYSA App'),
        ),
      ],
    );
  }
}
