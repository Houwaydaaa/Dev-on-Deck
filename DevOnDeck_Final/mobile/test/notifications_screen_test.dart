import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/models/shared/notification_model.dart';
import 'package:devondeck_mobile/services/notification_service.dart';
import 'package:devondeck_mobile/screens/shared/notifications_screen.dart';
import 'package:devondeck_mobile/theme/app_theme.dart';

class NotificationsTest extends NotificationService {
  final lus = <int>{3};
  @override
  Future<List<NotificationModel>> obtenirNotifications(
          UserSession session) async =>
      [
        for (final id in [1, 2, 3])
          NotificationModel(
              id: id,
              titre: 'Notification $id',
              message: 'Un nouveau message vous attend.',
              type: 'MESSAGE',
              lue: lus.contains(id))
      ];
  @override
  Future<void> marquerCommeLue(UserSession session, int id) async {
    lus.add(id);
  }

  @override
  Future<void> toutMarquerCommeLu(UserSession session) async {
    lus.addAll([1, 2, 3]);
  }
}

void main() {
  for (final role in [UserRole.developpeur, UserRole.organisation]) {
    testWidgets('Filtrage et lecture des notifications pour $role',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final service = NotificationsTest();
      await tester.pumpWidget(MaterialApp(
          theme: AppTheme.light,
          home: NotificationsScreen(
              service: service,
              session:
                  UserSession(id: '1', email: '', token: '', role: role))));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Non lus · 2'));
      await tester.pumpAndSettle();
      expect(find.text('Notification 3'), findsNothing);
      await tester.tap(find.text('Marquer comme lue').first);
      await tester.pumpAndSettle();
      expect(find.text('Non lus · 1'), findsOneWidget);
      expect(find.text('Notification 1'), findsNothing);
      await tester.tap(find.text('Tout lire'));
      await tester.pumpAndSettle();
      expect(find.text('Aucune notification non lue'), findsOneWidget);
      await tester.tap(find.text('Tout'));
      await tester.pumpAndSettle();
      expect(find.text('Notification 1'), findsOneWidget);
      expect(service.lus.length, 3);
    });
  }
}
