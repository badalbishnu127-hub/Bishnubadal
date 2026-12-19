import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../theme.dart';

/// Shown whenever the profile is locked. SOS works without the PIN.
/// Shows no name or photo: a locked phone reveals nothing about her.
class LockScreen extends StatefulWidget {
  final AppState state;
  const LockScreen({super.key, required this.state});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final pin = TextEditingController();
  String? msg;
  bool busy = false;

  @override
  void dispose() {
    pin.dispose();
    super.dispose();
  }

  Future<void> _unlock() async {
    final s = widget.state.s;
    setState(() => busy = true);
    final r = await widget.state.unlock(pin.text.trim());
    if (!mounted) return;
    pin.clear();
    setState(() {
      busy = false;
      if (r.startsWith('wrong:')) {
        msg = s.t('wrong_left').replaceAll('{n}', r.substring(6));
      } else if (r.startsWith('locked:')) {
        msg = s.t('locked_for').replaceAll('{s}', r.substring(7));
      } else {
        msg = null;
      }
    });
  }

  Future<void> _forgot() async {
    final s = widget.state.s;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('forgot')),
        content: Text(s.t('forgot_confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.t('cancel'))),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: C.sos),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(s.t('delete'))),
        ],
      ),
    );
    if (ok == true) await widget.state.deleteAccount();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: [
          const SizedBox(height: 30),
          const Icon(Icons.lock, size: 72, color: C.pink),
          const SizedBox(height: 10),
          const Text('GPVC', textAlign: TextAlign.center, style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900)),
          Text(s.t('lock_sub'), textAlign: TextAlign.center, style: const TextStyle(color: C.text2)),
          const SizedBox(height: 22),
          TextField(
            controller: pin,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            autofocus: true,
            style: const TextStyle(fontSize: 28, letterSpacing: 10, fontWeight: FontWeight.w800),
            decoration: const InputDecoration(hintText: 'PIN', counterText: ''),
            onSubmitted: (_) => _unlock(),
          ),
          if (msg != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(msg!, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFFFB3C4))),
            ),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.sos),
            onPressed: busy ? null : _unlock,
            child: busy
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(s.t('unlock')),
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: C.sosDeep, minimumSize: const Size.fromHeight(66)),
            onPressed: widget.state.manualSos,
            icon: const Icon(Icons.sos, size: 30),
            label: Text(s.t('sos_now')),
          ),
          const SizedBox(height: 20),
          TextButton(onPressed: _forgot, child: Text(s.t('forgot'), style: const TextStyle(color: C.text2))),
        ]),
      ),
    );
  }
}
