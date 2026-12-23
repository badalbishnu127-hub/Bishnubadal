import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/common.dart';
import '../../data/models/models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/driver_repository.dart';
import '../session/session_providers.dart';

final serviceAreasProvider = StreamProvider.autoDispose<List<ServiceArea>>(
  (ref) => ref.watch(driverRepositoryProvider).watchServiceAreas(),
);

/// Multi-step registration: personal → licence → vehicle (ambulance, bike or car) → service area → review/submit.
/// Each step is saved to Firestore as the driver moves forward, so progress is never lost.
class DriverRegistrationScreen extends ConsumerStatefulWidget {
  const DriverRegistrationScreen({super.key});

  @override
  ConsumerState<DriverRegistrationScreen> createState() => _DriverRegistrationScreenState();
}

class _DriverRegistrationScreenState extends ConsumerState<DriverRegistrationScreen> {
  int _step = 0;
  final _forms = List.generate(4, (_) => GlobalKey<FormState>());
  final _fullName = TextEditingController();
  final _ecName = TextEditingController();
  final _ecPhone = TextEditingController();
  final _licence = TextEditingController();
  final _plate = TextEditingController();
  final _model = TextEditingController();
  DateTime? _licenceExpiry;
  DateTime? _bluebookValidUntil;
  DrivingExperience? _experience;
  AmbulanceType _type = AmbulanceType.basic;
  VehicleKind _kind = VehicleKind.ambulance;
  String? _serviceAreaId;
  String? _serviceAreaName;
  final Map<String, String?> _urls = {
    'photo': null,
    'license': null,
    'vehicle': null,
    'bluebook': null,
    'insurance': null,
    'permit': null,
  };
  final Set<String> _uploading = {};
  bool _loaded = false;

  @override
  void dispose() {
    for (final c in [_fullName, _ecName, _ecPhone, _licence, _plate, _model]) {
      c.dispose();
    }
    super.dispose();
  }

  void _load(DriverProfile? d, Ambulance? a) {
    if (_loaded || d == null) return;
    _loaded = true;
    _fullName.text = d.fullName;
    _ecName.text = d.emergencyContactName ?? '';
    _ecPhone.text = d.emergencyContactPhone ?? '';
    _licence.text = d.licenseNumber ?? '';
    _licenceExpiry = d.licenseExpiry;
    _experience = d.experience;
    _serviceAreaId = d.serviceAreaId;
    _serviceAreaName = d.serviceAreaName;
    _urls['photo'] = d.photoUrl;
    _urls['license'] = d.licensePhotoUrl;
    if (a != null) {
      _plate.text = a.registrationNumber;
      _model.text = a.model ?? '';
      _type = a.type == AmbulanceType.any ? AmbulanceType.basic : a.type;
      _kind = a.kind;
      _urls['vehicle'] = a.vehiclePhotoUrl;
      _urls['bluebook'] = a.bluebookUrl;
      _urls['insurance'] = a.insuranceUrl;
      _urls['permit'] = a.permitUrl;
      _bluebookValidUntil = a.bluebookValidUntil;
    }
  }

  String get _uid => ref.read(authUserProvider).value!.uid;

