import 'package:flutter/material.dart';

import 'app_dependencies.dart';
import 'core/theme/app_theme.dart';
import 'pages/splash/splash_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(SmartGadgetsApp(dependencies: AppDependencies.instance));
}

class SmartGadgetsApp extends StatelessWidget {
  final AppDependencies dependencies;

  const SmartGadgetsApp({
    super.key,
    required this.dependencies,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Gadgets',
      theme: AppTheme.light(),
      home: SplashPage(dependencies: dependencies),
    );
  }
}
