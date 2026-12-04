import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/events/presentation/home_shell.dart';

class DegashApp extends StatelessWidget {
  const DegashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Degash',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const HomeShell(),
    );
  }
}
