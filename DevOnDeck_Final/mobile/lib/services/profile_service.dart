import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/developer_profile.dart';
import '../models/user_session.dart';
import 'api_exception.dart';

class ProfileService {
  final String baseUrl;
  final http.Client client;

  ProfileService({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ?? ApiConfig.baseUrl,
        client = client ?? http.Client();

  // Lire le profil du développeur connecté (JWT).
  Future<DeveloperProfile?> lireProfil(UserSession session) async {
    _verifierSession(session);
    final url = Uri.parse('${baseUrl.replaceAll(RegExp(r'/+$'), '')}/profil');
    final response = await _envoyer(() => client.get(url, headers: _headers(session)));
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) throw _erreur(response);
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map<String, dynamic>) throw ApiException('Réponse du profil invalide.');
    return DeveloperProfile.fromJson(data);
  }

  // Mettre à jour le profil existant.
  Future<void> modifierProfil(DeveloperProfile profil, UserSession session) async {
    _verifierSession(session);
    final url = Uri.parse('${baseUrl.replaceAll(RegExp(r'/+$'), '')}/profil');
    final response = await _envoyer(() => client.put(url,
      headers: _headers(session), body: jsonEncode(profil.toJson())));
    if (response.statusCode != 200) throw _erreur(response);
  }

  void _verifierSession(UserSession session) {
    if (session.role != UserRole.developpeur) {
      throw ApiException('Seul un développeur peut gérer ce profil.', statusCode: 403);
    }
    if (session.token.isEmpty) throw ApiException('Veuillez vous reconnecter.', statusCode: 401);
  }

  Map<String, String> _headers(UserSession session) => {
    'Content-Type': 'application/json; charset=utf-8',
    'Accept': 'application/json',
    'Authorization': 'Bearer ${session.token}',
  };

  Future<http.Response> _envoyer(Future<http.Response> Function() requete) async {
    try {
      return await requete().timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw ApiException('Le serveur met trop de temps à répondre.');
    } on http.ClientException {
      throw ApiException('Erreur réseau. Vérifiez la connexion.');
    } catch (error) {
      if (error is ApiException) rethrow;
      throw ApiException('Impossible de contacter le serveur.');
    }
  }

  ApiException _erreur(http.Response response) {
    String message = 'Échec de l’opération (${response.statusCode}).';
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is Map && data['message'] is String) message = data['message'] as String;
      if (data is Map && data['fieldErrors'] is Map) {
        final errors = Map<String, dynamic>.from(data['fieldErrors'] as Map);
        if (errors.isNotEmpty) message = errors.entries.map((e) => '${e.key} : ${e.value}').join('\n');
      }
    } on FormatException { /* réponse non JSON */ }
    if (response.statusCode == 401) message = 'Session expirée. Reconnectez-vous.';
    if (response.statusCode == 403) message = 'Accès refusé pour ce rôle.';
    return ApiException(message, statusCode: response.statusCode);
  }

  // US-08-T06 : enregistrement auprès de Spring Boot / PostgreSQL.
  Future<void> creerProfil(DeveloperProfile profil, UserSession session) async {
    _verifierSession(session);
    final url = Uri.parse('${baseUrl.replaceAll(RegExp(r'/+$'), '')}/profil');
    final reponse = await _envoyer(() => client.post(
      url,
      headers: _headers(session),
      body: jsonEncode(profil.toJson()),
    ));

    if (reponse.statusCode == 200 || reponse.statusCode == 201) return;

    // Message renvoyé par l'API Spring Boot.
    String message = 'Échec de l’enregistrement (${reponse.statusCode}).';
    try {
      final donnees = jsonDecode(utf8.decode(reponse.bodyBytes));
      if (donnees is Map && donnees['message'] is String) {
        message = donnees['message'] as String;
      }
      if (donnees is Map && donnees['fieldErrors'] is Map) {
        final erreurs = Map<String, dynamic>.from(donnees['fieldErrors'] as Map);
        if (erreurs.isNotEmpty) {
          message = erreurs.entries.map((e) => '${e.key} : ${e.value}').join('\n');
        }
      }
    } on FormatException {
      // Une erreur HTTP peut avoir un corps vide ou non JSON.
    }

    if (reponse.statusCode == 401) message = 'Session expirée. Reconnectez-vous.';
    if (reponse.statusCode == 403) message = 'Accès refusé pour ce rôle.';
    if (reponse.statusCode == 409) message = 'Ce profil existe déjà.';

    throw ApiException(message, statusCode: reponse.statusCode);
  }
}
