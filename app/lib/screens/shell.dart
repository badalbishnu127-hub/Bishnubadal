import 'package:flutter/material.dart';

import '../services/app_state.dart';
import 'active_alert_screen.dart';
import 'contacts_screen.dart';
import 'countdown_screen.dart';
import 'history_screen.dart';
import 'lock_screen.dart';
import 'register_screen.dart';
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

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  int _tab = 0;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Security wall: lock again after a minute in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused) _pausedAt = DateTime.now();
    if (s == AppLifecycleState.resumed) {
      final at = _pausedAt;
      _pausedAt = null;
      if (at != null && DateTime.now().difference(at) > const Duration(minutes: 1) && widget.state.phase == Phase.idle) {
        widget.state.lock();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = widget.state;
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) {
        if (!st.settings.onboarded) return OnboardingScreen(state: st);
        if (!st.registered) return RegisterScreen(state: st);
        if (st.locked && (st.phase == Phase.idle || st.phase == Phase.checkIn)) return LockScreen(state: st);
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
