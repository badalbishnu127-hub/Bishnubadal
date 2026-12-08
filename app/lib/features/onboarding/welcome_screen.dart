import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/booking_widgets.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/common.dart';
import '../../routing/app_router.dart';
import '../session/session_providers.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(localeProvider).languageCode;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: [
            Row(
              children: [
                const AmbulinkLogo(size: 44),
                const SizedBox(width: 10),
                const AmbulinkWordmark(size: 22),
                const Spacer(),
                SegmentedButton<String>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(visualDensity: VisualDensity.compact),
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('EN')),
                    ButtonSegment(value: 'ne', label: Text('ने')),
                  ],
                  selected: {lang},
                  onSelectionChanged: (s) => ref.read(localeProvider.notifier).set(s.first),
                ),
              ],
            ),
            const SizedBox(height: 36),
            Container(
              height: 180,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.red, AppColors.redDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Stack(
                children: [
                  Positioned(right: -20, bottom: -30, child: Icon(Icons.airport_shuttle, size: 190, color: Colors.white.withValues(alpha: 0.15))),
                  const Padding(
                    padding: EdgeInsets.all(22),
                    child: Align(alignment: Alignment.topLeft, child: AmbulinkLogo(size: 64, inverted: true)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text(l.welcomeTitle, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            Text(l.welcomeBody, style: const TextStyle(color: AppColors.textMuted, fontSize: 15.5)),
            const SizedBox(height: 20),
            for (final p in [
              (Icons.verified_user, l.welcomePoint1),
              (Icons.priority_high_rounded, l.welcomePoint2),
              (Icons.share_location, l.welcomePoint3),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(color: AppColors.redSoft, borderRadius: BorderRadius.circular(10)),
                      child: Icon(p.$1, color: AppColors.red, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(p.$2, style: const TextStyle(fontWeight: FontWeight.w600))),
                  ],
                ),
              ),
            const SizedBox(height: 28),
            FilledButton(
              key: const Key('get-started'),
              onPressed: () => context.push(Routes.login),
              child: Text(l.getStarted),
            ),
            const SizedBox(height: 16),
            const EmergencyCallCard(compact: true),
            const SizedBox(height: 16),
            Text(l.emergencyDisclaimer, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}
