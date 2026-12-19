import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/profile.dart';
import '../services/app_state.dart';
import '../services/phone_auth.dart';
import '../theme.dart';

/// 7-step sign-up: mobile login → about you → family → address → education →
/// document → security wall (PIN + what to share). With [edit] it opens on
/// step 2 with her saved profile.
class RegisterScreen extends StatefulWidget {
  final AppState state;
  final Profile? edit;
  const RegisterScreen({super.key, required this.state, this.edit});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

const _steps = ['phone', 'me', 'family', 'address', 'edu', 'doc', 'wall'];

class _RegisterScreenState extends State<RegisterScreen> {
  late Profile p;
  int step = 0;
  String? error;
  bool busy = false;

  final phone = TextEditingController();
  final code = TextEditingController();
  final name = TextEditingController();
  final father = TextEditingController();
  final mother = TextEditingController();
  final brothers = TextEditingController();
  final sisters = TextEditingController();
  final order = TextEditingController();
  final school = TextEditingController();
  final prev = TextEditingController();
  final pin1 = TextEditingController();
  final pin2 = TextEditingController();
  late final Map<String, TextEditingController> perm, cur;

  final PhoneAuth phoneAuth = PhoneAuth();
  final ImagePicker picker = ImagePicker();
  bool codeSent = false;
  bool hasDocPhoto = false;
  bool hasVideo = false;
  DateTime? videoTime;
  bool girl = false, agree = false;

  bool get editing => widget.edit != null;

  @override
  void initState() {
    super.initState();
    p = widget.edit?.copy() ?? Profile();
    perm = {for (final k in ['district', 'municipality', 'ward', 'tole']) k: TextEditingController()};
    cur = {for (final k in ['district', 'municipality', 'ward', 'tole']) k: TextEditingController()};
    phone.text = p.phone;
    name.text = p.name;
    father.text = p.father;
    mother.text = p.mother;
    brothers.text = editing ? '${p.brothers}' : '';
    sisters.text = editing ? '${p.sisters}' : '';
    order.text = editing ? '${p.birthOrder}' : '';
    school.text = p.school;
    prev.text = p.previousSchools;
    _fillAddr(perm, p.permanent);
    _fillAddr(cur, p.current);
    for (final c in [brothers, sisters, order]) {
      c.addListener(() {
        if (mounted) setState(() {});
      });
    }
    if (editing) {
      step = 1;
      girl = p.girlConfirmed;
      agree = true;
    }
  }

  void _fillAddr(Map<String, TextEditingController> c, Address a) {
    c['district']!.text = a.district;
    c['municipality']!.text = a.municipality;
    c['ward']!.text = a.ward;
    c['tole']!.text = a.tole;
  }

  Address _readAddr(Map<String, TextEditingController> c, String province) => Address(
        province: province,
        district: c['district']!.text.trim(),
        municipality: c['municipality']!.text.trim(),
        ward: c['ward']!.text.trim(),
        tole: c['tole']!.text.trim(),
      );

  @override
  void dispose() {
    for (final c in [phone, code, name, father, mother, brothers, sisters, order, school, prev, pin1, pin2,
      ...perm.values, ...cur.values]) {
      c.dispose();
    }
    super.dispose();
  }

  String t(String k) => widget.state.s.t(k);

  void _sync() {
    p.name = name.text.trim();
    p.father = father.text.trim();
    p.mother = mother.text.trim();
    p.brothers = int.tryParse(brothers.text.trim()) ?? 0;
    p.sisters = int.tryParse(sisters.text.trim()) ?? 0;
    p.birthOrder = int.tryParse(order.text.trim()) ?? 1;
    p.permanent = _readAddr(perm, p.permanent.province);
    p.current = _readAddr(cur, p.current.province);
    p.school = school.text.trim();
    p.previousSchools = prev.text.trim();
  }

