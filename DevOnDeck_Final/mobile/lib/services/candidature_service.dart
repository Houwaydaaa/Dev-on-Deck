
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'package:devondeck_mobile/models/shared/candidature.dart';
import 'package:devondeck_mobile/models/organization/candidature_recue.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'api_exception.dart';

class CandidatureService {
  final String baseUrl;
  final http.Client client;

  CandidatureService({
    String? baseUrl,
    http.Client? client,
  })  : baseUrl = baseUrl ?? ApiConfig.baseUrl,
        client = client ?? http.Client();

  // US-19 : envoyer une candidature.
  Future<Map<String, dynamic>> postuler({
    required int offreEmploiId,
    required UserSession session,
  }) async {
    if (ApiConfig.modeDemo) {
      throw ApiException(
        'La candidature nécessite une connexion au serveur réel.',
      );
    }

    if (session.role != UserRole.developpeur) {
      throw ApiException(
        'Seul un développeur peut postuler à une offre.',
      );
    }

    final uri = Uri.parse('$baseUrl/api/candidatures');

    try {
      final response = await client.post(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${session.token}',
        },
        body: jsonEncode({
          'offreEmploiId': offreEmploiId,
        }),
      ).timeout(const Duration(seconds: 20));

      final Map<String, dynamic> data =
          response.body.isNotEmpty
              ? jsonDecode(response.body) as Map<String, dynamic>
              : {};

      if (response.statusCode == 201) {
        return data;
      }

      _gererErreur(response.statusCode, data);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Le serveur met trop de temps à répondre.');
    } on FormatException {
      throw ApiException('La réponse du serveur est invalide.');
    } catch (_) {
      throw ApiException(
        'Impossible de contacter le serveur. Vérifiez votre connexion.',
      );
    }
  }

  // US-20 : récupérer les candidatures du développeur connecté.
  Future<List<Candidature>> mesCandidatures({
    required UserSession session,
  }) async {
    if (ApiConfig.modeDemo) {
      throw ApiException(
        'Cette fonctionnalité nécessite une connexion au serveur réel.',
      );
    }

    if (session.role != UserRole.developpeur) {
      throw ApiException(
        'Seul un développeur peut consulter ses candidatures.',
      );
    }

    final uri = Uri.parse('$baseUrl/api/candidatures');

    try {
      final response = await client.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ${session.token}',
        },
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final List<dynamic> data =
            jsonDecode(response.body) as List<dynamic>;

        return data
            .map((item) => Candidature.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ))
            .toList();
      }

      final Map<String, dynamic> data =
          response.body.isNotEmpty
              ? jsonDecode(response.body) as Map<String, dynamic>
              : {};

      _gererErreur(response.statusCode, data);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Le serveur met trop de temps à répondre.');
    } on FormatException {
      throw ApiException('La réponse du serveur est invalide.');
    } catch (_) {
      throw ApiException(
        'Impossible de contacter le serveur. Vérifiez votre connexion.',
      );
    }
  }

  // US-21 : récupérer les candidatures reçues par l'organisation.
  Future<List<CandidatureRecue>> candidaturesRecues({
    required UserSession session,
    required Map<int, String> offres,
  }) async {
    if (ApiConfig.modeDemo) {
      throw ApiException(
        'Cette fonctionnalité nécessite une connexion au serveur réel.',
      );
    }

    if (session.role != UserRole.organisation) {
      throw ApiException(
        'Seule une organisation peut consulter les candidatures reçues.',
      );
    }

    try {
      final List<CandidatureRecue> resultats = [];

      for (final offre in offres.entries) {
          final offreId = offre.key;
          final titreOffre = offre.value;
          final uri = Uri.parse(
          '$baseUrl/api/job-offers/$offreId/candidatures',
        );

        final response = await client.get(
          uri,
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer ${session.token}',
          },
        ).timeout(const Duration(seconds: 20));

        if (response.statusCode == 200) {
          final List<dynamic> data =
              jsonDecode(response.body) as List<dynamic>;

          resultats.addAll(
            data.map((item) {
              final json = Map<String, dynamic>.from(item as Map);

              return CandidatureRecue.fromJson({
                ...json,
                'offreEmploiId': offreId,
                 'titreOffre': titreOffre,
              });
            }),
          );
        } else {
          final Map<String, dynamic> data =
              response.body.isNotEmpty
                  ? jsonDecode(response.body) as Map<String, dynamic>
                  : {};

          _gererErreur(response.statusCode, data);
        }
      }

      return resultats;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Le serveur met trop de temps à répondre.');
    } on FormatException {
      throw ApiException('La réponse du serveur est invalide.');
    } catch (_) {
      throw ApiException(
        'Impossible de contacter le serveur. Vérifiez votre connexion.',
      );
    }
  }

  Never _gererErreur(int statusCode, Map<String, dynamic> data) {
    final message = data['message']?.toString();

    if (statusCode == 401) {
      throw ApiException(
        'Votre session a expiré. Veuillez vous reconnecter.',
        statusCode: 401,
      );
    }

    if (statusCode == 403) {
      throw ApiException(
        message ?? 'Vous n’êtes pas autorisé à effectuer cette action.',
        statusCode: 403,
      );
    }

    throw ApiException(
      message ?? 'Erreur lors de la communication avec le serveur.',
      statusCode: statusCode,
    );
  }

Future<void> modifierStatut({
  required int candidatureId,
  required String statut,
  required UserSession session,
}) async {
  if (ApiConfig.modeDemo) {
    throw ApiException(
      'Cette fonctionnalité nécessite une connexion au serveur.',
    );
  }

  if (session.role != UserRole.organisation) {
    throw ApiException(
      'Seule une organisation peut modifier le statut.',
    );
  }

  if (statut != 'ACCEPTEE' && statut != 'REFUSEE') {
    throw ApiException('Statut invalide.');
  }

  final uri = Uri.parse(
    '$baseUrl/api/candidatures/$candidatureId/statut',
  );

  try {
    final response = await client.patch(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${session.token}',
      },
      body: jsonEncode({'statut': statut}),
    ).timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      return;
    }

    final Map<String, dynamic> data = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : {};

    _gererErreur(response.statusCode, data);
  } on ApiException {
    rethrow;
  } on TimeoutException {
    throw ApiException('Le serveur met trop de temps à répondre.');
  } on FormatException {
    throw ApiException('La réponse du serveur est invalide.');
  } catch (_) {
    throw ApiException(
      'Impossible de contacter le serveur. Vérifiez votre connexion.',
    );
  }
}

  void dispose() {
    client.close();
  }
}
