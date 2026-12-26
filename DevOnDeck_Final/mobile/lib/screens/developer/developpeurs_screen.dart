
import 'package:flutter/material.dart';

import 'package:devondeck_mobile/models/developer/developer_search_profile.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/services/developpeur_recherche_service.dart';
import 'package:devondeck_mobile/theme/app_theme.dart';
import 'package:devondeck_mobile/widgets/app_widgets.dart';
import 'package:devondeck_mobile/screens/developer/developpeur_details_screen.dart';

/// Écran permettant de consulter et rechercher les développeurs.
/// La liste est publique, mais les détails nécessitent une connexion.
class DeveloppeursScreen extends StatefulWidget {
  final UserSession? session;
  final DeveloppeurRechercheService? service;

  const DeveloppeursScreen({
    super.key,
    this.session,
    this.service,
  });

  @override
  State<DeveloppeursScreen> createState() => _DeveloppeursScreenState();
}

class _DeveloppeursScreenState extends State<DeveloppeursScreen> {
  // Service permettant de récupérer et rechercher les développeurs.
  late final DeveloppeurRechercheService _service =
      widget.service ?? DeveloppeurRechercheService();

  // Contrôleur de la barre de recherche.
  final TextEditingController _rechercheController =
      TextEditingController();

  // Liste des développeurs récupérés depuis le backend.
  List<DeveloperSearchProfile> _developpeurs = [];

  bool _loading = true;
  String? _error;
  String _recherche = '';

  @override
  void initState() {
    super.initState();

    // Charger automatiquement les développeurs à l'ouverture.
    _charger();
  }

