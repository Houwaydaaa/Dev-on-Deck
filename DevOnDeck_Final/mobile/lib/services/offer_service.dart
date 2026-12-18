import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/offer.dart';
import '../models/user_session.dart';
import 'api_exception.dart';

/// Accès aux offres d'emploi du backend Spring Boot.
class OfferService {
  final String baseUrl;
  final http.Client client;

  OfferService({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ?? ApiConfig.baseUrl,
        client = client ?? http.Client();

  String get _racine =>
      '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/api/job-offers';

  Map<String, String> _headers(UserSession session, {bool json = false}) => {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${session.token}',
        if (json) 'Content-Type': 'application/json; charset=utf-8',
      };

  Future<List<Offer>> getAllOffers(UserSession session) =>
      _chargerToutesLesPages(session, _racine);

  Future<List<Offer>> getMyOffers(UserSession session) =>
      _chargerToutesLesPages(session, '$_racine/mes-offres');

  Future<List<Offer>> searchOffers(
    UserSession session, {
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
    return _chargerToutesLesPages(
      session,
      '$_racine?${Uri(queryParameters: params).query}',
    );
  }

  Future<List<Offer>> _chargerToutesLesPages(
    UserSession session,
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
      offres.addAll(contenu.map((e) => Offer.fromJson(
            Map<String, dynamic>.from(e as Map),
          )));
      derniere = donnees['last'] == true || contenu.isEmpty;
      page++;
    }
    return offres;
  }

  Future<Offer> getOfferById(int id, UserSession session) async {
    final data = await _request(
      'GET', Uri.parse('$_racine/$id'), session,
      messageParDefaut: 'Impossible de charger cette offre.',
    );
    return Offer.fromJson(data);
  }

  Future<Offer> createOffer(
    Map<String, dynamic> payload,
    UserSession session,
  ) async {
    final data = await _request(
      'POST', Uri.parse(_racine), session,
      body: payload,
      messageParDefaut: 'Impossible de publier cette offre.',
      successCodes: const [200, 201],
    );
    return Offer.fromJson(data);
  }

  Future<Offer> updateOffer(
    int id,
    Map<String, dynamic> payload,
    UserSession session,
  ) async {
    final data = await _request(
      'PUT', Uri.parse('$_racine/$id'), session,
      body: payload,
      messageParDefaut: 'Impossible de modifier cette offre.',
    );
    return Offer.fromJson(data);
  }

  Future<void> deleteOffer(int id, UserSession session) async {
    await _request(
      'DELETE', Uri.parse('$_racine/$id'), session,
      messageParDefaut: 'Impossible de supprimer cette offre.',
      allowEmpty: true,
      successCodes: const [200, 204],
    );
  }

  Future<Map<String, dynamic>> _request(
    String method,
    Uri url,
    UserSession session, {
    Map<String, dynamic>? body,
    required String messageParDefaut,
    bool allowEmpty = false,
    List<int> successCodes = const [200],
  }) async {
    http.Response response;
    try {
      final headers = _headers(session, json: body != null);
      final encoded = body == null ? null : jsonEncode(body);
      switch (method) {
        case 'GET':
          response = await client.get(url, headers: headers)
              .timeout(const Duration(seconds: 20));
          break;
        case 'POST':
          response = await client.post(url, headers: headers, body: encoded)
              .timeout(const Duration(seconds: 20));
          break;
        case 'PUT':
          response = await client.put(url, headers: headers, body: encoded)
              .timeout(const Duration(seconds: 20));
          break;
        case 'DELETE':
          response = await client.delete(url, headers: headers)
              .timeout(const Duration(seconds: 20));
          break;
        default:
          throw ApiException('Opération non prise en charge.');
      }
    } on TimeoutException {
      throw ApiException('Le serveur met trop de temps à répondre.');
    } on http.ClientException {
      throw ApiException('Erreur réseau. Vérifiez la connexion au serveur.');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Impossible de contacter le serveur.');
    }

    if (successCodes.contains(response.statusCode)) {
      if (allowEmpty || response.bodyBytes.isEmpty) return <String, dynamic>{};
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
        throw ApiException(messageParDefaut);
      } on FormatException {
        throw ApiException('Réponse invalide du serveur.');
      }
    }

    var message = messageParDefaut;
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map) {
        final candidate = decoded['message'] ?? decoded['error'];
        if (candidate is String && candidate.isNotEmpty) message = candidate;
      }
    } on FormatException {
      // Le serveur peut renvoyer un corps vide ou non JSON.
    }
    if (response.statusCode == 401) {
      message = 'Session expirée. Reconnectez-vous.';
    } else if (response.statusCode == 403) {
      message = 'Vous n’avez pas l’autorisation d’effectuer cette action.';
    } else if (response.statusCode == 404) {
      message = 'Offre introuvable.';
    }
    throw ApiException(message, statusCode: response.statusCode);
  }
}
