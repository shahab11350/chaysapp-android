import 'package:flutter/material.dart';

import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/editor/data/content_store.dart';
import '../../features/editor/presentation/editor_screen.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/publishing/data/publishing_store.dart';
import '../../features/publishing/presentation/destinations_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';

class StudioShell extends StatefulWidget {
  const StudioShell({super.key});

  @override
  State<StudioShell> createState() => _StudioShellState();
}

class _StudioShellState extends State<StudioShell> {
  int _selectedIndex = 0;
  late final ContentStore _contentStore;
  late final PublishingStore _publishingStore;

  static const _destinations = <NavigationDestination>[
    NavigationDestination(
      icon: Icon(Icons.dashboard_outlined),
      selectedIcon: Icon(Icons.dashboard),
      label: 'خانه',
    ),
    NavigationDestination(
      icon: Icon(Icons.edit_note_outlined),
      selectedIcon: Icon(Icons.edit_note),
      label: 'ویرایشگر',
    ),
    NavigationDestination(
      icon: Icon(Icons.folder_outlined),
      selectedIcon: Icon(Icons.folder),
      label: 'آرشیو',
    ),
    NavigationDestination(
      icon: Icon(Icons.route_outlined),
      selectedIcon: Icon(Icons.route),
      label: 'مقصدها',
    ),
    NavigationDestination(
      icon: Icon(Icons.settings_outlined),
      selectedIcon: Icon(Icons.settings),
      label: 'تنظیمات',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _contentStore = ContentStore()..initialize();
    _publishingStore = PublishingStore()..initialize();
  }

  @override
  void dispose() {
    _contentStore.dispose();
    _publishingStore.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SHAHAB STUDIO',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          DashboardScreen(onOpenEditor: () => _selectTab(1)),
          EditorScreen(store: _contentStore, publishingStore: _publishingStore),
          LibraryScreen(store: _contentStore, publishingStore: _publishingStore),
          DestinationsScreen(store: _publishingStore),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        destinations: _destinations,
        onDestinationSelected: _selectTab,
      ),
    );
  }
}
