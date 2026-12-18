import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../theme.dart';

class OnboardingScreen extends StatelessWidget {
  final AppState state;
  const OnboardingScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Align(
              alignment: Alignment.centerRight,
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'ne', label: Text('नेपाली')),
                  ButtonSegment(value: 'en', label: Text('English')),
                ],
                selected: {state.settings.language},
                onSelectionChanged: (v) => state.updateSettings((x) => x.language = v.first),
              ),
            ),
            const Spacer(),
            const Icon(Icons.shield, size: 96, color: C.sos),
            const SizedBox(height: 12),
            const Text('GPVC',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: 4)),
            const Text('Girls Protection Voice Command',
                textAlign: TextAlign.center, style: TextStyle(color: C.text2)),
            const SizedBox(height: 10),
            Text(s.t('tagline'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: C.pink, fontWeight: FontWeight.w700)),
            const SizedBox(height: 28),
            Text(s.t('welcome_body'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 14),
            Text(s.t('privacy_note'),
                textAlign: TextAlign.center, style: const TextStyle(color: C.text2)),
            const Spacer(),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: C.sos),
              onPressed: () async {
                await state.updateSettings((x) => x.onboarded = true);
                await state.refreshStatus();
              },
              child: Text(s.t('get_started')),
            ),
          ]),
        ),
      ),
    );
  }
}
