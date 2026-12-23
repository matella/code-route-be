import 'package:flutter/material.dart';

void main() {
  runApp(const CodeRouteApp());
}

class CodeRouteApp extends StatelessWidget {
  const CodeRouteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CodeRoute BE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0055A4)),
        useMaterial3: true,
      ),
      home: const Scaffold(body: Center(child: Text('CodeRoute BE'))),
    );
  }
}
