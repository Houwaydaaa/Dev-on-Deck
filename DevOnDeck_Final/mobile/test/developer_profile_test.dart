import 'package:flutter_test/flutter_test.dart';
import 'package:devondeck_mobile/models/developer/developer_profile.dart';

void main() {
  test('les champs obligatoires sont validés', () {
    expect(ProfileValidator.champObligatoire('', 'le prénom', 80), isNotNull);
    expect(ProfileValidator.champObligatoire('Emna', 'le prénom', 80), isNull);
    expect(ProfileValidator.champObligatoire('x' * 81, 'le prénom', 80), isNotNull);
  });

  test('le portfolio est facultatif et doit être une URL valide', () {
    expect(ProfileValidator.lienPortfolio(''), isNull);
    expect(ProfileValidator.lienPortfolio('https://github.com/demo'), isNull);
    expect(ProfileValidator.lienPortfolio('pas-un-lien'), isNotNull);
  });

  test('le JSON envoyé ne contient pas le mail ni l id de compte', () {
    final profil = DeveloperProfile(
      prenom: ' Emna ',
      nom: 'Test',
      titreProfessionnel: 'Développeuse Flutter',
      ville: 'Tunis',
    );
    expect(profil.toJson()['prenom'], 'Emna');
    expect(profil.toJson().containsKey('email'), isFalse);
    expect(profil.toJson().containsKey('utilisateurId'), isFalse);
    expect(profil.toJson()['competencesPrincipales'], isEmpty);
    expect(profil.toJson()['competencesSupplementaires'], isEmpty);
  });
}

