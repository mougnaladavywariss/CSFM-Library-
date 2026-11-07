import 'package:flutter/material.dart';

import 'screens/login_screen.dart';

void main() {
  runApp(const CSWMLibraryApp());
}

class CSWMLibraryApp extends StatelessWidget {
  const CSWMLibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CSFM Library+',
      home: LoginScreen(),
    );
  }
}
