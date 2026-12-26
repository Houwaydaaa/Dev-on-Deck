import 'package:flutter/material.dart';

import 'package:devondeck_mobile/models/developer/matching_result.dart';
import 'package:devondeck_mobile/models/shared/offer.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/services/matching_service.dart';
import 'package:devondeck_mobile/services/offer_service.dart';
import 'package:devondeck_mobile/theme/app_theme.dart';
import 'package:devondeck_mobile/widgets/app_widgets.dart';
import 'package:devondeck_mobile/widgets/matching_widgets.dart';
import 'package:devondeck_mobile/screens/developer/developpeur_details_screen.dart';

/// US-26 et US-27 : choisir une offre, voir les développeurs classés avec leur pourcentage.
class MatchingScreen extends StatefulWidget {
  final UserSession session;
  final OfferService? offerService;
  final MatchingService? matchingService;

  const MatchingScreen({
    super.key,
    required this.session,
    this.offerService,
    this.matchingService,
  });

  @override
  State<MatchingScreen> createState() => _MatchingScreenState();
}

class _MatchingScreenState extends State<MatchingScreen> {
  late final OfferService _offerService = widget.offerService ?? OfferService();
  late final MatchingService _matchingService =
      widget.matchingService ?? MatchingService();

  List<Offer> _offres = [];
  bool _chargementOffres = true;
  String? _erreurOffres;
  int? _offreId;

  MatchingRanking? _classement;
  bool _chargementClassement = false;
  String? _erreurClassement;

  // Numéro de la dernière demande : une réponse plus ancienne est ignorée.
  int _demande = 0;

  @override
  void initState() {
    super.initState();
    _chargerOffres();
  }

  Future<void> _chargerOffres() async {
    setState(() {
      _chargementOffres = true;
      _erreurOffres = null;
    });

    try {
      final offres = await _offerService.getMyOffers(widget.session);
      if (!mounted) return;
      setState(() {
        _offres = offres;
        _offreId ??= offres.isEmpty ? null : offres.first.id;
      });
      final id = _offreId;
      if (id != null) await _chargerClassement(id);
    } catch (e) {
      if (mounted) setState(() => _erreurOffres = e.toString());
    } finally {
      if (mounted) setState(() => _chargementOffres = false);
    }
  }

  Future<void> _chargerClassement(int offreId) async {
    final demande = ++_demande;
    setState(() {
      _chargementClassement = true;
      _erreurClassement = null;
      _classement = null;
    });

    try {
      final resultat = await _matchingService.obtenirClassement(
        offreId,
        widget.session,
      );
      if (mounted && demande == _demande) {
        setState(() => _classement = resultat);
      }
    } catch (e) {
      if (mounted && demande == _demande) {
        setState(() => _erreurClassement = e.toString());
      }
    } finally {
      if (mounted && demande == _demande) {
        setState(() => _chargementClassement = false);
      }
    }
  }

  void _changerOffre(int? id) {
    if (id == null || id == _offreId) return;
    setState(() => _offreId = id);
    _chargerClassement(id);
  }

  Future<void> _rafraichir() async {
    final id = _offreId;
    if (id == null) {
      await _chargerOffres();
    } else {
      await _chargerClassement(id);
    }
  }

  void _ouvrirAnalyse(MatchingResult developpeur) {
    final offreId = _offreId;
    if (offreId == null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => _AnalyseMatching(
        offreId: offreId,
        developpeur: developpeur,
        session: widget.session,
        service: _matchingService,
      ),
    );
  }

