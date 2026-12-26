
import 'package:flutter/material.dart';

import 'package:devondeck_mobile/models/shared/offer.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/services/offer_service.dart';
import 'package:devondeck_mobile/services/recherche_sauvegardee_service.dart';
import 'package:devondeck_mobile/theme/app_theme.dart';
import 'package:devondeck_mobile/screens/shared/offer_details_screen.dart';

/// Page de consultation des offres d'emploi.
///
/// Les visiteurs peuvent consulter les offres sans connexion.
/// La connexion est demandée uniquement pour consulter les détails.
///
/// Cette page peut également être intégrée dans RoleHomeScreen.
/// Dans ce cas, showAppBar = false permet de conserver une seule AppBar.
class OffersScreen extends StatefulWidget {
  final UserSession? session;
  final OfferService? service;

  /// Afficher ou masquer la barre supérieure.
  final bool showAppBar;

  const OffersScreen({
    super.key,
    this.session,
    this.service,
    this.showAppBar = true,
  });

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  late final OfferService _service =
      widget.service ?? OfferService();

  final RechercheSauvegardeeService _rechercheService =
      RechercheSauvegardeeService();

  final TextEditingController _rechercheController =
      TextEditingController();

  List<Offer> _offres = [];

  bool _chargement = true;
  bool _sauvegardeEnCours = false;

  String? _erreur;

  String _terme = '';
  String _typeContrat = 'Tous';
  String _modeTravail = 'Tous';

  @override
  void initState() {
    super.initState();
    _charger();
  }

  @override
  void dispose() {
    _rechercheController.dispose();
    _rechercheService.dispose();
    super.dispose();
  }

