import 'package:flutter/material.dart';

import 'app_state.dart';
import 'ui/screens/clean_screen.dart';
import 'ui/screens/data_screen.dart';
import 'ui/screens/eda_screen.dart';
import 'ui/screens/learn_screen.dart';
import 'ui/screens/model_screen.dart';
import 'ui/screens/settings_screen.dart';

void main() => runApp(DsMlApp(state: AppState()));


class DsMlApp extends StatelessWidget {
  const DsMlApp({super.key, required this.state});
  final AppState state;

  ThemeData _theme(Brightness b) => ThemeData(
        useMaterial3: true,
        brightness: b,
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1BBF6A), brightness: b),
      );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DS ML Lab',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: HomeShell(state: state),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.state});
  final AppState state;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final pages = <(IconData, String, Widget)>[
          (Icons.table_chart_outlined, s.tr('Data', 'Data'), DataScreen(state: s)),
          (Icons.cleaning_services_outlined, s.tr('Clean', 'Clean'), CleanScreen(state: s)),
          (Icons.insights_outlined, 'EDA', EdaScreen(state: s)),
          (Icons.psychology_outlined, s.tr('Model', 'Model'), ModelScreen(state: s)),
          (Icons.school_outlined, s.tr('Sikne', 'Learn'), LearnScreen(state: s)),
        ];
        final wide = MediaQuery.sizeOf(context).width >= 840;
        final body = SafeArea(child: pages[tab].$3);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Data Science ML Lab'),
            actions: [
              TextButton(
                onPressed: s.toggleLang,
                child: Text(s.lang == Lang.ne ? 'EN' : 'नेपाली'),
              ),
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => SettingsScreen(state: s))),
              ),
            ],
          ),
          // Tablet / computer ma side menu, phone ma tala menu
          body: wide
              ? Row(children: [
                  NavigationRail(
                    selectedIndex: tab,
                    onDestinationSelected: (i) => setState(() => tab = i),
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (final p in pages)
                        NavigationRailDestination(icon: Icon(p.$1), label: Text(p.$2))
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: body),
                ])
              : body,
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: tab,
                  onDestinationSelected: (i) => setState(() => tab = i),
                  destinations: [
                    for (final p in pages) NavigationDestination(icon: Icon(p.$1), label: p.$2)
                  ],
                ),
        );
      },
    );
  }
}
