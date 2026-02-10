import 'dart:async';
import 'package:flutter/material.dart';
import '../services/auth_storage.dart';
import '../services/garage_api_service.dart';
import '../theme/app_colors.dart';
import 'choice_screen.dart';
import 'connexion_pro_screen.dart';
import 'pro_home_screen.dart';

/// Écran de chargement : fond plein (Makena), favicon au centre, loader en bas, 4 s puis navigation.
/// Si un token existe et la session est active → dashboard. Sinon si token invalide → login. Sinon → choice.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 4), _goToNext);
  }

  Future<void> _goToNext() async {
    if (!mounted) return;

    final token = await AuthStorage.getToken();
    if (token == null || token.isEmpty) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ChoiceScreen()),
      );
      return;
    }

    // Vérifier si la session est toujours active
    final meRes = await GarageApiService.getMe(token);
    if (!mounted) return;

    if (meRes.success && meRes.garage != null) {
      final userName = await AuthStorage.getUserName();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ProHomeScreen(
            token: token,
            userName: userName ?? meRes.garage!['raison_sociale'] as String? ?? '',
          ),
        ),
      );
    } else {
      await AuthStorage.clear();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ConnexionProScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.makenaBlue,
              Color(0xFF1e3a8a),
              Color(0xFF172554),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),
              // Logo au centre (PNG pour éviter les erreurs de parsing SVG)
              ColorFiltered(
                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                child: Image.asset(
                  'assets/images/logo_makena.png',
                  width: 160,
                  height: 50,
                  fit: BoxFit.contain,
                ),
              ),
              const Spacer(flex: 2),
              // Loader en bas (couleur Makena orange)
              Padding(
                padding: const EdgeInsets.only(bottom: 48),
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.makenaOrange),
                    backgroundColor: AppColors.makenaOrange.withValues(alpha: 0.3),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
