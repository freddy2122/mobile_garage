import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../config/api_config.dart';
import '../services/garage_api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/audio_player_widget.dart';

/// Contenu du tableau de bord (stats, demandes récentes, banner abonnement).
class ProTableauBordScreen extends StatefulWidget {
  const ProTableauBordScreen({
    super.key,
    required this.token,
    required this.userName,
    this.onTapAbonnement,
  });

  final String token;
  final String userName;
  final VoidCallback? onTapAbonnement;

  @override
  State<ProTableauBordScreen> createState() => _ProTableauBordScreenState();
}

class _ProTableauBordScreenState extends State<ProTableauBordScreen> {
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic> _stats = {};
  Map<String, dynamic>? _garage;
  List<Map<String, dynamic>> _demandesRecentes = [];
  bool _subscriptionActive = false;
  String? _subscriptionTier;
  String? _subscriptionEndDate;
  String? _audioUrl;
  bool _isRecording = false;
  bool _uploadingAudio = false;
  final AudioRecorder _recorder = AudioRecorder();

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final dashboardRes = await GarageApiService.getDashboard(widget.token);
    final subRes = await GarageApiService.getSubscriptionStatus(widget.token);

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (dashboardRes.success) {
        _stats = dashboardRes.statsDemandes;
        _demandesRecentes = dashboardRes.demandesRecentes;
        _garage = dashboardRes.garage;
        final g = dashboardRes.garage;
        if (g != null && g['id'] != null && (g['audio_path'] != null || g['audio_url'] != null)) {
          _audioUrl = g['audio_url'] as String?;
          if (_audioUrl == null || _audioUrl!.isEmpty) {
            _audioUrl = '${ApiConfig.baseUrl}/api/garages/${g['id']}/audio';
          }
        } else {
          _audioUrl = null;
        }
      } else {
        _error = dashboardRes.message ?? 'Erreur lors du chargement.';
      }
      _subscriptionActive = subRes.isActive;
      _subscriptionTier = subRes.subscriptionTier;
      _subscriptionEndDate = subRes.subscriptionEndDate;
    });
  }

  String _formatStatut(String? s) {
    if (s == null) return '-';
    switch (s) {
      case 'nouvelle': return 'Nouvelle';
      case 'en-cours': return 'En cours';
      case 'terminee': return 'Terminée';
      case 'annulee': return 'Annulée';
      default: return s;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.makenaOrange));
    }
    if (_error != null) {
      return _buildError();
    }
    return RefreshIndicator(
      onRefresh: _loadDashboard,
      color: AppColors.makenaOrange,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildWelcome(),
            const SizedBox(height: 20),
            _buildSubscriptionBanner(),
            const SizedBox(height: 20),
            _buildStatsCards(),
            const SizedBox(height: 20),
            _buildAudioSection(),
            const SizedBox(height: 20),
            _buildDemandesRecentes(),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadDashboard,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.makenaOrange, foregroundColor: Colors.white),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcome() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.makenaBlue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bienvenue${widget.userName.isNotEmpty ? ', ${widget.userName}' : ''} !',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.makenaBlue,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Voici un aperçu de votre activité.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionBanner() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.onTapAbonnement,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.makenaOrange, AppColors.makenaOrange.withValues(alpha: 0.8)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: AppColors.makenaOrange.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                child: const Icon(Icons.credit_card, color: Colors.white, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_subscriptionActive) ...[
                      Text(
                        'Abonnement ${_subscriptionTier == 'premium' ? 'Premium' : 'Standard'} actif',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      if (_subscriptionEndDate != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Valide jusqu\'au ${_formatDate(_subscriptionEndDate!)}',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        'Gérer mon abonnement',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.95), fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                    ] else ...[
                      const Text(
                        'Boostez votre visibilité',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Abonnez-vous pour apparaître en priorité dans les résultats',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.add_circle_outline, color: Colors.white, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'S\'abonner maintenant',
                            style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String d) {
    try {
      final dt = DateTime.parse(d);
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return d;
    }
  }

  Future<void> _startRecording() async {
    if (await _recorder.hasPermission()) {
      setState(() => _isRecording = true);
      try {
        final dir = await getTemporaryDirectory();
        final path = '${dir.path}/garage_audio_${DateTime.now().millisecondsSinceEpoch}.wav';
        await _recorder.start(const RecordConfig(encoder: AudioEncoder.wav, sampleRate: 44100), path: path);
      } catch (e) {
        if (mounted) {
          setState(() => _isRecording = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Autorisation microphone refusée.')),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _recorder.stop();
      if (path != null && mounted) {
        setState(() => _isRecording = false);
        _uploadAudioFile(File(path));
      } else if (mounted) {
        setState(() => _isRecording = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isRecording = false);
    }
  }

  Future<void> _uploadAudioFile(File file) async {
    setState(() => _uploadingAudio = true);
    final ok = await GarageApiService.uploadAudio(widget.token, file);
    try {
      await file.delete();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _uploadingAudio = false);
    if (ok) {
      _loadDashboard();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur lors de l\'envoi de l\'audio.'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deleteAudio() async {
    final ok = await GarageApiService.deleteAudio(widget.token);
    if (!mounted) return;
    if (ok) {
      setState(() => _audioUrl = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Audio supprimé.'), backgroundColor: Colors.green),
      );
    }
  }

  Widget _buildAudioSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.mic, color: AppColors.makenaOrange, size: 24),
            const SizedBox(width: 8),
            Text(
              'Description audio',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.makenaBlue,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: _uploadingAudio
              ? const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.makenaOrange)),
                    SizedBox(width: 12),
                    Text('Envoi en cours…'),
                  ],
                )
              : _audioUrl != null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.play_circle, color: AppColors.makenaBlue),
                            const SizedBox(width: 8),
                            const Text('Enregistrement actuel', style: TextStyle(fontWeight: FontWeight.w600)),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: _deleteAudio,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        AudioPlayerWidget(url: _audioUrl!),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: _deleteAudio,
                          child: const Text('Supprimer et réenregistrer'),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Enregistrez la description audio de votre garage.',
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isRecording ? _stopRecording : _startRecording,
                            icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                            label: Text(_isRecording ? 'Arrêter l\'enregistrement' : 'Commencer l\'enregistrement'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isRecording ? Colors.red : AppColors.makenaOrange,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
        ),
      ],
    );
  }

  Widget _buildStatsCards() {
    final total = (_stats['total'] as num?)?.toInt() ?? 0;
    final nouvelles = (_stats['nouvelles'] as num?)?.toInt() ?? 0;
    final enCours = (_stats['en_cours'] as num?)?.toInt() ?? 0;
    final terminees = (_stats['terminees'] as num?)?.toInt() ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistiques des demandes',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.makenaBlue,
              ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _StatCard(label: 'Total', value: total.toString(), icon: Icons.assignment, color: AppColors.makenaBlue)),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(label: 'Nouvelles', value: nouvelles.toString(), icon: Icons.fiber_new, color: AppColors.makenaOrange)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _StatCard(label: 'En cours', value: enCours.toString(), icon: Icons.hourglass_empty, color: const Color(0xFF3b82f6))),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(label: 'Terminées', value: terminees.toString(), icon: Icons.check_circle, color: Colors.green)),
          ],
        ),
      ],
    );
  }

  Widget _buildDemandesRecentes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Demandes récentes',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.makenaBlue,
                  ),
            ),
            if (_demandesRecentes.isNotEmpty)
              Text('${_demandesRecentes.length} dernière(s)', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ],
        ),
        const SizedBox(height: 12),
        if (_demandesRecentes.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                Icon(Icons.inbox, size: 48, color: Colors.grey.shade400),
                const SizedBox(width: 16),
                Expanded(child: Text('Aucune demande pour le moment.', style: TextStyle(color: Colors.grey.shade600))),
              ],
            ),
          )
        else
          ...(_demandesRecentes.map((d) => _DemandeTile(
                nomClient: d['nom_client'] as String? ?? '-',
                service: d['service'] as String? ?? '-',
                ville: d['ville'] as String? ?? '',
                statut: d['statut'] as String?,
                date: d['created_at'] as String?,
                onFormatStatut: _formatStatut,
              ))),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}

