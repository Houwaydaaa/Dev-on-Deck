import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/services/api_exception.dart';
import 'package:devondeck_mobile/services/matching_service.dart';

http.Response _json(Object corps, [int statut = 200]) => http.Response(
  jsonEncode(corps),
  statut,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  final organisation = UserSession(
    id: 'org-1',
    email: 'organisation@example.org',
    token: 'jwt-test',
    role: UserRole.organisation,
  );

  test('le classement est demandé avec l offre et le jeton JWT', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/matching/classement');
      expect(request.url.queryParameters['offre'], '12');
      expect(request.headers['Authorization'], 'Bearer jwt-test');
      return _json({
        'offreId': 12,
        'offreTitre': 'Développeur Flutter',
        'competencesRequises': ['Flutter', 'Dart'],
        'evaluable': true,
        'total': 2,
        'developpeurs': [
          {
            'developpeurId': 4,
            'prenom': 'Amal',
            'nom': 'Ben Ali',
            'pourcentage': 100,
            'rang': 1,
          },
          {
            'developpeurId': 9,
            'prenom': 'Bilel',
            'nom': 'Gharbi',
            'pourcentage': 50,
            'rang': 2,
          },
        ],
      });
    });

    final service = MatchingService(
      baseUrl: 'http://serveur.test',
      client: client,
    );
    final classement = await service.obtenirClassement(12, organisation);

    expect(classement.total, 2);
    expect(classement.developpeurs.first.nomComplet, 'Amal Ben Ali');
    expect(classement.developpeurs.last.pourcentage, 50);
  });

  test('le calcul unitaire envoie les deux identifiants', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/matching');
      expect(request.url.queryParameters['offre'], '12');
      expect(request.url.queryParameters['developpeur'], '4');
      return _json({
        'offreId': 12,
        'developpeurId': 4,
        'pourcentage': 67,
        'competencesCommunes': ['Flutter', 'Dart'],
        'competencesManquantes': ['SQL'],
      });
    });

    final service = MatchingService(
      baseUrl: 'http://serveur.test/',
      client: client,
    );
    final resultat = await service.obtenirMatching(12, 4, organisation);

    expect(resultat.pourcentage, 67);
    expect(resultat.competencesManquantes, ['SQL']);
  });

  test('le message du serveur est conservé quand l offre n est pas à l organisation', () async {
    final client = MockClient(
      (request) async => _json({
        'message': 'Cette offre n\'appartient pas à votre organisation.',
      }, 403),
    );
    final service = MatchingService(
      baseUrl: 'http://serveur.test',
      client: client,
    );

    await expectLater(
      service.obtenirClassement(12, organisation),
      throwsA(
        predicate<ApiException>(
          (e) =>
              e.statusCode == 403 &&
              e.message ==
                  'Cette offre n\'appartient pas à votre organisation.',
        ),
      ),
    );
  });

  test('une session expirée donne un message clair', () async {
    final client = MockClient((request) async => http.Response('', 401));
    final service = MatchingService(
      baseUrl: 'http://serveur.test',
      client: client,
    );

    await expectLater(
      service.obtenirClassement(12, organisation),
      throwsA(
        predicate<ApiException>(
          (e) => e.message == 'Session expirée. Reconnectez-vous.',
        ),
      ),
    );
  });

  test(
    'un développeur ne peut pas appeler le matching et aucune requête part',
    () async {
      var appels = 0;
      final client = MockClient((request) async {
        appels++;
        return _json({});
      });
      final service = MatchingService(
        baseUrl: 'http://serveur.test',
        client: client,
      );
      final developpeur = UserSession(
        id: 'dev-1',
        email: 'dev@example.org',
        token: 'jwt-test',
        role: UserRole.developpeur,
      );

      await expectLater(
        service.obtenirClassement(12, developpeur),
        throwsA(isA<ApiException>()),
      );
      expect(appels, 0);
    },
  );

  test('une session sans jeton est refusée', () async {
    final service = MatchingService(
      baseUrl: 'http://serveur.test',
      client: MockClient((request) async => _json({})),
    );
    final sansJeton = UserSession(
      id: 'org-1',
      email: 'organisation@example.org',
      token: '',
      role: UserRole.organisation,
    );

    await expectLater(
      service.obtenirMatching(1, 1, sansJeton),
      throwsA(
        predicate<ApiException>(
          (e) => e.message == 'Session invalide. Reconnectez-vous.',
        ),
      ),
    );
  });

  test('une réponse qui n est pas un objet JSON est rejetée', () async {
    final client = MockClient((request) async => _json([1, 2, 3]));
    final service = MatchingService(
      baseUrl: 'http://serveur.test',
      client: client,
    );

    await expectLater(
      service.obtenirClassement(12, organisation),
      throwsA(
        predicate<ApiException>(
          (e) => e.message == 'Format de réponse invalide.',
        ),
      ),
    );
  });

  test('une coupure réseau est expliquée', () async {
    final client = MockClient(
      (request) async => throw http.ClientException('hors ligne'),
    );
    final service = MatchingService(
      baseUrl: 'http://serveur.test',
      client: client,
    );

    await expectLater(
      service.obtenirClassement(12, organisation),
      throwsA(
        predicate<ApiException>((e) => e.message.startsWith('Erreur réseau')),
      ),
    );
  });
}