  /// Récupération des offres depuis le backend.
  Future<void> _charger() async {
    if (!mounted) return;

    setState(() {
      _chargement = true;
      _erreur = null;
    });

    try {
      final resultat =
          await _service.getAllOffers(widget.session);

      if (!mounted) return;

      setState(() {
        _offres = resultat;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _erreur = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _chargement = false;
        });
      }
    }
  }

  /// Filtrage par mot-clé, contrat et mode de travail.
  List<Offer> get _offresFiltrees {
    return _offres.where((offre) {
      final champs = <String>[
        offre.title,
        offre.company,
        offre.location,
        offre.description,
        offre.details,
        offre.contractType,
        offre.workMode,
        offre.experience,
        ...offre.skills,
        ...offre.missions,
        ...offre.profile,
        ...offre.advantages,
      ];

      final correspondRecherche = _terme.isEmpty ||
          champs.any(
            (champ) =>
                champ.toLowerCase().contains(_terme),
          );

      final correspondContrat = _typeContrat == 'Tous' ||
          offre.contractType.toLowerCase().contains(
                _typeContrat.toLowerCase(),
              );

      final correspondMode = _modeTravail == 'Tous' ||
          offre.workMode.toLowerCase().contains(
                _modeTravail.toLowerCase(),
              );

      return correspondRecherche && correspondContrat &&
          correspondMode;
    }).toList();
  }

  /// Un visiteur doit se connecter avant d'ouvrir les détails.
  void _ouvrirDetails(Offer offre) {
    if (widget.session == null) {
      Navigator.of(context).pushNamed('/login');
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OfferDetailsScreen(
          offerId: offre.id,
          session: widget.session,
          service: _service,
        ),
      ),
    );
  }

  /// Sauvegarde une recherche pour un utilisateur connecté.
  Future<void> _sauvegarderRecherche() async {
    final session = widget.session;

    if (session == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Connectez-vous pour sauvegarder une recherche.',
          ),
        ),
      );
      return;
    }

    final motCle = _rechercheController.text.trim();

    if (motCle.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Saisissez un mot-clé avant de sauvegarder.',
          ),
        ),
      );
      return;
    }

    final nomController = TextEditingController(
      text: 'Recherche $motCle',
    );

    final nom = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sauvegarder la recherche'),
          content: TextField(
            controller: nomController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Nom de la recherche',
              hintText: 'Exemple : Recherche Java',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  nomController.text.trim(),
                );
              },
              child: const Text('Sauvegarder'),
            ),
          ],
        );
      },
    );

    nomController.dispose();

    if (!mounted || nom == null) return;

    if (nom.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez saisir un nom pour la recherche.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _sauvegardeEnCours = true;
    });

    try {
      await _rechercheService.sauvegarder(
        nom: nom.trim(),
        motCle: motCle,
        competence: '',
        session: session,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Recherche sauvegardée avec succès !',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _sauvegardeEnCours = false;
        });
      }
    }
  }

  /// Widget réutilisable pour les filtres.
  Widget _filtre({
    required String label,
    required String valeur,
    required List<String> choix,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: valeur,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      items: choix.map((element) {
        return DropdownMenuItem<String>(
          value: element,
          child: Text(
            element,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  /// Affiche une information sous forme d'étiquette.
  Widget _etiquette(IconData icone, String texte) {
    if (texte.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.lavande,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icone,
            size: 15,
            color: AppColors.violet,
          ),
          const SizedBox(width: 5),
          Text(
            texte,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  /// Carte représentant une offre.
  Widget _carteOffre(Offer offre) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              offre.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.nuit,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              offre.company,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.violet,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _etiquette(
                  Icons.location_on_outlined,
                  offre.location,
                ),
                _etiquette(
                  Icons.work_outline,
                  offre.contractType,
                ),
                _etiquette(
                  Icons.laptop_mac,
                  offre.workMode,
                ),
              ],
            ),
            if (offre.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                offre.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.secondaire,
                  height: 1.4,
                ),
              ),
            ],
            if (offre.salary.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'Salaire : ${offre.salary}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _ouvrirDetails(offre),
                icon: const Icon(Icons.visibility_outlined),
                label: const Text('Voir les détails'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.violet,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final offres = _offresFiltrees;

    return Scaffold(
      backgroundColor: AppColors.lavande,

      // Dans RoleHomeScreen, on masque cette AppBar
      // pour éviter d'avoir deux barres supérieures.
      appBar: widget.showAppBar
          ? AppBar(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.nuit,
              elevation: 0,
              title: const Text(
                'Les offres',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              actions: [
                IconButton(
                  tooltip: 'Actualiser',
                  onPressed: _chargement ? null : _charger,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            )
          : null,

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 24, 18, 30),
            children: [
              const Text(
                'DEVONDECK',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.violet,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Découvrez nos offres d’emploi',
                style: TextStyle(
                  color: AppColors.nuit,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Trouvez l’opportunité qui correspond à vos compétences.',
                style: TextStyle(
                  color: AppColors.secondaire,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),

              // Barre de recherche.
              TextField(
                controller: _rechercheController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText:
                      'Rechercher une offre ou une compétence...',
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.violet,
                  ),
                  suffixIcon: IconButton(
                    tooltip: 'Effacer',
                    onPressed: () {
                      _rechercheController.clear();
                      setState(() {
                        _terme = '';
                      });
                    },
                    icon: const Icon(Icons.close),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (valeur) {
                  setState(() {
                    _terme = valeur.trim().toLowerCase();
                  });
                },
                onSubmitted: (valeur) {
                  setState(() {
                    _terme = valeur.trim().toLowerCase();
                  });
                },
              ),
              const SizedBox(height: 12),

              // Filtres.
              Row(
                children: [
                  Expanded(
                    child: _filtre(
                      label: 'Contrat',
                      valeur: _typeContrat,
                      choix: const [
                        'Tous',
                        'CDI',
                        'CDD',
                        'Stage',
                        'Freelance',
                        'Alternance',
                      ],
                      onChanged: (valeur) {
                        setState(() {
                          _typeContrat = valeur ?? 'Tous';
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _filtre(
                      label: 'Mode',
                      valeur: _modeTravail,
                      choix: const [
                        'Tous',
                        'Présentiel',
                        'Distanciel',
                        'Hybride',
                      ],
                      onChanged: (valeur) {
                        setState(() {
                          _modeTravail = valeur ?? 'Tous';
                        });
                      },
                    ),
                  ),
                ],
              ),

              // La sauvegarde est réservée aux utilisateurs connectés.
              if (widget.session != null) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _sauvegardeEnCours
                      ? null
                      : _sauvegarderRecherche,
                  icon: _sauvegardeEnCours
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.bookmark_border),
                  label: const Text('Sauvegarder ma recherche'),
                ),
              ],
              const SizedBox(height: 22),

              // Chargement.
              if (_chargement)
                const Padding(
                  padding: EdgeInsets.all(35),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )

              // Erreur de récupération.
              else if (_erreur != null)
                Card(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 38,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Impossible de charger les offres.',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _erreur!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _charger,
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                )

              // Aucun résultat.
              else if (offres.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 45,
                        color: AppColors.secondaire,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Aucune offre trouvée.',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Essayez de modifier votre recherche ou vos filtres.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )

              // Liste des résultats.
              else ...[
                Text(
                  '${offres.length} offre(s) trouvée(s)',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.nuit,
                  ),
                ),
                const SizedBox(height: 12),
                ...offres.map(_carteOffre),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
