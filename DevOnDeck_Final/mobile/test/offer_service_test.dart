import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/services/offer_service.dart';

void main() {
  final session = UserSession(
    id: 'orga-1',
    email: 'organisation@example.org',
    token: 'jwt-test',
    role: UserRole.organisation,
  );

  final offerJson = {
    'id': 12,
    'title': 'Développeur Flutter',
    'description': 'Description courte',
    'company': 'Studio Digital',
    'location': 'Bizerte',
    'contractType': 'CDI',
    'skills': ['Flutter', 'Dart'],
  };

  test('liste les offres avec le JWT et la pagination', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.headers['Authorization'], 'Bearer jwt-test');
      expect(request.url.path, '/api/job-offers');
      expect(request.url.queryParameters['page'], '0');
      expect(request.url.queryParameters['size'], '50');
      return http.Response(jsonEncode({
        'content': [offerJson],
        'last': true,
      }), 200, headers: {'content-type': 'application/json; charset=utf-8'});
    });

    final offers = await OfferService(
      baseUrl: 'http://localhost:8081', client: client,
    ).getAllOffers(session);
    expect(offers.single.id, 12);
  });

  test('liste uniquement les offres de l’organisation connectée', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/job-offers/mes-offres');
      expect(request.headers['Authorization'], 'Bearer jwt-test');
      return http.Response(jsonEncode({'content': [offerJson], 'last': true}), 200, headers: {'content-type': 'application/json; charset=utf-8'});
    });
    final offers = await OfferService(
      baseUrl: 'http://localhost:8081', client: client,
    ).getMyOffers(session);
    expect(offers.single.title, 'Développeur Flutter');
  });

  test('crée une offre avec les noms de champs attendus par le backend', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/job-offers');
      expect(request.headers['Authorization'], 'Bearer jwt-test');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['titre'], 'Développeur Flutter');
      expect(body['typeContrat'], 'CDI');
      expect(body['dateLimite'], '2027-01-31');
      return http.Response(jsonEncode(offerJson), 201, headers: {'content-type': 'application/json; charset=utf-8'});
    });

    final offer = await OfferService(
      baseUrl: 'http://localhost:8081', client: client,
    ).createOffer({
      'titre': 'Développeur Flutter',
      'typeContrat': 'CDI',
      'dateLimite': '2027-01-31',
    }, session);
    expect(offer.id, 12);
  });

  test('modifie une offre', () async {
    final client = MockClient((request) async {
      expect(request.method, 'PUT');
      expect(request.url.path, '/api/job-offers/12');
      return http.Response(jsonEncode(offerJson), 200, headers: {'content-type': 'application/json; charset=utf-8'});
    });
    final offer = await OfferService(
      baseUrl: 'http://localhost:8081', client: client,
    ).updateOffer(12, {'titre': 'Développeur Flutter'}, session);
    expect(offer.id, 12);
  });

  test('supprime une offre avec une réponse HTTP 204', () async {
    final client = MockClient((request) async {
      expect(request.method, 'DELETE');
      expect(request.url.path, '/api/job-offers/12');
      return http.Response('', 204);
    });
    await OfferService(
      baseUrl: 'http://localhost:8081', client: client,
    ).deleteOffer(12, session);
  });
}
