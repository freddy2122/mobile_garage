import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

/// API publique (sans auth) pour les utilisateurs clients.
class PublicApiService {
  static final _client = http.Client();

  /// GET /api/site-settings - paramètres du site (inclut mapbox_access_token).
  static Future<Map<String, dynamic>> getSiteSettings() async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/api/site-settings');
      final response = await _client.get(uri, headers: {'Accept': 'application/json'});
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final json = jsonDecode(response.body);
        return Map<String, dynamic>.from(json as Map);
      }
    } catch (_) {}
    return {};
  }

  /// GET /api/garages - liste des garages approuvés
  static Future<GaragesListResponse> getGarages({
    String? type,
    String? ville,
    String? vehicleType,
    bool? premium,
  }) async {
    final query = <String, String>{};
    if (type != null && type.isNotEmpty) query['type'] = type;
    if (ville != null && ville.isNotEmpty) query['ville'] = ville;
    if (vehicleType != null && vehicleType.isNotEmpty) query['vehicle_type'] = vehicleType;
    if (premium != null) query['premium'] = premium.toString();

    final uri = Uri.parse('${ApiConfig.baseUrl}/api/garages').replace(queryParameters: query.isEmpty ? null : query);
    final response = await _client.get(uri, headers: {'Accept': 'application/json'});

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(response.body);
      List<dynamic> data = [];
      if (json is List) {
        data = json;
      } else if (json is Map && json['data'] != null) {
        data = json['data'] as List;
      }
      return GaragesListResponse(
        success: true,
        garages: data.map((e) => Map<String, dynamic>.from(e as Map)).toList(),
      );
    }
    return GaragesListResponse(success: false, garages: []);
  }

  /// GET /api/garages/{id} - détail d'un garage (note, avis, etc.)
  static Future<GarageDetailResponse> getGarage(int id) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/api/garages/$id');
      final response = await _client.get(uri, headers: {'Accept': 'application/json'});
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return GarageDetailResponse(success: true, garage: json);
      }
    } catch (_) {}
    return GarageDetailResponse(success: false, garage: null);
  }
}

class GarageDetailResponse {
  GarageDetailResponse({required this.success, this.garage});
  final bool success;
  final Map<String, dynamic>? garage;
}

class GaragesListResponse {
  GaragesListResponse({required this.success, required this.garages});
  final bool success;
  final List<Map<String, dynamic>> garages;
}