  Future<void> _pick(String key) async {
    final l = context.l10n;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.photo_camera), title: Text(l.takePhoto), onTap: () => Navigator.pop(ctx, ImageSource.camera)),
            ListTile(leading: const Icon(Icons.photo_library), title: Text(l.chooseFromGallery), onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
          ],
        ),
      ),
    );
    if (source == null) return;
    final file = await ImagePicker().pickImage(source: source, maxWidth: 1800, imageQuality: 80);
    if (file == null || !mounted) return;
    setState(() => _uploading.add(key));
    await guarded(context, () async {
      final repo = ref.read(driverRepositoryProvider);
      final f = File(file.path);
      final url = key == 'photo'
          ? await repo.uploadProfilePhoto(_uid, f)
          : await repo.uploadDocument(_uid, DriverDocType.values.byName(key), f);
      setState(() => _urls[key] = url);
    });
    if (mounted) setState(() => _uploading.remove(key));
  }

  /// Validates and saves the current step. Returns true to move on.
  Future<bool> _saveStep() async {
    final l = context.l10n;
    if (_step < 4 && !(_forms[_step].currentState?.validate() ?? true)) return false;
    final repo = ref.read(driverRepositoryProvider);
    switch (_step) {
      case 0:
        if (_urls['photo'] == null) {
          showSnack(context, '${l.profilePhoto}: ${l.required}', error: true);
          return false;
        }
        return guarded(context, () => repo.saveDriverProfile(_uid, {
              'fullName': _fullName.text.trim(),
              'photoUrl': _urls['photo'],
              'emergencyContactName': _ecName.text.trim(),
              'emergencyContactPhone': Validators.normalizePhone(_ecPhone.text),
            }));
      case 1:
        if (_licenceExpiry == null || _urls['license'] == null || _experience == null) {
          final what = _licenceExpiry == null
              ? l.licenceExpiry
              : _urls['license'] == null
                  ? l.licencePhoto
                  : l.drivingExperience;
          showSnack(context, '$what: ${l.required}', error: true);
          return false;
        }
        if (!_licenceExpiry!.isAfter(DateTime.now())) {
          showSnack(context, l.licenceExpired, error: true);
          return false;
        }
        return guarded(context, () => repo.saveDriverProfile(_uid, {
              'licenseNumber': _licence.text.trim().toUpperCase(),
              'licenseExpiry': _licenceExpiry,
              'licensePhotoUrl': _urls['license'],
              'experience': _experience!.wire,
            }));
      case 2:
        for (final k in ['vehicle', 'bluebook', 'insurance']) {
          if (_urls[k] == null) {
            showSnack(context, '${_docLabel(l, k)}: ${l.required}', error: true);
            return false;
          }
        }
        if (_bluebookValidUntil == null) {
          showSnack(context, '${l.bluebookValidUntil}: ${l.required}', error: true);
          return false;
        }
        if (!_bluebookValidUntil!.isAfter(DateTime.now())) {
          showSnack(context, l.bluebookExpired, error: true);
          return false;
        }
        if (_kind.isRide && _model.text.trim().length < 2) {
          showSnack(context, '${l.vehicleModelColour}: ${l.required}', error: true);
          return false;
        }
        return guarded(context, () => repo.saveAmbulance(
              _uid,
              kind: _kind,
              registrationNumber: _plate.text,
              type: _type,
              model: _model.text,
              vehiclePhotoUrl: _urls['vehicle'],
              bluebookUrl: _urls['bluebook'],
              insuranceUrl: _urls['insurance'],
              permitUrl: _urls['permit'],
              bluebookValidUntil: _bluebookValidUntil,
            ));
      case 3:
        if (_serviceAreaId == null) {
          showSnack(context, '${l.serviceArea}: ${l.required}', error: true);
          return false;
        }
        return guarded(context, () => repo.saveDriverProfile(_uid, {
              'serviceAreaId': _serviceAreaId,
              'serviceAreaName': _serviceAreaName,
            }));
    }
    return true;
  }

  Future<void> _submit() async {
    final ok = await guarded(context, () => ref.read(driverRepositoryProvider).submitVerification());
    if (ok && mounted) {
      showSnack(context, context.l10n.verificationPendingBody);
      context.pop();
    }
  }

  String _docLabel(dynamic l, String key) => switch (key) {
        'photo' => l.profilePhoto,
        'license' => l.licencePhoto,
        'vehicle' => l.vehiclePhoto,
        'bluebook' => l.bluebook,
        'insurance' => l.insurance,
        _ => l.permit,
      } as String;

  Widget _uploadTile(String key, {bool optional = false}) {
    final l = context.l10n;
    final done = _urls[key] != null;
    final busy = _uploading.contains(key);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: busy ? null : () => _pick(key),
        child: ListTile(
          leading: done
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(_urls[key]!, width: 44, height: 44, fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(Icons.description, color: AppColors.success)),
                )
              : const Icon(Icons.upload_file, color: AppColors.navy),
          title: Text(_docLabel(l, key) + (optional ? ' (${l.optional})' : '')),
          subtitle: Text(busy ? l.uploading : (done ? l.uploaded : l.takePhoto)),
          trailing: busy
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(done ? Icons.check_circle : Icons.add_a_photo_outlined, color: done ? AppColors.success : AppColors.textMuted),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final driver = ref.watch(driverProfileProvider).value;
    final amb = ref.watch(ambulanceProvider).value;
    _load(driver, amb);
    final locale = ref.watch(localeProvider).languageCode;
    final editable = driver?.verificationStatus.canEditDocuments ?? true;

    if (!editable) {
      return Scaffold(
        appBar: AppBar(title: Text(l.driverRegistration)),
        body: EmptyState(icon: Icons.hourglass_top, message: l.verificationPendingBody),
      );
    }

    final steps = <Step>[
      Step(
        title: Text(l.stepPersonal),
        isActive: _step >= 0,
        state: _step > 0 ? StepState.complete : StepState.indexed,
        content: Form(
          key: _forms[0],
          child: Column(
            children: [
              _uploadTile('photo'),
              TextFormField(
                controller: _fullName,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l.fullName),
                validator: (v) => Validators.requiredText(v, min: 2, max: 80, message: l.required),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ecName,
                decoration: InputDecoration(labelText: l.emergencyContactName),
                validator: (v) => Validators.requiredText(v, min: 2, max: 80, message: l.required),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ecPhone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: l.emergencyContactPhone),
                validator: (v) => Validators.normalizePhone(v ?? '') == null ? l.invalidPhone : null,
              ),
            ],
          ),
        ),
      ),
      Step(
        title: Text(l.stepLicence),
        isActive: _step >= 1,
        state: _step > 1 ? StepState.complete : StepState.indexed,
        content: Form(
          key: _forms[1],
          child: Column(
            children: [
              TextFormField(
                controller: _licence,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(labelText: l.licenceNumber),
                validator: (v) => Validators.isPlausibleLicence(v ?? '') ? null : l.required,
              ),
              const SizedBox(height: 12),
              AppCard(
                padding: EdgeInsets.zero,
                onTap: () async {
                  final now = DateTime.now();
                  final d = await showDatePicker(
                    context: context,
                    firstDate: now,
                    lastDate: DateTime(now.year + 15),
                    initialDate: _licenceExpiry != null && _licenceExpiry!.isAfter(now) ? _licenceExpiry! : now.add(const Duration(days: 365)),
                  );
                  if (d != null) setState(() => _licenceExpiry = d);
                },
                child: ListTile(
                  leading: const Icon(Icons.event),
                  title: Text(l.licenceExpiry),
                  subtitle: Text(Fmt.date(_licenceExpiry, locale: locale)),
                ),
              ),
              const SizedBox(height: 10),
              _uploadTile('license'),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(l.drivingExperience, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in DrivingExperience.values)
                    ChoiceChip(
                      key: Key('experience-${e.wire}'),
                      label: Text(e.label(l)),
                      selected: _experience == e,
                      onSelected: (_) => setState(() => _experience = e),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      Step(
        title: Text(l.stepVehicle),
        isActive: _step >= 2,
        state: _step > 2 ? StepState.complete : StepState.indexed,
        content: Form(
          key: _forms[2],
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(l.whatDoYouDrive, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final k in VehicleKind.values)
                    ChoiceChip(
                      key: Key('vehicle-kind-${k.wire}'),
                      avatar: Icon(k.icon, size: 18),
                      label: Text(k.label(l)),
                      selected: _kind == k,
                      onSelected: (_) => setState(() => _kind = k),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  _kind.isRide ? l.rideDriverNote : l.ambulanceDriverNote,
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _plate,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(labelText: l.registrationNumber, hintText: l.registrationHint),
                validator: (v) => Validators.isPlausiblePlate(v ?? '') ? null : l.required,
              ),
              const SizedBox(height: 12),
              if (!_kind.isRide) ...[
                DropdownButtonFormField<AmbulanceType>(
                  initialValue: _type,
                  decoration: InputDecoration(labelText: l.ambulanceType),
                  items: [for (final t in AmbulanceType.registrable) DropdownMenuItem(value: t, child: Text(t.label(l)))],
                  onChanged: (t) => setState(() => _type = t ?? AmbulanceType.basic),
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _model,
                decoration: InputDecoration(
                  labelText: _kind.isRide ? l.vehicleModelColour : '${l.vehicleModel} (${l.optional})',
                  hintText: _kind == VehicleKind.bike ? l.bikeModelHint : (_kind == VehicleKind.car ? l.carModelHint : null),
                ),
              ),
              const SizedBox(height: 12),
              _uploadTile('vehicle'),
              _uploadTile('bluebook'),
              AppCard(
                padding: EdgeInsets.zero,
                onTap: () async {
                  final now = DateTime.now();
                  final d = await showDatePicker(
                    context: context,
                    firstDate: now,
                    lastDate: DateTime(now.year + 10),
                    initialDate: _bluebookValidUntil != null && _bluebookValidUntil!.isAfter(now)
                        ? _bluebookValidUntil!
                        : now.add(const Duration(days: 365)),
                  );
                  if (d != null) setState(() => _bluebookValidUntil = d);
                },
                child: ListTile(
                  leading: const Icon(Icons.event_available),
                  title: Text(l.bluebookValidUntil),
                  subtitle: Text(Fmt.date(_bluebookValidUntil, locale: locale)),
                ),
              ),
              const SizedBox(height: 10),
              _uploadTile('insurance'),
              if (!_kind.isRide) _uploadTile('permit', optional: true),
            ],
          ),
        ),
      ),
      Step(
        title: Text(l.stepServiceArea),
        isActive: _step >= 3,
        state: _step > 3 ? StepState.complete : StepState.indexed,
        content: Form(
          key: _forms[3],
          child: ref.watch(serviceAreasProvider).when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(serviceAreasProvider)),
                data: (areas) => areas.isEmpty
                    ? Text(l.noServiceAreas)
                    : RadioGroup<String>(
                        groupValue: _serviceAreaId,
                        onChanged: (v) => setState(() {
                          _serviceAreaId = v;
                          _serviceAreaName = areas.firstWhere((a) => a.id == v).name;
                        }),
                        child: Column(
                          children: [for (final a in areas) RadioListTile<String>(value: a.id, title: Text(a.name))],
                        ),
                      ),
              ),
        ),
      ),
      Step(
        title: Text(l.stepReview),
        isActive: _step >= 4,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (driver?.verificationStatus == VerificationStatus.rejected && driver?.rejectionReason != null)
              AppCard(color: AppColors.redSoft, child: Text('${l.verificationRejected}: ${driver!.rejectionReason}')),
            const SizedBox(height: 8),
            InfoRow(icon: Icons.person, label: l.fullName, value: _fullName.text),
            InfoRow(icon: Icons.badge_outlined, label: l.licenceNumber, value: _licence.text),
            InfoRow(icon: Icons.airport_shuttle, label: l.registrationNumber, value: '${_plate.text} · ${_type.label(l)}'),
            InfoRow(icon: Icons.map_outlined, label: l.serviceArea, value: _serviceAreaName ?? '—'),
            const SizedBox(height: 12),
            Text(l.reviewInfo, style: const TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 12),
            BusyButton(key: const Key('submit-verification'), label: l.submitForVerification, onPressed: _submit),
          ],
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.driverRegistration)),
      body: Stepper(
        currentStep: _step,
        onStepTapped: (i) {
          if (i < _step) setState(() => _step = i);
        },
        onStepContinue: _step < 4
            ? () async {
                if (await _saveStep() && mounted) setState(() => _step += 1);
              }
            : null,
        onStepCancel: _step > 0 ? () => setState(() => _step -= 1) : null,
        controlsBuilder: (context, details) {
          if (_step == 4) {
            return Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: details.onStepCancel, child: Text(l.back)));
          }
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                Expanded(child: BusyButton(label: l.next, onPressed: () async => details.onStepContinue?.call())),
                if (_step > 0) ...[
                  const SizedBox(width: 12),
                  TextButton(onPressed: details.onStepCancel, child: Text(l.back)),
                ],
              ],
            ),
          );
        },
        steps: steps,
      ),
    );
  }
}