class _DemandeTile extends StatelessWidget {
  const _DemandeTile({
    required this.nomClient,
    required this.service,
    required this.ville,
    required this.statut,
    required this.date,
    required this.onFormatStatut,
  });
  final String nomClient;
  final String service;
  final String ville;
  final String? statut;
  final String? date;
  final String Function(String?) onFormatStatut;

  @override
  Widget build(BuildContext context) {
    String dateStr = '-';
    if (date != null && date!.isNotEmpty) {
      try {
        final dt = DateTime.parse(date!);
        dateStr = '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
      } catch (_) {}
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppColors.makenaBlue.withValues(alpha: 0.2),
          child: const Icon(Icons.person, color: AppColors.makenaBlue),
        ),
        title: Text(nomClient, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(service, style: const TextStyle(fontSize: 13)),
            if (ville.isNotEmpty) Text(ville, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _statutColor(statut).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(onFormatStatut(statut), style: TextStyle(fontSize: 11, color: _statutColor(statut), fontWeight: FontWeight.w500)),
                ),
                const SizedBox(width: 8),
                Text(dateStr, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _statutColor(String? s) {
    switch (s) {
      case 'nouvelle': return AppColors.makenaOrange;
      case 'en-cours': return const Color(0xFF3b82f6);
      case 'terminee': return Colors.green;
      case 'annulee': return Colors.grey;
      default: return Colors.grey;
    }
  }
}
