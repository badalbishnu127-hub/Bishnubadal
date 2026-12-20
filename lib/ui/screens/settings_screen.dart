import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.state});
  final AppState state;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController url = TextEditingController(text: widget.state.backendUrl);

  @override
  void dispose() {
    url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: AppPage(children: [
        Heading(s.tr('Cloud AI server (bhavishya ko lagi)', 'Cloud AI server (future)'),
            sub: s.tr(
                'backend/main.py lai Render, Railway wa Google Cloud ma deploy garera URL yaha halnus. Tyaspachhi Random Forest jasta thulo model ra AI explanation chalchha.',
                'Deploy backend/main.py and paste its URL here to unlock cloud models and AI explanations.')),
        TextField(
          controller: url,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
              labelText: 'Server URL', hintText: 'https://my-ml-server.onrender.com', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: () {
            s.setBackend(url.text);
            Navigator.pop(context);
          },
          child: Text(s.tr('Save', 'Save')),
        ),
        const SizedBox(height: 24),
        ListTile(
          title: Text(s.tr('Bhasa', 'Language')),
          trailing: TextButton(onPressed: () => setState(s.toggleLang), child: Text(s.lang == Lang.ne ? 'नेपाली' : 'English')),
        ),
        const ListTile(title: Text('Version'), trailing: Text('1.0.0')),
      ]),
    );
  }
}
