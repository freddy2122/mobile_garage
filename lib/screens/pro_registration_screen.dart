import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../data/countries.dart';
import '../data/profession_types.dart';
import '../models/pro_registration_data.dart';
import '../services/garage_api_service.dart';
import '../theme/app_colors.dart';
import 'choice_screen.dart';
import 'connexion_pro_screen.dart';

/// Inscription professionnel en 3 étapes : Services → Identité → Localisation.
class ProRegistrationScreen extends StatefulWidget {
  const ProRegistrationScreen({super.key});

  @override
  State<ProRegistrationScreen> createState() => _ProRegistrationScreenState();
}

class _ProRegistrationScreenState extends State<ProRegistrationScreen> {
  int _step = 0;
  final ProRegistrationData _data = ProRegistrationData();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _errorMessage;

  void _nextStep() {
    if (!_validateStep()) return;
    setState(() {
      _errorMessage = null;
      _step++;
    });
  }

  bool _validateStep() {
    switch (_step) {
      case 0:
        if (_data.type == null || _data.type!.isEmpty) {
          setState(() => _errorMessage = 'Veuillez sélectionner un métier.');
          return false;
        }
        if (isAutomobileType(_data.type) && (_data.vehicleType == null || _data.vehicleType!.isEmpty)) {
          setState(() => _errorMessage = 'Veuillez sélectionner le type de véhicule.');
          return false;
        }
        return true;
      case 1:
        _formKey.currentState?.save();
        if (_formKey.currentState?.validate() ?? false) {
          return true;
        }
        return false;
      case 2:
        _formKey.currentState?.save();
        if (_data.pays == null || _data.pays!.isEmpty) {
          setState(() => _errorMessage = 'Veuillez sélectionner un pays.');
          return false;
        }
        if (_formKey.currentState?.validate() ?? false) {
          return true;
        }
        return false;
      default:
        return true;
    }
  }

  Future<void> _submit() async {
    if (!_validateStep()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final res = await GarageApiService.register(_data);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (res.success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ConnexionProScreen(
            message: res.message ?? 'Inscription réussie. Connectez-vous.',
          ),
        ),
      );
    } else {
      setState(() => _errorMessage = res.message ?? 'Erreur lors de l\'inscription.');
    }
  }

  Future<void> _useMyLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Activez la géolocalisation dans les paramètres.')),
        );
      }
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Autorisation de localisation refusée.')),
        );
      }
      return;
    }

    setState(() => _isLoading = true);
    try {
      final pos = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          _data.latitude = pos.latitude;
          _data.longitude = pos.longitude;
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Position enregistrée : ${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impossible d\'obtenir la position : $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inscription professionnel'),
        backgroundColor: AppColors.makenaBlue,
        foregroundColor: Colors.white,
        leading: _step > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _step--),
              )
            : null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Indicateur d'étape
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i <= _step ? AppColors.makenaOrange : Colors.grey.shade300,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(_errorMessage!, style: TextStyle(color: Colors.red.shade800)),
                ),
                const SizedBox(height: 16),
              ],

              if (_step == 0) _buildStepServices(),
              if (_step == 1) _buildStepIdentity(),
              if (_step == 2) _buildStepLocation(),

              const SizedBox(height: 24),

              if (_isLoading)
                const Center(child: CircularProgressIndicator(color: AppColors.makenaOrange))
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _step < 2 ? _nextStep : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.makenaOrange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(_step < 2 ? 'Suivant' : "S'inscrire"),
                  ),
                ),
              const SizedBox(height: 16),
              if (_errorMessage != null) ...[
                Text(
                  'Vous pouvez revenir à une étape précédente pour corriger vos informations.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
              ],
              TextButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const ConnexionProScreen()),
                  );
                },
                child: const Text('Déjà inscrit ? Se connecter'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const ChoiceScreen()),
                  );
                },
                child: const Text('Retour à l\'accueil'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepServices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Métier', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        ...professionTypes.map((p) => RadioListTile<String>(
              title: Text(p.label),
              value: p.value,
              groupValue: _data.type,
              onChanged: (v) => setState(() => _data.type = v),
            )),
        if (isAutomobileType(_data.type)) ...[
          const SizedBox(height: 16),
          const Text('Type de véhicule', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          ...vehicleTypes.map((v) => RadioListTile<String>(
                title: Text(v.label),
                value: v.value,
                groupValue: _data.vehicleType,
                onChanged: (val) => setState(() => _data.vehicleType = val),
              )),
        ],
      ],
    );
  }

  Widget _buildStepIdentity() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            decoration: const InputDecoration(labelText: 'Raison sociale *'),
            onSaved: (v) => _data.raisonSociale = v?.trim(),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatoire' : null,
            initialValue: _data.raisonSociale,
          ),
          const SizedBox(height: 16),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Téléphone *'),
            keyboardType: TextInputType.phone,
            onSaved: (v) => _data.telephone = v?.trim(),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatoire' : null,
            initialValue: _data.telephone,
          ),
          const SizedBox(height: 16),
          TextFormField(
            decoration: const InputDecoration(labelText: 'WhatsApp (optionnel)'),
            keyboardType: TextInputType.phone,
            onSaved: (v) => _data.telephoneWhatsapp = v?.trim(),
            initialValue: _data.telephoneWhatsapp,
          ),
          const SizedBox(height: 16),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Email *'),
            keyboardType: TextInputType.emailAddress,
            onSaved: (v) => _data.email = v?.trim(),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Obligatoire';
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v)) return 'Email invalide';
              return null;
            },
            initialValue: _data.email,
          ),
          const SizedBox(height: 16),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Mot de passe *'),
            obscureText: true,
            onSaved: (v) => _data.password = v,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Obligatoire';
              if (v.length < 8) return 'Minimum 8 caractères';
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Confirmer le mot de passe *'),
            obscureText: true,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Obligatoire';
              if (v != _data.password) return 'Les mots de passe ne correspondent pas';
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStepLocation() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Pays *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(border: OutlineInputBorder()),
            value: (_data.pays == null || _data.pays!.isEmpty) ? null : _data.pays,
            hint: const Text('Sélectionnez un pays'),
            items: commonCountries.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _data.pays = v),
            onSaved: (v) => _data.pays = v,
            validator: (v) => (v == null || v.isEmpty) ? 'Obligatoire' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Ville *'),
            onSaved: (v) => _data.ville = v?.trim(),
            initialValue: _data.ville,
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatoire' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Adresse *'),
            onSaved: (v) => _data.adresse = v?.trim(),
            initialValue: _data.adresse,
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatoire' : null,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _isLoading ? null : _useMyPosition,
            icon: const Icon(Icons.my_location),
            label: const Text('Ma position (géolocalisation)'),
          ),
        ],
      ),
    );
  }

  void _useMyPosition() => _useMyLocation();
}
