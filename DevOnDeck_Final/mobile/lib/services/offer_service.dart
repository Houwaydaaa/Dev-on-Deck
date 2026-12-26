
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'package:devondeck_mobile/models/shared/offer.dart';
import 'package:devondeck_mobile/models/organization/offer_dashboard.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'api_exception.dart';

/// Service responsable de la communication avec les API des offres.
class OfferService {
  final String baseUrl;
  final http.Client client;

  OfferService({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ?? ApiConfig.baseUrl,
        client = client ?? http.Client();

  /// Adresse principale de l'API des offres.
  String get _racine =>
      '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/api/job-offers';

  /// Prépare les en-têtes HTTP.
  ///
  /// La session est facultative pour les consultations publiques.
  /// Si l'utilisateur est connecté, son token est envoyé au backend.
  Map<String, String> _headers(
    UserSession? session, {
    bool json = false,
  }) {
    return {
      'Accept': 'application/json',
      if (session != null && session.token.trim().isNotEmpty)
        'Authorization': 'Bearer ${session.token}',
      if (json) 'Content-Type': 'application/json; charset=utf-8',
    };
  }

  // ============================================================
  // CONSULTATION PUBLIQUE DES OFFRES
  // ============================================================

  /// Récupère toutes les offres publiées.
  /// Fonctionne avec ou sans connexion.
  Future<List<Offer>> getAllOffers([UserSession? session]) {
    return _chargerToutesLesPages(session, _racine);
  }

  /// Recherche des offres par mot-clé ou compétence.
  ///
  /// La session est un paramètre positionnel obligatoire,
  /// mais sa valeur peut être null pour les visiteurs.
  Future<List<Offer>> searchOffers(
    UserSession? session, {
    String? motCle,
    String? competence,
  }) {
    final params = <String, String>{};

    if (motCle != null && motCle.trim().isNotEmpty) {
      params['motCle'] = motCle.trim();
    }

    if (competence != null && competence.trim().isNotEmpty) {
      params['competence'] = competence.trim();
    }

    final endpoint = params.isEmpty
        ? _racine
        : '$_racine?${Uri(queryParameters: params).query}';

    return _chargerToutesLesPages(session, endpoint);
  }

  /// Consulte les détails d'une offre.
  /// La session est facultative.
  Future<Offer> getOfferById(
    int id, [
    UserSession? session,
  ]) async {
    final data = await _request(
      'GET',
      Uri.parse('$_racine/$id'),
      session,
      messageParDefaut: 'Impossible de charger cette offre.',
    );

    return Offer.fromJson(data);
  }

  /// Charge toutes les pages renvoyées par Spring Boot.
  Future<List<Offer>> _chargerToutesLesPages(
    UserSession? session,
    String endpoint,
  ) async {
    final offres = <Offer>[];
    var page = 0;
    var derniere = false;

    while (!derniere) {
      final uri = Uri.parse(endpoint);

      final params = Map<String, String>.from(uri.queryParameters)
        ..['page'] = '$page'
        ..['size'] = '50';

      final donnees = await _request(
        'GET',
        uri.replace(queryParameters: params),
        session,
        messageParDefaut: 'Erreur lors du chargement des offres.',
      );

      final contenu = (donnees['content'] as List?) ?? const [];

      offres.addAll(
        contenu.map(
          (e) => Offer.fromJson(
            Map<String, dynamic>.from(e as Map),
          ),
        ),
      );

      derniere = donnees['last'] == true || contenu.isEmpty;
      page++;
    }

    return offres;
  }

  // ============================================================
  // FONCTIONNALITÉS RÉSERVÉES AUX UTILISATEURS CONNECTÉS
  // ============================================================

  /// Récupère les offres de l'organisation connectée.
  Future<List<Offer>> getMyOffers(UserSession session) {
    return _chargerToutesLesPages(
      session,
      '$_racine/mes-offres',
    );
  }

  /// Récupère le tableau de bord des offres de l'organisation.
  Future<List<OfferDashboard>> getMyOffersDashboard(
    UserSession session,
  ) async {
    http.Response response;

    try {
      response = await client
          .get(
            Uri.parse('$_racine/mes-offres/dashboard'),
            headers: _headers(session),
          )
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw ApiException('Le serveur met trop de temps à répondre.');
    } on http.ClientException {
      throw ApiException(
        'Erreur réseau. Vérifiez la connexion au serveur.',
      );
    } catch (_) {
      throw ApiException('Impossible de contacter le serveur.');
    }

    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));

        if (decoded is! List) {
          throw ApiException('Format de réponse invalide.');
        }

        return decoded
            .map(
              (item) => OfferDashboard.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();
      } on FormatException {
        throw ApiException('Réponse invalide du serveur.');
      }
    }

