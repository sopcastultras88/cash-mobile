import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/l10n_ext.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';
import '../notifications/notifications_screen.dart';
import '../route/route_screen.dart';

/// Оболочка приложения: четыре раздела внизу, как в макетах.
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;

  static const _placeholders = <String>[
    'Уведомления появятся в день 7',
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final brigade = state.brigade;
    final titles = <String>[
      context.l10n.home,
      context.l10n.route,
      context.l10n.notifications,
      context.l10n.profile,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titles[_index], style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            if (brigade != null && _index == 0)
              Text(
                brigade.name + ' · ' + brigade.vehicle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
                    ),
              ),
          ],
        ),
        actions: [
          if (_index == 3)
            IconButton(
              tooltip: context.l10n.logout,
              icon: const Icon(Icons.logout),
              onPressed: () {
                context.read<AppState>().signOut();
                Navigator.of(context)
                    .pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
              },
            ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: [
          const HomeScreen(),
          const RouteScreen(),
          const NotificationsScreen(),
          _profile(context),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: context.l10n.home),
          NavigationDestination(icon: const Icon(Icons.route_outlined), selectedIcon: const Icon(Icons.route), label: context.l10n.route),
          NavigationDestination(
              icon: const Icon(Icons.notifications_none),
              selectedIcon: const Icon(Icons.notifications),
              label: context.l10n.notifications),
          NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: context.l10n.profile),
        ],
      ),
    );
  }

  Widget _placeholder(BuildContext context, String text, IconData icon) {
    final t = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 34, color: t.colorScheme.onSurface.withValues(alpha: 0.3)),
          const SizedBox(height: 10),
          Text(text, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.55))),
        ],
      ),
    );
  }

  Widget _profile(BuildContext context) {
    final state = context.watch<AppState>();
    final t = Theme.of(context);
    final brigade = state.brigade;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(state.user?.name ?? '', style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  brigade == null ? '' : brigade.name + ' · ' + brigade.vehicle,
                  style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6)),
                ),
                if (brigade != null) ...[
                  const SizedBox(height: 10),
                  Text('Бригадир: ' + brigade.foreman, style: t.textTheme.bodySmall),
                  Text('Водитель: ' + brigade.driver, style: t.textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(context.l10n.language),
                trailing: DropdownButton<String>(
                  value: state.locale.languageCode,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 'ru', child: Text('Русский')),
                    DropdownMenuItem(value: 'az', child: Text('Azərbaycanca')),
                    DropdownMenuItem(value: 'en', child: Text('English')),
                  ],
                  onChanged: (v) {
                    if (v != null) state.setLocale(Locale(v));
                  },
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: Text(context.l10n.theme),
                trailing: SegmentedButton<AppThemeKind>(
                  segments: const [
                    ButtonSegment(value: AppThemeKind.bs, label: Text('BS/2')),
                    ButtonSegment(value: AppThemeKind.alternative, label: Text('Alt')),
                  ],
                  selected: {state.theme},
                  onSelectionChanged: (s) => state.setTheme(s.first),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.cloud_outlined),
            title: Text('Источник данных'),
            subtitle: Text(state.isRemote ? 'мок-сервер' : 'локальная копия'),
          ),
        ),
      ],
    );
  }
}