  void _ouvrirProfil(MatchingResult developpeur) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DeveloppeurDetailsScreen(
          developpeurId: developpeur.developpeurId,
          session: widget.session,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: RefreshIndicator(
          onRefresh: _rafraichir,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 24, 18, 28),
            children: [
              const Text(
                'Matching profils et offres',
                style: TextStyle(
                  color: AppColors.nuit,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choisissez une offre : les développeurs sont classés selon les compétences qu’elle demande.',
                style: TextStyle(color: AppColors.secondaire, height: 1.45),
              ),
              const SizedBox(height: 20),
              ..._contenu(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _contenu() {
    if (_chargementOffres) {
      return const [
        Padding(
          padding: EdgeInsets.all(30),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (_erreurOffres != null) {
      return [_carteErreur(_erreurOffres!, _chargerOffres)];
    }

    if (_offres.isEmpty) {
      return const [
        AppCard(
          child: Text(
            'Vous n’avez pas encore publié d’offre. Publiez-en une pour voir les profils qui lui correspondent.',
            style: TextStyle(height: 1.45),
          ),
        ),
      ];
    }

    return [
      _panneauOffre(),
      const SizedBox(height: 18),
      ..._classementWidgets(),
    ];
  }

  Widget _carteErreur(String message, Future<void> Function() reessayer) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: const TextStyle(color: AppColors.erreur)),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: reessayer, child: const Text('Réessayer')),
        ],
      ),
    );
  }

  Widget _panneauOffre() {
    final requises = _classement?.competencesRequises ?? const <String>[];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.heroDegrade,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Offre à analyser',
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            initialValue: _offreId,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            items: _offres
                .map(
                  (offre) => DropdownMenuItem<int>(
                    value: offre.id,
                    child: Text(
                      offre.location.isEmpty
                          ? offre.title
                          : '${offre.title} — ${offre.location}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: _changerOffre,
          ),
          if (requises.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Compétences demandées',
              style: TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: requises
                  .map((c) => MatchingSkillChip(texte: c, surFondSombre: true))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _classementWidgets() {
    if (_chargementClassement) {
      return const [
        Padding(
          padding: EdgeInsets.all(30),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    final erreur = _erreurClassement;
    if (erreur != null) {
      return [
        _carteErreur(erreur, () async {
          final id = _offreId;
          if (id != null) await _chargerClassement(id);
        }),
      ];
    }

    final classement = _classement;
    if (classement == null) return const [];

    if (!classement.evaluable) {
      return [
        AppCard(
          child: Text(
            'L’offre « ${classement.offreTitre} » ne précise aucune compétence : '
            'le matching ne peut pas être calculé. Ajoutez les compétences demandées pour obtenir un classement.',
            style: const TextStyle(height: 1.45),
          ),
        ),
      ];
    }

    if (classement.developpeurs.isEmpty) {
      return const [
        AppCard(
          child: Text(
            'Aucun profil développeur n’est disponible pour le moment.',
          ),
        ),
      ];
    }

    final exAequo = rangsExAequo(classement.developpeurs);

    return [
      Wrap(
        spacing: 28,
        runSpacing: 10,
        children: [
          _chiffre('Profils classés', '${classement.total}'),
          _chiffre('Meilleur score', '${classement.meilleurScore} %'),
          _chiffre('Profils à 80 % ou plus', '${classement.profilsExcellents}'),
        ],
      ),
      const SizedBox(height: 16),
      ...classement.developpeurs.map(
        (dev) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _CarteMatching(
            developpeur: dev,
            exAequo: dev.rang != null && exAequo.contains(dev.rang),
            onAnalyser: () => _ouvrirAnalyse(dev),
            onProfil: () => _ouvrirProfil(dev),
          ),
        ),
      ),
    ];
  }

  Widget _chiffre(String libelle, String valeur) {
    return Container(
      padding: const EdgeInsets.only(left: 12),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: AppColors.corail, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            libelle,
            style: const TextStyle(color: AppColors.secondaire, fontSize: 12),
          ),
          const SizedBox(height: 2),
          Text(
            valeur,
            style: const TextStyle(
              color: AppColors.nuit,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Une carte du classement : rang, identité, score, compétences et actions.
class _CarteMatching extends StatelessWidget {
  final MatchingResult developpeur;
  final bool exAequo;
  final VoidCallback onAnalyser;
  final VoidCallback onProfil;

  const _CarteMatching({
    required this.developpeur,
    required this.exAequo,
    required this.onAnalyser,
    required this.onProfil,
  });

  @override
  Widget build(BuildContext context) {
    final dev = developpeur;
    final premier = dev.rang == 1;
    final podium = dev.rang != null && dev.rang! <= 3;

    final accent = premier
        ? AppColors.corail
        : (podium ? AppColors.violetVif : AppColors.bordure);

    // Un trait de couleur sur le bord gauche met en valeur les meilleurs profils.
    return Stack(
      children: [
        AppCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _badgeRang(dev.rang, premier),
                  const SizedBox(width: 12),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.violet,
                    child: Text(
                      dev.initiales,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dev.nomComplet,
                          style: const TextStyle(
                            color: AppColors.nuit,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          dev.titreProfessionnel.isEmpty
                              ? 'Développeur'
                              : dev.titreProfessionnel,
                          style: const TextStyle(color: AppColors.secondaire),
                        ),
                        if (dev.ville.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 14,
                                color: AppColors.secondaire,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                dev.ville,
                                style: const TextStyle(
                                  color: AppColors.secondaire,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    children: [
                      MatchingGauge(valeur: dev.pourcentage),
                      const SizedBox(height: 4),
                      Text(
                        libelleNiveau(dev.niveau),
                        style: const TextStyle(
                          color: AppColors.secondaire,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (exAequo)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Ex æquo : même pourcentage qu’un autre profil.',
                    style: TextStyle(color: AppColors.secondaire, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 14),
              MatchingBar(valeur: dev.pourcentage),
              const SizedBox(height: 6),
              Text(
                '${dev.competencesCommunes.length} compétence(s) sur ${dev.competencesRequises.length} demandée(s)',
                style: const TextStyle(
                  color: AppColors.secondaire,
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  ...dev.competencesCommunes.map(
                    (c) => MatchingSkillChip(texte: c),
                  ),
                  ...dev.competencesManquantes.map(
                    (c) => MatchingSkillChip(texte: c, possedee: false),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: onAnalyser,
                    icon: const Icon(Icons.insights_outlined),
                    label: const Text('Voir l’analyse'),
                  ),
                  TextButton.icon(
                    onPressed: onProfil,
                    icon: const Icon(Icons.person_outline),
                    label: const Text('Voir le profil'),
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          left: 0,
          top: 18,
          bottom: 18,
          child: SizedBox(
            width: 5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _badgeRang(int? rang, bool premier) {
    return Container(
      constraints: const BoxConstraints(minWidth: 40),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: premier ? AppColors.accentDegrade : null,
        border: premier ? null : Border.all(color: AppColors.bordure, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        rang == null ? '—' : '$rang',
        style: TextStyle(
          color: premier ? Colors.white : AppColors.violet,
          fontWeight: FontWeight.bold,
          fontSize: premier ? 17 : 15,
        ),
      ),
    );
  }
}

/// Analyse détaillée d'un développeur : appelle GET /api/matching (US-26).
class _AnalyseMatching extends StatefulWidget {
  final int offreId;
  final MatchingResult developpeur;
  final UserSession session;
  final MatchingService service;

  const _AnalyseMatching({
    required this.offreId,
    required this.developpeur,
    required this.session,
    required this.service,
  });

  @override
  State<_AnalyseMatching> createState() => _AnalyseMatchingState();
}

class _AnalyseMatchingState extends State<_AnalyseMatching> {
  MatchingResult? _resultat;
  bool _chargement = true;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });

    try {
      final resultat = await widget.service.obtenirMatching(
        widget.offreId,
        widget.developpeur.developpeurId,
        widget.session,
      );
      if (mounted) setState(() => _resultat = resultat);
    } catch (e) {
      if (mounted) setState(() => _erreur = e.toString());
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final resultat = _resultat;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.developpeur.nomComplet,
              style: const TextStyle(
                color: AppColors.nuit,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.developpeur.titreProfessionnel.isEmpty
                  ? 'Développeur'
                  : widget.developpeur.titreProfessionnel,
              style: const TextStyle(color: AppColors.secondaire),
            ),
            const SizedBox(height: 18),
            if (_chargement)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_erreur != null) ...[
              Text(_erreur!, style: const TextStyle(color: AppColors.erreur)),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _charger,
                child: const Text('Réessayer'),
              ),
            ] else if (resultat != null) ...[
              Row(
                children: [
                  MatchingGauge(valeur: resultat.pourcentage, taille: 104),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          libelleNiveau(resultat.niveau),
                          style: const TextStyle(
                            color: AppColors.nuit,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          resultat.explicationCalcul,
                          style: const TextStyle(height: 1.4),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Offre : ${resultat.offreTitre}',
                          style: const TextStyle(
                            color: AppColors.secondaire,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                'Compétences possédées (${resultat.competencesCommunes.length})',
                style: const TextStyle(
                  color: AppColors.nuit,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              if (resultat.competencesCommunes.isEmpty)
                const Text(
                  'Aucune compétence demandée n’est présente dans ce profil.',
                  style: TextStyle(color: AppColors.secondaire),
                )
              else
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: resultat.competencesCommunes
                      .map((c) => MatchingSkillChip(texte: c))
                      .toList(),
                ),
              const SizedBox(height: 18),
              Text(
                'Compétences manquantes (${resultat.competencesManquantes.length})',
                style: const TextStyle(
                  color: AppColors.nuit,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              if (resultat.competencesManquantes.isEmpty)
                const Text(
                  'Le profil couvre toutes les compétences demandées.',
                  style: TextStyle(color: AppColors.secondaire),
                )
              else
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: resultat.competencesManquantes
                      .map((c) => MatchingSkillChip(texte: c, possedee: false))
                      .toList(),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