  String? _check() {
    _sync();
    final now = DateTime.now();
    switch (_steps[step]) {
      case 'phone':
        final e = ProfileRules.phone(phone.text);
        if (e != null) return e;
        p.phone = ProfileRules.normalizePhone(phone.text);
        return p.phoneVerified ? null : 'e_phone_code';
      case 'me':
        return ProfileRules.me(p, now);
      case 'family':
        return ProfileRules.family(p);
      case 'address':
        return ProfileRules.address(p);
      case 'edu':
        return ProfileRules.education(p);
      case 'doc':
        final e = ProfileRules.document(p, hasPhoto: hasDocPhoto, hasVideo: hasVideo, videoTime: videoTime, now: now);
        if (e == null) {
          p.documentSubmitted = true;
          if (p.documentType == 'parent' && hasVideo) p.familyVideoSubmitted = true;
        }
        return e;
      case 'wall':
        if (!(editing && pin1.text.isEmpty && pin2.text.isEmpty)) {
          final e = ProfileRules.pin(pin1.text.trim(), pin2.text.trim());
          if (e != null) return e;
        }
        if (!girl) return 'e_girl';
        if (!agree) return 'e_agree';
        p.girlConfirmed = true;
        return null;
    }
    return null;
  }

  Future<void> _next() async {
    final e = _check();
    setState(() => error = e);
    if (e != null) return;
    if (step < _steps.length - 1) {
      setState(() => step++);
      return;
    }
    setState(() => busy = true);
    final newPin = pin1.text.trim();
    if (editing) {
      await widget.state.saveProfile(p, newPin: newPin.isEmpty ? null : newPin);
    } else {
      await widget.state.register(p, newPin);
    }
    pin1.clear();
    pin2.clear();
    if (!mounted) return;
    setState(() => busy = false);
    if (editing) Navigator.of(context).pop();
  }

