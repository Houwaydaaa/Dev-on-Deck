
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'package:devondeck_mobile/models/shared/notification_model.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';

class NotificationService {
  String get _baseUrl => ApiConfig.baseUrl;

  Map<String, String> _headers(UserSession session) {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${session.token}',
    };
  }

  Future<void> envoyer(UserSession session, int destinataireId, String message) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/notifications'),
      headers: _headers(session),
      body: jsonEncode({'destinataireId': destinataireId, 'message': message}),
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      String erreur = 'Envoi impossible.';
      try {
        final donnees = jsonDecode(response.body);
        if (donnees is Map && donnees['message'] is String) erreur = donnees['message'];
      } catch (_) {}
      throw Exception(erreur);
    }
  }

  Future<List<NotificationModel>> obtenirNotifications(
    UserSession session,
  ) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/notifications'),
      headers: _headers(session),
    );

    if (response.statusCode != 200) {
      throw Exception('Impossible de charger les notifications.');
    }

    final decoded = jsonDecode(response.body);

    final List<dynamic> donnees = decoded is List
        ? decoded
        : decoded['content'] as List<dynamic>;

    return donnees
        .map((item) => NotificationModel.fromJson(
              item as Map<String, dynamic>,
            ))
        .toList();
  }

  Future<int> obtenirNombreNonLues(UserSession session) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/notifications/non-lues/count'),
      headers: _headers(session),
    );

    if (response.statusCode != 200) {
      throw Exception('Impossible de charger le compteur.');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is num) return decoded.toInt();
    if (decoded is Map && decoded['count'] is num) {
      return (decoded['count'] as num).toInt();
    }

    throw Exception('Format du compteur invalide.');
  }

  Future<void> marquerCommeLue(
    UserSession session,
    int id,
  ) async {
    final response = await http.patch(
      Uri.parse('$_baseUrl/api/notifications/$id/lue'),
      headers: _headers(session),
    );

    if (response.statusCode != 200) {
      throw Exception('Impossible de marquer la notification comme lue.');
    }
  }

  Future<void> toutMarquerCommeLu(UserSession session) async {
    final response = await http.patch(
      Uri.parse('$_baseUrl/api/notifications/lire-tout'),
      headers: _headers(session),
    );

    if (response.statusCode != 200) {
      throw Exception('Impossible de marquer les notifications comme lues.');
    }
  }
}