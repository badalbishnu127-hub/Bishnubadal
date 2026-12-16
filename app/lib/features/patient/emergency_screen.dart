import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/failure.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/booking_widgets.dart';
import '../../core/widgets/common.dart';
import '../../data/models/models.dart';
import '../../data/repositories/booking_repository.dart';
import '../../data/services/geocoding_service.dart';
import '../../routing/app_router.dart';
import '../common/location_helper.dart';
import '../session/session_providers.dart';

/// One-tap CRITICAL request using the current location. Always offers 102 first.
class EmergencyScreen extends ConsumerStatefulWidget {
  const EmergencyScreen({super.key, this.initialCaseType = CaseType.medical, this.initialRequester = RequesterRelation.self});
  final CaseType initialCaseType;
  final RequesterRelation initialRequester;

  @override
  ConsumerState<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends ConsumerState<EmergencyScreen> {
  final _notes = TextEditingController();
  final String _requestId = BookingRepository.newClientRequestId();
  late CaseType _caseType = widget.initialCaseType;
  late RequesterRelation _requester = widget.initialRequester;
  int _injured = 1;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _requestCritical() async {
    final l = context.l10n;
    final active = ref.read(activeBookingProvider).value;
    if (active != null) {
      context.pushReplacement(Routes.tracking(active.id));
      return;
    }
    final ok = await confirmDialog(context, title: l.confirmRequestTitle, body: l.confirmCriticalBody, confirmLabel: l.requestCritical);
    if (!ok || !mounted) return;
    final pos = await obtainPosition(context, ref);
    if (pos == null || !mounted) return;
    final address = await ref.read(geocodingServiceProvider).addressFor(pos.latitude, pos.longitude);
    try {
      final id = await ref.read(bookingRepositoryProvider).createBooking(
            condition: PatientCondition.critical,
            caseType: _caseType,
            requesterRelation: _requester,
            injuredCount: _injured,
            pickup: Place(lat: pos.latitude, lng: pos.longitude, address: address),
            ambulanceType: AmbulanceType.any,
            notes: _notes.text,
            clientRequestId: _requestId,
          );
      if (mounted) context.pushReplacement(Routes.tracking(id));
    } on AppFailure catch (e) {
      if (!mounted) return;
      final existing = (e.details is Map) ? (e.details as Map)['bookingId'] as String? : null;
      if (existing != null) {
        context.pushReplacement(Routes.tracking(existing));
      } else {
        showSnack(context, e.message, error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(l.emergencyTitle),
        backgroundColor: AppColors.red,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const OfflineBanner(),
          Text(l.emergencyCallFirst, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.redDark)),
          const SizedBox(height: 8),
          Text(l.emergencyCallFirstBody, style: const TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('emergency-call-102'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64), backgroundColor: AppColors.redDark),
            onPressed: () => callNumber(context, AppConfig.ambulanceEmergencyNumber),
            icon: const Icon(Icons.call, size: 28),
            label: Text(l.call102, style: const TextStyle(fontSize: 18)),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => callNumber(context, AppConfig.policeEmergencyNumber),
            icon: const Icon(Icons.local_police_outlined),
            label: Text(l.police100),
          ),
          const SizedBox(height: 28),
          const Divider(),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppColors.criticalSoft, borderRadius: BorderRadius.circular(12)),
                child: Icon(PatientCondition.critical.icon, color: AppColors.critical),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${PatientCondition.critical.label(l).toUpperCase()} — ${PatientCondition.critical.description(l)}',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.critical),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SectionTitle(l.whatHappened),
          CaseTypeSelector(value: _caseType, onChanged: (c) => setState(() => _caseType = c)),
          if (_caseType == CaseType.accident) ...[
            const SizedBox(height: 12),
            SectionTitle(l.howManyInjured),
            InjuredCountSelector(value: _injured, onChanged: (n) => setState(() => _injured = n)),
          ],
          const SizedBox(height: 16),
          SectionTitle(l.whoNeedsAmbulance),
          RequesterSelector(value: _requester, onChanged: (r) => setState(() => _requester = r)),
          const SizedBox(height: 4),
          Text(l.sendingYourLocation, style: const TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 12),
          TextField(controller: _notes, maxLength: 300, maxLines: 2, decoration: InputDecoration(labelText: l.notesForDriver)),
          BusyButton(
            key: const Key('request-critical'),
            label: l.requestCritical,
            icon: Icons.emergency,
            color: AppColors.critical,
            onPressed: _requestCritical,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () =>
                context.pushReplacement('${Routes.book}?condition=critical&case=${_caseType.wire}&for=${_requester.wire}'),
            child: Text('${l.destination} / ${l.ambulanceType} →'),
          ),
          const SizedBox(height: 12),
          Text(l.emergencyDisclaimer, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}
