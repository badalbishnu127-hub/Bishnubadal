import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// iPhone ma app ko list herna paidaina, tyasaile chalti ka app ra tiniharu ko
/// server (domain) haru yaha rakhieko chha.
class BlockItem {
  final String id;
  final String name;
  final IconData icon;
  final List<String> domains;
  const BlockItem(this.id, this.name, this.icon, this.domains);
}

const catalog = <BlockItem>[
  BlockItem('facebook', 'Facebook', Icons.facebook,
      ['facebook.com', 'facebook.net', 'fbcdn.net', 'fb.com', 'fbsbx.com']),
  BlockItem('messenger', 'Messenger', Icons.chat_bubble,
      ['messenger.com', 'm.me', 'msngr.com']),
  BlockItem('instagram', 'Instagram', Icons.camera_alt,
      ['instagram.com', 'cdninstagram.com', 'ig.me']),
  BlockItem('whatsapp', 'WhatsApp', Icons.phone_in_talk,
      ['whatsapp.com', 'whatsapp.net', 'wa.me']),
  BlockItem('tiktok', 'TikTok', Icons.music_note, [
    'tiktok.com', 'tiktokv.com', 'tiktokcdn.com', 'tiktokcdn-us.com',
    'byteoversea.com', 'ibytedtos.com', 'ibyteimg.com', 'musical.ly'
  ]),
  BlockItem('youtube', 'YouTube', Icons.play_circle_fill, [
    'youtube.com', 'youtu.be', 'ytimg.com', 'googlevideo.com',
    'youtubei.googleapis.com', 'youtube-nocookie.com'
  ]),
  BlockItem('snapchat', 'Snapchat', Icons.photo_camera_front,
      ['snapchat.com', 'snap.com', 'sc-cdn.net', 'snapkit.com', 'feelinsonice-hrd.appspot.com']),
  BlockItem('x', 'X (Twitter)', Icons.alternate_email,
      ['twitter.com', 'x.com', 'twimg.com', 't.co']),
  BlockItem('telegram', 'Telegram', Icons.send,
      ['telegram.org', 't.me', 'telegram.me', 'telesco.pe']),
  BlockItem('viber', 'Viber', Icons.call, ['viber.com']),
  BlockItem('netflix', 'Netflix', Icons.movie,
      ['netflix.com', 'nflxvideo.net', 'nflximg.net', 'nflxext.com', 'nflxso.net']),
  BlockItem('freefire', 'Free Fire', Icons.sports_esports,
      ['garena.com', 'freefiremobile.com', 'ff.garena.com']),
  BlockItem('pubg', 'PUBG Mobile', Icons.sports_esports,
      ['pubgmobile.com', 'igamecj.com', 'proximabeta.com', 'gpubgm.com']),
];

class IosEngine {
  static const _ch = MethodChannel('netblock/engine');

  static Future<Map<String, dynamic>> getRules() async {
    final m = await _ch.invokeMethod<Map<dynamic, dynamic>>('getRules') ?? {};
    return Map<String, dynamic>.from(m);
  }

  static Future<void> setRules({
    required Set<String> wifiIds,
    required Set<String> dataIds,
    required List<String> custom,
  }) {
    List<String> domainsFor(Set<String> ids) {
      final out = <String>{};
      for (final it in catalog) {
        if (ids.contains(it.id)) out.addAll(it.domains);
      }
      for (final c in custom) {
        if (ids.contains('custom:$c')) out.add(c);
      }
      return out.toList();
    }

    return _ch.invokeMethod('setRules', {
      'wifiIds': wifiIds.toList(),
      'dataIds': dataIds.toList(),
      'custom': custom,
      'wifiDomains': domainsFor(wifiIds),
      'dataDomains': domainsFor(dataIds),
    });
  }

  static Future<bool> start() async => await _ch.invokeMethod<bool>('start') ?? false;
  static Future<void> stop() => _ch.invokeMethod('stop');
}

class IosHomePage extends StatefulWidget {
  const IosHomePage({super.key});
  @override
  State<IosHomePage> createState() => _IosHomePageState();
}

