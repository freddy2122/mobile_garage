import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../data/countries.dart';
import '../services/garage_api_service.dart';
import '../theme/app_colors.dart';

/// Centre par défaut (Cotonou) lorsque aucune position n'est connue.
const _defaultLat = 6.3694;
const _defaultLng = 2.4240;

/// Écran Localisation avec OpenStreetMap (position utilisateur via Geolocator).
class ProLocalisationScreen extends StatefulWidget {
  const ProLocalisationScreen({super.key, required this.token});

  final String token;

  @override
  State<ProLocalisationScreen> createState() => _ProLocalisationScreenState();
}

class _ProLocalisationScreenState extends State<ProLocalisationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mapController = MapController();
  bool _loading = true;
  bool _saving = false;
  bool _gettingLocation = false;

  String _pays = '';
  String _ville = '';
  String _adresse = '';
  double? _latitude;
  double? _longitude;

  double get _centerLat => _latitude ?? _defaultLat;
  double get _centerLng => _longitude ?? _defaultLng;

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
        _pays = g['pays'] as String? ?? '';
        _ville = g['ville'] as String? ?? '';
        _adresse = g['adresse'] as String? ?? '';
        final lat = g['latitude'];
        final lng = g['longitude'];
        _latitude = lat != null ? (lat is num ? lat.toDouble() : double.tryParse(lat.toString())) : null;
        _longitude = lng != null ? (lng is num ? lng.toDouble() : double.tryParse(lng.toString())) : null;
      });
    } else if (mounted) {
      setState(() => _loading = false);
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

    setState(() => _gettingLocation = true);
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (mounted) {
        setState(() {
          _latitude = pos.latitude;
          _longitude = pos.longitude;
          _gettingLocation = false;
        });
        _moveCameraTo(pos.latitude, pos.longitude);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Position récupérée. Cliquez sur Enregistrer pour sauvegarder.'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _gettingLocation = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible d\'obtenir la position. Vérifiez que la géolocalisation est activée.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _moveCameraTo(double lat, double lng) {
    _mapController.move(LatLng(lat, lng), 15);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    _formKey.currentState?.save();
    if (_pays.isEmpty || _ville.isEmpty || _adresse.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pays, ville et adresse sont obligatoires.')),
      );
      return;
    }

    setState(() => _saving = true);

    final payload = <String, dynamic>{
      'pays': _pays,
      'ville': _ville,
      'adresse': _adresse,
    };
    if (_latitude != null && _longitude != null) {
      payload['latitude'] = _latitude;
      payload['longitude'] = _longitude;
    }

    final result = await GarageApiService.updateLocation(widget.token, payload);

    if (mounted) {
      setState(() => _saving = false);
      if (result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Localisation mise à jour.'), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message ?? 'Erreur lors de la mise à jour.'),
            backgroundColor: Colors.red,
          ),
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
            DropdownButtonFormField<String>(
              value: _pays.isEmpty ? null : _pays,
              decoration: const InputDecoration(labelText: 'Pays *'),
              items: commonCountries.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _pays = v ?? ''),
              onSaved: (v) => _pays = v ?? '',
              validator: (v) => (v == null || v.isEmpty) ? 'Obligatoire' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _ville,
              decoration: const InputDecoration(labelText: 'Ville *'),
              onSaved: (v) => _ville = v?.trim() ?? '',
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatoire' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _adresse,
              decoration: const InputDecoration(labelText: 'Adresse *'),
              onSaved: (v) => _adresse = v?.trim() ?? '',
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatoire' : null,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _gettingLocation ? null : _useMyLocation,
              icon: _gettingLocation
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location),
              label: Text(_gettingLocation ? 'Récupération...' : 'Ma position (géolocalisation)'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.makenaBlue,
                side: const BorderSide(color: AppColors.makenaBlue),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _latitude != null && _longitude != null
                  ? 'Coordonnées : ${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}'
                  : 'Cliquez sur « Ma position » pour récupérer vos coordonnées',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 220,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: LatLng(_centerLat, _centerLng),
                    initialZoom: _latitude != null ? 15 : 10,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.makena_mobile',
                    ),
                    if (_latitude != null && _longitude != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(_latitude!, _longitude!),
                            width: 40,
                            height: 40,
                            child: Icon(Icons.location_on, color: AppColors.makenaOrange, size: 40),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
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
                  : const Text('Enregistrer la localisation'),
            ),
          ],
        ),
      ),
    );
  }
}