  @override
  void dispose() {
    _rechercheController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // CHARGEMENT DES DÉVELOPPEURS
  // ------------------------------------------------------------

  /// Charge la liste publique des développeurs.
  Future<void> _charger() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _service.listerDeveloppeurs(
        widget.session,
      );

      if (mounted) {
        setState(() {
          _developpeurs = result;
          _recherche = '';
          _rechercheController.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // ------------------------------------------------------------
  // RECHERCHE PAR COMPÉTENCES
  // ------------------------------------------------------------

  /// Recherche les développeurs selon leurs compétences.
  Future<void> _rechercher() async {
    final terme = _rechercheController.text.trim();

    if (terme.isEmpty) {
      await _charger();
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _service.rechercherParCompetences(
        terme,
        widget.session,
      );

      if (mounted) {
        setState(() {
          _developpeurs = result;
          _recherche = terme;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // ------------------------------------------------------------
  // FILTRAGE LOCAL DES RÉSULTATS
  // ------------------------------------------------------------

  /// Filtre les résultats selon le nom, la ville, le titre
  /// professionnel ou les compétences.
  List<DeveloperSearchProfile> get _developpeursFiltres {
    final terme = _recherche.trim().toLowerCase();

    if (terme.isEmpty) {
      return _developpeurs;
    }

    return _developpeurs.where((developpeur) {
      final contenu = [
        developpeur.prenom,
        developpeur.nom,
        developpeur.titreProfessionnel,
        developpeur.ville,
        ...developpeur.competencesPrincipales,
        ...developpeur.competencesSupplementaires,
      ].join(' ').toLowerCase();

      return contenu.contains(terme);
    }).toList();
  }

  // ------------------------------------------------------------
  // CONSTRUCTION DE L'ÉCRAN
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final resultats = _developpeursFiltres;

    return Scaffold(
      // Scaffold fournit le contexte Material nécessaire
      // au TextField, aux boutons et aux autres composants.
      backgroundColor: AppColors.lavande,

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.nuit,
        elevation: 0,
        title: const Text(
          'Découvrir les talents',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: RefreshIndicator(
            onRefresh: _charger,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 24, 18, 28),
              children: [
                const Text(
                  'COMMUNAUTÉ DEVONDECK',
                  style: TextStyle(
                    color: AppColors.violet,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 9),

                const Text(
                  'Explorer les développeurs',
                  style: TextStyle(
                    color: AppColors.nuit,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Découvrez les profils et les compétences des '
                  'développeurs inscrits sur DevOnDeck.',
                  style: TextStyle(
                    color: AppColors.secondaire,
                    height: 1.45,
                  ),
                ),

                const SizedBox(height: 20),

                // Barre de recherche.
                TextField(
                  controller: _rechercheController,
                  onChanged: (value) {
                    setState(() {
                      _recherche = value;
                    });
                  },
                  onSubmitted: (_) => _rechercher(),
                  decoration: InputDecoration(
                    hintText: 'Nom, prénom, ville ou compétence...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _recherche.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Effacer',
                            onPressed: () {
                              _rechercheController.clear();

                              setState(() {
                                _recherche = '';
                              });
                            },
                            icon: const Icon(Icons.close),
                          ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.bordure,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.violet,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _rechercher,
                    icon: const Icon(Icons.search),
                    label: const Text('Rechercher'),
                  ),
                ),

                const SizedBox(height: 20),

                // ------------------------------------------------
                // AFFICHAGE DU CHARGEMENT, DES ERREURS ET DES RÉSULTATS
                // ------------------------------------------------

                if (_loading)
                  const Padding(
                    padding: EdgeInsets.all(30),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )

                else if (_error != null)
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AppColors.erreur,
                          size: 30,
                        ),

                        const SizedBox(height: 10),

                        const Text(
                          'Impossible de charger les développeurs.',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.erreur,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          _error!,
                          style: const TextStyle(
                            color: AppColors.secondaire,
                          ),
                        ),

                        const SizedBox(height: 12),

                        OutlinedButton.icon(
                          onPressed: _charger,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  )

                else if (_developpeurs.isEmpty)
                  const AppCard(
                    child: Column(
                      children: [
                        Icon(
                          Icons.people_outline_rounded,
                          size: 42,
                          color: AppColors.secondaire,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Aucun développeur inscrit pour le moment.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )

                else if (resultats.isEmpty)
                  const AppCard(
                    child: Text(
                      'Aucun profil ne correspond à votre recherche.',
                      textAlign: TextAlign.center,
                    ),
                  )

                else ...[
                  Text(
                    '${resultats.length} développeur(s)',
                    style: const TextStyle(
                      color: AppColors.secondaire,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  for (final developpeur in resultats) ...[
                    _carteDeveloppeur(developpeur),
                    const SizedBox(height: 13),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // CARTE D'UN DÉVELOPPEUR
  // ------------------------------------------------------------

  /// Construit la carte d'un développeur.
  Widget _carteDeveloppeur(
    DeveloperSearchProfile developpeur,
  ) {
    final nomComplet =
        '${developpeur.prenom} ${developpeur.nom}'.trim();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Informations principales du développeur.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor:
                    AppColors.violet.withValues(alpha: 0.12),
                child: Text(
                  developpeur.prenom.isNotEmpty
                      ? developpeur.prenom[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: AppColors.violet,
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
                      nomComplet.isEmpty
                          ? 'Développeur'
                          : nomComplet,
                      style: const TextStyle(
                        color: AppColors.nuit,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    if (developpeur.titreProfessionnel.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        developpeur.titreProfessionnel,
                        style: const TextStyle(
                          color: AppColors.secondaire,
                        ),
                      ),
                    ],

                    if (developpeur.ville.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 15,
                            color: AppColors.secondaire,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            developpeur.ville,
                            style: const TextStyle(
                              color: AppColors.secondaire,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          // Compétences principales du développeur.
          if (developpeur.competencesPrincipales.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: developpeur.competencesPrincipales
                  .map(
                    (competence) => AppTag(
                      texte: competence,
                    ),
                  )
                  .toList(),
            ),
          ],

          // Aperçu de la biographie.
          if ((developpeur.bio ?? '').isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              developpeur.bio!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(height: 1.4),
            ),
          ],

          const SizedBox(height: 14),

          // Bouton d'accès au profil détaillé.
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                // Récupérer la session dans une variable locale.
                final session = widget.session;

                // Si le visiteur n'est pas connecté,
                // le rediriger vers la page de connexion.
                if (session == null) {
                  Navigator.of(context).pushNamed('/login');
                  return;
                }

                // Si l'utilisateur est connecté,
                // ouvrir le profil détaillé.
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DeveloppeurDetailsScreen(
                      developpeurId: developpeur.id,
                      session: session,
                      service: _service,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.person_outline),
              label: const Text('Voir le profil'),
            ),
          ),
        ],
      ),
    );
  }
}
