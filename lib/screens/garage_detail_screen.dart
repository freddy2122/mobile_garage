import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/api_config.dart';
import '../data/profession_types.dart';
import '../services/public_api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/garage_avatar.dart';
import '../widgets/audio_player_widget.dart';

/// Écran détail d'un garage. Plus d'infos pour les abonnés premium.
class GarageDetailScreen extends StatefulWidget {
  const GarageDetailScreen({super.key, required this.garageId, this.garageFromList});

  final int garageId;
  final Map<String, dynamic>? garageFromList;

  @override
  State<GarageDetailScreen> createState() => _GarageDetailScreenState();
}

class _GarageDetailScreenState extends State<GarageDetailScreen> {
  bool _loading = true;
  Map<String, dynamic>? _garage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await PublicApiService.getGarage(widget.garageId);
    if (mounted) {
      setState(() {
        _garage = res.success && res.garage != null ? res.garage : widget.garageFromList;
        _loading = false;
      });
    }
  }

  String _photoUrl() {
    if (_garage == null) return '';
    final p = _garage!['photo_url'] as String?;
    if (p == null || p.isEmpty) return '';
    return p.startsWith('http') ? p : '${ApiConfig.baseUrl}${p.startsWith('/') ? '' : '/'}$p';
  }

  String _initials() {
    final rs = _garage?['raison_sociale'] as String? ?? 'G';
    if (rs.length >= 2) return rs.substring(0, 2).toUpperCase();
    return rs.isNotEmpty ? rs[0].toUpperCase() : 'G';
  }

  bool get _hasPremiumSubscription {
    if (_garage == null) return false;
    if (_garage!['subscription_status'] != 'active') return false;
    if (_garage!['subscription_tier'] != 'premium') return false;
    final end = _garage!['subscription_end_date'];
    if (end == null) return true;
    try {
      final d = DateTime.tryParse(end.toString());
      return d == null || d.isAfter(DateTime.now());
    } catch (_) {
      return true;
    }
  }

  String _typeLabel(String? type) {
    if (type == null || type.isEmpty) return '';
    for (final t in professionTypes) {
      if (t.value == type) return t.label;
    }
    return type;
  }

  String _vehicleLabel(String? v) {
    if (v == null || v.isEmpty) return '';
    const map = {'poids_leger': 'Poids léger', 'poids_lourd': 'Poids lourd', 'les_deux': 'Les deux'};
    return map[v] ?? v;
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(backgroundColor: AppColors.makenaBlue, foregroundColor: Colors.white),
        body: const Center(child: CircularProgressIndicator(color: AppColors.makenaOrange)),
      );
    }
    if (_garage == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: AppColors.makenaBlue, foregroundColor: Colors.white),
        body: const Center(child: Text('Garage introuvable')),
      );
    }

    final g = _garage!;
    final photoUrl = _photoUrl();
    final rs = g['raison_sociale'] as String? ?? '';
    final ville = g['ville'] as String? ?? '';
    final pays = g['pays'] as String? ?? '';
    final type = g['type'] as String?;
    final vehicleType = g['vehicle_type'] as String?;
    final description = g['description'] as String? ?? '';
    final horaires = g['horaires'] as String? ?? '';
    final telephone = g['telephone'] as String? ?? '';
    final email = g['email'] as String? ?? '';
    final adresse = g['adresse'] as String? ?? '';
    final lat = g['latitude'];
    final lng = g['longitude'];
    final note = (g['note_moyenne'] ?? g['temoignages_approved_avg_note'])?.toDouble() ?? 0.0;
    final avisCount = g['avis_count'] ?? g['temoignages_approved_count'] ?? 0;
    final audioUrl = g['audio_url'] as String?;
    final telephoneWhatsapp = g['telephone_whatsapp'] as String? ?? telephone;

    String? whatsappUrl;
    if (telephoneWhatsapp.isNotEmpty) {
      var num = telephoneWhatsapp.replaceAll(RegExp(r'[^\d+]'), '');
      if (num.startsWith('0')) num = '229${num.substring(1)}';
      else if (!num.startsWith('+')) num = '229$num';
      num = num.replaceAll('+', '');
      whatsappUrl = 'https://wa.me/$num';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(rs, overflow: TextOverflow.ellipsis),
        backgroundColor: AppColors.makenaBlue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: GarageAvatar(
                photoUrl: photoUrl.isNotEmpty ? photoUrl : null,
                initials: _initials(),
                radius: 50,
                fontSize: 36,
              ),
            ),
            if (g['is_premium'] == true) ...[
              const SizedBox(height: 8),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.makenaOrange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('Premium', style: TextStyle(fontSize: 12, color: AppColors.makenaOrange, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (ville.isNotEmpty || pays.isNotEmpty)
              Text('$ville${ville.isNotEmpty && pays.isNotEmpty ? ', $pays' : pays}', style: TextStyle(color: Colors.grey.shade600)),
            if (type != null && type.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(_typeLabel(type), style: const TextStyle(fontWeight: FontWeight.w500)),
              ),
            if (vehicleType != null && vehicleType.isNotEmpty && automobileTypes.contains(type))
              Text(_vehicleLabel(vehicleType), style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            if (note > 0 || avisCount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.star, size: 18, color: Colors.amber.shade700),
                    const SizedBox(width: 4),
                    Text('${note.toStringAsFixed(1)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    if (avisCount > 0) Text(' ($avisCount avis)', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  ],
                ),
              ),
            const SizedBox(height: 20),

            if (_hasPremiumSubscription) ...[
              if (description.isNotEmpty) ...[
                const Text('Description', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(description, style: TextStyle(height: 1.4, color: Colors.grey.shade800)),
                const SizedBox(height: 16),
              ],
              if (horaires.isNotEmpty) ...[
                const Text('Horaires', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(horaires, style: TextStyle(height: 1.4, color: Colors.grey.shade800)),
                const SizedBox(height: 16),
              ],
              if (adresse.isNotEmpty) ...[
                const Text('Adresse', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(adresse, style: TextStyle(height: 1.4, color: Colors.grey.shade800)),
                const SizedBox(height: 16),
              ],
              Row(
                children: [
                  if (telephone.isNotEmpty)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _launchUrl('tel:$telephone'),
                        icon: const Icon(Icons.phone, size: 20),
                        label: const Text('Appeler'),
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.makenaBlue, side: const BorderSide(color: AppColors.makenaBlue)),
                      ),
                    ),
                  if (telephone.isNotEmpty && whatsappUrl != null) const SizedBox(width: 12),
                  if (whatsappUrl != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _launchUrl(whatsappUrl!),
                        icon: const Icon(Icons.chat, size: 20),
                        label: const Text('WhatsApp'),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), foregroundColor: Colors.white),
                      ),
                    ),
                ],
              ),
              if (email.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _launchUrl('mailto:$email'),
                    icon: const Icon(Icons.email, size: 20),
                    label: Text(email),
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.makenaBlue, side: const BorderSide(color: AppColors.makenaBlue)),
                  ),
                ),
              ],
              if (lat != null && lng != null) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _launchUrl('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng'),
                    icon: const Icon(Icons.directions, size: 20),
                    label: const Text('Suivre l\'itinéraire'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.makenaOrange, foregroundColor: Colors.white),
                  ),
                ),
              ],
              if (audioUrl != null && audioUrl.toString().trim().isNotEmpty) ...[
                const SizedBox(height: 20),
                const Text('Présentation audio', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                AudioPlayerWidget(
                  url: audioUrl.toString().startsWith('http') ? audioUrl.toString() : '${ApiConfig.baseUrl}${audioUrl.toString().startsWith('/') ? '' : '/'}${audioUrl}',
                ),
              ],
            ] else ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.amber.shade800),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Téléphone, email et adresse détaillée sont réservés aux abonnés Premium. Vous pouvez toutefois localiser ce professionnel et suivre l\'itinéraire.',
                        style: TextStyle(fontSize: 13, color: Colors.amber.shade900),
                      ),
                    ),
                  ],
                ),
              ),
              if (lat != null && lng != null) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _launchUrl('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng'),
                    icon: const Icon(Icons.directions, size: 20),
                    label: const Text('Voir la localisation et suivre l\'itinéraire'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.makenaOrange, foregroundColor: Colors.white),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
