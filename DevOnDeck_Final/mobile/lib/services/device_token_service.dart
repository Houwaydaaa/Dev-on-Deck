
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';

class DeviceTokenService {
  String get _baseUrl => ApiConfig.baseUrl;

  Future<void> enregistrer(UserSession session) async {
    if (session.token == 'DEMO_NON_VALIDE' || kIsWeb) return;

    try {
      final autorisation =
          await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (autorisation.authorizationStatus ==
          AuthorizationStatus.denied) {
        debugPrint('Notifications refusées par l’utilisateur.');
        return;
      }

      final token = await FirebaseMessaging.instance.getToken();

      if (token == null || token.isEmpty) return;

      await _envoyerToken(session, token);

      FirebaseMessaging.instance.onTokenRefresh.listen((nouveauToken) {
        _envoyerToken(session, nouveauToken);
      });
    } catch (e) {
      debugPrint('Erreur enregistrement FCM : $e');
    }
  }

  Future<void> _envoyerToken(
    UserSession session,
    String token,
  ) async {
    final plateforme = defaultTargetPlatform == TargetPlatform.android
        ? 'android'
        : defaultTargetPlatform == TargetPlatform.iOS
            ? 'ios'
            : 'autre';

    try {
      final reponse = await http.post(
        Uri.parse('$_baseUrl/api/appareils/token'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${session.token}',
        },
        body: jsonEncode({
          'token': token,
          'plateforme': plateforme,
        }),
      );

      if (reponse.statusCode == 200) {
        debugPrint('Token FCM enregistré avec succès.');
      } else {
        debugPrint('Échec enregistrement FCM : ${reponse.statusCode}');
      }
    } catch (e) {
      debugPrint('Erreur réseau FCM : $e');
    }
  }
  Future<void> supprimer(UserSession session) async {
  if (session.token == 'DEMO_NON_VALIDE' || kIsWeb) return;

  try {
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null || token.isEmpty) return;

    await http.delete(
      Uri.parse(
        '$_baseUrl/api/appareils/token?token=${Uri.encodeQueryComponent(token)}',
      ),
      headers: {
        'Authorization': 'Bearer ${session.token}',
      },
    );
  } catch (e) {
    debugPrint('Erreur suppression token FCM : $e');
  }
}
}
