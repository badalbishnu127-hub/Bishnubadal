import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/failure.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/booking_widgets.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/map_view.dart';
import '../../data/models/models.dart';
import '../../data/repositories/booking_repository.dart';
import '../../data/services/geocoding_service.dart';
import '../../routing/app_router.dart';
import '../common/location_helper.dart';
import '../session/session_providers.dart';

enum _PickMode { none, pickup, destination }

class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({
    super.key,
    this.initialCondition = PatientCondition.normal,
    this.initialCaseType = CaseType.medical,
    this.initialRequester = RequesterRelation.self,
  });
  final PatientCondition initialCondition;
  final CaseType initialCaseType;
  final RequesterRelation initialRequester;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final _mapKey = GlobalKey<MapViewState>();
  final _notes = TextEditingController();
  final _patientName = TextEditingController();
  late PatientCondition _condition = widget.initialCondition;
  late CaseType _caseType = widget.initialCaseType;
  late RequesterRelation _requester = widget.initialRequester;
  int _injured = 1;
  AmbulanceType _type = AmbulanceType.any;
  Place? _pickup;
  Place? _destination;
  _PickMode _mode = _PickMode.none;
  (double, double)? _cameraCenter;
  List<NearbyAmbulance> _nearby = const [];
  FareQuote? _quote;
  bool _quoteLoading = false;
  bool _locating = true;
  Timer? _nearbyTimer;
  final String _requestId = BookingRepository.newClientRequestId();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _locate());
  }

  @override
  void dispose() {
    _nearbyTimer?.cancel();
    _notes.dispose();
    _patientName.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    final pos = await obtainPosition(context, ref);
    if (!mounted) return;
    setState(() => _locating = false);
    if (pos == null) return;
    final address = await ref.read(geocodingServiceProvider).addressFor(pos.latitude, pos.longitude);
    if (!mounted) return;
    setState(() => _pickup = Place(lat: pos.latitude, lng: pos.longitude, address: address));
    _mapKey.currentState?.moveTo(pos.latitude, pos.longitude);
    _refreshNearby();
    _nearbyTimer?.cancel();
    _nearbyTimer = Timer.periodic(const Duration(seconds: 30), (_) => _refreshNearby());
  }

  Future<void> _refreshNearby() async {
    final p = _pickup;
    if (p == null) return;
    try {
      final list = await ref.read(bookingRepositoryProvider).nearbyAmbulances(p.lat, p.lng, type: _type);
      if (mounted) setState(() => _nearby = list);
    } catch (_) {
      // Non-critical: the booking still works without the preview.
    }
  }

  Future<void> _refreshQuote() async {
    final p = _pickup, d = _destination;
    if (p == null || d == null) {
      setState(() => _quote = null);
      return;
    }
    setState(() => _quoteLoading = true);
    try {
      final q = await ref.read(bookingRepositoryProvider).fareEstimate(p, d, _type);
      if (mounted) setState(() => _quote = q);
    } catch (_) {
      if (mounted) setState(() => _quote = null);
    } finally {
      if (mounted) setState(() => _quoteLoading = false);
    }
  }

  Future<void> _confirmPick() async {
    final c = _cameraCenter;
    if (c == null) return;
    final mode = _mode;
    setState(() => _mode = _PickMode.none);
    final address = await ref.read(geocodingServiceProvider).addressFor(c.$1, c.$2);
    final place = Place(lat: c.$1, lng: c.$2, address: address);
    if (!mounted) return;
    setState(() {
      if (mode == _PickMode.pickup) {
        _pickup = place;
      } else {
        _destination = place;
      }
    });
    if (mode == _PickMode.pickup) _refreshNearby();
    _refreshQuote();
  }

  Future<void> _searchDestination() async {
    final result = await showModalBottomSheet<Place>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const PlaceSearchSheet(),
    );
    if (result == null || !mounted) return;
    setState(() => _destination = result);
    _refreshQuote();
  }

  Future<void> _submit() async {
    final l = context.l10n;
    final pickup = _pickup;
    if (pickup == null) {
      await _locate();
      return;
    }
    if (_destination == null && _condition != PatientCondition.critical) {
      showSnack(context, l.selectDestination, error: true);
      return;
    }
    if (_condition == PatientCondition.critical) {
      final ok = await confirmDialog(context, title: l.confirmRequestTitle, body: l.confirmCriticalBody, confirmLabel: l.requestCritical);
      if (!ok || !mounted) return;
    }
    try {
      final id = await ref.read(bookingRepositoryProvider).createBooking(
            condition: _condition,
            caseType: _caseType,
            requesterRelation: _requester,
            injuredCount: _injured,
            pickup: pickup,
            destination: _destination,
            ambulanceType: _type,
            notes: _notes.text,
            patientName: _patientName.text,
            clientRequestId: _requestId,
          );
      if (mounted) context.pushReplacement(Routes.tracking(id));
    } on AppFailure catch (e) {
      if (!mounted) return;
      final existing = (e.details is Map) ? (e.details as Map)['bookingId'] as String? : null;
      if (e.code == 'already-exists' && existing != null) {
        showSnack(context, l.alreadyActive);
        context.pushReplacement(Routes.tracking(existing));
      } else {
        showSnack(context, e.message, error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = ref.watch(localeProvider).languageCode;
    final pins = <MapPin>[
      if (_pickup != null && _mode == _PickMode.none)
        MapPin(id: 'pickup', lat: _pickup!.lat, lng: _pickup!.lng, kind: PinKind.pickup, title: l.pickup),
      if (_destination != null && _mode == _PickMode.none)
        MapPin(id: 'dest', lat: _destination!.lat, lng: _destination!.lng, kind: PinKind.destination, title: l.destination),
      for (final a in _nearby)
        MapPin(id: 'amb-${a.ref}', lat: a.lat, lng: a.lng, kind: PinKind.ambulance, title: a.type.label(l)),
    ];
    final nearest = _nearby.isEmpty ? null : _nearby.first;

    return Scaffold(
      appBar: AppBar(title: Text(l.findAmbulance)),
      body: Column(
        children: [
          const OfflineBanner(),
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.36,
            child: Stack(
              children: [
                MapView(
                  key: _mapKey,
                  pins: pins,
                  fitToPins: _mode == _PickMode.none,
                  onCameraMove: (lat, lng) => _cameraCenter = (lat, lng),
                ),
                if (_mode != _PickMode.none) ...[
                  CenterPin(color: _mode == _PickMode.pickup ? AppColors.red : AppColors.info),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 12,
                    child: FilledButton(
                      onPressed: _confirmPick,
                      child: Text(_mode == _PickMode.pickup ? l.setPickupHere : l.setDestinationHere),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(padding: const EdgeInsets.all(10), child: Text(l.pickOnMap, textAlign: TextAlign.center)),
                    ),
                  ),
                ],
                if (_locating) const Positioned(top: 12, right: 12, child: CircularProgressIndicator()),
                Positioned(
                  right: 12,
                  bottom: _mode == _PickMode.none ? 12 : 72,
                  child: FloatingActionButton.small(
                    heroTag: 'locate',
                    backgroundColor: Colors.white,
                    onPressed: _locate,
                    tooltip: l.useMyLocation,
                    child: const Icon(Icons.my_location, color: AppColors.navy),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.my_location, color: AppColors.red),
                        title: Text(l.pickup, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                        subtitle: Text(
                          _pickup?.displayName ?? (_locating ? l.loading : l.currentLocation),
                          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit_location_alt_outlined),
                          onPressed: () => setState(() => _mode = _PickMode.pickup),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.local_hospital, color: AppColors.navy),
                        title: Text(
                          _condition == PatientCondition.critical ? l.destinationOptionalCritical : l.destination,
                          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                        subtitle: Text(
                          _destination?.displayName ?? l.searchDestination,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _destination == null ? AppColors.textMuted : AppColors.navy,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: _searchDestination,
                        trailing: IconButton(
                          icon: const Icon(Icons.pin_drop_outlined),
                          onPressed: () => setState(() => _mode = _PickMode.destination),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.airport_shuttle, size: 18, color: AppColors.textMuted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        nearest == null ? l.nearbyAmbulances(0) : '${l.nearbyAmbulances(_nearby.length)} · ${l.nearestEta(nearest.etaMinutes)}',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SectionTitle(l.whoNeedsAmbulance),
                RequesterSelector(value: _requester, onChanged: (r) => setState(() => _requester = r)),
                if (_requester != RequesterRelation.self)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(l.requesterSharedNotice, style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                  ),
                const SizedBox(height: 8),
                SectionTitle(l.whatHappened),
                CaseTypeSelector(value: _caseType, onChanged: (c) => setState(() => _caseType = c)),
                if (_caseType == CaseType.accident) ...[
                  const SizedBox(height: 12),
                  SectionTitle(l.howManyInjured),
                  InjuredCountSelector(value: _injured, onChanged: (n) => setState(() => _injured = n)),
                ],
                const SizedBox(height: 16),
                SectionTitle(l.patientCondition),
                ConditionSelector(value: _condition, onChanged: (c) => setState(() => _condition = c)),
                const SizedBox(height: 8),
                SectionTitle(l.ambulanceType),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in AmbulanceType.values)
                      ChoiceChip(
                        label: Text(t.label(l)),
                        selected: _type == t,
                        selectedColor: AppColors.navy,
                        labelStyle: TextStyle(color: _type == t ? Colors.white : AppColors.navy, fontWeight: FontWeight.w600),
                        showCheckmark: false,
                        onSelected: (_) {
                          setState(() => _type = t);
                          _refreshNearby();
                          _refreshQuote();
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _patientName,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: '${l.patientName} (${l.optional})',
                    helperText: _requester == RequesterRelation.bystander ? l.patientNameUnknownHint : null,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notes,
                  maxLength: 300,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: l.notesForDriver),
                ),
                if (_destination != null) ...[
                  AppCard(
                    child: Row(
                      children: [
                        const Icon(Icons.payments_outlined, color: AppColors.navy),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.estimatedFare, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                              if (_quoteLoading)
                                const LinearProgressIndicator()
                              else if (_quote != null)
                                Text(
                                  '${l.fareRange(Fmt.npr(_quote!.fare.low, locale: locale), Fmt.npr(_quote!.fare.high, locale: locale))}'
                                  ' · ${l.distanceKm(Fmt.km(_quote!.distanceKm))}',
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                                )
                              else
                                const Text('—'),
                              const SizedBox(height: 4),
                              Text('${l.cashPayment}. ${l.approxNote}',
                                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (_condition == PatientCondition.critical) ...[
                  const EmergencyCallCard(compact: true),
                  const SizedBox(height: 12),
                ],
                BusyButton(
                  key: const Key('submit-booking'),
                  label: _condition == PatientCondition.critical ? l.requestCritical : l.requestAmbulance,
                  icon: _condition == PatientCondition.critical ? Icons.emergency : Icons.airport_shuttle,
                  color: _condition.color,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet that searches places by name; pops the chosen [Place].
class PlaceSearchSheet extends ConsumerStatefulWidget {
  const PlaceSearchSheet({super.key, this.hint});
  final String? hint;

  @override
  ConsumerState<PlaceSearchSheet> createState() => _PlaceSearchSheetState();
}

class _PlaceSearchSheetState extends ConsumerState<PlaceSearchSheet> {
  final _ctrl = TextEditingController();
  Timer? _debounce;
  List<Place> _results = const [];
  bool _loading = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () async {
      setState(() => _loading = true);
      final r = await ref.read(geocodingServiceProvider).search(q);
      if (mounted) {
        setState(() {
          _results = r;
          _loading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _ctrl,
                autofocus: true,
                onChanged: _onChanged,
                decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: widget.hint ?? l.searchDestination),
              ),
            ),
            if (_loading) const LinearProgressIndicator(),
            Expanded(
              child: ListView.separated(
                itemCount: _results.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (_, i) => ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(_results[i].displayName),
                  onTap: () => Navigator.pop(context, _results[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
