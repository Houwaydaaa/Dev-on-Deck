import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:devondeck_mobile/models/developer/developer_profile.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/services/auth_service.dart';
import 'package:devondeck_mobile/services/profile_service.dart';
import 'package:devondeck_mobile/services/api_exception.dart';

void main() {
  test('connexion : envoie email et password, lit JWT et rôle', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/auth/login');
      expect(request.method, 'POST');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['email'], 'dev@example.org');
      expect(body['password'], 'secret');
      return http.Response(jsonEncode({
        'token': 'jwt-test',
        'user': {'id': '42', 'email': 'dev@example.org', 'role': 'developpeur'}
      }), 200, headers: {'content-type': 'application/json'});
    });

    final session = await AuthService(baseUrl: 'http://localhost:8080', client: client)
        .seConnecter('dev@example.org', 'secret');
    expect(session.role, UserRole.developpeur);
    expect(session.token, 'jwt-test');
  });

  test('création profil : URL, JSON et en-tête JWT corrects', () async {
    final session = UserSession(
      id: '42', email: 'dev@example.org', token: 'jwt-test',
      role: UserRole.developpeur,
    );
    final profil = DeveloperProfile(
      prenom: 'Emna', nom: 'Test', titreProfessionnel: 'Flutter', ville: 'Tunis',
    );
    final client = MockClient((request) async {
      expect(request.url.path, '/profil');
      expect(request.headers['Authorization'], 'Bearer jwt-test');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['prenom'], 'Emna');
      expect(body.containsKey('email'), isFalse);
      return http.Response('{"id":"profil-1"}', 201, headers: {'content-type': 'application/json; charset=utf-8'});
    });

    await ProfileService(baseUrl: 'http://localhost:8080', client: client)
        .creerProfil(profil, session);
  });

  test('un autre rôle ne peut pas créer un profil développeur', () async {
    final session = UserSession(
      id: '1', email: 'orga@example.org', token: 'jwt',
      role: UserRole.organisation,
    );
    final profil = DeveloperProfile(
      prenom: 'A', nom: 'B', titreProfessionnel: 'C', ville: 'D',
    );
    final client = MockClient((request) async => http.Response('OK', 200));
    await expectLater(
      ProfileService(baseUrl: 'http://localhost:8080', client: client)
          .creerProfil(profil, session),
      throwsA(isA<ApiException>()),
    );
  });

  test('le code 409 est expliqué', () async {
    final session = UserSession(
      id: '1', email: 'dev@example.org', token: 'jwt',
      role: UserRole.developpeur,
    );
    final client = MockClient((request) async => http.Response('''{"message":"Déjà créé"}''', 409));
    final profil = DeveloperProfile(
      prenom: 'A', nom: 'B', titreProfessionnel: 'C', ville: 'D',
    );
    await expectLater(
      ProfileService(baseUrl: 'http://localhost:8080', client: client)
          .creerProfil(profil, session),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'statut', 409)),
    );
  });
  test('lecture du profil : GET utilise le JWT et désérialise les compétences', () async {
    final session = UserSession(
      id: '42', email: 'dev@example.org', token: 'jwt-test',
      role: UserRole.developpeur,
    );
    final client = MockClient((request) async {
      expect(request.url.path, '/profil');
      expect(request.method, 'GET');
      expect(request.headers['Authorization'], 'Bearer jwt-test');
      return http.Response(jsonEncode({
        'prenom': 'Emna', 'nom': 'Test', 'titreProfessionnel': 'Développeuse',
        'ville': 'Tunis', 'bio': 'Bio', 'description': 'Description',
        'competencesPrincipales': ['Java', 'Python'],
        'competencesSupplementaires': ['React'],
      }), 200, headers: {'content-type': 'application/json; charset=utf-8'});
    });
    final profil = await ProfileService(baseUrl: 'http://localhost:8080', client: client)
        .lireProfil(session);
    expect(profil?.competencesPrincipales, ['Java', 'Python']);
    expect(profil?.competencesSupplementaires, ['React']);
    expect(profil?.description, 'Description');
  });

  test('modification du profil : PUT transmet bio et compétences avec JWT', () async {
    final session = UserSession(
      id: '42', email: 'dev@example.org', token: 'jwt-test',
      role: UserRole.developpeur,
    );
    final profil = DeveloperProfile(
      prenom: 'Emna', nom: 'Test', titreProfessionnel: 'Flutter', ville: 'Tunis',
      bio: 'Ma bio', description: 'Mes projets',
      competencesPrincipales: ['Dart', 'Flutter'],
      competencesSupplementaires: ['Docker'],
    );
    final client = MockClient((request) async {
      expect(request.method, 'PUT');
      expect(request.headers['Authorization'], 'Bearer jwt-test');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['description'], 'Mes projets');
      expect(body['competencesPrincipales'], ['Dart', 'Flutter']);
      return http.Response('{}', 200, headers: {'content-type': 'application/json; charset=utf-8'});
    });
    await ProfileService(baseUrl: 'http://localhost:8080', client: client)
        .modifierProfil(profil, session);
  });

}
