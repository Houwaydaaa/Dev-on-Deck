import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'api_exception.dart';

/// Service dédié aux opérations de l'espace administrateur.
/// Toutes les requêtes utilisent le token JWT de la session administrateur.
class AdminService {
  final UserSession session;
  final String baseUrl;
  final http.Client client;

  AdminService({
    required this.session,
    String? baseUrl,
    http.Client? client,
  })  : baseUrl = baseUrl ?? ApiConfig.baseUrl,
        client = client ?? http.Client();

  /// Supprime les slashs finaux de l'URL pour construire les routes correctement.
  String get _racine => baseUrl.replaceAll(RegExp(r'/+$'), '');

  /// En-têtes communs avec authentification JWT.
  Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
        'Authorization': 'Bearer ${session.token}',
      };

  /// Décode la réponse JSON, y compris les caractères accentués.
  dynamic _decoder(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;

    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      throw const FormatException(
        'Le serveur a retourné une réponse JSON invalide.',
      );
    }
  }

  /// Récupère le message d'erreur envoyé par le backend.
  String _messageErreur(http.Response response) {
    try {
      final donnees = _decoder(response);
      if (donnees is Map && donnees['message'] is String) {
        return donnees['message'] as String;
      }
    } catch (_) {
      // Utiliser le message générique si la réponse n'est pas du JSON.
    }

    switch (response.statusCode) {
      case 401:
        return 'Session expirée. Veuillez vous reconnecter.';
      case 403:
        return 'Accès refusé : cette action est réservée à l’administrateur.';
      case 404:
        return 'Ressource introuvable.';
      default:
        return 'Erreur serveur (${response.statusCode}).';
    }
  }

  /// Vérifie le code HTTP et retourne les données de la réponse.
  dynamic _verifier(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return _decoder(response);
    }

    throw ApiException(
      _messageErreur(response),
      statusCode: response.statusCode,
    );
  }

  /// Récupère les comptes développeurs et organisations.
  Future<List<Map<String, dynamic>>> listerComptes() async {
    final response = await client.get(
      Uri.parse('$_racine/api/admin/comptes'),
      headers: _headers,
    );

    final donnees = _verifier(response);

    if (donnees is! List) {
      throw const FormatException(
        'Format inattendu lors du chargement des comptes.',
      );
    }

    return donnees
        .map((element) => Map<String, dynamic>.from(element as Map))
        .toList();
  }

  /// Modifie le statut d'un compte : ACTIF ou SUSPENDU.
  Future<Map<String, dynamic>> modifierStatutCompte(
    int id,
    String nouveauStatut,
  ) async {
    final response = await client.patch(
      Uri.parse('$_racine/api/admin/comptes/$id/statut'),
      headers: _headers,
      body: jsonEncode({'status': nouveauStatut}),
    );

    final donnees = _verifier(response);

    if (donnees is! Map || donnees['account'] is! Map) {
      throw const FormatException(
        'Réponse inattendue lors de la modification du compte.',
      );
    }

    return Map<String, dynamic>.from(donnees['account'] as Map);
  }

  /// Récupère une page d'offres administrables.
  Future<Map<String, dynamic>> listerOffres({
    int page = 0,
    int size = 50,
  }) async {
    final uri = Uri.parse('$_racine/api/admin/offres').replace(
      queryParameters: {
        'page': page.toString(),
        'size': size.toString(),
      },
    );

    final response = await client.get(uri, headers: _headers);
    final donnees = _verifier(response);

    if (donnees is! Map) {
      throw const FormatException(
        'Format inattendu lors du chargement des offres.',
      );
    }

    return Map<String, dynamic>.from(donnees);
  }

  /// Modifie le statut d'une offre : OUVERTE ou FERMEE.
  Future<Map<String, dynamic>> modifierStatutOffre(
    int id,
    String nouveauStatut,
  ) async {
    final response = await client.patch(
      Uri.parse('$_racine/api/admin/offres/$id/statut'),
      headers: _headers,
      body: jsonEncode({'status': nouveauStatut}),
    );

    final donnees = _verifier(response);

    if (donnees is! Map || donnees['offer'] is! Map) {
      throw const FormatException(
        'Réponse inattendue lors de la modification de l’offre.',
      );
    }

    return Map<String, dynamic>.from(donnees['offer'] as Map);
  }

  /// Supprime une offre (le backend peut la fermer si elle a des candidatures).
  Future<void> supprimerOffre(int id) async {
    final response = await client.delete(
      Uri.parse('$_racine/api/admin/offres/$id'),
      headers: _headers,
    );

    _verifier(response);
  }

  /// Récupère les statistiques globales de la plateforme.
  Future<Map<String, dynamic>> obtenirStatistiques() async {
    final response = await client.get(
      Uri.parse('$_racine/api/admin/statistiques'),
      headers: _headers,
    );

    final donnees = _verifier(response);

    if (donnees is! Map) {
      throw const FormatException(
        'Format inattendu lors du chargement des statistiques.',
      );
    }

    return Map<String, dynamic>.from(donnees);
  }
}
