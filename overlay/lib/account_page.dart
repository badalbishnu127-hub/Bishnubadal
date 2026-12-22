import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'auth.dart';

/// App kholda: login chha ki chhaina, ani Face/Thumb lock herne.
class AppGate extends StatefulWidget {
  final Widget child;
  const AppGate({super.key, required this.child});
  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> with WidgetsBindingObserver {
  bool _ready = false;
  bool _locked = false;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _start() async {
    await AuthService.init();
    final lock = await AuthService.lockEnabled();
    if (!mounted) return;
    setState(() {
      _locked = lock;
      _ready = true;
    });
    if (lock) _tryUnlock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) async {
    if (s == AppLifecycleState.paused) _pausedAt = DateTime.now();
    if (s == AppLifecycleState.resumed && _pausedAt != null) {
      final away = DateTime.now().difference(_pausedAt!);
      _pausedAt = null;
      // 30 second bhanda badhi bahira gaye feri lock
      if (away.inSeconds > 30 && await AuthService.lockEnabled() && mounted) {
        setState(() => _locked = true);
        _tryUnlock();
      }
    }
  }

  Future<void> _tryUnlock() async {
    final ok = await AuthService.unlock();
    if (ok && mounted) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_locked) return LockScreen(onUnlock: _tryUnlock);
    if (!AuthService.firebaseReady) return widget.child;
    return StreamBuilder<User?>(
      stream: AuthService.changes,
      initialData: AuthService.user,
      builder: (_, snap) => snap.data == null ? const LoginPage() : widget.child,
    );
  }
}

class LockScreen extends StatelessWidget {
  final VoidCallback onUnlock;
  const LockScreen({super.key, required this.onUnlock});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.primary,
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.lock, size: 80, color: Colors.white),
          const SizedBox(height: 16),
          const Text('NetBlock lock chha',
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: cs.primary),
            onPressed: onUnlock,
            icon: const Icon(Icons.fingerprint),
            label: const Text('Face / Thumb le kholnus'),
          ),
        ]),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _busy = false;
  String? _err;

  Future<void> _google() async {
    setState(() {
      _busy = true;
      _err = null;
    });
    final e = await AuthService.signInWithGoogle();
    if (mounted) setState(() {
      _busy = false;
      _err = e;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.shield, size: 90, color: cs.primary),
              const SizedBox(height: 8),
              const Text('NetBlock', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
              const Text('App ko internet ra photo afnai hatma', textAlign: TextAlign.center),
              const SizedBox(height: 36),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                onPressed: _busy ? null : _google,
                icon: const Icon(Icons.account_circle),
                label: const Text('Google bata login garnus'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                onPressed: _busy ? null : () => showPhoneSheet(context, link: false),
                icon: const Icon(Icons.phone),
                label: const Text('Account recover: mobile number le'),
              ),
              if (_busy) const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
              if (_err != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(_err!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Number halne -> OTP -> link wa login
Future<void> showPhoneSheet(BuildContext context, {required bool link}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: _PhoneSheet(link: link),
    ),
  );
}

class _PhoneSheet extends StatefulWidget {
  final bool link;
  const _PhoneSheet({required this.link});
  @override
  State<_PhoneSheet> createState() => _PhoneSheetState();
}

class _PhoneSheetState extends State<_PhoneSheet> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  String? _verId;
  bool _busy = false;
  String? _msg;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  void _done(String? err) {
    if (!mounted) return;
    if (err == null) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(widget.link ? 'Number account ma jodiyo.' : 'Account khulyo.')));
    } else {
      setState(() {
        _busy = false;
        _msg = err;
      });
    }
  }

  Future<void> _send() async {
    if (_phone.text.trim().length < 7) {
      setState(() => _msg = 'Thik mobile number halnus.');
      return;
    }
    setState(() {
      _busy = true;
      _msg = null;
    });
    await AuthService.sendCode(
      _phone.text,
      onSent: (id) => setState(() {
        _verId = id;
        _busy = false;
        _msg = '${AuthService.normalize(_phone.text)} ma code pathaiyo.';
      }),
      onError: (e) => setState(() {
        _busy = false;
        _msg = e;
      }),
      onAuto: (cred) async => _done(await AuthService.useCredential(cred, link: widget.link)),
    );
  }

  Future<void> _verify() async {
    setState(() => _busy = true);
    _done(await AuthService.useCode(_verId!, _code.text, link: widget.link));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.link ? 'Account recover ko lagi number jodnus' : 'Number le account recover',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(widget.link
              ? 'Google account harayo bhane yahi number le feri khulchha.'
              : 'Pahile account ma jodeko number halnus.'),
          const SizedBox(height: 16),
          TextField(
            controller: _phone,
            enabled: _verId == null,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
                prefixText: '+977 ', labelText: 'Mobile number', border: OutlineInputBorder()),
          ),
          if (_verId != null) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(labelText: '6 ank ko code', border: OutlineInputBorder()),
            ),
          ],
          if (_msg != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_msg!)),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            onPressed: _busy ? null : (_verId == null ? _send : _verify),
            child: _busy
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(_verId == null ? 'Code pathaunus' : 'Pakka garnus'),
          ),
        ]),
      ),
    );
  }
}

/// Account tab: profile, number, Face/Thumb lock, logout
class AccountPage extends StatefulWidget {
  const AccountPage({super.key});
  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  bool _lock = false;
  bool _canBio = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final l = await AuthService.lockEnabled();
    final c = await AuthService.canUseBiometric();
    if (mounted) setState(() {
      _lock = l;
      _canBio = c;
    });
  }

  Future<void> _toggleLock(bool on) async {
    if (on) {
      // Pahile ek choti scan garera pakka garne
      if (!await AuthService.unlock()) return;
    }
    await AuthService.setLock(on);
    if (mounted) setState(() => _lock = on);
  }

  @override
  Widget build(BuildContext context) {
    final u = AuthService.user;
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(children: [
        if (u != null) ...[
          ListTile(
            leading: CircleAvatar(
              backgroundImage: u.photoURL != null ? NetworkImage(u.photoURL!) : null,
              child: u.photoURL == null ? const Icon(Icons.person) : null,
            ),
            title: Text(u.displayName ?? 'NetBlock user'),
            subtitle: Text(u.email ?? u.phoneNumber ?? ''),
          ),
          ListTile(
            leading: const Icon(Icons.phone),
            title: const Text('Recover number'),
            subtitle: Text(u.phoneNumber ?? 'Jodeko chhaina. Account harauna nadina number jodnus.'),
            trailing: u.phoneNumber == null
                ? FilledButton(
                    onPressed: () async {
                      await showPhoneSheet(context, link: true);
                      if (mounted) setState(() {});
                    },
                    child: const Text('Jodnus'))
                : const Icon(Icons.check_circle, color: Colors.green),
          ),
          const Divider(),
        ] else
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Login ahile band chha'),
            subtitle: Text('Firebase setup bhaye pachhi Google login ra number recover chalchha.'),
          ),
        SwitchListTile(
          secondary: const Icon(Icons.fingerprint),
          title: const Text('Face / Thumb lock'),
          subtitle: Text(_canBio
              ? 'App kholda Face wa Thumb scan maagchha'
              : 'Yo phone ma Face/Thumb wa screen lock set chhaina'),
          value: _lock,
          onChanged: _canBio ? _toggleLock : null,
        ),
        if (u != null) ...[
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () => AuthService.signOut(),
          ),
        ],
      ]),
    );
  }
}
