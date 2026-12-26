import 'package:flutter_test/flutter_test.dart';
import 'package:devondeck_mobile/models/shared/message_model.dart';

void main() {
  test('lecture du message envoyé par Spring Boot', () {
    final message = MessageModel.fromJson({
      'id': 1,
      'expediteurId': 2,
      'destinataireId': 3,
      'expediteurNom': 'Studio',
      'destinataireNom': 'Amal',
      'contenu': 'Bonjour',
      'lue': false,
      'dateCreation': '2026-12-18T10:00:00'
    });
    expect(message.expediteurId, 2);
    expect(message.destinataireId, 3);
    expect(message.contenu, 'Bonjour');
    expect(message.lue, isFalse);
  });
}
