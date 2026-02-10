import 'package:flutter/material.dart';
import '../services/garage_api_service.dart';
import '../theme/app_colors.dart';

/// Écran Paramètres (comme ParametresGaragiste front).
class ProParametresScreen extends StatefulWidget {
  const ProParametresScreen({super.key, required this.token});

  final String token;

  @override
  State<ProParametresScreen> createState() => _ProParametresScreenState();
}

class _ProParametresScreenState extends State<ProParametresScreen> {
  bool _loading = true;
  bool _saving = false;
  bool _paymentRemindersEnabled = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await GarageApiService.getSettings(widget.token);
    if (mounted) {
      setState(() {
        _loading = false;
        _paymentRemindersEnabled = res.paymentRemindersEnabled;
      });
    }
  }

  Future<void> _saveNotifications() async {
    setState(() => _saving = true);
    await GarageApiService.updateSettings(widget.token, paymentRemindersEnabled: _paymentRemindersEnabled);
    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Préférences enregistrées.'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.makenaOrange));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Préférences de notifications',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.makenaBlue,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Choisissez les types de notifications que vous souhaitez recevoir.',
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Rappels de paiement', style: TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(
                            'Email quelques jours avant la fin de votre abonnement pour le renouveler à temps.',
                            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _paymentRemindersEnabled,
                      onChanged: (v) => setState(() => _paymentRemindersEnabled = v),
                      activeColor: AppColors.makenaOrange,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _saveNotifications,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.makenaOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _saving
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Enregistrer les préférences'),
            ),
          ),
        ],
      ),
    );
  }
}
