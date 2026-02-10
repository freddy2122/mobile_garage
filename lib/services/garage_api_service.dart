import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/pro_registration_data.dart';

class GarageApiService {
  static final _client = http.Client();

  /// POST /api/garage/register
  static Future<GarageRegisterResponse> register(ProRegistrationData data) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/garage/register');
    final body = jsonEncode(data.toApiPayload());
    final response = await _client.post(
      url,
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: body,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return GarageRegisterResponse(success: true, message: json['message'] as String?);
    }

    String message = 'Une erreur est survenue.';
    try {
      final json = jsonDecode(response.body);
      if (json is Map && json['errors'] != null) {
        final errors = json['errors'] as Map<String, dynamic>;
        message = (errors.values.firstOrNull as List?)?.firstOrNull?.toString() ?? message;
      } else if (json is Map && json['message'] != null) {
        message = json['message'] as String;
      }
    } catch (_) {}
    return GarageRegisterResponse(success: false, message: message);
  }

  /// POST /api/garage/login
  static Future<GarageLoginResponse> login(String email, String password) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/garage/login');
    final body = jsonEncode({'email': email, 'password': password});
    final response = await _client.post(
      url,
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: body,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return GarageLoginResponse(
        success: true,
        token: json['token'] as String? ?? '',
        userName: (json['user'] as Map?)?['name'] as String? ?? '',
      );
    }

    String message = 'Identifiants incorrects.';
    try {
      final json = jsonDecode(response.body);
      if (json is Map && json['message'] != null) {
        message = json['message'] as String;
      }
    } catch (_) {}
    return GarageLoginResponse(success: false, message: message);
  }

  static Map<String, String> _authHeaders(String token) => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  };

  /// GET /api/garage/dashboard
  static Future<DashboardResponse> getDashboard(String token) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/garage/dashboard');
    final response = await _client.get(url, headers: _authHeaders(token));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return DashboardResponse(
        success: true,
        statsDemandes: json['stats_demandes'] as Map<String, dynamic>? ?? {},
        demandesRecentes: (json['demandes_recentes'] as List?)?.cast<Map<String, dynamic>>() ?? [],
        servicesPopulaires: (json['services_populaires'] as List?)?.cast<Map<String, dynamic>>() ?? [],
        garage: json['garage'] as Map<String, dynamic>?,
      );
    }
    return DashboardResponse(success: false, message: _extractMessage(response.body));
  }

  /// GET /api/garage/subscription/status
  static Future<SubscriptionStatusResponse> getSubscriptionStatus(String token) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/garage/subscription/status');
    final response = await _client.get(url, headers: _authHeaders(token));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return SubscriptionStatusResponse(
        success: true,
        isActive: json['is_active'] as bool? ?? false,
        subscriptionTier: json['subscription_tier'] as String?,
        subscriptionEndDate: json['subscription_end_date'] as String?,
      );
    }
    return SubscriptionStatusResponse(success: false, isActive: false);
  }

  /// GET /api/garage/subscription/plans
  static Future<SubscriptionPlansResponse> getSubscriptionPlans(String token) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/garage/subscription/plans');
    final response = await _client.get(url, headers: _authHeaders(token));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return SubscriptionPlansResponse(
        success: true,
        plans: json['plans'] as Map<String, dynamic>? ?? {},
        singlePlan: json['single_plan'] as bool? ?? false,
        professionalType: json['type'] as String?,
      );
    }
    return SubscriptionPlansResponse(success: false, plans: {}, singlePlan: false, professionalType: null);
  }

  /// POST /api/garage/subscription/payment
  static Future<PaymentInitResponse> initiatePayment(String token, String tier) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/garage/subscription/payment');
    final body = jsonEncode({'subscription_tier': tier});
    final response = await _client.post(url, headers: _authHeaders(token), body: body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return PaymentInitResponse(
        success: true,
        paymentUrl: json['payment_url'] as String?,
      );
    }
    String msg = _extractMessage(response.body);
    try {
      final json = jsonDecode(response.body);
      if (json is Map && json['code'] == 'PAYMENT_CONFIG_MISSING') {
        msg = 'Le paiement n\'est pas encore configuré. Contactez le support.';
      }
    } catch (_) {}
    return PaymentInitResponse(success: false, message: msg);
  }

  /// GET /api/garage/settings
  static Future<SettingsResponse> getSettings(String token) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/garage/settings');
    final response = await _client.get(url, headers: _authHeaders(token));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return SettingsResponse(
        success: true,
        paymentRemindersEnabled: json['payment_reminders_enabled'] as bool? ?? true,
      );
    }
    return SettingsResponse(success: false, paymentRemindersEnabled: true);
  }

  /// PUT /api/garage/settings
  static Future<bool> updateSettings(String token, {bool? paymentRemindersEnabled}) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/garage/settings');
    final body = jsonEncode({'payment_reminders_enabled': paymentRemindersEnabled});
    final response = await _client.put(url, headers: _authHeaders(token), body: body);
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  /// GET /api/garage/me
  static Future<GarageMeResponse> getMe(String token) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/garage/me');
    final response = await _client.get(url, headers: _authHeaders(token));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final g = json['garage'] as Map<String, dynamic>?;
      return GarageMeResponse(
        success: true,
        garage: g,
      );
    }
    return GarageMeResponse(success: false);
  }

  /// PUT /api/garage/profile
  static Future<bool> updateProfile(String token, Map<String, dynamic> payload) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/garage/profile');
    final body = jsonEncode(payload);
    final response = await _client.put(url, headers: _authHeaders(token), body: body);
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  /// POST /api/garage/audio - upload audio file
  static Future<bool> uploadAudio(String token, File file) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/garage/audio');
    final request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';
    request.files.add(await http.MultipartFile.fromPath('audio', file.path));
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  /// POST /api/garage/photo - upload photo
  static Future<bool> uploadPhoto(String token, File file) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/garage/photo');
    final request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';
    request.files.add(await http.MultipartFile.fromPath('photo', file.path));
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  /// DELETE /api/garage/audio
  static Future<bool> deleteAudio(String token) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/garage/audio');
    final response = await _client.delete(url, headers: _authHeaders(token));
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  /// PUT /api/garage/location
  static Future<({bool success, String? message})> updateLocation(String token, Map<String, dynamic> payload) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/garage/location');
    final body = jsonEncode(payload);
    try {
      final response = await _client.put(url, headers: _authHeaders(token), body: body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return (success: true, message: null);
      }
      return (success: false, message: _extractMessage(response.body));
    } catch (e) {
      return (success: false, message: 'Erreur réseau : $e');
    }
  }

  /// POST /api/garage/logout
  static Future<void> logout(String token) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/garage/logout');
    try {
      await _client.post(url, headers: _authHeaders(token));
    } catch (_) {}
  }

  static String _extractMessage(String body) {
    try {
      final json = jsonDecode(body);
      if (json is Map && json['message'] != null) return json['message'] as String;
    } catch (_) {}
    return 'Erreur lors du chargement.';
  }
}

