import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/models/shared/message_model.dart';
import 'package:devondeck_mobile/services/message_service.dart';
import 'package:devondeck_mobile/screens/shared/messages_screen.dart';

class MessagerieTest extends MessageService {
  bool lu = false;
  @override
  Future<List<MessageModel>> lister(UserSession session) async => [
        MessageModel(
            id: 3,
            expediteurId: 2,
            destinataireId: 1,
            expediteurNom: 'Alex',
            destinataireNom: 'Sam',
            contenu: 'Bonjour',
            lue: lu,
            dateCreation: '2026-01-01T10:00:00')
      ];
  @override
  Future<void> lire(UserSession session, int id) async {
    expect(id, 3);
    lu = true;
  }
}

void main() {
  for (final role in [UserRole.developpeur, UserRole.organisation]) {
    testWidgets('Lecture et compteur pour $role', (tester) async {
      await tester.pumpWidget(MaterialApp(
          home: MessagesScreen(
              service: MessagerieTest(),
              session:
                  UserSession(id: '1', email: '', token: '', role: role))));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Non lus · 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Alex'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Marquer comme lu'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Non lus · 0'), findsOneWidget);
      expect(find.text('Alex'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
