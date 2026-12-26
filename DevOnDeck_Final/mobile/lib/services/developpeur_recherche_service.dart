
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'package:devondeck_mobile/models/developer/developer_search_profile.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'api_exception.dart';

/// Service de consultation et de recherche des profils développeurs.
class DeveloppeurRechercheService {
  final String baseUrl;
  final http.Client client;

  DeveloppeurRechercheService({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ?? ApiConfig.baseUrl,
        client = client ?? http.Client();

  // Adresse principale de l'API des développeurs.
  String get _racine =>
      '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/api/developpeurs';

  /// Prépare les en-têtes HTTP.
  ///
  /// Aucun token n'est nécessaire pour consulter les profils publics.
  /// Si une session existe, son token est transmis au backend.
  Map<String, String> _headers(UserSession? session) => {
        'Accept': 'application/json',
        if (session != null && session.token.trim().isNotEmpty)
          'Authorization': 'Bearer ${session.token}',
      };

  // ============================================================
  // CONSULTATION PUBLIQUE DES DÉVELOPPEURS
  // Les trois méthodes suivantes fonctionnent sans connexion.
  // ============================================================

  /// Récupère la liste des développeurs.
  Future<List<DeveloperSearchProfile>> listerDeveloppeurs([
    UserSession? session,
  ]) async {
    final data = await _request(
      Uri.parse(_racine),
      session,
      'Impossible de charger les développeurs.',
    );

    if (data is! List) {
      throw ApiException('Format de réponse invalide.');
    }

    return data
        .map(
          (element) => DeveloperSearchProfile.fromJson(
            Map<String, dynamic>.from(element as Map),
          ),
        )
        .toList();
  }

  /// Recherche des développeurs selon leurs compétences.
  Future<List<DeveloperSearchProfile>> rechercherParCompetences(
    String competences, [
    UserSession? session,
  ]) async {
    final url = Uri.parse('$_racine/recherche').replace(
      queryParameters: {'competences': competences},
    );

    final data = await _request(
      url,
      session,
      'Impossible de rechercher les développeurs.',
    );

    if (data is! List) {
      throw ApiException('Format de réponse invalide.');
    }

    return data
        .map(
          (element) => DeveloperSearchProfile.fromJson(
            Map<String, dynamic>.from(element as Map),
          ),
        )
        .toList();
  }

  /// Récupère le détail public d'un développeur.
  Future<DeveloperSearchProfile> obtenirDeveloppeur(
    int id, [
    UserSession? session,
  ]) async {
    final data = await _request(
      Uri.parse('$_racine/$id'),
      session,
      'Impossible de charger ce profil.',
    );

    if (data is! Map) {
      throw ApiException('Format de réponse invalide.');
    }

    return DeveloperSearchProfile.fromJson(
      Map<String, dynamic>.from(data),
    );
  }

  // ============================================================
  // REQUÊTE HTTP COMMUNE
  // ============================================================

  Future<dynamic> _request(
    Uri url,
    UserSession? session,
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
      // Réponse non JSON.
    }

    if (response.statusCode == 401) {
      message = 'Session expirée. Reconnectez-vous.';
    } else if (response.statusCode == 403) {
      message = 'Accès refusé.';
    } else if (response.statusCode == 404) {
      message = 'Développeur introuvable.';
    }

    throw ApiException(message, statusCode: response.statusCode);
  }

  /// Ferme le client HTTP.
  void dispose() {
    client.close();
  }
}
