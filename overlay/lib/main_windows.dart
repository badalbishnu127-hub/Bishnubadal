import 'package:flutter/material.dart';

import 'windows_page.dart';

/// Windows ko lagi chhuttai entry (mobile ko Firebase/photo plugin bina)
void main() => runApp(MaterialApp(
      title: 'NetBlock',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const WindowsHomePage(),
    ));
