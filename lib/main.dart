import 'package:flutter/material.dart';

import 'onboard/splash_screen.dart';
import 'theme/app_colors.dart';

void main() {
  runApp(const MasterDocumentReaderApp());
}

class MasterDocumentReaderApp extends StatelessWidget {
  const MasterDocumentReaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Master Document Reader',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.mainBackground,
      ),
      home: const SplashScreen(),
    );
  }
}
