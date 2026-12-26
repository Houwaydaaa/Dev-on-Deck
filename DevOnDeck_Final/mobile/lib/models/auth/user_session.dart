import 'dart:convert';

// Le rôle provient de la réponse du serveur après connexion.
enum UserRole { developpeur, organisation, administrateur }

String nomDuRole(UserRole role) {
  switch (role) {
    case UserRole.developpeur:
      return 'Développeur';
    case UserRole.organisation:
      return 'Organisation';
    case UserRole.administrateur:
      return 'Administrateur';
  }
}

UserRole lireRole(String valeur) {
  switch (valeur.trim().toLowerCase()) {
    case 'developpeur':
    case 'développeur':
    case 'role_developpeur':
      return UserRole.developpeur;
    case 'organisation':
    case 'role_organisation':
      return UserRole.organisation;
    case 'administrateur':
    case 'admin':
    case 'role_administrateur':
    case 'role_admin':
      return UserRole.administrateur;
    default:
      throw const FormatException('Rôle inconnu dans la réponse du serveur.');
  }
}

class UserSession {
  final String id;
  final String email;
  String _token;
  String get token => _token;
  final UserRole role;
  final String prenom;
  final String nom;
  final String ville;

  UserSession({
    required this.id,
    required this.email,
    required String token,
    required this.role,
    this.prenom = '',
    this.nom = '',
    this.ville = '',
  }) : _token = token;

  DateTime? get expiration {
    try {
      final parties = token.split('.');
      if (parties.length != 3) return null;
      final json = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parties[1]))));
      return DateTime.fromMillisecondsSinceEpoch((json['exp'] as num).toInt() * 1000);
    } catch (_) {
      return null;
    }
  }

  void remplacerToken(String nouveauToken) {
    _token = nouveauToken;
  }

  // Format du backend Spring Boot : {"token":"...", "user":{...}}.
  factory UserSession.fromLoginResponse(Map<String, dynamic> donnees) {
    final utilisateur = donnees['user'];
    final token = donnees['token'];

    if (utilisateur is! Map || token is! String || token.isEmpty) {
      throw const FormatException('Réponse de connexion incomplète.');
    }

    final user = Map<String, dynamic>.from(utilisateur);
    final id = user['id']?.toString() ?? '';
    final email = user['email']?.toString() ?? '';
    if (id.isEmpty || email.isEmpty) {
      throw const FormatException('Identité utilisateur manquante.');
    }

    return UserSession(
      id: id,
      email: email,
      token: token,
      role: lireRole(user['role']?.toString() ?? ''),
      prenom: user['prenom']?.toString() ?? '',
      nom: user['nom']?.toString() ?? '',
      ville: user['ville']?.toString() ?? '',
    );
  }
}
