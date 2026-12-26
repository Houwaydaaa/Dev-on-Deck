import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:devondeck_mobile/models/developer/matching_result.dart';
import 'package:devondeck_mobile/models/shared/offer.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/screens/developer/matching_screen.dart';
import 'package:devondeck_mobile/services/api_exception.dart';
import 'package:devondeck_mobile/services/matching_service.dart';
import 'package:devondeck_mobile/services/offer_service.dart';

Offer _offre(int id, String titre) => Offer(
  id: id,
  title: titre,
  description: '',
  details: '',
  company: 'Studio Digital',
  companyDescription: '',
  location: 'Tunis',
  contractType: 'CDI',
  workMode: '',
  duration: '',
  experience: '',
  salary: '',
  status: 'OUVERTE',
  publishedDate: '',
  deadline: '',
  skills: const [],
  missions: const [],
  profile: const [],
  advantages: const [],
);

MatchingResult _dev(
  int id,
  String prenom,
  int pourcentage,
  int rang,
  List<String> communes,
  List<String> manquantes,
) => MatchingResult(
  offreId: 1,
  offreTitre: 'Développeur full-stack',
  developpeurId: id,
  prenom: prenom,
  nom: 'Test',
  titreProfessionnel: 'Ingénieure logiciel',
  ville: 'Bizerte',
  pourcentage: pourcentage,
  competencesRequises: [...communes, ...manquantes],
  competencesCommunes: communes,
  competencesManquantes: manquantes,
  rang: rang,
);

final _classement = MatchingRanking(
  offreId: 1,
  offreTitre: 'Développeur full-stack',
  competencesRequises: const ['Java', 'React', 'SQL', 'Python'],
  total: 3,
  developpeurs: [
    _dev(10, 'Amal', 100, 1, ['Java', 'React', 'SQL', 'Python'], []),
    _dev(11, 'Bilel', 50, 2, ['Java', 'React'], ['SQL', 'Python']),
    _dev(12, 'Chaima', 50, 2, ['Java', 'SQL'], ['React', 'Python']),
  ],
);

class _FauxOffres extends OfferService {
  final List<Offer> offres;
  final Object? erreur;

  _FauxOffres(this.offres, {this.erreur});

  @override
  Future<List<Offer>> getMyOffers(UserSession session) async {
    if (erreur != null) throw erreur!;
    return offres;
  }
}

class _FauxMatching extends MatchingService {
  final MatchingRanking classement;
  final List<int> offresDemandees = [];
  final List<int> developpeursAnalyses = [];

  _FauxMatching(this.classement);

  @override
  Future<MatchingRanking> obtenirClassement(
    int offreId,
    UserSession session,
  ) async {
    offresDemandees.add(offreId);
    return classement;
  }

  @override
  Future<MatchingResult> obtenirMatching(
    int offreId,
    int developpeurId,
    UserSession session,
  ) async {
    developpeursAnalyses.add(developpeurId);
    return classement.developpeurs.firstWhere(
      (d) => d.developpeurId == developpeurId,
    );
  }
}

final _session = UserSession(
  id: 'org-1',
  email: 'organisation@example.org',
  token: 'jwt-test',
  role: UserRole.organisation,
);

Future<void> _afficher(
  WidgetTester tester, {
  required OfferService offres,
  required MatchingService matching,
}) async {
  tester.view.physicalSize = const Size(900, 3200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MatchingScreen(
          session: _session,
          offerService: offres,
          matchingService: matching,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('le classement de la première offre est affiché dans l ordre', (
    tester,
  ) async {
    final matching = _FauxMatching(_classement);
    await _afficher(
      tester,
      offres: _FauxOffres([
        _offre(1, 'Développeur full-stack'),
        _offre(2, 'Data analyst'),
      ]),
      matching: matching,
    );

    expect(matching.offresDemandees, [1]);

    final amal = tester.getTopLeft(find.text('Amal Test')).dy;
    final bilel = tester.getTopLeft(find.text('Bilel Test')).dy;
    final chaima = tester.getTopLeft(find.text('Chaima Test')).dy;
    expect(amal < bilel, isTrue);
    expect(bilel < chaima, isTrue);

    expect(find.text('Profils classés'), findsOneWidget);
    expect(find.text('Meilleur score'), findsOneWidget);
    // Bilel et Chaima ont 50 % : l égalité est signalée sur les deux cartes.
    expect(find.textContaining('Ex æquo'), findsNWidgets(2));
  });

  testWidgets('changer d offre recharge le classement', (tester) async {
    final matching = _FauxMatching(_classement);
    await _afficher(
      tester,
      offres: _FauxOffres([
        _offre(1, 'Développeur full-stack'),
        _offre(2, 'Data analyst'),
      ]),
      matching: matching,
    );

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Data analyst — Tunis').last);
    await tester.pumpAndSettle();

    expect(matching.offresDemandees, [1, 2]);
  });

  testWidgets('l analyse détaillée appelle le matching unitaire', (
    tester,
  ) async {
    final matching = _FauxMatching(_classement);
    await _afficher(
      tester,
      offres: _FauxOffres([_offre(1, 'Développeur full-stack')]),
      matching: matching,
    );

    await tester.tap(find.text('Voir l’analyse').at(1));
    await tester.pumpAndSettle();

    expect(matching.developpeursAnalyses, [11]);
    expect(find.text('Compétences possédées (2)'), findsOneWidget);
    expect(find.text('Compétences manquantes (2)'), findsOneWidget);
    expect(
      find.text('2 compétence(s) commune(s) ÷ 4 requise(s) × 100 = 50 %'),
      findsOneWidget,
    );
  });

  testWidgets('un message s affiche quand l organisation n a aucune offre', (
    tester,
  ) async {
    await _afficher(
      tester,
      offres: _FauxOffres(const []),
      matching: _FauxMatching(_classement),
    );

    expect(find.textContaining('pas encore publié d’offre'), findsOneWidget);
  });

  testWidgets('l erreur du serveur est affichée avec un bouton réessayer', (
    tester,
  ) async {
    await _afficher(
      tester,
      offres: _FauxOffres(
        const [],
        erreur: ApiException('Session expirée. Reconnectez-vous.'),
      ),
      matching: _FauxMatching(_classement),
    );

    expect(find.text('Session expirée. Reconnectez-vous.'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });

  testWidgets('une offre sans compétence ne peut pas être classée', (
    tester,
  ) async {
    const sansCompetence = MatchingRanking(
      offreId: 1,
      offreTitre: 'Offre vide',
      evaluable: false,
    );
    await _afficher(
      tester,
      offres: _FauxOffres([_offre(1, 'Offre vide')]),
      matching: _FauxMatching(sansCompetence),
    );

    expect(find.textContaining('ne précise aucune compétence'), findsOneWidget);
  });

  testWidgets('aucun profil développeur : message dédié', (tester) async {
    await _afficher(
      tester,
      offres: _FauxOffres([_offre(1, 'Développeur full-stack')]),
      matching: _FauxMatching(
        const MatchingRanking(offreId: 1, offreTitre: 'Développeur full-stack'),
      ),
    );

    expect(find.textContaining('Aucun profil développeur'), findsOneWidget);
  });
}