class DashboardResponse {
  DashboardResponse({
    required this.success,
    this.statsDemandes = const {},
    this.demandesRecentes = const [],
    this.servicesPopulaires = const [],
    this.garage,
    this.message,
  });
  final bool success;
  final Map<String, dynamic> statsDemandes;
  final List<Map<String, dynamic>> demandesRecentes;
  final List<Map<String, dynamic>> servicesPopulaires;
  final Map<String, dynamic>? garage;
  final String? message;
}

class SubscriptionStatusResponse {
  SubscriptionStatusResponse({required this.success, required this.isActive, this.subscriptionTier, this.subscriptionEndDate});
  final bool success;
  final bool isActive;
  final String? subscriptionTier;
  final String? subscriptionEndDate;
}

class GarageRegisterResponse {
  GarageRegisterResponse({required this.success, this.message});
  final bool success;
  final String? message;
}

class GarageLoginResponse {
  GarageLoginResponse({required this.success, this.token, this.userName, this.message});
  final bool success;
  final String? token;
  final String? userName;
  final String? message;
}

class SubscriptionPlansResponse {
  SubscriptionPlansResponse({required this.success, required this.plans, required this.singlePlan, this.professionalType});
  final bool success;
  final Map<String, dynamic> plans;
  final bool singlePlan;
  final String? professionalType;
}

class PaymentInitResponse {
  PaymentInitResponse({required this.success, this.paymentUrl, this.message});
  final bool success;
  final String? paymentUrl;
  final String? message;
}

class SettingsResponse {
  SettingsResponse({required this.success, this.paymentRemindersEnabled = true});
  final bool success;
  final bool paymentRemindersEnabled;
}

class GarageMeResponse {
  GarageMeResponse({required this.success, this.garage});
  final bool success;
  final Map<String, dynamic>? garage;
}
