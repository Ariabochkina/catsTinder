import 'package:flutter/material.dart';

import 'theme.dart';
import 'ui/home_shell.dart';

class KototinderApp extends StatelessWidget {
  const KototinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kototinder',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const HomeShell(),
    );
  }
}
