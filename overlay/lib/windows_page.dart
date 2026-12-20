import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

/// Windows ma euta program (.exe)
class WinProgram {
  String name;
  String path;
  bool blocked;
  WinProgram({required this.name, required this.path, this.blocked = false});

  String get key => path.toLowerCase();

  Map<String, dynamic> toJson() => {'name': name, 'path': path, 'blocked': blocked};

  static WinProgram fromJson(Map<String, dynamic> m) => WinProgram(
        name: (m['name'] ?? '') as String,
        path: (m['path'] ?? '') as String,
        blocked: m['blocked'] == true,
      );
}

/// Windows ko block engine: Windows Firewall ma "NetBlock" group ko rule banauchha.
class WindowsEngine {
  static Directory get _dir {
    final base = Platform.environment['APPDATA'] ?? Directory.systemTemp.path;
    return Directory('$base\\NetBlock');
  }

  static File get _rulesFile => File('${_dir.path}\\rules.json');

  static Future<(bool, List<WinProgram>)> load() async {
    try {
      final m = jsonDecode(await _rulesFile.readAsString()) as Map<String, dynamic>;
      final list = (m['programs'] as List? ?? [])
          .map((e) => WinProgram.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return (m['enabled'] == true, list);
    } catch (_) {
      return (false, <WinProgram>[]);
    }
  }

  static Future<void> save(bool enabled, List<WinProgram> programs) async {
    await _dir.create(recursive: true);
    await _rulesFile.writeAsString(jsonEncode({
      'enabled': enabled,
      'programs': programs.map((p) => p.toJson()).toList(),
    }));
  }

  /// PowerShell command lai quote ko jhanjhat bina chalaune
  static List<String> _psArgs(String script) {
    final units = <int>[];
    for (final c in script.codeUnits) {
      units
        ..add(c & 0xff)
        ..add(c >> 8);
    }
    return ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-EncodedCommand', base64Encode(units)];
  }

  /// Ahile chalirakheka program haru (Windows ko afnai system program bahek)
  static Future<List<WinProgram>> runningPrograms() async {
    const script = r'''
$list = Get-Process | Where-Object { $_.Path -and $_.Path -notlike "$env:WINDIR*" } |
  Sort-Object Path -Unique |
  ForEach-Object {
    $n = $_.Description
    if (-not $n) { $n = $_.ProcessName }
    [pscustomobject]@{ name = $n; path = $_.Path }
  }
@($list) | ConvertTo-Json -Compress
''';
    try {
      final r = await Process.run('powershell', _psArgs(script));
      final out = (r.stdout as String).trim();
      if (out.isEmpty) return [];
      var decoded = jsonDecode(out);
      if (decoded is Map) decoded = [decoded];
      return (decoded as List)
          .map((e) => WinProgram.fromJson(Map<String, dynamic>.from(e as Map)))
          .where((p) => p.path.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static String _q(String s) => s.replaceAll("'", "''");

  /// Firewall rule haru lagu garne. Admin permission (UAC) ek choti sodhchha.
  /// User le "No" thichyo bhane false.
  static Future<bool> apply(bool enabled, List<WinProgram> programs) async {
    final sb = StringBuffer()
      ..writeln(r"$ErrorActionPreference = 'SilentlyContinue'")
      ..writeln("Remove-NetFirewallRule -Group 'NetBlock'");
    if (enabled) {
      for (final p in programs.where((p) => p.blocked)) {
        for (final dir in ['Outbound', 'Inbound']) {
          sb.writeln("New-NetFirewallRule -DisplayName 'NetBlock - ${_q(p.name)}' "
              "-Group 'NetBlock' -Direction $dir -Action Block -Profile Any "
              "-Program '${_q(p.path)}' | Out-Null");
        }
      }
    }
    await _dir.create(recursive: true);
    final ps1 = File('${_dir.path}\\apply.ps1');
    // UTF-8 BOM sanga lekhne, Nepali/aru akshar bhaye pani bigrinna
    await ps1.writeAsBytes([0xEF, 0xBB, 0xBF, ...utf8.encode(sb.toString())]);

    final outer = '''
try {
  \$p = Start-Process powershell -Verb RunAs -Wait -PassThru -WindowStyle Hidden -ErrorAction Stop `
    -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File', ('"' + '${_q(ps1.path)}' + '"'))
  exit \$p.ExitCode
} catch { exit 1 }
''';
    try {
      final r = await Process.run('powershell', _psArgs(outer));
      return r.exitCode == 0;
    } catch (_) {
      return false;
    }
  }
}

class WindowsHomePage extends StatefulWidget {
  const WindowsHomePage({super.key});
  @override
  State<WindowsHomePage> createState() => _WindowsHomePageState();
}

class _WindowsHomePageState extends State<WindowsHomePage> {
  final Map<String, WinProgram> _programs = {};
  bool _enabled = false;
  bool _loading = true;
  bool _dirty = false; // lagu garna baki change chha
  bool _busy = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final (enabled, saved) = await WindowsEngine.load();
    final running = await WindowsEngine.runningPrograms();
    if (!mounted) return;
    setState(() {
      _enabled = enabled;
      for (final p in saved) {
        _programs[p.key] = p;
      }
      for (final p in running) {
        _programs.putIfAbsent(p.key, () => p);
      }
      _loading = false;
    });
  }

  List<WinProgram> get _sorted {
    final l = _programs.values.toList();
    l.sort((a, b) {
      if (a.blocked != b.blocked) return a.blocked ? -1 : 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return l;
  }

  Future<void> _persist() =>
      WindowsEngine.save(_enabled, _programs.values.where((p) => p.blocked).toList());

  Future<void> _applyNow(bool enabled) async {
    setState(() => _busy = true);
    final ok = await WindowsEngine.apply(enabled, _programs.values.toList());
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) {
        _enabled = enabled;
        _dirty = false;
      }
    });
    if (ok) {
      await _persist();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Admin permission chahinchha. Windows le sodhda "Yes" thichnus.'),
      ));
    }
  }

