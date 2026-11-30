// lib/models/data_sources/api_client.dart
// Unique point d'accès réseau de l'application : elle parle à l'API REST Node.js (Contrôleur),
// jamais directement à la base de données (règle d'or du cahier des charges MVC).
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  /// Surchargeable : flutter run --dart-define=API_BASE_URL=http://192.168.1.20:3000
  static const _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');

  String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) return _configuredBaseUrl;
    // 10.0.2.2 = machine hôte vue depuis l'émulateur Android
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  String? _token;

  String? get token => _token;
  bool get estConnecte => _token != null;

  void definirToken(String? token) => _token = token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=utf-8',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<dynamic> get(String chemin, {Map<String, String>? query}) async {
    final uri = Uri.parse('$baseUrl$chemin').replace(queryParameters: query);
    return _traiter(
      () => http.get(uri, headers: _headers).timeout(const Duration(seconds: 10)),
    );
  }

  Future<dynamic> post(String chemin, Map<String, dynamic> corps) async {
    final uri = Uri.parse('$baseUrl$chemin');
    return _traiter(
      () => http
          .post(uri, headers: _headers, body: jsonEncode(corps))
          .timeout(const Duration(seconds: 10)),
    );
  }

  Future<dynamic> put(String chemin, Map<String, dynamic> corps) async {
    final uri = Uri.parse('$baseUrl$chemin');
    return _traiter(
      () => http
          .put(uri, headers: _headers, body: jsonEncode(corps))
          .timeout(const Duration(seconds: 10)),
    );
  }

  Future<dynamic> delete(String chemin) async {
    final uri = Uri.parse('$baseUrl$chemin');
    return _traiter(
      () => http
          .delete(uri, headers: _headers)
          .timeout(const Duration(seconds: 10)),
    );
  }

  Future<dynamic> _traiter(Future<http.Response> Function() requete) async {
    final http.Response reponse;
    try {
      reponse = await requete();
    } on TimeoutException {
      throw ApiException('Le serveur ne répond pas. Vérifiez votre connexion.');
    } catch (_) {
      throw ApiException('Serveur injoignable. Vérifiez votre connexion.');
    }

    final corps = reponse.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(utf8.decode(reponse.bodyBytes));
    if (reponse.statusCode >= 200 && reponse.statusCode < 300) return corps;

    final message = corps is Map
        ? (corps['message'] ?? corps['error'] ?? 'Erreur ${reponse.statusCode}').toString()
        : 'Erreur ${reponse.statusCode}';
    throw ApiException(message, statusCode: reponse.statusCode);
  }
}
