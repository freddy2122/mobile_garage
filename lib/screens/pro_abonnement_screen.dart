import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/garage_api_service.dart';
import '../theme/app_colors.dart';

/// Écran d'abonnement (comme PaiementAbonnement front).
class ProAbonnementScreen extends StatefulWidget {
  const ProAbonnementScreen({super.key, required this.token});

  final String token;

  @override
  State<ProAbonnementScreen> createState() => _ProAbonnementScreenState();
}

class _ProAbonnementScreenState extends State<ProAbonnementScreen> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _plans = {};
  bool _singlePlan = false;
  String? _professionalType;
  bool _subscriptionActive = false;
  String? _subscriptionTier;
  String? _subscriptionEndDate;
  String? _loadingTier;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final plansRes = await GarageApiService.getSubscriptionPlans(widget.token);
    final statusRes = await GarageApiService.getSubscriptionStatus(widget.token);

    if (!mounted) return;
    setState(() {
      _loading = false;
      if (plansRes.success) {
        _plans = plansRes.plans;
        _singlePlan = plansRes.singlePlan;
        _professionalType = plansRes.professionalType;
      } else {
        _error = 'Erreur chargement des plans';
      }
      _subscriptionActive = statusRes.isActive;
      _subscriptionTier = statusRes.subscriptionTier;
      _subscriptionEndDate = statusRes.subscriptionEndDate;
    });
  }

  Future<void> _handlePayment(String tier) async {
    setState(() {
      _loadingTier = tier;
      _error = null;
    });

    final res = await GarageApiService.initiatePayment(widget.token, tier);

    if (!mounted) return;
    setState(() => _loadingTier = null);

    if (res.success && res.paymentUrl != null && res.paymentUrl!.isNotEmpty) {
      final uri = Uri.tryParse(res.paymentUrl!);
      if (uri != null && await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        setState(() => _error = 'Impossible d\'ouvrir la page de paiement.');
      }
    } else {
      setState(() => _error = res.message ?? 'Erreur lors du paiement.');
    }
  }

  static const _avantagesStandard = [
    'Visibilité sur la plateforme',
    'Géolocalisation de votre garage',
    'Gestion de vos demandes',
    'Statistiques de base',
    'Support client standard',
  ];

  static const _avantagesPremium = [
    'Tous les avantages Standard',
    'Badge "Garage Premium" visible',
    'Mise en avant dans les recherches',
    'Statistiques détaillées',
    'Support prioritaire',
  ];

  @override
  Widget build(BuildContext context) {
    if (_loading && _plans.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppColors.makenaOrange));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red.shade700),
                  const SizedBox(width: 12),
                  Expanded(child: Text(_error!, style: TextStyle(color: Colors.red.shade800))),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_subscriptionActive) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade300),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green.shade700, size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _singlePlan ? 'Abonnement actif' : 'Abonnement ${_subscriptionTier == 'premium' ? 'Premium' : 'Standard'} actif',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade900, fontSize: 16),
                        ),
                        if (_subscriptionEndDate != null)
                          Text(
                            'Valide jusqu\'au ${_formatDate(_subscriptionEndDate!)}',
                            style: TextStyle(color: Colors.green.shade700, fontSize: 13),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
          Text(
            'Choisissez votre abonnement',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.makenaBlue,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            _singlePlan
                ? 'Professionnel moto : abonnement unique à 3 000 FCFA/mois.'
                : 'Professionnel automobile : Standard 10 000 FCFA ou Premium 20 000 FCFA par mois.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          ),
          const SizedBox(height: 24),
          if (_singlePlan) _buildSinglePlanCard() else _buildDualPlans(),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lock, color: AppColors.makenaOrange, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'Paiement sécurisé',
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.makenaBlue),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Le paiement est sécurisé via FedaPay. Vous serez redirigé vers une page sécurisée pour payer avec Mobile Money (MTN, Orange, Moov).',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSinglePlanCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.makenaOrange, AppColors.makenaOrange.withValues(alpha: 0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            const Text('Abonnement Moto', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('3 000 FCFA / mois', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            ..._avantagesStandard.map((a) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.white70, size: 20),
                      const SizedBox(width: 12),
                      Text(a, style: const TextStyle(color: Colors.white, fontSize: 14)),
                    ],
                  ),
                )),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _subscriptionActive || _loadingTier != null
                    ? null
                    : () => _handlePayment('standard'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.makenaOrange,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _loadingTier == 'standard'
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.makenaOrange),
                      )
                    : Text(_subscriptionActive ? 'Abonnement actif' : 'S\'abonner — 3 000 FCFA/mois'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDualPlans() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('Standard', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('10 000 FCFA', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const Text('/mois', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 16),
                  ..._avantagesStandard.take(4).map((a) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.check, color: Colors.green.shade600, size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: Text(a, style: const TextStyle(fontSize: 12))),
                          ],
                        ),
                      )),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: (_subscriptionActive && _subscriptionTier == 'standard') || _loadingTier != null
                          ? null
                          : () => _handlePayment('standard'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.makenaBlue,
                        side: const BorderSide(color: AppColors.makenaBlue),
                      ),
                      child: _loadingTier == 'standard'
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Choisir Standard'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Card(
            elevation: 4,
            color: AppColors.makenaOrange.withValues(alpha: 0.05),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.star, color: AppColors.makenaOrange, size: 20),
                      const SizedBox(width: 4),
                      Text('Premium', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: AppColors.makenaOrange)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('20 000 FCFA', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.makenaOrange)),
                  const Text('/mois', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 16),
                  ..._avantagesPremium.take(4).map((a) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.check, color: AppColors.makenaOrange, size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: Text(a, style: const TextStyle(fontSize: 12))),
                          ],
                        ),
                      )),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (_subscriptionActive && _subscriptionTier == 'premium') || _loadingTier != null
                          ? null
                          : () => _handlePayment('premium'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.makenaOrange,
                        foregroundColor: Colors.white,
                      ),
                      child: _loadingTier == 'premium'
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Choisir Premium'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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
}
