import 'package:flutter/material.dart';
import '../config/api_config.dart';
import '../data/profession_types.dart';
import '../services/public_api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/garage_avatar.dart';
import 'garage_detail_screen.dart';

/// Page d'accueil client : contenu principal + carousel des professionnels premium en bas.
class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({
    super.key,
    this.onNavigateToRecherche,
  });

  /// Si fourni, appelé pour basculer vers l'onglet Recherche (depuis le scaffold).
  final VoidCallback? onNavigateToRecherche;

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _premiumGarages = [];

  @override
  void initState() {
    super.initState();
    _loadPremium();
  }

  Future<void> _loadPremium() async {
    setState(() => _loading = true);
    final res = await PublicApiService.getGarages(premium: true);
    if (mounted) {
      setState(() {
        _loading = false;
        _premiumGarages = res.garages;
      });
    }
  }

  String _photoUrl(Map<String, dynamic> g) {
    final p = g['photo_url'] as String?;
    if (p == null || p.isEmpty) return '';
    return p.startsWith('http') ? p : '${ApiConfig.baseUrl}${p.startsWith('/') ? '' : '/'}$p';
  }

  String _initials(String rs) {
    final t = rs.trim();
    if (t.length >= 2) return t.substring(0, 2).toUpperCase();
    return t.isNotEmpty ? t[0].toUpperCase() : 'G';
  }

  String _typeLabel(String? type) {
    if (type == null || type.isEmpty) return '';
    for (final t in professionTypes) {
      if (t.value == type) return t.label;
    }
    return type;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Text(
            'Trouvez votre professionnel',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.makenaBlue,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Recherchez un garage par ville ou par type de métier.',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: widget.onNavigateToRecherche,
              icon: const Icon(Icons.search, size: 22),
              label: const Text('Rechercher un garage'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.makenaOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Icon(Icons.star, size: 20, color: AppColors.makenaOrange),
              const SizedBox(width: 8),
              Text(
                'Professionnels Premium',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_loading)
            const SizedBox(
              height: 160,
              child: Center(child: CircularProgressIndicator(color: AppColors.makenaOrange)),
            )
          else if (_premiumGarages.isEmpty)
            Container(
              height: 140,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star_outline, size: 40, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text(
                    'Aucun professionnel abonné  pour le moment',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            SizedBox(
              height: 200,
              child: PageView.builder(
                controller: PageController(viewportFraction: 0.85),
                itemCount: _premiumGarages.length,
                itemBuilder: (context, i) {
                  final g = _premiumGarages[i];
                  final rs = g['raison_sociale'] as String? ?? '';
                  final ville = g['ville'] as String? ?? '';
                  final type = g['type'] as String?;
                  final photoUrl = _photoUrl(g);
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _PremiumCard(
                      raisonSociale: rs,
                      ville: ville,
                      typeLabel: _typeLabel(type),
                      photoUrl: photoUrl,
                      initials: _initials(rs),
                      onTap: () {
                        final id = g['id'];
                        if (id != null) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => GarageDetailScreen(
                                garageId: id is int ? id : int.tryParse(id.toString()) ?? 0,
                                garageFromList: g,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _PremiumCard extends StatelessWidget {
  const _PremiumCard({
    required this.raisonSociale,
    required this.ville,
    required this.typeLabel,
    required this.photoUrl,
    required this.initials,
    required this.onTap,
  });

  final String raisonSociale;
  final String ville;
  final String typeLabel;
  final String photoUrl;
  final String initials;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              GarageAvatar(
                photoUrl: photoUrl.isNotEmpty ? photoUrl : null,
                initials: initials,
                radius: 36,
                fontSize: 22,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            raisonSociale,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.makenaOrange.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Premium',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.makenaOrange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (ville.isNotEmpty || typeLabel.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        [ville, typeLabel].where((e) => e.isNotEmpty).join(' • '),
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.makenaBlue),
            ],
          ),
        ),
      ),
    );
  }
}