    var message = 'Erreur lors du chargement du tableau de bord.';

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));

      if (decoded is Map) {
        message = (decoded['message'] ?? message).toString();
      }
    } catch (_) {
      // Le corps de la réponse peut être vide ou non JSON.
    }

    if (response.statusCode == 401) {
      message = 'Session expirée. Reconnectez-vous.';
    } else if (response.statusCode == 403) {
      message = 'Vous n’avez pas l’autorisation d’effectuer cette action.';
    }

    throw ApiException(
      message,
      statusCode: response.statusCode,
    );
  }

  /// Publie une nouvelle offre.
  Future<Offer> createOffer(
    Map<String, dynamic> payload,
    UserSession session,
  ) async {
    final data = await _request(
      'POST',
      Uri.parse(_racine),
      session,
      body: payload,
      messageParDefaut: 'Impossible de publier cette offre.',
      successCodes: const [200, 201],
    );

    return Offer.fromJson(data);
  }

  /// Modifie une offre existante.
  Future<Offer> updateOffer(
    int id,
    Map<String, dynamic> payload,
    UserSession session,
  ) async {
    final data = await _request(
      'PUT',
      Uri.parse('$_racine/$id'),
      session,
      body: payload,
      messageParDefaut: 'Impossible de modifier cette offre.',
    );

    return Offer.fromJson(data);
  }

  /// Supprime une offre.
  Future<void> deleteOffer(
    int id,
    UserSession session,
  ) async {
    await _request(
      'DELETE',
      Uri.parse('$_racine/$id'),
      session,
      messageParDefaut: 'Impossible de supprimer cette offre.',
      allowEmpty: true,
      successCodes: const [200, 204],
    );
  }

  // ============================================================
  // MÉTHODE HTTP COMMUNE
  // ============================================================

  /// Exécute une requête HTTP et traite la réponse.
  ///
  /// Les GET publics acceptent une session null.
  /// Les opérations de modification nécessitent une session valide.
  Future<Map<String, dynamic>> _request(
    String method,
    Uri url,
    UserSession? session, {
    Map<String, dynamic>? body,
    required String messageParDefaut,
    bool allowEmpty = false,
    List<int> successCodes = const [200],
  }) async {
    http.Response response;

    try {
      final headers = _headers(
        session,
        json: body != null,
      );

      final encoded = body == null ? null : jsonEncode(body);

      switch (method) {
        case 'GET':
          response = await client
              .get(url, headers: headers)
              .timeout(const Duration(seconds: 20));
          break;

        case 'POST':
          response = await client
              .post(
                url,
                headers: headers,
                body: encoded,
              )
              .timeout(const Duration(seconds: 20));
          break;

        case 'PUT':
          response = await client
              .put(
                url,
                headers: headers,
                body: encoded,
              )
              .timeout(const Duration(seconds: 20));
          break;

        case 'DELETE':
          response = await client
              .delete(url, headers: headers)
              .timeout(const Duration(seconds: 20));
          break;

        default:
          throw ApiException('Opération non prise en charge.');
      }
    } on TimeoutException {
      throw ApiException('Le serveur met trop de temps à répondre.');
    } on http.ClientException {
      throw ApiException(
        'Erreur réseau. Vérifiez la connexion au serveur.',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Impossible de contacter le serveur.');
    }

    // Vérifie si le code HTTP indique une réussite.
    if (successCodes.contains(response.statusCode)) {
      if (allowEmpty || response.bodyBytes.isEmpty) {
        return <String, dynamic>{};
      }

      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));

        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }

        throw ApiException(messageParDefaut);
      } on FormatException {
        throw ApiException('Réponse invalide du serveur.');
      }
    }

    // Récupère le message d'erreur éventuellement envoyé par le backend.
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
      // Le serveur peut renvoyer un corps vide ou non JSON.
    }

    // Messages adaptés aux erreurs HTTP courantes.
    if (response.statusCode == 401) {
      message = 'Session expirée. Reconnectez-vous.';
    } else if (response.statusCode == 403) {
      message = 'Vous n’avez pas l’autorisation d’effectuer cette action.';
    } else if (response.statusCode == 404) {
      message = 'Offre introuvable.';
    }

    throw ApiException(
      message,
      statusCode: response.statusCode,
    );
  }

  /// Ferme le client HTTP lorsque le service n'est plus utilisé.
  void dispose() {
    client.close();
  }
}
