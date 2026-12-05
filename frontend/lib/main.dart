import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'page/home_page.dart';
import 'page/register_page.dart';

void main() {
  debugPaintBaselinesEnabled = false;
  debugPaintSizeEnabled = false;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Frontend',
      initialRoute: 'home',
      routes: {
        'home': (context) => const HomePage(),
        'register': (context) => const RegisterPage(),
      },
    );
  }
}
