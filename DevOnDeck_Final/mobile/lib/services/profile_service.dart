
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config/api_config.dart';
import 'package:devondeck_mobile/models/developer/developer_profile.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'api_exception.dart';

class ProfileService {
  final String baseUrl;
  final http.Client client;

  ProfileService({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ?? ApiConfig.baseUrl,
        client = client ?? http.Client();

  // Construire les URLs à partir de l'adresse centrale de l'API.
  String get _base => baseUrl.replaceAll(RegExp(r'/+$'), '');

  // Lire le profil du développeur connecté.
  Future<DeveloperProfile?> lireProfil(UserSession session) async {
    _verifierSession(session);

    final url = Uri.parse('$_base/profil');
    final response = await _envoyer(
      () => client.get(url, headers: _headers(session)),
    );

    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) throw _erreur(response);

    final data = jsonDecode(utf8.decode(response.bodyBytes));

    if (data is! Map<String, dynamic>) {
      throw ApiException('Réponse du profil invalide.');
    }

    return DeveloperProfile.fromJson(data);
  }

  // Mettre à jour les informations du profil.
  Future<void> modifierProfil(
    DeveloperProfile profil,
    UserSession session,
  ) async {
    _verifierSession(session);

    final url = Uri.parse('$_base/profil');

    final response = await _envoyer(
      () => client.put(
        url,
        headers: _headers(session),
        body: jsonEncode(profil.toJson()),
      ),
    );

    if (response.statusCode != 200) throw _erreur(response);
  }

  // Créer le profil du développeur.
  Future<void> creerProfil(
    DeveloperProfile profil,
    UserSession session,
  ) async {
    _verifierSession(session);

    final url = Uri.parse('$_base/profil');

    final response = await _envoyer(
      () => client.post(
        url,
        headers: _headers(session),
        body: jsonEncode(profil.toJson()),
      ),
    );

    if (response.statusCode == 200 || response.statusCode == 201) return;

    if (response.statusCode == 409) {
      throw ApiException(
        'Ce profil existe déjà.',
        statusCode: response.statusCode,
      );
    }

    throw _erreur(response);
  }

  // Envoyer une photo au backend avec une requête multipart.
  // Le nom du champ "photo" correspond au contrôleur Spring Boot.
  Future<void> uploadProfilePhoto(
    XFile fichier,
    UserSession session,
  ) async {
    _verifierSession(session);

    try {
      final url = Uri.parse('$_base/profil/photo');
      final requete = http.MultipartRequest('POST', url);

      // L'authentification JWT est obligatoire.
      // Ne pas définir manuellement Content-Type : MultipartRequest le fait.
      requete.headers['Accept'] = 'application/json';
      requete.headers['Authorization'] = 'Bearer ${session.token}';

      // Lire les octets : cette méthode fonctionne sur Android et Flutter Web.
      final octets = await fichier.readAsBytes();

      requete.files.add(
        http.MultipartFile.fromBytes(
          'photo',
          octets,
          filename: fichier.name,
        ),
      );

      final flux = await client.send(requete).timeout(
        const Duration(seconds: 30),
      );

      final response = await http.Response.fromStream(flux);

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw _erreur(response);
      }
    } on TimeoutException {
      throw ApiException('Le transfert de la photo a pris trop de temps.');
    } on http.ClientException {
      throw ApiException('Erreur réseau pendant l’envoi de la photo.');
    } catch (error) {
      if (error is ApiException) rethrow;
      throw ApiException('Impossible d’envoyer la photo.');
    }
  }

  // Supprimer la photo enregistrée sur le serveur.
  Future<void> deleteProfilePhoto(UserSession session) async {
    _verifierSession(session);

    final url = Uri.parse('$_base/profil/photo');

    final response = await _envoyer(
      () => client.delete(
        url,
        headers: _headers(session),
      ),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw _erreur(response);
    }
  }

  // Vérifier que la session appartient bien à un développeur connecté.
  void _verifierSession(UserSession session) {
    if (session.role != UserRole.developpeur) {
      throw ApiException(
        'Seul un développeur peut gérer ce profil.',
        statusCode: 403,
      );
    }

    if (session.token.isEmpty) {
      throw ApiException(
        'Veuillez vous reconnecter.',
        statusCode: 401,
      );
    }
  }

  // En-têtes des requêtes JSON classiques.
  Map<String, String> _headers(UserSession session) => {
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
        'Authorization': 'Bearer ${session.token}',
      };

  // Envoyer une requête avec un délai maximal de 15 secondes.
  Future<http.Response> _envoyer(
    Future<http.Response> Function() requete,
  ) async {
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

  // Récupérer le message d'erreur renvoyé par Spring Boot.
  ApiException _erreur(http.Response response) {
    String message = 'Échec de l’opération (${response.statusCode}).';

    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (data is Map && data['message'] is String) {
        message = data['message'] as String;
      }

      if (data is Map && data['fieldErrors'] is Map) {
        final errors = Map<String, dynamic>.from(
          data['fieldErrors'] as Map,
        );

        if (errors.isNotEmpty) {
          message = errors.entries
              .map((e) => '${e.key} : ${e.value}')
              .join('\n');
        }
      }
    } on FormatException {
      // La réponse du serveur n'est pas au format JSON.
    }

    if (response.statusCode == 401) {
      message = 'Session expirée. Reconnectez-vous.';
    }

    if (response.statusCode == 403) {
      message = 'Accès refusé pour ce rôle.';
    }

    return ApiException(message, statusCode: response.statusCode);
  }
}
