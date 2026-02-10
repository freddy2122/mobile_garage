import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_colors.dart';
import 'client_a_propos_screen.dart';
import 'client_home_screen.dart';
import 'recherche_garages_screen.dart';

/// Scaffold pour le flux "Je cherche un pro" : logo Makena + bottom nav.
/// Page d'accueil = ClientHomeScreen (carousel des pros premium en bas).
/// Onglet Recherche = RechercheGaragesScreen.
class ClientScaffold extends StatefulWidget {
  const ClientScaffold({super.key});

  @override
  State<ClientScaffold> createState() => _ClientScaffoldState();
}

class _ClientScaffoldState extends State<ClientScaffold> {
  int _selectedIndex = 0;

  static const _screens = [
    _Screen(label: 'Accueil', icon: Icons.home),
    _Screen(label: 'Recherche', icon: Icons.search),
    _Screen(label: 'À propos', icon: Icons.info_outline),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ColorFiltered(
          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          child: Image.asset(
            'assets/images/logo_makena.png',
            height: 32,
            width: 120,
            fit: BoxFit.contain,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.makenaBlue,
        foregroundColor: Colors.white,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          ClientHomeScreen(
            onNavigateToRecherche: () => setState(() => _selectedIndex = 1),
          ),
          const RechercheGaragesScreen(),
          const ClientAProposScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: _screens
            .map((s) => NavigationDestination(
                  icon: Icon(s.icon),
                  label: s.label,
                ))
            .toList(),
      ),
    );
  }
}

class _Screen {
  const _Screen({required this.label, required this.icon});
  final String label;
  final IconData icon;
}
