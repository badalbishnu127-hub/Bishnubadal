import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/failure.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/map_view.dart';
import '../../data/models/models.dart';
import '../../data/repositories/booking_repository.dart';
import '../../data/services/geocoding_service.dart';
import '../../routing/app_router.dart';
import '../common/location_helper.dart';
import '../patient/booking_screen.dart' show PlaceSearchSheet;
import '../session/session_providers.dart';

enum _PickMode { none, pickup, drop }

/// Ride sharing and parcel delivery: pick up, drop, choose bike or car, see the fare, book.
/// With [delivery] the screen also asks what is sent, its size, the receiver and who pays.
class RideBookingScreen extends ConsumerStatefulWidget {
  const RideBookingScreen({super.key, this.initialVehicle, this.delivery = false});
  final RideVehicle? initialVehicle;
  final bool delivery;

  @override
  ConsumerState<RideBookingScreen> createState() => _RideBookingScreenState();
}

class _RideBookingScreenState extends ConsumerState<RideBookingScreen> {
  final _mapKey = GlobalKey<MapViewState>();
  final _notes = TextEditingController();
  final _item = TextEditingController();
  final _receiverName = TextEditingController();
  final _receiverPhone = TextEditingController();
  final _senderName = TextEditingController();
  final _senderPhone = TextEditingController();
  final _itemValue = TextEditingController();
  final _passengerName = TextEditingController();
  final _passengerPhone = TextEditingController();
  bool _forSomeoneElse = false;
  PackageSize _size = PackageSize.small;
  DeliveryPayer _payer = DeliveryPayer.sender;
  late RideVehicle _vehicle = widget.initialVehicle ?? RideVehicle.bike;
  int _seats = 1;
  Place? _pickup;
  Place? _drop;
  _PickMode _mode = _PickMode.none;
  (double, double)? _cameraCenter;
  RideQuotes? _quotes;
  bool _loadingQuotes = false;
  bool _locating = true;
  final String _requestId = BookingRepository.newClientRequestId();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _locate());
  }

  @override
  void dispose() {
    for (final c in [_notes, _item, _receiverName, _receiverPhone, _senderName, _senderPhone, _itemValue, _passengerName, _passengerPhone]) {
      c.dispose();
    }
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
    _refreshQuotes();
  }

  Future<void> _refreshQuotes() async {
    final p = _pickup, d = _drop;
    if (p == null || d == null) {
      setState(() => _quotes = null);
      return;
    }
    setState(() => _loadingQuotes = true);
    try {
      final repo = ref.read(bookingRepositoryProvider);
      final q = widget.delivery ? await repo.deliveryQuotes(p, d, _size) : await repo.rideQuotes(p, d);
      if (mounted) setState(() => _quotes = q);
    } catch (_) {
      if (mounted) setState(() => _quotes = null);
    } finally {
      if (mounted) setState(() => _loadingQuotes = false);
    }
  }

  Future<void> _confirmPick() async {
    final c = _cameraCenter;
    if (c == null) return;
    final mode = _mode;
    setState(() => _mode = _PickMode.none);
    final address = await ref.read(geocodingServiceProvider).addressFor(c.$1, c.$2);
    if (!mounted) return;
    final place = Place(lat: c.$1, lng: c.$2, address: address);
    setState(() {
      if (mode == _PickMode.pickup) {
        _pickup = place;
      } else {
        _drop = place;
      }
    });
    _refreshQuotes();
  }

  Future<void> _searchDrop() async {
    final l = context.l10n;
    final result = await showModalBottomSheet<Place>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => PlaceSearchSheet(hint: l.whereTo),
    );
    if (result == null || !mounted) return;
    setState(() => _drop = result);
    _refreshQuotes();
  }

  RideQuote? get _selectedQuote {
    for (final q in _quotes?.options ?? const <RideQuote>[]) {
      if (q.vehicle == _vehicle) return q;
    }
    return null;
  }

  Future<void> _submit() async {
    final l = context.l10n;
    final pickup = _pickup;
    if (pickup == null) {
      await _locate();
      return;
    }
    final drop = _drop;
    if (drop == null) {
      showSnack(context, l.selectDrop, error: true);
      return;
    }
    if (widget.delivery) {
      final phone = Validators.normalizePhone(_receiverPhone.text);
      if (_item.text.trim().length < 2) {
        showSnack(context, '${l.whatAreYouSending}: ${l.required}', error: true);
        return;
      }
      if (_receiverName.text.trim().length < 2) {
        showSnack(context, '${l.receiverName}: ${l.required}', error: true);
        return;
      }
      if (phone == null) {
        showSnack(context, '${l.receiverPhone}: ${l.invalidPhone}', error: true);
        return;
      }
      String? senderPhone;
      if (_senderPhone.text.trim().isNotEmpty) {
        senderPhone = Validators.normalizePhone(_senderPhone.text);
        if (senderPhone == null) {
          showSnack(context, '${l.senderPhone}: ${l.invalidPhone}', error: true);
          return;
        }
      }
      final value = _itemValue.text.trim().isEmpty ? null : double.tryParse(_itemValue.text.trim());
      if (_itemValue.text.trim().isNotEmpty && (value == null || value < 0)) {
        showSnack(context, '${l.itemValue}: ${l.required}', error: true);
        return;
      }
      try {
        final id = await ref.read(bookingRepositoryProvider).createDelivery(
              vehicle: _vehicle,
              size: _size,
              pickup: pickup,
              destination: drop,
              itemDescription: _item.text,
              receiverName: _receiverName.text,
              receiverPhone: phone,
              payer: _payer,
              senderName: _senderName.text,
              senderPhone: senderPhone,
              itemValue: value,
              notes: _notes.text,
              clientRequestId: _requestId,
            );
        if (mounted) context.pushReplacement(Routes.tracking(id));
      } on AppFailure catch (e) {
        if (mounted) _onFailure(e);
      }
      return;
    }
    String? passengerPhone;
    if (_forSomeoneElse) {
      passengerPhone = Validators.normalizePhone(_passengerPhone.text);
      if (_passengerName.text.trim().length < 2) {
        showSnack(context, '${l.passengerName}: ${l.required}', error: true);
        return;
      }
      if (passengerPhone == null) {
        showSnack(context, '${l.passengerPhone}: ${l.invalidPhone}', error: true);
        return;
      }
    }
    try {
      final id = await ref.read(bookingRepositoryProvider).createRide(
            passengerName: _forSomeoneElse ? _passengerName.text : null,
            passengerPhone: passengerPhone,
            vehicle: _vehicle,
            pickup: pickup,
            destination: drop,
            seats: _vehicle == RideVehicle.bike ? 1 : _seats,
            notes: _notes.text,
            clientRequestId: _requestId,
          );
      if (mounted) context.pushReplacement(Routes.tracking(id));
    } on AppFailure catch (e) {
      if (mounted) _onFailure(e);
    }
  }

  void _onFailure(AppFailure e) {
    final existing = (e.details is Map) ? (e.details as Map)['bookingId'] as String? : null;
    if (e.code == 'already-exists' && existing != null) {
      showSnack(context, context.l10n.alreadyActive);
      context.pushReplacement(Routes.tracking(existing));
    } else {
      showSnack(context, e.message, error: true);
    }
  }

  void _setSize(PackageSize size) {
    setState(() {
      _size = size;
      if (!size.fitsOn(_vehicle)) _vehicle = RideVehicle.car;
    });
    _refreshQuotes();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = ref.watch(localeProvider).languageCode;
    final pins = <MapPin>[
      if (_pickup != null && _mode == _PickMode.none)
        MapPin(id: 'pickup', lat: _pickup!.lat, lng: _pickup!.lng, kind: PinKind.pickup, title: l.pickup),
      if (_drop != null && _mode == _PickMode.none)
        MapPin(id: 'drop', lat: _drop!.lat, lng: _drop!.lng, kind: PinKind.destination, title: l.dropLocation),
    ];
    final quote = _selectedQuote;

    return Scaffold(
      appBar: AppBar(title: Text(widget.delivery ? l.sendParcel : l.bookRide)),
      body: Column(
        children: [
          const OfflineBanner(),
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.32,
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
                      child: Text(_mode == _PickMode.pickup ? l.setPickupHere : l.setDropHere),
                    ),
                  ),
                ],
                if (_locating) const Positioned(top: 12, right: 12, child: CircularProgressIndicator()),
                Positioned(
                  right: 12,
                  bottom: _mode == _PickMode.none ? 12 : 72,
                  child: FloatingActionButton.small(
                    heroTag: 'ride-locate',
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
                        leading: const Icon(Icons.trip_origin, color: AppColors.success),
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
                        key: const Key('ride-drop'),
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.place, color: AppColors.red),
                        title: Text(l.dropLocation, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                        subtitle: Text(
                          _drop?.displayName ?? l.whereTo,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _drop == null ? AppColors.textMuted : AppColors.navy,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: _searchDrop,
                        trailing: IconButton(
                          icon: const Icon(Icons.pin_drop_outlined),
                          onPressed: () => setState(() => _mode = _PickMode.drop),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (widget.delivery) ...[
                  SectionTitle(l.parcelSize),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final p in PackageSize.values)
                        ChoiceChip(
                          key: Key('parcel-${p.wire}'),
                          label: Text(p.label(l)),
                          selected: _size == p,
                          selectedColor: AppColors.navy,
                          labelStyle: TextStyle(color: _size == p ? Colors.white : AppColors.navy, fontWeight: FontWeight.w700),
                          showCheckmark: false,
                          onSelected: (_) => _setSize(p),
                        ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 12),
                    child: Text(_size.description(l), style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                  ),
                  TextField(
                    key: const Key('parcel-item'),
                    controller: _item,
                    maxLength: 120,
                    decoration: InputDecoration(labelText: l.whatAreYouSending, hintText: l.whatAreYouSendingHint),
                  ),
                  TextField(
                    key: const Key('parcel-value'),
                    controller: _itemValue,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: '${l.itemValue} (${l.optional})',
                      prefixText: 'Rs ',
                      helperText: l.itemValueHint,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SectionTitle(l.sender),
                  TextField(
                    controller: _senderName,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(labelText: '${l.senderName} (${l.optional})', helperText: l.senderDefaultHint),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _senderPhone,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(labelText: '${l.senderPhone} (${l.optional})', prefixText: '+977 '),
                  ),
                  const SizedBox(height: 16),
                  SectionTitle(l.receiver),
                  TextField(
                    controller: _receiverName,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(labelText: l.receiverName),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _receiverPhone,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(labelText: l.receiverPhone, prefixText: '+977 '),
                  ),
                  const SizedBox(height: 16),
                  SectionTitle(l.whoPays),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final p in DeliveryPayer.values)
                        ChoiceChip(
                          label: Text(p.label(l)),
                          selected: _payer == p,
                          selectedColor: AppColors.navy,
                          labelStyle: TextStyle(color: _payer == p ? Colors.white : AppColors.navy, fontWeight: FontWeight.w700),
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _payer = p),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                SectionTitle(l.chooseVehicle),
                if (_loadingQuotes) const LinearProgressIndicator(),
                for (final v in RideVehicle.values)
                  if (!widget.delivery || _size.fitsOn(v)) ...[
                  _VehicleOption(
                    vehicle: v,
                    delivery: widget.delivery,
                    selected: _vehicle == v,
                    quote: _quotes?.options.where((q) => q.vehicle == v).firstOrNull,
                    locale: locale,
                    onTap: () => setState(() {
                      _vehicle = v;
                      if (_seats > v.seats) _seats = v.seats;
                    }),
                  ),
                  const SizedBox(height: 10),
                ],
                if (!widget.delivery) ...[
                  SwitchListTile(
                    key: const Key('ride-for-other'),
                    contentPadding: EdgeInsets.zero,
                    value: _forSomeoneElse,
                    onChanged: (v) => setState(() => _forSomeoneElse = v),
                    title: Text(l.bookForSomeoneElse),
                    subtitle: Text(l.bookForSomeoneElseDesc, style: const TextStyle(fontSize: 12.5)),
                  ),
                  if (_forSomeoneElse) ...[
                    TextField(
                      controller: _passengerName,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(labelText: l.passengerName),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passengerPhone,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(labelText: l.passengerPhone, prefixText: '+977 '),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
                if (!widget.delivery && _vehicle == RideVehicle.car) ...[
                  SectionTitle(l.passengers),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (var n = 1; n <= RideVehicle.car.seats; n++)
                        ChoiceChip(
                          label: Text('$n'),
                          selected: _seats == n,
                          selectedColor: AppColors.navy,
                          labelStyle: TextStyle(color: _seats == n ? Colors.white : AppColors.navy, fontWeight: FontWeight.w700),
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _seats = n),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _notes,
                  maxLength: 200,
                  decoration: InputDecoration(
                    labelText: '${widget.delivery ? l.noteForCourier : l.noteForRider} (${l.optional})',
                  ),
                ),
                if (quote != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '${l.cashPayment}. ${l.approxNote}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ),
                BusyButton(
                  key: const Key('submit-ride'),
                  label: [
                    widget.delivery ? l.sendBy(_vehicle.label(l)) : l.bookVehicle(_vehicle.label(l)),
                    if (quote != null) Fmt.npr(quote.fare.amount, locale: locale),
                  ].join(' · '),
                  icon: widget.delivery ? Icons.local_shipping_outlined : _vehicle.icon,
                  color: AppColors.navy,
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

class _VehicleOption extends StatelessWidget {
  const _VehicleOption({
    required this.vehicle,
    this.delivery = false,
    required this.selected,
    required this.quote,
    required this.locale,
    required this.onTap,
  });
  final RideVehicle vehicle;
  final bool delivery;
  final bool selected;
  final RideQuote? quote;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final q = quote;
    final sub = <String>[
      delivery ? vehicle.deliveryDescription(l) : vehicle.description(l),
      if (q != null && q.nearbyCount > 0 && q.etaMinutes != null) l.nearestEta(q.etaMinutes!),
      if (q != null && q.nearbyCount == 0) l.noneNearbyNow,
    ].join(' · ');
    return Material(
      color: selected ? AppColors.navy.withValues(alpha: 0.06) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? AppColors.navy : AppColors.border, width: selected ? 2 : 1),
      ),
      child: InkWell(
        key: Key('vehicle-${vehicle.wire}'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(14)),
                child: Icon(vehicle.icon, color: AppColors.navy, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vehicle.label(l), style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(sub, style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                  ],
                ),
              ),
              if (q != null)
                Text(
                  Fmt.npr(q.fare.amount, locale: locale),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.navy),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
