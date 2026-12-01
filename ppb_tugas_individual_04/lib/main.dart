import 'package:flutter/material.dart';

import 'pages/installment_application_page.dart';

void main() => runApp(const InstallmentApp());

class InstallmentApp extends StatelessWidget {
  const InstallmentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Simulasi Cicilan',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF00695C)),
      home: const InstallmentApplicationPage(),
    );
  }
}
