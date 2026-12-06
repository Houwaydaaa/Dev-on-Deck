import 'package:flutter/material.dart';

import 'screens/inscription_developpeur_screen.dart';
import 'screens/inscription_organisation_screen.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

// Point d'entrée de l'application mobile DevOnDeck.
void main() {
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
      // Connexion et inscriptions. Les espaces par rôle s'ouvrent après la connexion.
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
