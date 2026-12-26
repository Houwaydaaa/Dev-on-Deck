import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:devondeck_mobile/main.dart';

void main() {
  testWidgets('la connexion est l ecran de demarrage', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.byKey(const Key('lien_inscription')), findsOneWidget);
    expect(find.text('Flutter Demo Home Page'), findsNothing);
    // La démonstration n'apparaît que si DEMO_MODE=true.
    expect(find.text('Mode démonstration'), findsNothing);
  });

  testWidgets('le lien mène à l inscription développeur', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('lien_inscription')));
    await tester.tap(find.byKey(const Key('lien_inscription')));
    await tester.pumpAndSettle();
    expect(find.text('Créer mon profil développeur'), findsOneWidget);
  });
}