  Future<void> _sendCode() async {
    final e = ProfileRules.phone(phone.text);
    if (e != null) {
      setState(() => error = e);
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    final res = await phoneAuth.send(ProfileRules.normalizePhone(phone.text), onAutoVerified: () {
      if (mounted) setState(() => p.phoneVerified = true);
    });
    if (!mounted) return;
    setState(() {
      busy = false;
      codeSent = res == null;
      error = res;
    });
  }

  Future<void> _verify() async {
    setState(() => busy = true);
    final res = await phoneAuth.confirm(code.text);
    if (!mounted) return;
    setState(() {
      busy = false;
      error = res;
      if (res == null) p.phoneVerified = true;
    });
  }

  Future<void> _pickPhoto(ImageSource src) async {
    try {
      final x = await picker.pickImage(source: src, maxWidth: 360, maxHeight: 360, imageQuality: 80,
          preferredCameraDevice: CameraDevice.front);
      if (x == null) return;
      final bytes = await x.readAsBytes();
      setState(() => p.photoBase64 = base64Encode(bytes));
    } catch (_) {}
  }

  Future<void> _pickDoc() async {
    try {
      // Only checked here; the picture itself is not kept by the app.
      final x = await picker.pickImage(source: ImageSource.camera, maxWidth: 1200, imageQuality: 70);
      if (x != null) setState(() => hasDocPhoto = true);
    } catch (_) {}
  }

  Future<void> _recordVideo() async {
    try {
      final x = await picker.pickVideo(source: ImageSource.camera, maxDuration: const Duration(seconds: 15),
          preferredCameraDevice: CameraDevice.front);
      if (x == null) return;
      DateTime? when;
      try {
        when = await x.lastModified();
      } catch (_) {}
      setState(() {
        hasVideo = true;
        videoTime = when ?? DateTime.now();
      });
    } catch (_) {}
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 100),
      lastDate: now,
      initialDate: p.dob ?? DateTime(now.year - 14, 1, 1),
    );
    if (d != null) setState(() => p.dob = d);
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    final name = _steps[step];
    return Scaffold(
      backgroundColor: C.bg,
      appBar: editing ? AppBar(title: Text(t('edit_profile'))) : null,
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 32), children: [
          Row(children: [
            const Icon(Icons.shield, color: C.sos, size: 34),
            const SizedBox(width: 10),
            Expanded(child: Text(t('w_$name'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800))),
          ]),
          const SizedBox(height: 12),
          Row(
            children: List.generate(
                _steps.length,
                (i) => Expanded(
                      child: Container(
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                            color: i <= step ? C.sos : C.card2, borderRadius: BorderRadius.circular(6)),
                      ),
                    )),
          ),
          const SizedBox(height: 8),
          Text(t('w_${name}_sub'), style: const TextStyle(color: C.text2)),
          const SizedBox(height: 14),
          ..._body(name),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(t(error!), style: const TextStyle(color: Color(0xFFFFB3C4))),
            ),
          if (error == 'e_no_server' && name == 'phone')
            TextButton(
              onPressed: () => setState(() {
                p.phone = ProfileRules.normalizePhone(phone.text);
                p.phoneVerified = false;
                error = null;
                step++;
              }),
              child: Text(t('skip_verify')),
            ),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                onPressed: busy || step == 0 || (editing && step == 1) ? null : () => setState(() => step--),
                child: Text(t('back')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: C.sos),
                onPressed: busy ? null : _next,
                child: busy
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(step == _steps.length - 1 ? t('finish') : t('next')),
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _field(TextEditingController c, String label,
          {TextInputType? type, String? hint, int lines = 1, bool obscure = false, int? maxLength}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          keyboardType: type,
          obscureText: obscure,
          maxLines: lines,
          maxLength: maxLength,
          decoration: InputDecoration(labelText: t(label), hintText: hint, counterText: ''),
        ),
      );

  Widget _check(bool v, String label, ValueChanged<bool> on) => Card(
        child: CheckboxListTile(
          value: v,
          onChanged: (x) => setState(() => on(x ?? false)),
          title: Text(t(label)),
          controlAffinity: ListTileControlAffinity.leading,
        ),
      );

  Widget _provinceBox(String value, ValueChanged<String> on) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: DropdownButtonFormField<String>(
          value: value.isEmpty ? null : value,
          decoration: InputDecoration(labelText: t('province')),
          items: provinces.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(widget.state.provinceName(e.key))))
              .toList(),
          onChanged: (v) => setState(() => on(v ?? '')),
        ),
      );

  List<Widget> _addressFields(Map<String, TextEditingController> c) => [
        _field(c['district']!, 'district'),
        _field(c['municipality']!, 'municipality'),
        _field(c['ward']!, 'ward', type: TextInputType.number, maxLength: 2),
        _field(c['tole']!, 'tole'),
      ];

  String _className(String c) => switch (c) {
        'nursery' => 'Nursery',
        'lkg' => 'LKG',
        'ukg' => 'UKG',
        'bachelor' => t('bachelor'),
        'master' => t('master'),
        'none' => t('not_studying'),
        _ => '${widget.state.s.ne ? 'कक्षा' : 'Class'} $c',
      };

  List<Widget> _body(String name) {
    switch (name) {
      case 'phone':
        return [
          _field(phone, 'phone', type: TextInputType.phone, hint: '98XXXXXXXX', maxLength: 14),
          if (p.phoneVerified)
            Text(t('phone_ok'), style: const TextStyle(color: C.ok, fontWeight: FontWeight.w700))
          else ...[
            FilledButton.tonal(onPressed: busy ? null : _sendCode, child: Text(codeSent ? t('resend') : t('send_code'))),
            if (codeSent) ...[
              const SizedBox(height: 12),
              _field(code, 'enter_code', type: TextInputType.number, maxLength: 6),
              FilledButton(onPressed: busy ? null : _verify, child: Text(t('verify'))),
            ],
          ],
        ];
      case 'me':
        final photo = p.photoBase64;
        return [
          Row(children: [
            CircleAvatar(
              radius: 46,
              backgroundColor: C.card2,
              backgroundImage: photo == null ? null : MemoryImage(base64Decode(photo)),
              child: photo == null ? const Icon(Icons.person, size: 40) : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(t('photo'), style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Row(children: [
                  Expanded(
                      child: OutlinedButton.icon(
                          onPressed: () => _pickPhoto(ImageSource.camera),
                          icon: const Icon(Icons.photo_camera),
                          label: Text(t('take_photo')))),
                  const SizedBox(width: 6),
                  Expanded(
                      child: OutlinedButton.icon(
                          onPressed: () => _pickPhoto(ImageSource.gallery),
                          icon: const Icon(Icons.photo),
                          label: Text(t('pick_photo')))),
                ]),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          _field(this.name, 'full_name'),
          DropdownButtonFormField<String>(
            value: p.gender.isEmpty ? null : p.gender,
            decoration: InputDecoration(labelText: t('gender')),
            items: ['girl', 'woman', 'other'].map((g) => DropdownMenuItem(value: g, child: Text(t('g_$g')))).toList(),
            onChanged: (v) => setState(() => p.gender = v ?? ''),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.cake_outlined),
              title: Text(t('dob')),
              subtitle: Text(p.dob == null
                  ? '—'
                  : '${p.dob!.year}-${p.dob!.month.toString().padLeft(2, '0')}-${p.dob!.day.toString().padLeft(2, '0')}'),
              trailing: Text(p.age == null ? '' : '${t('age_is')}: ${p.age} ${t('years')}',
                  style: const TextStyle(color: C.pink, fontWeight: FontWeight.w800, fontSize: 16)),
              onTap: _pickDob,
            ),
          ),
        ];
      case 'family':
        final b = int.tryParse(brothers.text) ?? 0, s = int.tryParse(sisters.text) ?? 0, o = int.tryParse(order.text);
        return [
          _field(father, 'father'),
          _field(mother, 'mother'),
          Row(children: [
            Expanded(child: _field(brothers, 'brothers', type: TextInputType.number, maxLength: 2)),
            const SizedBox(width: 10),
            Expanded(child: _field(sisters, 'sisters', type: TextInputType.number, maxLength: 2)),
          ]),
          _field(order, 'order', type: TextInputType.number, maxLength: 2),
          if (o != null)
            Text(t('order_out').replaceAll('{n}', '${b + s + 1}').replaceAll('{o}', '$o'),
                style: const TextStyle(color: C.text2)),
        ];
      case 'address':
        return [
          Text(t('perm_addr'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
          const SizedBox(height: 8),
          _provinceBox(p.permanent.province, (v) => p.permanent.province = v),
          ..._addressFields(perm),
          _check(p.sameAddress, 'same_addr', (v) => p.sameAddress = v),
          if (!p.sameAddress) ...[
            const SizedBox(height: 10),
            Text(t('cur_addr'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
            const SizedBox(height: 8),
            _provinceBox(p.current.province, (v) => p.current.province = v),
            ..._addressFields(cur),
          ],
        ];
      case 'edu':
        return [
          DropdownButtonFormField<String>(
            value: p.classLevel.isEmpty ? null : p.classLevel,
            decoration: InputDecoration(labelText: t('class')),
            items: classes.map((c) => DropdownMenuItem(value: c, child: Text(_className(c)))).toList(),
            onChanged: (v) => setState(() => p.classLevel = v ?? ''),
          ),
          const SizedBox(height: 10),
          _field(school, 'school'),
          _field(prev, 'prev_school', hint: t('prev_hint'), lines: 3),
        ];
      case 'doc':
        return [
          DropdownButtonFormField<String>(
            value: p.documentType,
            decoration: InputDecoration(labelText: t('doc_type')),
            items: documentTypes.map((d) => DropdownMenuItem(value: d, child: Text(t('doc_$d')))).toList(),
            onChanged: (v) => setState(() => p.documentType = v ?? 'citizenship'),
          ),
          const SizedBox(height: 10),
          Text(t('doc_help'), style: const TextStyle(color: C.text2)),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            onPressed: _pickDoc,
            icon: Icon(hasDocPhoto || p.documentSubmitted ? Icons.check_circle : Icons.badge_outlined),
            label: Text(hasDocPhoto || p.documentSubmitted ? t('doc_added') : t('doc_photo')),
          ),
          if (p.documentType == 'parent') ...[
            const SizedBox(height: 16),
            Text(t('vid_label'), style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(t('vid_help'), style: const TextStyle(color: C.text2)),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: _recordVideo,
              icon: Icon(hasVideo || p.familyVideoSubmitted ? Icons.check_circle : Icons.videocam),
              label: Text(hasVideo || p.familyVideoSubmitted ? t('doc_added') : t('record_video')),
            ),
          ],
        ];
      case 'wall':
        final sh = p.share;
        return [
          Card(
            color: C.card2,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('wall_title'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 4),
                Text(t('wall_body')),
              ]),
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _field(pin1, 'app_pin', type: TextInputType.number, obscure: true, maxLength: 6)),
            const SizedBox(width: 10),
            Expanded(child: _field(pin2, 'app_pin2', type: TextInputType.number, obscure: true, maxLength: 6)),
          ]),
          Text(t('share_title'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          _check(sh.name, 'sh_name', (v) => sh.name = v),
          _check(sh.photo, 'sh_photo', (v) => sh.photo = v),
          _check(sh.age, 'sh_age', (v) => sh.age = v),
          _check(sh.currentAddress, 'sh_cur', (v) => sh.currentAddress = v),
          _check(sh.parents, 'sh_parents', (v) => sh.parents = v),
          _check(sh.school, 'sh_school', (v) => sh.school = v),
          const SizedBox(height: 8),
          _check(girl, 'girl_confirm', (v) => girl = v),
          _check(agree, 'agree', (v) => agree = v),
        ];
    }
    return const [];
  }
}
