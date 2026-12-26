
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'api_exception.dart';

class AuthService {
  final String baseUrl;
  final http.Client client;

  AuthService({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ?? ApiConfig.baseUrl,
        client = client ?? http.Client();

  String get _racine => baseUrl.replaceAll(RegExp(r'/+$'), '');

  Future<UserSession> seConnecter(String email, String motDePasse) async {
    final url = Uri.parse('$_racine/api/auth/login');

    // Diagnostic : vérifier l'URL et l'email, sans afficher le mot de passe.
    print('LOGIN URL: $url');
    print('LOGIN EMAIL: ${email.trim()}');

    http.Response reponse;

    try {
      reponse = await client
          .post(
            url,
            headers: {'Content-Type': 'application/json; charset=utf-8'},
            body: jsonEncode({
              'email': email.trim(),
              'password': motDePasse,
            }),
          )
          .timeout(const Duration(seconds: 15));

      // Diagnostic de la réponse du serveur.
      print('LOGIN STATUS: ${reponse.statusCode}');
      print('LOGIN RESPONSE: ${reponse.body}');
    } on TimeoutException {
      throw ApiException('Le serveur met trop de temps à répondre.');
    } on http.ClientException {
      throw ApiException('Connexion réseau impossible. Vérifiez Spring Boot.');
    } catch (erreur) {
      if (erreur is ApiException) rethrow;
      throw ApiException('Serveur inaccessible. Vérifiez Spring Boot.');
    }

    if (reponse.statusCode == 401) {
      throw ApiException(
        'E-mail ou mot de passe incorrect.',
        statusCode: 401,
      );
    }

    if (reponse.statusCode != 200) {
      throw ApiException(
        _messageServeur(reponse) ??
            'Erreur de connexion (${reponse.statusCode}).',
        statusCode: reponse.statusCode,
      );
    }

    try {
      final donnees = jsonDecode(utf8.decode(reponse.bodyBytes));

      if (donnees is! Map<String, dynamic>) {
        throw const FormatException('Réponse JSON incorrecte.');
      }

      return UserSession.fromLoginResponse(donnees);
    } on FormatException catch (erreur) {
      throw ApiException(
        'Réponse de connexion invalide : ${erreur.message}',
      );
    }
  }

  Future<void> renouveler(UserSession session) async {
    final ancien = session.token;

    final response = await client.post(
      Uri.parse('$_racine/api/auth/renouveler'),
      headers: {'Authorization': 'Bearer $ancien'},
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw ApiException(
        _messageServeur(response) ?? 'Session expirée.',
        statusCode: response.statusCode,
      );
    }

    final nouvelle = UserSession.fromLoginResponse(
      Map<String, dynamic>.from(
        jsonDecode(utf8.decode(response.bodyBytes)),
      ),
    );

    if (nouvelle.id != session.id || nouvelle.role != session.role) {
      throw ApiException('Session invalide.');
    }

    if (session.token == ancien) {
      session.remplacerToken(nouvelle.token);
    }
  }

  // Révoque le token côté serveur.
  Future<void> deconnecter(UserSession session) async {
    if (session.token.isEmpty || session.token == 'DEMO_NON_VALIDE') return;

    try {
      await client.post(
        Uri.parse('$_racine/api/auth/logout'),
        headers: {'Authorization': 'Bearer ${session.token}'},
      ).timeout(const Duration(seconds: 10));
    } catch (_) {
      // Hors ligne : la session locale est tout de même supprimée.
    }
  }

  String? _messageServeur(http.Response reponse) {
    try {
      final donnees = jsonDecode(utf8.decode(reponse.bodyBytes));

      if (donnees is Map && donnees['message'] is String) {
        return donnees['message'] as String;
      }
    } catch (_) {}

    return null;
  }
}
