import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/models/shared/message_model.dart';

class MessageService {
  Map<String, String> _headers(UserSession session) => {
    'Authorization': 'Bearer ${session.token}',
    'Content-Type': 'application/json',
  };

  void _verifier(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    String message = 'Communication impossible.';
    try {
      final json = jsonDecode(response.body);
      if (json is Map && json['message'] is String) message = json['message'];
    } catch (_) {}
    throw Exception(message);
  }

  Future<List<MessageModel>> lister(UserSession session) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/messages'),
      headers: _headers(session),
    ).timeout(const Duration(seconds: 15));
    _verifier(response);
    final liste = jsonDecode(response.body) as List;
    return liste.map((m) => MessageModel.fromJson(Map<String, dynamic>.from(m))).toList();
  }

  Future<void> envoyer(UserSession session, int destinataireId, String contenu) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/messages'),
      headers: _headers(session),
      body: jsonEncode({'destinataireId': destinataireId, 'contenu': contenu}),
    ).timeout(const Duration(seconds: 15));
    _verifier(response);
  }

  Future<void> lire(UserSession session, int id) async {
    final response = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}/api/messages/$id/lue'),
      headers: _headers(session),
    ).timeout(const Duration(seconds: 15));
    _verifier(response);
  }
}
