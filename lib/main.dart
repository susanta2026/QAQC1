import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_provider.dart';
import 'ui/screens/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final provider = AppProvider();
  await provider.initialize();
  runApp(
    ChangeNotifierProvider.value(
      value: provider,
      child: const QInspectApp(),
    ),
  );
}

class QInspectApp extends StatelessWidget {
  const QInspectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Q-Inspect QA/QC & NDT',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      home: const MainShell(),
    );
  }
}
