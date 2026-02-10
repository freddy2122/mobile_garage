import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'pro_registration_screen.dart';
import 'client_scaffold.dart';

/// Écran de choix : grandes cartes cliquables (Je cherche un pro / Je suis professionnel).
class ChoiceScreen extends StatelessWidget {
  const ChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Image.asset(
                'assets/images/logo_makena.png',
                height: 48,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 48),
              Text(
                'Bienvenue sur Makena',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
              ),
              const SizedBox(height: 40),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ChoiceCard(
                      title: 'Je cherche un pro',
                      subtitle: 'Trouvez un garage ou un professionnel près de chez vous',
                      icon: Icons.search,
                      backgroundColor: AppColors.makenaOrange,
                      foregroundColor: Colors.white,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ClientScaffold()),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    _ChoiceCard(
                      title: 'Je suis professionnel',
                      subtitle: 'Créez votre espace et développez votre activité',
                      icon: Icons.build_circle_outlined,
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.makenaBlue,
                      accentColor: AppColors.makenaBlue,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ProRegistrationScreen()),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    this.accentColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: (accentColor ?? backgroundColor).withOpacity(0.15),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
            border: accentColor != null
                ? Border.all(color: accentColor!.withOpacity(0.3), width: 1.5)
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: (accentColor ?? foregroundColor).withOpacity(accentColor != null ? 0.12 : 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 32, color: accentColor ?? foregroundColor),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: foregroundColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: foregroundColor.withOpacity(0.85),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: (accentColor ?? foregroundColor).withOpacity(0.8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
