
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../models/user_session.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'create_profile_screen.dart';
import 'offers_screen.dart';
import 'offer_form_screen.dart';
import 'my_offers_screen.dart';
import 'my_applications_screen.dart';
import 'received_applications_screen.dart';
import 'developpeurs_screen.dart';
import '../services/device_token_service.dart';
import 'notifications_screen.dart';
import 'messages_screen.dart';
import '../services/notification_service.dart';
import '../models/notification_model.dart';


// US-07-T05 : menu et navigation adaptés au rôle connecté.
class _Rubrique {
  final String titre;
  final IconData icone;

  const _Rubrique(this.titre, this.icone);
}

class RoleHomeScreen extends StatefulWidget {
  final UserSession session;
  final bool modeDemo;

  const RoleHomeScreen({
    super.key,
    required this.session,
    required this.modeDemo,
  });

  @override
  State<RoleHomeScreen> createState() => _RoleHomeScreenState();
}

class _RoleHomeScreenState extends State<RoleHomeScreen> {
  int _selection = 0;
  late UserSession _session;
  final NotificationService _notificationService =
    NotificationService();
    int _nombreNotificationsNonLues = 0;
    Timer? _timerNotifications;
    StreamSubscription<RemoteMessage>? _pushSubscription;
    Timer? _timerSession;
    bool _renouvellement = false;
    bool _deconnexion = false;

  @override
  void initState() {
    super.initState();
    _session = widget.session;
    _chargerCompteurNotifications();
    if (!widget.modeDemo) {
      _timerSession = Timer.periodic(const Duration(seconds: 30), (_) {
        _verifierSession();
      });
    }
    if (!widget.modeDemo && _session.role != UserRole.administrateur) {
      _pushSubscription = FirebaseMessaging.onMessage.listen((message) {
        if (!mounted || _deconnexion) return;
        _chargerCompteurNotifications();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vous avez reçu une notification.')));
      });
      _timerNotifications = Timer.periodic(const Duration(seconds: 30), (_) {
        _chargerCompteurNotifications();
      });
    }

  }

  @override
  void dispose() {
    _timerNotifications?.cancel();
    _pushSubscription?.cancel();
    _timerSession?.cancel();
    super.dispose();
  }

  List<_Rubrique> get _rubriques {
    switch (_session.role) {
      case UserRole.developpeur:
        return const [
          _Rubrique('Tableau de bord', Icons.dashboard_outlined),
          _Rubrique('Mon profil', Icons.person_outline),
          _Rubrique('Rechercher des offres', Icons.search),
          _Rubrique('Mes candidatures', Icons.assignment_outlined),
          _Rubrique('Messages', Icons.chat_bubble_outline),
        ];
      case UserRole.organisation:
        return const [
          _Rubrique('Tableau de bord', Icons.dashboard_outlined),
          _Rubrique('Publier une offre', Icons.add),
          _Rubrique('Mes offres', Icons.work_outline),
          _Rubrique('Candidatures reçues', Icons.assignment_outlined),
          _Rubrique('Développeurs', Icons.people_outline),
          _Rubrique('Messages', Icons.chat_bubble_outline),
        ];
      case UserRole.administrateur:
        return const [
          _Rubrique('Tableau de bord', Icons.dashboard_outlined),
          _Rubrique('Gestion des comptes', Icons.people_outline),
          _Rubrique('Gestion des offres', Icons.work_outline),
          _Rubrique('Supervision de l’activité', Icons.monitor_heart_outlined),
          _Rubrique('Statistiques', Icons.bar_chart_outlined),
        ];
    }
  }

  List<int> get _onglets {
    switch (_session.role) {
      case UserRole.developpeur:
        return const [0, 1, 2, 3, 4];
      case UserRole.organisation:
        return const [0, 2, 4, 5];
      case UserRole.administrateur:
        return const [0, 1, 2, 4];
    }
  }

  void _ouvrirRubrique(int index) {
    setState(() => _selection = index);
  }

  void _changerRole(UserRole role) {
    if (!widget.modeDemo) return;

    setState(() {
      _session = UserSession(
        id: 'demo-${role.name}',
        email: '${role.name}@demo.local',
        token: 'DEMO_NON_VALIDE',
        role: role,
        prenom: role == UserRole.organisation
            ? 'Studio Digital'
            : role == UserRole.administrateur
                ? 'Administrateur'
                : 'Alex',
      );
      _selection = 0;
    });

    Navigator.of(context).pop();
  }

