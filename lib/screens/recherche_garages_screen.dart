import 'package:flutter/material.dart';
import '../config/api_config.dart';
import 'garage_detail_screen.dart';
import '../data/profession_types.dart';
import '../services/public_api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/garage_avatar.dart';

/// Écran de recherche de garages pour les utilisateurs qui cherchent un pro.
class RechercheGaragesScreen extends StatefulWidget {
  const RechercheGaragesScreen({super.key});

  @override
  State<RechercheGaragesScreen> createState() => _RechercheGaragesScreenState();
}

class _RechercheGaragesScreenState extends State<RechercheGaragesScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _garages = [];
  String? _filterType;
  String _filterVille = '';
  String? _filterVehicleType;

  @override
  void initState() {
    super.initState();
    _search();
  }

  Future<void> _search() async {
    setState(() => _loading = true);
    final res = await PublicApiService.getGarages(
      type: _filterType,
      ville: _filterVille.isEmpty ? null : _filterVille.trim(),
      vehicleType: _filterVehicleType,
    );
    if (mounted) {
      setState(() {
        _loading = false;
        _garages = res.garages;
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Ville...',
                      prefixIcon: Icon(Icons.location_city),
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    onChanged: (v) => _filterVille = v,
                    onSubmitted: (_) => _search(),
                  ),
                ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => _showFilters(context),
                icon: const Icon(Icons.filter_list),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.makenaBlue.withOpacity(0.2),
                  foregroundColor: AppColors.makenaBlue,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _loading ? null : _search,
                icon: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.search),
                style: IconButton.styleFrom(backgroundColor: AppColors.makenaOrange, foregroundColor: Colors.white),
              ),
            ],
          ),
        ),
        Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.makenaOrange))
                : _garages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text(
                              'Aucun garage trouvé',
                              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        itemCount: _garages.length,
                        itemBuilder: (context, i) {
                          final g = _garages[i];
                          final rs = g['raison_sociale'] as String? ?? '';
                          final ville = g['ville'] as String? ?? '';
                          final type = g['type'] as String?;
                          final photoUrl = _photoUrl(g);
                          final isPremium = g['is_premium'] == true;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: GarageAvatar(
                                photoUrl: photoUrl.isNotEmpty ? photoUrl : null,
                                initials: _initials(rs),
                                radius: 28,
                                fontSize: 18,
                              ),
                              title: Row(
                                children: [
                                  Expanded(child: Text(rs, style: const TextStyle(fontWeight: FontWeight.w600))),
                                  if (isPremium)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.makenaOrange.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text('Premium', style: TextStyle(fontSize: 10, color: AppColors.makenaOrange, fontWeight: FontWeight.bold)),
                                    ),
                                ],
                              ),
                              subtitle: Text(
                                [ville, _typeLabel(type)].where((e) => e.isNotEmpty).join(' • '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () {
                                final id = g['id'];
                                if (id != null) {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => GarageDetailScreen(garageId: id is int ? id : int.tryParse(id.toString()) ?? 0, garageFromList: g),
                                    ),
                                  );
                                }
                              },
                            ),
                          );
                        },
                      ),
        ),
        ],
    );
  }

  void _showFilters(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModal) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Filtres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _filterType,
                  decoration: const InputDecoration(labelText: 'Type de métier'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Tous')),
                    ...professionTypes.map((e) => DropdownMenuItem(value: e.value, child: Text(e.label))),
                  ],
                  onChanged: (v) {
                    setState(() => _filterType = v);
                    setModal(() {});
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _filterVehicleType,
                  decoration: const InputDecoration(labelText: 'Type de véhicule'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Tous')),
                    ...vehicleTypes.map((e) => DropdownMenuItem(value: e.value, child: Text(e.label))),
                  ],
                  onChanged: (v) {
                    setState(() => _filterVehicleType = v);
                    setModal(() {});
                  },
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _search();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.makenaOrange,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Appliquer'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
