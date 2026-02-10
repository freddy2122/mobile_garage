import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'config/api_config.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF1e3a8a),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MakenaApp());
}

class MakenaApp extends StatelessWidget {
  const MakenaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Makena',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFf97316),
          primary: const Color(0xFF1e3a8a),
          secondary: const Color(0xFFf97316),
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
