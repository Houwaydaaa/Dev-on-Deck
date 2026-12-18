
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'screens/inscription_developpeur_screen.dart';
import 'screens/inscription_organisation_screen.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

// Gestion des notifications reçues en arrière-plan.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  await Firebase.initializeApp();
}

// Point d'entrée de l'application mobile DevOnDeck.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation Firebase.
  await Firebase.initializeApp();

  // Enregistrement du gestionnaire des notifications en arrière-plan.
  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  // Demande d'autorisation pour les notifications.
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  // Réception des notifications lorsque l'application est ouverte.
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    debugPrint('Notification reçue : ${message.notification?.title}');
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DevOnDeck',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routes: {
        '/': (context) => const LoginScreen(),
        '/login': (context) => const LoginScreen(),
        '/inscription/developpeur': (context) =>
            const InscriptionDeveloppeurScreen(),
        '/inscription/organisation': (context) =>
            const InscriptionOrganisationScreen(),
      },
      initialRoute: '/',
    );
  }
}
