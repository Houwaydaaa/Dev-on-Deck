import 'package:flutter_test/flutter_test.dart';
import 'package:devondeck_mobile/models/developer/matching_result.dart';

MatchingResult _dev(int id, int pourcentage, int rang) => MatchingResult(
  offreId: 1,
  developpeurId: id,
  prenom: 'Prénom',
  nom: 'Nom$id',
  pourcentage: pourcentage,
  rang: rang,
);

void main() {
  group('Lecture de la réponse du serveur', () {
    test('un calcul unitaire est lu avec ses compétences', () {
      final r = MatchingResult.fromJson({
        'offreId': 12,
        'offreTitre': 'Développeur Flutter',
        'developpeurId': 5,
        'prenom': 'Amal',
        'nom': 'Ben Ali',
        'titreProfessionnel': 'Ingénieure mobile',
        'ville': 'Bizerte',
        'pourcentage': 75,
        'evaluable': true,
        'competencesRequises': ['Flutter', 'Dart', 'SQL', 'Firebase'],
        'competencesCommunes': ['Flutter', 'Dart', 'SQL'],
        'competencesManquantes': ['Firebase'],
        'rang': null,
      });

      expect(r.offreId, 12);
      expect(r.developpeurId, 5);
      expect(r.nomComplet, 'Amal Ben Ali');
      expect(r.initiales, 'AB');
      expect(r.pourcentage, 75);
      expect(r.competencesCommunes, ['Flutter', 'Dart', 'SQL']);
      expect(r.competencesManquantes, ['Firebase']);
      expect(r.rang, isNull);
      expect(r.niveau, NiveauMatching.bon);
    });

    test('les champs absents donnent des valeurs par défaut sans erreur', () {
      final r = MatchingResult.fromJson({'developpeurId': 3});

      expect(r.pourcentage, 0);
      expect(r.nomComplet, 'Développeur');
      expect(r.initiales, '?');
      expect(r.competencesRequises, isEmpty);
      expect(r.evaluable, isTrue);
    });

    test('un pourcentage hors limites est ramené entre 0 et 100', () {
      expect(MatchingResult.fromJson({'pourcentage': 250}).pourcentage, 100);
      expect(MatchingResult.fromJson({'pourcentage': -4}).pourcentage, 0);
      expect(MatchingResult.fromJson({'pourcentage': 66.6}).pourcentage, 67);
    });

    test('le classement est lu avec son total et ses chiffres clés', () {
      final c = MatchingRanking.fromJson({
        'offreId': 12,
        'offreTitre': 'Développeur Flutter',
        'competencesRequises': ['Flutter', 'Dart'],
        'evaluable': true,
        'total': 3,
        'developpeurs': [
          {'developpeurId': 1, 'pourcentage': 100, 'rang': 1},
          {'developpeurId': 2, 'pourcentage': 80, 'rang': 2},
          {'developpeurId': 3, 'pourcentage': 50, 'rang': 3},
        ],
      });

      expect(c.total, 3);
      expect(c.developpeurs.map((d) => d.developpeurId).toList(), [1, 2, 3]);
      expect(c.meilleurScore, 100);
      expect(c.profilsExcellents, 2);
    });

    test('un classement vide ne provoque pas d erreur', () {
      final c = MatchingRanking.fromJson({'offreId': 1, 'developpeurs': []});

      expect(c.developpeurs, isEmpty);
      expect(c.meilleurScore, 0);
      expect(c.total, 0);
    });
  });

  group('Affichage', () {
    test('le niveau dépend du pourcentage', () {
      expect(niveauMatching(100), NiveauMatching.excellent);
      expect(niveauMatching(80), NiveauMatching.excellent);
      expect(niveauMatching(79), NiveauMatching.bon);
      expect(niveauMatching(60), NiveauMatching.bon);
      expect(niveauMatching(59), NiveauMatching.partiel);
      expect(niveauMatching(40), NiveauMatching.partiel);
      expect(niveauMatching(39), NiveauMatching.faible);
      expect(libelleNiveau(NiveauMatching.faible), 'Profil éloigné');
    });

    test('la phrase de calcul donne les vrais nombres', () {
      const r = MatchingResult(
        offreId: 1,
        developpeurId: 1,
        pourcentage: 50,
        competencesRequises: const ['Java', 'React', 'SQL', 'Python'],
        competencesCommunes: const ['Java', 'React'],
      );
      expect(
        r.explicationCalcul,
        '2 compétence(s) commune(s) ÷ 4 requise(s) × 100 = 50 %',
      );
    });

    test('une offre sans compétence est expliquée', () {
      const r = MatchingResult(
        offreId: 1,
        developpeurId: 1,
        pourcentage: 0,
        evaluable: false,
      );
      expect(r.explicationCalcul.contains('aucune compétence requise'), isTrue);
    });

    test('les rangs partagés sont repérés comme ex æquo', () {
      final liste = [_dev(1, 80, 1), _dev(2, 80, 1), _dev(3, 50, 3)];

      expect(rangsExAequo(liste), {1});
      expect(rangsExAequo([_dev(1, 80, 1), _dev(2, 50, 2)]), isEmpty);
      expect(libelleRang(1, true), '1 ex æquo');
      expect(libelleRang(2, false), '2');
      expect(libelleRang(null, false), '—');
    });
  });
}
