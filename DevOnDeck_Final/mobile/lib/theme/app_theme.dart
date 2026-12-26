import 'package:flutter/material.dart';

// Mêmes couleurs que le web (projet-theme.css) : palette de Projet_DevOnDeck.
// Thème commun aux écrans de l’application.
class AppColors {
  // Palette de Projet_DevOnDeck (Inscription.module.css).
  static const violetFonce = Color(0xFF2A1450); // panneau, début du dégradé
  static const violetPanneau = Color(0xFF4A1F7A);
  static const violetVif = Color(0xFF7B2D8E); // focus des champs, fin du dégradé du panneau
  static const violet = Color(0xFF5B2D8E); // boutons, liens
  static const corail = Color(0xFFC0394F); // fin du dégradé des boutons
  static const peche = Color(0xFFFF9E8A); // accent sur fond sombre
  static const nuit = Color(0xFF1E1B2E); // titres et labels
  static const lavande = Color(0xFFF5F2F9); // fond des pages
  static const texte = Color(0xFF1E1B2E);
  static const secondaire = Color(0xFF6B6280); // textes secondaires
  static const bordure = Color(0xFFD9D0E8); // bordure des champs
  static const violetClair = Color(0xFFE9E3F1); // onglets, pastilles
  static const erreur = Color(0xFFC62828);

  // Fonds clairs pour les trois boutons de démonstration.
  static const demoDeveloppeur = Color(0xFFE9E3F1);
  static const demoOrganisation = Color(0xFFFBEAF0);
  static const demoAdministrateur = Color(0xFFFFF0E8);
  static const demoOrganisationTexte = Color(0xFFC0394F);
  static const demoAdministrateurTexte = Color(0xFF9E514A);

  static const fondDegrade = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [lavande, lavande],
  );

  // Bouton principal : violet -> rouge.
  static const accentDegrade = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [violet, corail],
  );

  // Panneau violet (en-têtes, bandeaux).
  static const heroDegrade = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [violetFonce, violetPanneau, violetVif],
  );
}

class AppTheme {
  static ThemeData get light {
    final couleurs = ColorScheme.fromSeed(
      seedColor: AppColors.violet,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.violet,
      secondary: AppColors.corail,
      surface: Colors.white,
      onSurface: AppColors.texte,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: couleurs,
      scaffoldBackgroundColor: AppColors.lavande,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.nuit,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 70,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 27,
          color: AppColors.nuit,
          fontWeight: FontWeight.w800,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppColors.nuit,
        ),
        titleMedium: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.nuit,
        ),
        bodyMedium: TextStyle(fontSize: 14, color: AppColors.texte),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: const TextStyle(color: AppColors.secondaire),
        prefixIconColor: AppColors.violet,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.bordure),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.bordure),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.violetVif, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.erreur),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.erreur, width: 1.5),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.violetClair,
        height: 74,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.violet,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
