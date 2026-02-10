import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../config/api_config.dart';
import '../data/countries.dart';
import '../services/garage_api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/garage_avatar.dart';

/// Écran Mon profil (comme ProfilGaragiste front).
class ProProfilScreen extends StatefulWidget {
  const ProProfilScreen({super.key, required this.token});

  final String token;

  @override
  State<ProProfilScreen> createState() => _ProProfilScreenState();
}

class _ProProfilScreenState extends State<ProProfilScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = true;
  bool _saving = false;

  String _raisonSociale = '';
  String _pays = '';
  String _ville = '';
  String _adresse = '';
  String _telephone = '';
  String _telephoneWhatsapp = '';
  String _email = '';
  String _description = '';
  String _horaires = '';
  String? _photoUrl;
  bool _uploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await GarageApiService.getMe(widget.token);
    if (mounted && res.success && res.garage != null) {
      final g = res.garage!;
      setState(() {
        _loading = false;
        _raisonSociale = g['raison_sociale'] as String? ?? '';
        _pays = g['pays'] as String? ?? '';
        _ville = g['ville'] as String? ?? '';
        _adresse = g['adresse'] as String? ?? '';
        _telephone = g['telephone'] as String? ?? '';
        _telephoneWhatsapp = g['telephone_whatsapp'] as String? ?? '';
        _email = g['email'] as String? ?? '';
        _description = g['description'] as String? ?? '';
        _horaires = g['horaires'] as String? ?? '';
        final p = g['photo_url'] as String?;
        _photoUrl = (p != null && p.isNotEmpty)
            ? (p.startsWith('http') ? p : '${ApiConfig.baseUrl}${p.startsWith('/') ? '' : '/'}$p')
            : null;
      });
    } else if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    _formKey.currentState?.save();
    setState(() => _saving = true);

    final ok = await GarageApiService.updateProfile(widget.token, {
      'raison_sociale': _raisonSociale,
      'pays': _pays,
      'ville': _ville,
      'adresse': _adresse,
      'telephone': _telephone,
      'telephone_whatsapp': _telephoneWhatsapp.isEmpty ? null : _telephoneWhatsapp,
      'email': _email,
      'description': _description.isEmpty ? null : _description,
      'horaires': _horaires.isEmpty ? null : _horaires,
    });

    if (mounted) {
      setState(() => _saving = false);
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil mis à jour.'), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de la mise à jour.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _pickAndUploadPhoto() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
    if (x == null || !mounted) return;
    final file = File(x.path);
    setState(() => _uploadingPhoto = true);
    final ok = await GarageApiService.uploadPhoto(widget.token, file);
    if (mounted) {
      setState(() => _uploadingPhoto = false);
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo mise à jour.'), backgroundColor: Colors.green),
        );
        _load();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de l\'upload de la photo.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.makenaOrange));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  _uploadingPhoto
                      ? CircleAvatar(
                          radius: 50,
                          backgroundColor: AppColors.makenaBlue.withOpacity(0.2),
                          child: const Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.makenaOrange),
                          ),
                        )
                      : GarageAvatar(
                          photoUrl: _photoUrl,
                          initials: _raisonSociale.trim().length >= 2
                              ? _raisonSociale.trim().substring(0, 2).toUpperCase()
                              : _raisonSociale.isNotEmpty
                                  ? _raisonSociale[0].toUpperCase()
                                  : 'G',
                          radius: 50,
                          fontSize: 36,
                        ),
                  Material(
                    color: AppColors.makenaOrange,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: _uploadingPhoto ? null : _pickAndUploadPhoto,
                      customBorder: const CircleBorder(),
                      child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.camera_alt, color: Colors.white, size: 24)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              initialValue: _raisonSociale,
              decoration: const InputDecoration(labelText: 'Raison sociale *'),
              onSaved: (v) => _raisonSociale = v?.trim() ?? '',
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatoire' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _pays.isEmpty ? null : _pays,
              decoration: const InputDecoration(labelText: 'Pays'),
              items: commonCountries.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _pays = v ?? ''),
              onSaved: (v) => _pays = v ?? '',
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _ville,
              decoration: const InputDecoration(labelText: 'Ville'),
              onSaved: (v) => _ville = v?.trim() ?? '',
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _adresse,
              decoration: const InputDecoration(labelText: 'Adresse'),
              onSaved: (v) => _adresse = v?.trim() ?? '',
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _telephone,
              decoration: const InputDecoration(labelText: 'Téléphone *'),
              keyboardType: TextInputType.phone,
              onSaved: (v) => _telephone = v?.trim() ?? '',
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatoire' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _telephoneWhatsapp,
              decoration: const InputDecoration(labelText: 'WhatsApp (optionnel)'),
              keyboardType: TextInputType.phone,
              onSaved: (v) => _telephoneWhatsapp = v?.trim() ?? '',
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _email,
              decoration: const InputDecoration(labelText: 'Email *'),
              keyboardType: TextInputType.emailAddress,
              onSaved: (v) => _email = v?.trim() ?? '',
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Obligatoire';
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v)) return 'Email invalide';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _description,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 3,
              onSaved: (v) => _description = v?.trim() ?? '',
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _horaires,
              decoration: const InputDecoration(labelText: 'Horaires'),
              maxLines: 2,
              onSaved: (v) => _horaires = v?.trim() ?? '',
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.makenaOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _saving
                  ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Enregistrer les modifications'),
            ),
          ],
        ),
      ),
    );
  }
}
