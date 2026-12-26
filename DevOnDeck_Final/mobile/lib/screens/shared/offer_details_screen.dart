import 'package:flutter/material.dart';

import 'package:devondeck_mobile/models/shared/offer.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/services/offer_service.dart';
import 'package:devondeck_mobile/services/candidature_service.dart';
import 'package:devondeck_mobile/services/api_exception.dart';
import 'package:devondeck_mobile/theme/app_theme.dart';
import 'package:devondeck_mobile/widgets/app_widgets.dart';

// Écran de détails d'une offre.
// Les visiteurs peuvent consulter les informations sans connexion.
// La candidature reste réservée aux développeurs connectés.
class OfferDetailsScreen extends StatefulWidget {
  final int offerId;
  final UserSession? session;
  final OfferService? service;

  const OfferDetailsScreen({
    super.key,
    required this.offerId,
    this.session,
    this.service,
  });

  @override
  State<OfferDetailsScreen> createState() => _OfferDetailsScreenState();
}

class _OfferDetailsScreenState extends State<OfferDetailsScreen> {
  late final OfferService _service = widget.service ?? OfferService();

  final CandidatureService _candidatureService = CandidatureService();

  Offer? _offre;

  String? _erreur;

  bool _chargement = true;
  bool _envoiEnCours = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  // Charge les détails de l'offre avec ou sans session.
  Future<void> _charger() async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });

    try {
      final offre = await _service.getOfferById(
        widget.offerId,
        widget.session,
      );

      if (!mounted) return;

      setState(() => _offre = offre);
    } catch (e) {
      if (!mounted) return;

      setState(() => _erreur = e.toString());
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  // Permet uniquement aux développeurs connectés de postuler.
  Future<void> _postuler() async {
    if (_envoiEnCours) return;

    final session = widget.session;

    // Vérification de la connexion et du rôle.
    if (session == null || session.role != UserRole.developpeur) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Connectez-vous avec un compte développeur pour postuler.',
          ),
        ),
      );
      return;
    }

    final confirmation = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la candidature'),
        content: const Text(
          'Voulez-vous vraiment postuler à cette offre ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirmation != true || !mounted) return;

    setState(() => _envoiEnCours = true);

    try {
      final resultat = await _candidatureService.postuler(
        offreEmploiId: widget.offerId,
        session: session,
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 45,
          ),
          title: const Text('Candidature envoyée !'),
          content: Text(
            'Votre candidature pour "${resultat['titreOffre'] ?? 'cette offre'}" a été enregistrée avec succès.\n\n'
            'Statut : ${resultat['statut'] ?? 'EN_ATTENTE'}',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Compris'),
            ),
          ],
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.erreur,
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Une erreur inattendue est survenue.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _envoiEnCours = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de l’offre'),
      ),
      body: SafeArea(
        child: _corps(),
      ),
    );
  }

  // Construit le contenu de la page.
  Widget _corps() {
    if (_chargement) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final offre = _offre;

    if (_erreur != null || offre == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _erreur ?? 'Offre introuvable.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.erreur,
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: _charger,
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            18,
            20,
            18,
            28,
          ),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppTag(texte: 'Offre d’emploi'),
                  const SizedBox(height: 12),
                  Text(
                    offre.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.nuit,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    offre.company,
                    style: const TextStyle(
                      color: AppColors.corail,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    offre.location,
                    style: const TextStyle(
                      color: AppColors.secondaire,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (offre.contractType.isNotEmpty)
                        AppTag(texte: offre.contractType),
                      if (offre.workMode.isNotEmpty)
                        AppTag(texte: offre.workMode),
                      if (offre.experience.isNotEmpty)
                        AppTag(texte: offre.experience),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Publié le : ${offre.publishedDate}',
                    style: const TextStyle(
                      color: AppColors.secondaire,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            _texte(
              'À propos de l’entreprise',
              offre.companyDescription,
            ),

            _texte(
              'Description du poste',
              offre.details.isEmpty ? offre.description : offre.details,
            ),

            _liste(
              'Missions principales',
              offre.missions,
            ),

            _liste(
              'Profil recherché',
              offre.profile,
            ),

            _competences(offre.skills),

            _liste(
              'Avantages',
              offre.advantages,
            ),

            // Informations complémentaires et candidature.
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _titre('Informations sur le poste'),

                  _info(
                    'Type de contrat',
                    offre.contractType,
                  ),

                  _info(
                    'Localisation',
                    offre.location,
                  ),

                  _info(
                    'Mode de travail',
                    offre.workMode,
                  ),

                  _info(
                    'Expérience',
                    offre.experience,
                  ),

                  _info(
                    'Durée',
                    offre.duration,
                  ),

                  _info(
                    'Salaire',
                    offre.salary,
                  ),

                  _info(
                    'Date limite',
                    offre.deadline,
                  ),

                  const SizedBox(height: 14),

                  // Le bouton de candidature est réservé
                  // aux développeurs connectés.
                  if (widget.session?.role == UserRole.developpeur)
                    AppPrimaryButton(
                      texte: _envoiEnCours
                          ? 'Envoi en cours...'
                          : 'Postuler à cette offre',
                      onPressed: _envoiEnCours ? null : _postuler,
                    )

                  // Le visiteur peut consulter l'offre,
                  // mais doit se connecter pour postuler.
                  else if (widget.session == null)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Connectez-vous avec un compte développeur pour postuler à cette offre.',
                        style: TextStyle(
                          color: AppColors.secondaire,
                          height: 1.5,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _titre(String texte) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          texte,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.nuit,
          ),
        ),
      );

  Widget _section(String titre, Widget contenu) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _titre(titre),
              contenu,
            ],
          ),
        ),
      );

  Widget _texte(String titre, String texte) => _section(
        titre,
        Text(
          texte,
          style: const TextStyle(height: 1.5),
        ),
      );

  Widget _liste(
    String titre,
    List<String> elements,
  ) =>
      _section(
        titre,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final e in elements)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 3,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(
                        top: 6,
                        right: 10,
                      ),
                      child: Icon(
                        Icons.circle,
                        size: 6,
                        color: AppColors.violet,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        e,
                        style: const TextStyle(
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );

  Widget _competences(List<String> competences) => _section(
        'Compétences requises',
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in competences) AppTag(texte: c),
          ],
        ),
      );

  Widget _info(String label, String valeur) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.secondaire,
              ),
            ),
            Text(
              valeur.isEmpty ? '—' : valeur,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.nuit,
              ),
            ),
          ],
        ),
      );
}
