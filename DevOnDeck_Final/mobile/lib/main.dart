
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

// Pages publiques
import 'screens/accueil/public_home_screen.dart';
import 'screens/developer/developpeurs_screen.dart';

// Pages d'authentification
import 'screens/auth/inscription_developpeur_screen.dart';
import 'screens/auth/login_screen.dart';

// Pages partagées
import 'screens/shared/offers_screen.dart';

// Thème de l'application
import 'theme/app_theme.dart';

/// Gestion des notifications reçues en arrière-plan.
/// Cette fonction est utilisée uniquement sur Android/iOS.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  await Firebase.initializeApp();
}

/// Point d'entrée de l'application DevOnDeck.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase est initialisé uniquement sur mobile.
  // Sur Flutter Web, l'application démarre sans Firebase.
  if (!kIsWeb) {
    try {
      await Firebase.initializeApp();

      // Gestionnaire des notifications en arrière-plan.
      FirebaseMessaging.onBackgroundMessage(
        firebaseMessagingBackgroundHandler,
      );

      // Demande d'autorisation des notifications.
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      // Réception des notifications lorsque l'application
      // est ouverte.
      FirebaseMessaging.onMessage.listen(
        (RemoteMessage message) {
          debugPrint(
            'Notification reçue : '
            '${message.notification?.title}',
          );
        },
      );
    } catch (e) {
      debugPrint('Firebase indisponible : $e');
    }
  }

  runApp(const MyApp());
}

/// Configuration principale de l'application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DevOnDeck',

      // Masquer le bandeau DEBUG.
      debugShowCheckedModeBanner: false,

      // Thème graphique DevOnDeck.
      theme: AppTheme.light,

      // Configuration des pages accessibles.
      routes: {
        // Page d'accueil publique affichée au démarrage.
        '/': (context) => const PublicHomeScreen(),

        // Consultation publique des offres.
        '/offres': (context) => const OffersScreen(),

        // Consultation publique des développeurs.
        '/talents': (context) => const DeveloppeursScreen(),

        // Connexion.
        '/login': (context) => const LoginScreen(),

        // Inscription développeur.
        '/inscription/developpeur': (context) =>
            const InscriptionDeveloppeurScreen(),

        // Inscription organisation.
        '/inscription/organisation': (context) =>
            const LoginScreen(),
      },

      // Toujours commencer par la page d'accueil publique.
      initialRoute: '/',
    );
  }
}
