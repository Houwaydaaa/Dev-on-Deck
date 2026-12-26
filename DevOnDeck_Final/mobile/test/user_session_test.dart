import 'package:flutter_test/flutter_test.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';

void main() {
  test('le rôle est lu dans la réponse de connexion', () {
    final session = UserSession.fromLoginResponse({
      'token': 'jwt-test',
      'user': {
        'id': 'id-1',
        'email': 'dev@example.org',
        'role': 'developpeur',
      }
    });
    expect(session.role, UserRole.developpeur);
    expect(session.email, 'dev@example.org');
  });

  test('un rôle inconnu est refusé', () {
    expect(() => lireRole('inconnu'), throwsFormatException);
  });

  test('trois rôles ont trois titres distincts', () {
    expect(nomDuRole(UserRole.developpeur), 'Développeur');
    expect(nomDuRole(UserRole.organisation), 'Organisation');
    expect(nomDuRole(UserRole.administrateur), 'Administrateur');
  });
}
