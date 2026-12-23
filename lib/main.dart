import 'package:flutter/material.dart';
import 'core/constants/app_constants.dart';
import 'presentation/pages/home/home_page.dart';
import 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SuketApp());
}

class SuketApp extends StatelessWidget {
  const SuketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Layanan Suket - ${AppConstants.schoolName}',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomePage(),
    );
  }
}
