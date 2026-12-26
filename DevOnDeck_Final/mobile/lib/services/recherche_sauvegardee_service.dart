
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/models/shared/offer.dart';
import 'package:devondeck_mobile/models/developer/recherche_sauvegardee.dart';
import 'api_exception.dart';

class RechercheSauvegardeeService {
  final String baseUrl;
  final http.Client client;

  RechercheSauvegardeeService({
    String? baseUrl,
    http.Client? client,
  })  : baseUrl = baseUrl ?? ApiConfig.baseUrl,
        client = client ?? http.Client();

  String get _racine =>
      '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/api/recherches-sauvegardees';

  Map<String, String> _headers(UserSession session) => {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${session.token}',
        'Content-Type': 'application/json; charset=utf-8',
      };

  void _verifierSession(UserSession session) {
    if (session.role != UserRole.developpeur) {
      throw ApiException(
        'Seuls les développeurs peuvent gérer leurs recherches.',
      );
    }

    if (session.token.trim().isEmpty) {
      throw ApiException('Session invalide. Reconnectez-vous.');
    }
  }

  // SAUVEGARDER UNE RECHERCHE
  Future<RechercheSauvegardee> sauvegarder({
    required String nom,
    required String motCle,
    required String competence,
    required UserSession session,
  }) async {
    _verifierSession(session);

    http.Response response;

    try {
      response = await client
          .post(
            Uri.parse(_racine),
            headers: _headers(session),
            body: jsonEncode({
              'nom': nom,
              'motCle': motCle,
              'competence': competence,
            }),
          )
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw ApiException('Le serveur met trop de temps à répondre.');
    } on http.ClientException {
      throw ApiException(
        'Erreur réseau. Vérifiez la connexion au serveur.',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Impossible de contacter le serveur.');
    }

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      try {
        final decoded = jsonDecode(
          utf8.decode(response.bodyBytes),
        );

        if (decoded is Map) {
          return RechercheSauvegardee.fromJson(
            Map<String, dynamic>.from(decoded),
          );
        }

        throw ApiException('Format de réponse invalide.');
      } on FormatException {
        throw ApiException('Réponse invalide du serveur.');
      }
    }

    var message = 'Impossible de sauvegarder la recherche.';

    try {
      final decoded = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if (decoded is Map) {
        message = (
          decoded['message'] ??
          decoded['error'] ??
          message
        ).toString();
      }
    } catch (_) {}

    if (response.statusCode == 401) {
      message = 'Session expirée. Reconnectez-vous.';
    } else if (response.statusCode == 403) {
      message = 'Vous n’avez pas l’autorisation.';
    }

    throw ApiException(
      message,
      statusCode: response.statusCode,
    );
  }

  // AFFICHER LES RECHERCHES SAUVEGARDEES
  Future<List<RechercheSauvegardee>> lister(
    UserSession session,
  ) async {
    _verifierSession(session);

    final response = await _request(
      'GET',
      Uri.parse(_racine),
      session,
    );

    if (response is! List) {
      throw ApiException('Format de réponse invalide.');
    }

    return response
        .map(
          (item) => RechercheSauvegardee.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  // RELANCER UNE RECHERCHE
  Future<List<Offer>> relancer(
    int id,
    UserSession session,
  ) async {
    _verifierSession(session);

    final response = await _request(
      'GET',
      Uri.parse('$_racine/$id/relancer?page=0&size=5'),
      session,
    );

    if (response is! Map || response['content'] is! List) {
      throw ApiException('Format des offres invalide.');
    }

    return (response['content'] as List)
        .map(
          (item) => Offer.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  // SUPPRIMER UNE RECHERCHE
  Future<void> supprimer(
    int id,
    UserSession session,
  ) async {
    _verifierSession(session);

    await _request(
      'DELETE',
      Uri.parse('$_racine/$id'),
      session,
      accepter204: true,
    );
  }

  // REQUETES GET ET DELETE
  Future<dynamic> _request(
    String method,
    Uri url,
    UserSession session, {
    bool accepter204 = false,
  }) async {
    http.Response response;

    try {
      switch (method) {
        case 'GET':
          response = await client
              .get(url, headers: _headers(session))
              .timeout(const Duration(seconds: 20));
          break;

        case 'DELETE':
          response = await client
              .delete(url, headers: _headers(session))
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

    if (response.statusCode == 200 ||
        (accepter204 && response.statusCode == 204)) {
      if (response.bodyBytes.isEmpty) return null;

      try {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        throw ApiException('Réponse invalide du serveur.');
      }
    }

    var message = 'Une erreur est survenue.';

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));

      if (decoded is Map) {
        message = (
          decoded['message'] ??
          decoded['error'] ??
          message
        ).toString();
      }
    } catch (_) {}

    if (response.statusCode == 401) {
      message = 'Session expirée. Reconnectez-vous.';
    } else if (response.statusCode == 403) {
      message = 'Vous n’avez pas l’autorisation.';
    } else if (response.statusCode == 404) {
      message = 'Recherche sauvegardée introuvable.';
    }

    throw ApiException(
      message,
      statusCode: response.statusCode,
    );
  }

  void dispose() {
    client.close();
  }
}
