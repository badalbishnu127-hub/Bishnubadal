import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'account_page.dart';
import 'ios_page.dart';
import 'photo_page.dart';
import 'windows_page.dart';

void main() => runApp(const NetBlockApp());

class NetBlockApp extends StatelessWidget {
  const NetBlockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NetBlock',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: Platform.isAndroid
          ? const AppGate(child: MobileShell(blocker: HomePage()))
          : Platform.isIOS
              ? const AppGate(child: MobileShell(blocker: IosHomePage()))
              : Platform.isWindows
                  ? const WindowsHomePage()
                  : const ComingSoonPage(),
    );
  }
}

/// Phone ma tala 2 tab: Net Block ra Photo Safa
class MobileShell extends StatefulWidget {
  final Widget blocker;
  const MobileShell({super.key, required this.blocker});
  @override
  State<MobileShell> createState() => _MobileShellState();
}

class _MobileShellState extends State<MobileShell> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _tab, children: [widget.blocker, const PhotoCleanerPage(), const AccountPage()]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.shield_outlined), selectedIcon: Icon(Icons.shield), label: 'Firewall'),
          NavigationDestination(icon: Icon(Icons.photo_library_outlined), selectedIcon: Icon(Icons.photo_library), label: 'Photo Safa'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }
}

/// Android ko block engine sanga kura garne bato.
class Engine {
  static const _ch = MethodChannel('netblock/engine');

  static Future<List<AppInfo>> getApps() async {
    final raw = await _ch.invokeMethod<List<dynamic>>('getApps') ?? [];
    return raw.map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      final icon = m['icon'] as Uint8List?;
      return AppInfo(
        pkg: m['package'] as String,
        name: m['name'] as String,
        icon: (icon == null || icon.isEmpty) ? null : icon,
      );
    }).toList();
  }

  static Future<Map<String, dynamic>> getRules() async {
    final m = await _ch.invokeMethod<Map<dynamic, dynamic>>('getRules') ?? {};
    return Map<String, dynamic>.from(m);
  }

  static Future<void> setRules(Set<String> wifi, Set<String> data) =>
      _ch.invokeMethod('setRules', {'wifi': wifi.toList(), 'data': data.toList()});

  static Future<bool> start() async =>
      await _ch.invokeMethod<bool>('start') ?? false;

  static Future<void> stop() => _ch.invokeMethod('stop');
}

class AppInfo {
  final String pkg;
  final String name;
  final Uint8List? icon;
  const AppInfo({required this.pkg, required this.name, this.icon});
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<AppInfo> _apps = [];
  final Set<String> _wifi = {};
  final Set<String> _data = {};
  bool _enabled = false;
  bool _loading = true;
  bool _onlyBlocked = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rules = await Engine.getRules();
    final apps = await Engine.getApps();
    if (!mounted) return;
    setState(() {
      _wifi
        ..clear()
        ..addAll(List<String>.from(rules['wifi'] ?? []));
      _data
        ..clear()
        ..addAll(List<String>.from(rules['data'] ?? []));
      _enabled = rules['enabled'] == true;
      _apps = apps;
      _loading = false;
    });
  }

  Future<void> _save() => Engine.setRules(_wifi, _data);

  Future<void> _toggleProtection(bool on) async {
    if (on) {
      final ok = await Engine.start();
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('VPN permission dinu parchha, tabai block garna milchha.'),
        ));
      }
      setState(() => _enabled = ok);
    } else {
      await Engine.stop();
      setState(() => _enabled = false);
    }
  }

  void _toggle(Set<String> set, String pkg) {
    setState(() => set.contains(pkg) ? set.remove(pkg) : set.add(pkg));
    _save();
  }

  void _bulk(String what) {
    final all = _apps.map((a) => a.pkg);
    setState(() {
      switch (what) {
        case 'wifi':
          _wifi.addAll(all);
        case 'data':
          _data.addAll(all);
        case 'clear':
          _wifi.clear();
          _data.clear();
      }
    });
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final q = _query.toLowerCase();
    final shown = _apps.where((a) {
      if (_onlyBlocked && !_wifi.contains(a.pkg) && !_data.contains(a.pkg)) {
        return false;
      }
      return q.isEmpty ||
          a.name.toLowerCase().contains(q) ||
          a.pkg.toLowerCase().contains(q);
    }).toList();
    final blockedCount =
        _apps.where((a) => _wifi.contains(a.pkg) || _data.contains(a.pkg)).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('NetBlock Firewall'),
        actions: [
          PopupMenuButton<String>(
            onSelected: _bulk,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'wifi', child: Text('Sabai app ko WiFi block')),
              PopupMenuItem(value: 'data', child: Text('Sabai app ko Data block')),
              PopupMenuItem(value: 'clear', child: Text('Sabai kholnu (unblock)')),
            ],
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Card(
                  margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  color: _enabled ? cs.primaryContainer : cs.surfaceContainerHighest,
                  child: SwitchListTile(
                    value: _enabled,
                    onChanged: _toggleProtection,
                    secondary: Icon(
                      _enabled ? Icons.shield : Icons.shield_outlined,
                      size: 36,
                      color: _enabled ? cs.primary : cs.outline,
                    ),
                    title: Text(
                      _enabled ? 'Protection ON' : 'Protection OFF',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    subtitle: Text('$blockedCount app block list ma chhan'),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.search),
                            hintText: 'App khojnus...',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          onChanged: (v) => setState(() => _query = v),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Blocked'),
                        selected: _onlyBlocked,
                        onSelected: (v) => setState(() => _onlyBlocked = v),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Row(
                    children: [
                      Expanded(child: Text('App', style: TextStyle(fontWeight: FontWeight.w600))),
                      SizedBox(width: 48, child: Center(child: Text('WiFi'))),
                      SizedBox(width: 48, child: Center(child: Text('Data'))),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (_, i) {
                      final a = shown[i];
                      final wifiBlocked = _wifi.contains(a.pkg);
                      final dataBlocked = _data.contains(a.pkg);
                      return ListTile(
                        leading: a.icon != null
                            ? Image.memory(a.icon!, width: 40, height: 40)
                            : const Icon(Icons.android, size: 40),
                        title: Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(a.pkg,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: wifiBlocked ? 'WiFi block chha' : 'WiFi khulla chha',
                              icon: Icon(wifiBlocked ? Icons.wifi_off : Icons.wifi,
                                  color: wifiBlocked ? Colors.red : Colors.green),
                              onPressed: () => _toggle(_wifi, a.pkg),
                            ),
                            IconButton(
                              tooltip: dataBlocked ? 'Data block chha' : 'Data khulla chha',
                              icon: Icon(
                                  dataBlocked
                                      ? Icons.signal_cellular_off
                                      : Icons.signal_cellular_alt,
                                  color: dataBlocked ? Colors.red : Colors.green),
                              onPressed: () => _toggle(_data, a.pkg),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'NetBlock ko yo device ko version chhittai aaudai chha.\n'
            '(Ahile Android, iPhone ra Windows version tayar chha.)',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }
}
