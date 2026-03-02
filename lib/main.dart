import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'pages/gallery_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Prefer portrait+landscape; the grid looks best on portrait mobile.
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const ElinextApp());
}

class ElinextApp extends StatelessWidget {
  const ElinextApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Image Gallery',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const GalleryPage(),
    );
  }
}