class _IosHomePageState extends State<IosHomePage> {
  final Set<String> _wifi = {};
  final Set<String> _data = {};
  final List<String> _custom = [];
  bool _enabled = false;
  bool _loading = true;
  final _domainCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _domainCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final r = await IosEngine.getRules();
    if (!mounted) return;
    setState(() {
      _wifi.addAll(List<String>.from(r['wifiIds'] ?? []));
      _data.addAll(List<String>.from(r['dataIds'] ?? []));
      _custom.addAll(List<String>.from(r['custom'] ?? []));
      _enabled = r['enabled'] == true;
      _loading = false;
    });
  }

  Future<void> _save() =>
      IosEngine.setRules(wifiIds: _wifi, dataIds: _data, custom: _custom);

  void _toggle(Set<String> set, String id) {
    setState(() => set.contains(id) ? set.remove(id) : set.add(id));
    _save();
  }

  Future<void> _toggleProtection(bool on) async {
    if (on) {
      final ok = await IosEngine.start();
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('iPhone le VPN configuration thapna sodhda "Allow" thichnus.'),
        ));
      }
      setState(() => _enabled = ok);
    } else {
      await IosEngine.stop();
      setState(() => _enabled = false);
    }
  }

  void _addCustom() {
    var d = _domainCtrl.text.trim().toLowerCase();
    d = d.replaceAll(RegExp(r'^https?://'), '').split('/').first;
    if (d.isEmpty || !d.contains('.') || _custom.contains(d)) return;
    setState(() {
      _custom.add(d);
      _wifi.add('custom:$d');
      _data.add('custom:$d');
      _domainCtrl.clear();
    });
    _save();
  }

  void _removeCustom(String d) {
    setState(() {
      _custom.remove(d);
      _wifi.remove('custom:$d');
      _data.remove('custom:$d');
    });
    _save();
  }

  Widget _row(String id, String title, Widget leading, {String? subtitle, VoidCallback? onDelete}) {
    final w = _wifi.contains(id);
    final d = _data.contains(id);
    return ListTile(
      leading: leading,
      title: Text(title),
      subtitle: subtitle == null
          ? null
          : Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11)),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(
          icon: Icon(w ? Icons.wifi_off : Icons.wifi, color: w ? Colors.red : Colors.green),
          onPressed: () => _toggle(_wifi, id),
        ),
        IconButton(
          icon: Icon(d ? Icons.signal_cellular_off : Icons.signal_cellular_alt,
              color: d ? Colors.red : Colors.green),
          onPressed: () => _toggle(_data, id),
        ),
        if (onDelete != null)
          IconButton(icon: const Icon(Icons.delete_outline), onPressed: onDelete),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final count = {..._wifi, ..._data}.length;
    return Scaffold(
      appBar: AppBar(title: const Text('NetBlock')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                Card(
                  margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  color: _enabled ? cs.primaryContainer : cs.surfaceContainerHighest,
                  child: SwitchListTile(
                    value: _enabled,
                    onChanged: _toggleProtection,
                    secondary: Icon(_enabled ? Icons.shield : Icons.shield_outlined,
                        size: 36, color: _enabled ? cs.primary : cs.outline),
                    title: Text(_enabled ? 'Protection ON' : 'Protection OFF',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    subtitle: Text('$count block list ma chhan'),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(children: [
                    Expanded(child: Text('App', style: TextStyle(fontWeight: FontWeight.w600))),
                    SizedBox(width: 48, child: Center(child: Text('WiFi'))),
                    SizedBox(width: 48, child: Center(child: Text('Data'))),
                  ]),
                ),
                for (final it in catalog)
                  _row(it.id, it.name, Icon(it.icon, size: 32)),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text('Aru website / app server thapnus',
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(children: [
                    Expanded(
                      child: TextField(
                        controller: _domainCtrl,
                        decoration: const InputDecoration(
                          hintText: 'jastai: example.com',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onSubmitted: (_) => _addCustom(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(onPressed: _addCustom, child: const Text('Thapnus')),
                  ]),
                ),
                for (final c in _custom)
                  _row('custom:$c', c, const Icon(Icons.language, size: 32),
                      onDelete: () => _removeCustom(c)),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'iPhone le arko app ko traffic chhutyauna didaina, tyasaile NetBlock le '
                    'app ko server (domain) block garchha. Facebook block garda Messenger pani '
                    'kehi had samma rokina sakchha.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
    );
  }
}
