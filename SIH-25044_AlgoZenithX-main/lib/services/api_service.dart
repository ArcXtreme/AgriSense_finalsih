import 'dart:convert';
import 'package:flutter/foundation.dart'; // For kIsWeb check
import 'package:http/http.dart' as http;

class ApiService {
  // Smart Base URL: Uses localhost for Web, and your PC IP for Phones
  static String get _baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api/v1';
    }
    // CHANGE THIS IP to your computer's real Wi-Fi IP (e.g., 192.168.x.x)
      return 'https://unnodding-arlena-covenantal.ngrok-free.dev/api/v1';

  }

  // Helper to build URIs and fix the "307 Redirect" issue automatically
 
    // Ensure the path ends with a slash to avoid 307 redirects from FastAPI
  static Uri _uri(String path) {
  // Remove trailing slash if it exists, because FastAPI redirects POST requests with slashes
  if (path.endsWith('/')) {
    path = path.substring(0, path.length - 1);
  }
  return Uri.parse('$_baseUrl$path');
}

  

  static Future<void> register({
    required String name,
    required String phone,
    required String password,
    String languagePreference = 'en',
  }) async {
    final res = await http.post(
      _uri('/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'phone': phone,
        'password': password,
        'language_preference': languagePreference,
      }),
    );

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Registration failed: ${res.body}');
    }
  }

  static Future<String> login({
    required String phone,
    required String password,
  }) async {
    final res = await http.post(
      _uri('/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'phone': phone,
        'password': password,
      }),
    );

    if (res.statusCode != 200) {
      throw Exception('Login failed: ${res.body}');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final token = data['access_token'] as String?;
    if (token == null || token.isEmpty) {
      throw Exception('No access token returned from server');
    }
    return token;
  }

  static Future<Map<String, dynamic>> simplePredict({
    required String accessToken,
    required String district,
    required String crop,
    required String season,
    required double areaAcres,
    int? irrigationDays,
    double? nKgPerHa,
    double? pKgPerHa,
    double? kKgPerHa,
  }) async {
    final body = <String, dynamic>{
      'district': district,
      'crop': crop,
      'season': season,
      'area_acres': areaAcres,
    };

    if (irrigationDays != null) body['irrigation_days'] = irrigationDays;
    if (nKgPerHa != null) body['n_kg_per_ha'] = nKgPerHa;
    if (pKgPerHa != null) body['p_kg_per_ha'] = pKgPerHa;
    if (kKgPerHa != null) body['k_kg_per_ha'] = kKgPerHa;

    final res = await http.post(
      _uri('/predict/simple'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode(body),
    );

    if (res.statusCode != 200) {
      throw Exception('Prediction failed: ${res.body}');
    }

    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> fetchDistrictForecast({
    required String accessToken,
    required String district,
    int days = 10,
  }) async {
    final encoded = Uri.encodeComponent(district);
    final res = await http.get(
      _uri('/weather/district-forecast?district=$encoded&days=$days'),
      headers: {
        'Authorization': 'Bearer $accessToken',
      },
    );

    if (res.statusCode != 200) {
      throw Exception('Unable to fetch weather forecast: ${res.body}');
    }

    return jsonDecode(res.body) as Map<String, dynamic>;
  }
}



