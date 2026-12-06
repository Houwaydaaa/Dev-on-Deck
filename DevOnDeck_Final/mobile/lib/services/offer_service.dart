import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/offer.dart';
import '../models/user_session.dart';
import 'api_exception.dart';
import 'demo_offers.dart';

// Lecture des offres d'emploi (GET /api/job-offers, JWT dans l'en-tête Authorization).
class OfferService {
  final String baseUrl;
  final http.Client client;
  final bool modeDemo;

  OfferService({String? baseUrl, http.Client? client, bool? modeDemo})
      : baseUrl = baseUrl ?? ApiConfig.baseUrl,
        client = client ?? http.Client(),
        modeDemo = modeDemo ?? ApiConfig.modeDemo;

  String get _racine =>
      '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/api/job-offers';

  // Toutes les offres (la recherche se fait ensuite sur le téléphone).
  Future<List<Offer>> getAllOffers(UserSession session) async {
    if (modeDemo) return offresDemo;

    final offres = <Offer>[];
    var page = 0;
    var derniere = false;
    while (!derniere) {
      final donnees = await _get(
        Uri.parse('$_racine?page=$page&size=50'),
        session,
        'Erreur lors du chargement des offres.',
      );
      final contenu = (donnees['content'] as List?) ?? const [];
      offres.addAll(
        contenu.map((e) => Offer.fromJson(Map<String, dynamic>.from(e as Map))),
      );
      derniere = donnees['last'] == true || contenu.isEmpty;
      page++;
    }
    return offres;
  }

  Future<Offer> getOfferById(int id, UserSession session) async {
    if (modeDemo) {
      return offresDemo.firstWhere(
        (o) => o.id == id,
        orElse: () => throw ApiException('Offre introuvable.', statusCode: 404),
      );
    }
    final donnees = await _get(
      Uri.parse('$_racine/$id'),
      session,
      'Impossible de charger cette offre.',
    );
    return Offer.fromJson(donnees);
  }

  Future<Map<String, dynamic>> _get(
    Uri url,
    UserSession session,
    String messageParDefaut,
  ) async {
    http.Response reponse;
    try {
      reponse = await client.get(url, headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${session.token}',
      }).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw ApiException('Le serveur met trop de temps à répondre.');
    } on http.ClientException {
      throw ApiException('Erreur réseau. Vérifiez la connexion.');
    } catch (_) {
      throw ApiException('Impossible de contacter le serveur.');
    }

    if (reponse.statusCode == 200) {
      final donnees = jsonDecode(utf8.decode(reponse.bodyBytes));
      if (donnees is Map) return Map<String, dynamic>.from(donnees);
      throw ApiException(messageParDefaut);
    }

    var message = messageParDefaut;
    try {
      final donnees = jsonDecode(utf8.decode(reponse.bodyBytes));
      if (donnees is Map && donnees['message'] is String) {
        message = donnees['message'] as String;
      }
    } on FormatException {
      // Corps vide ou non JSON.
    }
    if (reponse.statusCode == 401) message = 'Session expirée. Reconnectez-vous.';
    throw ApiException(message, statusCode: reponse.statusCode);
  }
}
