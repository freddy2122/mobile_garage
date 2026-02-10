import 'package:flutter/material.dart';
import 'pro_dashboard_scaffold.dart';

/// Écran d'accueil du professionnel après connexion.
/// Affiche le dashboard complet avec Drawer (Tableau de bord, Localisation, Profil, Abonnement, Paramètres).
class ProHomeScreen extends StatelessWidget {
  const ProHomeScreen({super.key, required this.userName, required this.token});

  final String userName;
  final String token;

  @override
  Widget build(BuildContext context) {
    return ProDashboardScaffold(token: token, userName: userName);
  }
}
