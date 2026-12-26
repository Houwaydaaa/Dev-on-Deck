import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:devondeck_mobile/screens/auth/login_screen.dart';
import 'package:devondeck_mobile/theme/app_theme.dart';

void main() {
  testWidgets('accueil avec boutons sobres et couleurs du site', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen(modeDemo: true)));
    expect(find.text('Mode démonstration'), findsOneWidget);
    expect(find.textContaining('Aucune donnée'), findsNothing);

    final boutons = [
      ('Tester : Développeur', AppColors.demoDeveloppeur),
      ('Tester : Organisation', AppColors.demoOrganisation),
      ('Tester : Administrateur', AppColors.demoAdministrateur),
    ];
    for (final (etiquette, couleur) in boutons) {
      final cible = find.text(etiquette);
      expect(cible, findsOneWidget);
      final material = tester.widget<Material>(
        find.ancestor(of: cible, matching: find.byType(Material)).first,
      );
      expect(material.color, couleur);
    }
  });

  testWidgets('le développeur voit les rubriques du web et son formulaire',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen(modeDemo: true)));
    await tester.ensureVisible(find.text('Tester : Développeur'));
    await tester.tap(find.text('Tester : Développeur'));
    await tester.pumpAndSettle();

    expect(find.text('Votre parcours commence ici'), findsOneWidget);
    expect(find.text('Mon profil'), findsOneWidget);
    await tester.tap(find.text('Mon profil'));
    await tester.pumpAndSettle();
    expect(find.text('Informations personnelles'), findsOneWidget);
  });

  testWidgets('l organisation voit Mes offres sans Mon profil', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen(modeDemo: true)));
    await tester.ensureVisible(find.text('Tester : Organisation'));
    await tester.tap(find.text('Tester : Organisation'));
    await tester.pumpAndSettle();

    expect(find.text('Recrutez les talents de demain'), findsOneWidget);
    expect(find.text('Mes offres'), findsWidgets);
    expect(find.text('Mon profil'), findsNothing);
  });

  testWidgets('l administrateur accède à son tableau de bord', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen(modeDemo: true)));
    await tester.ensureVisible(find.text('Tester : Administrateur'));
    await tester.tap(find.text('Tester : Administrateur'));
    await tester.pumpAndSettle();

    expect(find.text('Supervisez DevOnDeck'), findsOneWidget);
    expect(find.text('Mon profil'), findsNothing);
  });
}
