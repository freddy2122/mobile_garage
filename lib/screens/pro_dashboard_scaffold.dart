import 'package:flutter/material.dart';
import '../services/auth_storage.dart';
import '../services/garage_api_service.dart';
import '../theme/app_colors.dart';
import 'choice_screen.dart';
import 'pro_abonnement_screen.dart';
import 'pro_localisation_screen.dart';
import 'pro_parametres_screen.dart';
import 'pro_profil_screen.dart';
import 'pro_tableau_bord_screen.dart';

/// État de navigation du dashboard pro (comme la sidebar front).
enum ProDashboardPage {
  tableauBord,
  localisation,
  profil,
  abonnement,
  parametres,
}

/// Scaffold principal du dashboard pro avec Drawer (équivalent sidebar front).
class ProDashboardScaffold extends StatefulWidget {
  const ProDashboardScaffold({
    super.key,
    required this.token,
    required this.userName,
  });

  final String token;
  final String userName;

  @override
  State<ProDashboardScaffold> createState() => _ProDashboardScaffoldState();
}

class _ProDashboardScaffoldState extends State<ProDashboardScaffold> {
  ProDashboardPage _currentPage = ProDashboardPage.tableauBord;

  void _navigate(ProDashboardPage page) {
    setState(() => _currentPage = page);
    Navigator.of(context).pop(); // Fermer le drawer
  }

  Widget _buildBody() {
    switch (_currentPage) {
      case ProDashboardPage.tableauBord:
        return ProTableauBordScreen(
          token: widget.token,
          userName: widget.userName,
          onTapAbonnement: () => _navigate(ProDashboardPage.abonnement),
        );
      case ProDashboardPage.localisation:
        return ProLocalisationScreen(token: widget.token);
      case ProDashboardPage.profil:
        return ProProfilScreen(token: widget.token);
      case ProDashboardPage.abonnement:
        return ProAbonnementScreen(token: widget.token);
      case ProDashboardPage.parametres:
        return ProParametresScreen(token: widget.token);
    }
  }

  String _pageTitle() {
    switch (_currentPage) {
      case ProDashboardPage.tableauBord: return 'Tableau de bord';
      case ProDashboardPage.localisation: return 'Localisation';
      case ProDashboardPage.profil: return 'Mon profil';
      case ProDashboardPage.abonnement: return 'Abonnement';
      case ProDashboardPage.parametres: return 'Paramètres';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_pageTitle()),
        backgroundColor: AppColors.makenaBlue,
        foregroundColor: Colors.white,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
      ),
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppColors.makenaBlue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'Makena Pro',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (widget.userName.isNotEmpty)
                    Text(
                      widget.userName,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 14),
                    ),
                ],
              ),
            ),
            _DrawerItem(
              icon: Icons.home,
              label: 'Tableau de bord',
              selected: _currentPage == ProDashboardPage.tableauBord,
              onTap: () => _navigate(ProDashboardPage.tableauBord),
            ),
            _DrawerItem(
              icon: Icons.location_on,
              label: 'Localisation',
              selected: _currentPage == ProDashboardPage.localisation,
              onTap: () => _navigate(ProDashboardPage.localisation),
            ),
            _DrawerItem(
              icon: Icons.business,
              label: 'Mon profil',
              selected: _currentPage == ProDashboardPage.profil,
              onTap: () => _navigate(ProDashboardPage.profil),
            ),
            _DrawerItem(
              icon: Icons.credit_card,
              label: 'Abonnement',
              selected: _currentPage == ProDashboardPage.abonnement,
              onTap: () => _navigate(ProDashboardPage.abonnement),
            ),
            _DrawerItem(
              icon: Icons.settings,
              label: 'Paramètres',
              selected: _currentPage == ProDashboardPage.parametres,
              onTap: () => _navigate(ProDashboardPage.parametres),
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.grey),
              title: const Text('Déconnexion'),
              onTap: () async {
                Navigator.pop(context);
                final logout = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Déconnexion'),
                    content: const Text('Voulez-vous vraiment vous déconnecter ?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Annuler'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Déconnexion'),
                      ),
                    ],
                  ),
                );
                if (logout == true && mounted) {
                  await GarageApiService.logout(widget.token);
                  await AuthStorage.clear();
                  if (!mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const ChoiceScreen()),
                    (_) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
      body: _buildBody(),
    );
  }

}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: selected ? AppColors.makenaOrange : null),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          color: selected ? AppColors.makenaOrange : null,
        ),
      ),
      selected: selected,
      selectedTileColor: AppColors.makenaOrange.withValues(alpha: 0.15),
      onTap: onTap,
    );
  }
}
