import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../theme.dart';

class CountdownScreen extends StatelessWidget {
  final AppState state;
  const CountdownScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    return Scaffold(
      backgroundColor: C.sosDeep,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const Spacer(),
            const Icon(Icons.warning_amber_rounded, size: 72),
            const SizedBox(height: 12),
            Text(s.t('sending_in'),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            Text('${state.countdownLeft}',
                style: const TextStyle(fontSize: 120, fontWeight: FontWeight.w900)),
            if (state.lastAssessment != null)
              Text('${s.t('risk')}: ${state.lastAssessment!.risk.name.toUpperCase()}',
                  style: const TextStyle(color: Colors.white70)),
            const Spacer(),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: C.sosDeep),
              onPressed: state.sendNow,
              child: Text(s.t('send_now')),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(64),
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white, width: 2),
                textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              onPressed: state.cancelCountdown,
              child: Text(s.t('cancel_alert')),
            ),
          ]),
        ),
      ),
    );
  }
}
