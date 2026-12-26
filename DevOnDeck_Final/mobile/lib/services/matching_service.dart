import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'package:devondeck_mobile/models/developer/matching_result.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'api_exception.dart';

/// Accès à l'API de matching (US-26 et US-27) : réservé aux organisations.
class MatchingService {
  final String baseUrl;
  final http.Client client;

  MatchingService({String? baseUrl, http.Client? client})
    : baseUrl = baseUrl ?? ApiConfig.baseUrl,
      client = client ?? http.Client();

  String get _racine =>
      '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/api/matching';

  Map<String, String> _headers(UserSession session) => {
    'Accept': 'application/json',
    'Authorization': 'Bearer ${session.token}',
  };

  void _verifierSession(UserSession session) {
    if (session.role != UserRole.organisation) {
      throw ApiException('Le matching est réservé aux organisations.');
    }
    if (session.token.trim().isEmpty) {
      throw ApiException('Session invalide. Reconnectez-vous.');
    }
  }

  /// US-26 : GET /api/matching?offre=&developpeur=
  Future<MatchingResult> obtenirMatching(
    int offreId,
    int developpeurId,
    UserSession session,
  ) async {
    _verifierSession(session);

    final url = Uri.parse(_racine).replace(
      queryParameters: {'offre': '$offreId', 'developpeur': '$developpeurId'},
    );

    final data = await _request(
      url,
      session,
      'Impossible de calculer le matching.',
    );

    if (data is! Map) {
      throw ApiException('Format de réponse invalide.');
    }
    return MatchingResult.fromJson(Map<String, dynamic>.from(data));
  }

  /// US-27 : GET /api/matching/classement?offre=
  Future<MatchingRanking> obtenirClassement(
    int offreId,
    UserSession session,
  ) async {
    _verifierSession(session);

    final url = Uri.parse('$_racine/classement')
        .replace(queryParameters: {'offre': '$offreId'});

    final data = await _request(
      url,
      session,
      'Impossible de charger le classement.',
    );

    if (data is! Map) {
      throw ApiException('Format de réponse invalide.');
    }
    return MatchingRanking.fromJson(Map<String, dynamic>.from(data));
  }

  Future<dynamic> _request(
    Uri url,
    UserSession session,
    String messageParDefaut,
  ) async {
    http.Response response;

    try {
      response = await client
          .get(url, headers: _headers(session))
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw ApiException('Le serveur met trop de temps à répondre.');
    } on http.ClientException {
      throw ApiException('Erreur réseau. Vérifiez la connexion au serveur.');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Impossible de contacter le serveur.');
    }

    if (response.statusCode == 200) {
      try {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        throw ApiException('Réponse invalide du serveur.');
      }
    }

    var message = messageParDefaut;

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map) {
        final candidate = decoded['message'] ?? decoded['error'];
        if (candidate is String && candidate.isNotEmpty) {
          message = candidate;
        }
      }
    } on FormatException {
      // Réponse non JSON : on garde le message par défaut.
    }

    if (response.statusCode == 401) {
      message = 'Session expirée. Reconnectez-vous.';
    }

    throw ApiException(message, statusCode: response.statusCode);
  }
}
