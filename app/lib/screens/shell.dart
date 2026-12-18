import 'package:flutter/material.dart';

import '../services/app_state.dart';
import 'active_alert_screen.dart';
import 'contacts_screen.dart';
import 'countdown_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';
import 'settings_screen.dart';
import 'welfare_screen.dart';

class Shell extends StatefulWidget {
  final AppState state;
  const Shell({super.key, required this.state});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final st = widget.state;
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) {
        if (!st.settings.onboarded) return OnboardingScreen(state: st);
        switch (st.phase) {
          case Phase.countdown:
            return CountdownScreen(state: st);
          case Phase.active:
            return ActiveAlertScreen(state: st);
          case Phase.idle:
          case Phase.checkIn:
            break;
        }
        final s = st.s;
        final pages = [
          HomeScreen(state: st, onOpenTab: (i) => setState(() => _tab = i)),
          ContactsScreen(state: st),
          WelfareScreen(state: st),
          HistoryScreen(state: st),
          SettingsScreen(state: st),
        ];
        return Scaffold(
          body: SafeArea(child: pages[_tab]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              const NavigationDestination(icon: Icon(Icons.shield_outlined), label: 'GPVC'),
              NavigationDestination(icon: const Icon(Icons.people_outline), label: s.t('contacts')),
              NavigationDestination(icon: const Icon(Icons.favorite_outline), label: s.t('welfare')),
              NavigationDestination(icon: const Icon(Icons.history), label: s.t('history')),
              NavigationDestination(icon: const Icon(Icons.settings_outlined), label: s.t('settings')),
            ],
          ),
        );
      },
    );
  }
}