  void _toggle(WinProgram p) {
    setState(() {
      p.blocked = !p.blocked;
      _dirty = true;
    });
    _persist();
  }

  Future<void> _addProgram() async {
    const group = XTypeGroup(label: 'Programs', extensions: ['exe']);
    final file = await openFile(acceptedTypeGroups: [group]);
    if (file == null) return;
    final name = file.name.replaceAll(RegExp(r'\.exe$', caseSensitive: false), '');
    setState(() {
      final p = WinProgram(name: name, path: file.path, blocked: true);
      _programs[p.key] = p;
      _dirty = true;
    });
    _persist();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final q = _query.toLowerCase();
    final shown = _sorted
        .where((p) =>
            q.isEmpty || p.name.toLowerCase().contains(q) || p.path.toLowerCase().contains(q))
        .toList();
    final blockedCount = _programs.values.where((p) => p.blocked).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('NetBlock for Windows'),
        actions: [
          IconButton(
            tooltip: 'List refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _loading = true);
              _load();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addProgram,
        icon: const Icon(Icons.add),
        label: const Text('Program thapnus (.exe)'),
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
                    onChanged: _busy ? null : _applyNow,
                    secondary: Icon(
                      _enabled ? Icons.shield : Icons.shield_outlined,
                      size: 36,
                      color: _enabled ? cs.primary : cs.outline,
                    ),
                    title: Text(
                      _enabled ? 'Protection ON' : 'Protection OFF',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    subtitle: Text('$blockedCount program block list ma chhan'),
                  ),
                ),
                if (_dirty && _enabled)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: FilledButton.icon(
                      onPressed: _busy ? null : () => _applyNow(true),
                      icon: const Icon(Icons.check),
                      label: const Text('Change lagu garnus (Apply)'),
                    ),
                  ),
                if (_busy) const LinearProgressIndicator(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Program khojnus...',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: shown.length,
                    itemBuilder: (_, i) {
                      final p = shown[i];
                      return ListTile(
                        leading: Icon(Icons.desktop_windows,
                            color: p.blocked ? Colors.red : cs.outline),
                        title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(p.path,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11)),
                        trailing: IconButton(
                          tooltip: p.blocked ? 'Internet block chha' : 'Internet khulla chha',
                          icon: Icon(p.blocked ? Icons.wifi_off : Icons.wifi,
                              color: p.blocked ? Colors.red : Colors.green),
                          onPressed: () => _toggle(p),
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
