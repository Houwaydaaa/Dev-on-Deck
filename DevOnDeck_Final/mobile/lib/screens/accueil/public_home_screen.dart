
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Page d'accueil publique de DevOnDeck.
/// Présente la plateforme avant la connexion et permet
/// de consulter les offres et de découvrir les développeurs.
class PublicHomeScreen extends StatelessWidget {
  const PublicHomeScreen({super.key});

  // Navigation vers une autre page déclarée dans main.dart.
  void _ouvrir(BuildContext context, String route) {
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lavande,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _construireNavigation(context),
              _construireHero(context),
              _construireAvantages(),
              _construirePublics(context),
              _construireEtapes(),
              _construireAppelAction(context),
              _construireFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // NAVIGATION
  // ------------------------------------------------------------

  Widget _construireNavigation(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 15,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: AppColors.heroDegrade,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.code_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Text(
              'DevOnDeck',
              style: TextStyle(
                color: AppColors.violetFonce,
                fontSize: 21,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () => _ouvrir(context, '/login'),
            icon: const Icon(Icons.login_rounded, size: 18),
            label: const Text('Connexion'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.violetVif,
              textStyle: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // HERO
  // ------------------------------------------------------------

  Widget _construireHero(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 48, 25, 42),
      decoration: const BoxDecoration(
        gradient: AppColors.heroDegrade,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge de présentation.
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 15,
                ),
                SizedBox(width: 8),
                Text(
                  'LA PLATEFORME DES TALENTS TECH',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'Ton talent mérite\nles bonnes opportunités.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              height: 1.2,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.8,
            ),
          ),

          const SizedBox(height: 17),

          Text(
            'DevOnDeck rapproche les développeurs et les '
            'organisations pour créer de nouvelles opportunités '
            'professionnelles.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              fontSize: 15,
              height: 1.7,
            ),
          ),

          const SizedBox(height: 30),

          // Boutons pour consulter les offres et les talents.
          SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Premier bouton : découvrir les offres.
                ElevatedButton.icon(
                  onPressed: () => _ouvrir(context, '/offres'),
                  icon: const Icon(Icons.work_outline_rounded),
                  label: const Text('Découvrir les offres'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.violetFonce,
                    padding: const EdgeInsets.symmetric(
                      vertical: 17,
                    ),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Deuxième bouton : découvrir les développeurs.
                // La route /talents est déclarée dans main.dart.
                OutlinedButton.icon(
                  onPressed: () => _ouvrir(context, '/talents'),
                  icon: const Icon(Icons.people_alt_rounded),
                  label: const Text('Découvrir les talents'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(
                      color: Colors.white70,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 17,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // Élément visuel de présentation.
          Row(
            children: [
              const Icon(
                Icons.verified_rounded,
                color: Colors.white,
                size: 17,
              ),
              const SizedBox(width: 8),
              Text(
                'Développeurs  •  Organisations  •  Opportunités',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // AVANTAGES
  // ------------------------------------------------------------

  Widget _construireAvantages() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 38, 22, 32),
      child: Column(
        children: [
          _titreSection(
            'Pourquoi choisir DevOnDeck ?',
            'Tout ce dont tu as besoin pour avancer '
                'dans ton parcours professionnel.',
          ),

          const SizedBox(height: 24),

          _carteAvantage(
            Icons.person_search_rounded,
            'Des talents à découvrir',
            'Identifiez des développeurs selon leurs '
                'compétences et leurs profils.',
          ),

          const SizedBox(height: 14),

          _carteAvantage(
            Icons.work_outline_rounded,
            'Des opportunités adaptées',
            'Explorez des offres et trouvez des missions '
                'qui correspondent à vos objectifs.',
          ),

          const SizedBox(height: 14),

          _carteAvantage(
            Icons.handshake_outlined,
            'Des connexions professionnelles',
            'Facilitez les échanges entre développeurs '
                'et organisations.',
          ),
        ],
      ),
    );
  }

  // Titre commun aux différentes sections.
  Widget _titreSection(String titre, String description) {
    return Column(
      children: [
        Text(
          titre,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.violetFonce,
            fontSize: 23,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          description,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.secondaire,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _carteAvantage(
    IconData icone,
    String titre,
    String description,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.bordure),
        boxShadow: [
          BoxShadow(
            color: AppColors.violetFonce.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 49,
            height: 49,
            decoration: BoxDecoration(
              color: AppColors.violetClair,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icone,
              color: AppColors.violetVif,
              size: 25,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: const TextStyle(
                    color: AppColors.violetFonce,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.secondaire,
                    height: 1.5,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // ESPACES UTILISATEURS
  // ------------------------------------------------------------

  Widget _construirePublics(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(22, 35, 22, 38),
      child: Column(
        children: [
          _titreSection(
            'Une plateforme, deux espaces',
            'Choisis ton espace pour profiter des '
                'fonctionnalités de DevOnDeck.',
          ),

          const SizedBox(height: 25),

          _cartePublic(
            icone: Icons.code_rounded,
            titre: 'Je suis développeur',
            description:
                'Crée ton profil, présente tes compétences '
                'et postule aux offres qui te correspondent.',
            bouton: 'Rejoindre DevOnDeck',
            action: () => _ouvrir(
              context,
              '/inscription/developpeur',
            ),
          ),

          const SizedBox(height: 17),

          _cartePublic(
            icone: Icons.business_outlined,
            titre: 'Je représente une organisation',
            description:
                'Publie tes offres et découvre des profils '
                'de développeurs adaptés à tes besoins.',
            bouton: 'Créer un compte organisation',
            action: () => _ouvrir(
              context,
              '/inscription/organisation',
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartePublic({
    required IconData icone,
    required String titre,
    required String description,
    required String bouton,
    required VoidCallback action,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: AppColors.lavande,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.bordure),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              gradient: AppColors.heroDegrade,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icone,
              color: Colors.white,
              size: 28,
            ),
          ),

          const SizedBox(height: 17),

          Text(
            titre,
            style: const TextStyle(
              color: AppColors.violetFonce,
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),

          const SizedBox(height: 9),

          Text(
            description,
            style: const TextStyle(
              color: AppColors.secondaire,
              height: 1.6,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 19),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: action,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.violetVif,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              child: Text(bouton),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // ÉTAPES DE FONCTIONNEMENT
  // ------------------------------------------------------------

  Widget _construireEtapes() {
    final etapes = [
      (
        '01',
        'Inscris-toi',
        'Crée ton compte sur la plateforme.',
        Icons.person_add_alt_1_rounded,
      ),
      (
        '02',
        'Complète ton espace',
        'Présente ton profil ou ton organisation.',
        Icons.edit_note_rounded,
      ),
      (
        '03',
        'Passe à l’action',
        'Trouve des opportunités et développe ton réseau.',
        Icons.rocket_launch_rounded,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 38, 22, 20),
      child: Column(
        children: [
          _titreSection(
            'Comment ça marche ?',
            'Trois étapes simples pour commencer '
                'ton expérience sur DevOnDeck.',
          ),

          const SizedBox(height: 27),

          ...etapes.map(
            (etape) => Padding(
              padding: const EdgeInsets.only(bottom: 19),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 51,
                    height: 51,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: AppColors.bordure,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        etape.$4,
                        color: AppColors.violetVif,
                        size: 24,
                      ),
                    ),
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${etape.$1}  ${etape.$2}',
                          style: const TextStyle(
                            color: AppColors.violetFonce,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          etape.$3,
                          style: const TextStyle(
                            color: AppColors.secondaire,
                            height: 1.5,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // SECTION FINALE
  // ------------------------------------------------------------

  Widget _construireAppelAction(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(22, 12, 22, 30),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: AppColors.heroDegrade,
        borderRadius: BorderRadius.circular(23),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            color: Colors.white,
            size: 35,
          ),

          const SizedBox(height: 15),

          const Text(
            'Construisons ensemble\nles prochaines opportunités.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              height: 1.3,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 11),

          Text(
            'DevOnDeck : le point de rencontre entre '
            'les talents et les organisations.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              height: 1.6,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // FOOTER
  // ------------------------------------------------------------

  Widget _construireFooter() {
    return Container(
      color: AppColors.nuit,
      padding: const EdgeInsets.fromLTRB(24, 29, 24, 24),
      child: Column(
        children: [
          const Icon(
            Icons.code_rounded,
            color: Colors.white,
            size: 30,
          ),

          const SizedBox(height: 10),

          const Text(
            'DevOnDeck',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Connecter les talents aux opportunités.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 22),

          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.15),
          ),

          const SizedBox(height: 17),

          const Text(
            '© 2026 DevOnDeck - Tous droits réservés',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