  Future<void> _verifierSession() async {
    if (_renouvellement || _deconnexion || !mounted) return;
    final expiration = _session.expiration;
    if (expiration == null || !expiration.isAfter(DateTime.now())) {
      _deconnexion = true;
      _timerSession?.cancel();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session expirée. Veuillez vous reconnecter.')));
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
      return;
    }
    if (expiration.difference(DateTime.now()) > const Duration(minutes: 5)) return;
    _renouvellement = true;
    try {
      await AuthService().renouveler(_session);
    } catch (_) {
      // Une nouvelle tentative sera effectuée si la session est encore valide.
    } finally {
      _renouvellement = false;
    }
  }

  Future<void> _seDeconnecter() async {
  _deconnexion = true;
  _timerSession?.cancel();
  _timerNotifications?.cancel();
  _pushSubscription?.cancel();
  if (!widget.modeDemo) {
    await DeviceTokenService().supprimer(_session);

    try {
      await AuthService().deconnecter(_session);
    } catch (e) {
      debugPrint('Erreur déconnexion backend : $e');
    }
  }

  if (!mounted) return;

  Navigator.of(context).pushNamedAndRemoveUntil(
    '/login',
    (route) => false,
  );
}
Future<void> _chargerCompteurNotifications() async {
  if (widget.modeDemo || _session.role == UserRole.administrateur) return;

  try {
    final nombre = await _notificationService
        .obtenirNombreNonLues(_session);

    if (!mounted) return;

    setState(() {
      _nombreNotificationsNonLues = nombre;
    });
  } catch (e) {
    debugPrint('Erreur compteur notifications : $e');
  }
}

Future<void> _ouvrirNotifications() async {
  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => NotificationsScreen(
        session: _session,
        onNotificationTap: _naviguerVersNotification,
      ),
    ),
  );

  if (!mounted) return;

  await _chargerCompteurNotifications();
}
void _naviguerVersNotification(NotificationModel notification) {
  if (notification.type == 'MESSAGE') {
    if (_session.role == UserRole.developpeur) _ouvrirRubrique(4);
    if (_session.role == UserRole.organisation) _ouvrirRubrique(5);
  } else if (_session.role == UserRole.organisation &&
      notification.type == 'NOUVELLE_CANDIDATURE') {
    _ouvrirRubrique(3);
  } else if (_session.role == UserRole.developpeur &&
      notification.type == 'STATUT_CANDIDATURE') {
    _ouvrirRubrique(3);
  }
}

  @override
  Widget build(BuildContext context) {
    final menu = _rubriques;
    final onglets = _onglets;
    final indexOnglet = onglets.indexOf(_selection);
    final titre = menu[_selection].titre;

    Widget contenu;

    if (_session.role == UserRole.developpeur && _selection == 1) {
      contenu = CreateProfileScreen(
        session: _session,
        modeDemo: widget.modeDemo,
      );
    } else if (_session.role == UserRole.developpeur &&
        _selection == 2) {
      contenu = OffersScreen(session: _session);
    } else if (_session.role == UserRole.developpeur &&
        _selection == 3) {
      contenu = MyApplicationsScreen(session: _session);
    } else if (_session.role == UserRole.organisation &&
        _selection == 1) {
      contenu = OfferFormScreen(
        session: _session,
        showAppBar: false,
      );
    } else if (_session.role == UserRole.organisation &&
        _selection == 2) {
      contenu = MyOffersScreen(session: _session);
    } else if (_session.role == UserRole.organisation &&
        _selection == 3) {
      contenu = ReceivedApplicationsScreen(session: _session);
    } else if (_session.role == UserRole.organisation &&
        _selection == 4) {
      contenu = DeveloppeursScreen(session: _session);
    } else if ((_session.role == UserRole.developpeur && _selection == 4) ||
        (_session.role == UserRole.organisation && _selection == 5)) {
      contenu = MessagesScreen(session: _session, showAppBar: false, modeDemo: widget.modeDemo);
    } else if (_selection == 0) {
      contenu = _session.role == UserRole.developpeur
          ? _tableauDeveloppeur()
          : _tableauAutreRole();
    } else {
      contenu = _rubriqueSecondaire(
        titre,
        menu[_selection].icone,
      );
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const AppLogo(hauteur: 42),
        actions: [
  if (_session.role != UserRole.administrateur && !widget.modeDemo) IconButton(
    tooltip: 'Notifications',
    onPressed: _ouvrirNotifications,
    icon: Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(
          Icons.notifications_outlined,
          size: 27,
        ),
        if (_nombreNotificationsNonLues > 0)
          Positioned(
            right: -5,
            top: -5,
            child: Container(
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(
                minWidth: 18,
                minHeight: 18,
              ),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Text(
                _nombreNotificationsNonLues > 99
                    ? '99+'
                    : '$_nombreNotificationsNonLues',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    ),
  ),
  const SizedBox(width: 5),
  Tooltip(
    message: nomDuRole(_session.role),
    child: CircleAvatar(
      radius: 20,
      backgroundColor: AppColors.violet,
      child: Text(
        _session.prenom.isNotEmpty
            ? _session.prenom.substring(0, 1).toUpperCase()
            : nomDuRole(_session.role).substring(0, 1),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  ),
  const SizedBox(width: 15),
],
      ),
      drawer: _menuLateral(),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.fondDegrade,
        ),
        child: SafeArea(child: contenu),
      ),
      bottomNavigationBar: indexOnglet < 0
          ? null
          : NavigationBar(
              selectedIndex: indexOnglet,
              labelBehavior:
                  MediaQuery.sizeOf(context).width < 460 && _session.role != UserRole.administrateur
                      ? NavigationDestinationLabelBehavior.onlyShowSelected
                      : NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (index) =>
                  _ouvrirRubrique(onglets[index]),
              destinations: [
                for (final index in onglets)
                  NavigationDestination(
                    icon: Icon(menu[index].icone),
                    selectedIcon: Icon(
                      menu[index].icone,
                      color: AppColors.violet,
                    ),
                    label: _labelCourt(menu[index].titre),
                  ),
              ],
            ),
    );
  }

  String _labelCourt(String titre) {

    if (titre == 'Tableau de bord') return 'Accueil';
    if (titre == 'Rechercher des offres') return 'Offres';
    if (titre == 'Mes candidatures') return 'Candidatures';
    if (titre == 'Gestion des comptes') return 'Comptes';
    if (titre == 'Gestion des offres') return 'Offres';
    return titre;
  }

  Widget _menuLateral() {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2A1450),
              Color(0xFF4A1F7A),
              Color(0xFF7B2D8E),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Container(
                  width: double.infinity,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Center(
                    child: AppLogo(hauteur: 65),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(22, 0, 12, 14),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Menu principal',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _rubriques.length,
                  itemBuilder: (context, index) {
                    final rubrique = _rubriques[index];
                    final actif = index == _selection;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Material(
                        color: actif
                            ? AppColors.violet
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(11),
                        child: ListTile(
                          dense: true,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                          leading: Icon(
                            rubrique.icone,
                            color: Colors.white,
                          ),
                          title: Text(
                            rubrique.titre,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: actif
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                            ),
                          ),
                          onTap: () {
                            Navigator.of(context).pop();
                            _ouvrirRubrique(index);
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (widget.modeDemo)
                Container(
                  margin: const EdgeInsets.fromLTRB(17, 6, 17, 13),
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mode démo',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.nuit,
                        ),
                      ),
                      DropdownButton<UserRole>(
                        isExpanded: true,
                        value: _session.role,
                        items: [
                          for (final role in UserRole.values)
                            DropdownMenuItem(
                              value: role,
                              child: Text(nomDuRole(role)),
                            ),
                        ],
                        onChanged: (role) {
                          if (role != null) _changerRole(role);
                        },
                      ),
                    ],
                  ),
                ),
              ListTile(
                leading: const Icon(
                  Icons.logout,
                  color: Colors.white,
                ),
                title: const Text(
                  'Se déconnecter',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: _seDeconnecter,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pageScrollable(List<Widget> enfants) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 26, 18, 28),
          children: enfants,
        ),
      ),
    );
  }

  Widget _tableauDeveloppeur() {
    return _pageScrollable([
      const Text(
        'ESPACE DÉVELOPPEUR',
        style: TextStyle(
          fontSize: 12,
          color: AppColors.violet,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 10),
      const Text(
        'Votre parcours commence ici',
        style: TextStyle(
          color: AppColors.nuit,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 13),
      const Text(
        'Complétez votre profil professionnel, explorez les offres et gardez '
        'une vue claire sur vos candidatures.',
        style: TextStyle(
          color: AppColors.secondaire,
          height: 1.5,
          fontSize: 15,
        ),
      ),
      const SizedBox(height: 20),
      AppPrimaryButton(
        texte: 'Compléter mon profil',
        icone: Icons.arrow_forward,
        onPressed: () => _ouvrirRubrique(1),
      ),
      const SizedBox(height: 25),
      _progressionProfil(),
      const SizedBox(height: 20),
      _offresRecentes(),
      const SizedBox(height: 20),
      _candidatures(),
    ]);
  }

  Widget _progressionProfil() {
    final etapes = [
      ('Informations personnelles', true),
      ('Titre professionnel', true),
      ('Localisation', true),
      ('Compétences techniques', false),
      ('Expériences professionnelles', false),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Finalisez votre profil',
            style: TextStyle(
              fontSize: 21,
              color: AppColors.nuit,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Quelques informations renforcent la confiance des organisations.',
            style: TextStyle(color: AppColors.secondaire),
          ),
          const SizedBox(height: 12),
          const AppTag(texte: 'Exemple de progression'),
          const SizedBox(height: 20),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '3 étapes sur 5',
                style: TextStyle(
                  color: AppColors.nuit,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '60 % complété',
                style: TextStyle(color: AppColors.secondaire),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: const LinearProgressIndicator(
              value: 0.6,
              minHeight: 9,
              backgroundColor: Color(0xFFE9E3F1),
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.violet,
              ),
            ),
          ),
          const SizedBox(height: 18),
          for (final etape in etapes)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Icon(
                    etape.$2
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: etape.$2
                        ? AppColors.violet
                        : AppColors.bordure,
                    size: 23,
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      etape.$1,
                      style: const TextStyle(color: AppColors.texte),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 15),
          _lien(
            'Mettre à jour mon profil',
            () => _ouvrirRubrique(1),
          ),
        ],
      ),
    );
  }

  Widget _offresRecentes() {
    const offres = [
      ('Développeuse front-end React', 'Studio Digital', 'Tunis', '92 % matching'),
      ('Développeur full-stack TypeScript', 'Atlas Tech', 'Ariana', '87 % matching'),
      ('Développeuse web junior', 'Nova Conseil', 'Télétravail', '81 % matching'),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Offres récentes',
            style: TextStyle(
              fontSize: 21,
              color: AppColors.nuit,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Une sélection adaptée à un profil front-end.',
            style: TextStyle(color: AppColors.secondaire),
          ),
          const SizedBox(height: 12),
          const AppTag(texte: 'Exemples fictifs'),
          const SizedBox(height: 18),
          for (final offre in offres) ...[
            const Divider(color: AppColors.bordure, height: 20),
            Text(
              offre.$1,
              style: const TextStyle(
                color: AppColors.nuit,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '${offre.$2}  ·  ${offre.$3}',
              style: const TextStyle(color: AppColors.secondaire),
            ),
            const SizedBox(height: 9),
            AppTag(texte: offre.$4),
          ],
          const SizedBox(height: 17),
          _lien('Voir toutes les offres', () => _ouvrirRubrique(2)),
        ],
      ),
    );
  }

  Widget _candidatures() {
    const candidatures = [
      ('Développeuse front-end', 'Studio Digital', 'Entretien planifié'),
      ('Développeuse React', 'Atlas Tech', 'Profil en cours d’étude'),
      ('Intégratrice web', 'Nova Conseil', 'Candidature envoyée'),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mes candidatures',
            style: TextStyle(
              fontSize: 21,
              color: AppColors.nuit,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Votre suivi en un coup d’œil.',
            style: TextStyle(color: AppColors.secondaire),
          ),
          const SizedBox(height: 12),
          const AppTag(texte: 'Exemples fictifs'),
          const SizedBox(height: 15),
          const Text(
            '3 candidatures actives',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.violet,
            ),
          ),
          for (final candidature in candidatures) ...[
            const Divider(color: AppColors.bordure, height: 27),
            Text(
              candidature.$1,
              style: const TextStyle(
                color: AppColors.nuit,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              candidature.$2,
              style: const TextStyle(color: AppColors.secondaire),
            ),
            const SizedBox(height: 9),
            AppTag(texte: candidature.$3),
          ],
          const SizedBox(height: 18),
          _lien(
            'Suivre mes candidatures',
            () => _ouvrirRubrique(3),
          ),
        ],
      ),
    );
  }

  Widget _tableauAutreRole() {
    final organisation = _session.role == UserRole.organisation;
    final nom = _session.prenom.isEmpty
        ? nomDuRole(_session.role)
        : _session.prenom;

    final accroche = organisation
        ? 'Recrutez les talents de demain'
        : 'Supervisez DevOnDeck';

    final description = organisation
        ? 'Publiez vos besoins, consultez vos offres et retrouvez les '
            'candidatures de vos futurs collaborateurs.'
        : 'Retrouvez les rubriques de gestion des comptes, des offres et '
            'des indicateurs d’activité.';

    final cards = organisation
        ? [
            (1, 'Publier une offre', 'Accédez à l’espace de publication des offres.', Icons.add),
            (2, 'Mes offres', 'Retrouvez les annonces publiées par votre organisation.', Icons.work_outline),
            (3, 'Candidatures reçues', 'Accédez aux candidatures associées à vos offres.', Icons.assignment_outlined),
            (4, 'Rechercher des développeurs', 'Accédez à la recherche de profils selon les compétences.', Icons.people_outline),
          ]
        : [
            (1, 'Gestion des comptes', 'Accédez à la rubrique de gestion des utilisateurs.', Icons.people_outline),
            (2, 'Gestion des offres', 'Accédez à la rubrique de gestion des annonces.', Icons.work_outline),
            (4, 'Statistiques', 'Consultez l’espace prévu pour les indicateurs de la plateforme.', Icons.bar_chart_outlined),
          ];

    return _pageScrollable([
      Text(
        'ESPACE ${nomDuRole(_session.role).toUpperCase()}',
        style: const TextStyle(
          color: AppColors.violet,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        'Bienvenue, $nom.',
        style: const TextStyle(
          color: AppColors.nuit,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        organisation
            ? 'Pilotez vos recrutements depuis un espace clair et centralisé.'
            : 'Une vue d’ensemble sur les espaces et les activités de la plateforme.',
        style: const TextStyle(
          color: AppColors.secondaire,
          height: 1.5,
        ),
      ),
      const SizedBox(height: 25),
      Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          gradient: AppColors.heroDegrade,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.17),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                organisation
                    ? Icons.business_outlined
                    : Icons.verified_user_outlined,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'VOTRE ESPACE DEVONDECK',
              style: TextStyle(
                color: Color(0xFFF9D7EF),
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              accroche,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: const TextStyle(
                color: Colors.white,
                height: 1.55,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 25),
      const Text(
        'Accès rapides',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppColors.nuit,
        ),
      ),
      const SizedBox(height: 7),
      const Text(
        'Retrouvez les rubriques de votre espace.',
        style: TextStyle(color: AppColors.secondaire),
      ),
      const SizedBox(height: 17),
      LayoutBuilder(
        builder: (context, constraints) {
          final largeur = constraints.maxWidth >= 620
              ? (constraints.maxWidth - 14) / 2
              : constraints.maxWidth;

          return Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              for (var i = 0; i < cards.length; i++)
                SizedBox(
                  width: largeur,
                  child: _carteAcces(
                    numero: i + 1,
                    titre: cards[i].$2,
                    description: cards[i].$3,
                    icone: cards[i].$4,
                    onPressed: () => _ouvrirRubrique(cards[i].$1),
                  ),
                ),
            ],
          );
        },
      ),
    ]);
  }

  Widget _carteAcces({
    required int numero,
    required String titre,
    required String description,
    required IconData icone,
    required VoidCallback onPressed,
  }) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: AppColors.violetClair,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icone, color: AppColors.violet),
              ),
              Text(
                '0$numero',
                style: const TextStyle(
                  color: Color(0xFFD99AC9),
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ],
          ),
          const SizedBox(height: 19),
          Text(
            titre,
            style: const TextStyle(
              color: AppColors.nuit,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(
              color: AppColors.texte,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 19),
          _lien('Ouvrir', onPressed),
        ],
      ),
    );
  }

  Widget _rubriqueSecondaire(String titre, IconData icone) {
    return _pageScrollable([
      Text(
        'ESPACE ${nomDuRole(_session.role).toUpperCase()}',
        style: const TextStyle(
          color: AppColors.violet,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 12),
      Text(
        titre,
        style: const TextStyle(
          color: AppColors.nuit,
          fontSize: 27,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 20),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.violetClair,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                icone,
                color: AppColors.violet,
                size: 27,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              titre,
              style: const TextStyle(
                color: AppColors.nuit,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Cet espace sera complété lors de l’intégration des autres '
              'fonctionnalités de l’équipe.',
              style: TextStyle(
                color: AppColors.secondaire,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            _lien(
              'Retour au tableau de bord',
              () => _ouvrirRubrique(0),
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _lien(String texte, VoidCallback action) {
    return TextButton(
      onPressed: action,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            texte,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward, size: 18),
        ],
      ),
    );
  }
}


