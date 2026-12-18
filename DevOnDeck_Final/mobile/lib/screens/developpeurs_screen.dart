import 'package:flutter/material.dart';

import '../models/developer_search_profile.dart';
import '../models/user_session.dart';
import '../services/developpeur_recherche_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'developpeur_details_screen.dart';

class DeveloppeursScreen extends StatefulWidget {
  final UserSession session;
  final DeveloppeurRechercheService? service;

  const DeveloppeursScreen({
    super.key,
    required this.session,
    this.service,
  });

  @override
  State<DeveloppeursScreen> createState() => _DeveloppeursScreenState();
}

class _DeveloppeursScreenState extends State<DeveloppeursScreen> {
  late final DeveloppeurRechercheService _service =
      widget.service ?? DeveloppeurRechercheService();

  final TextEditingController _rechercheController = TextEditingController();

  List<DeveloperSearchProfile> _developpeurs = [];
  bool _loading = true;
  String? _error;
  String _recherche = '';
  

  @override
  void initState() {
    super.initState();
    _charger();
  }

  @override
  void dispose() {
    _rechercheController.dispose();
    super.dispose();
  }

  Future<void> _charger() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _service.listerDeveloppeurs(widget.session);
      if (mounted) {
        setState(() => _developpeurs = result);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }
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
      setState(() => _error = e.toString());
    }
  } finally {
    if (mounted) {
      setState(() => _loading = false);
    }
  }
}

  List<DeveloperSearchProfile> get _developpeursFiltres {
    final terme = _recherche.trim().toLowerCase();

    if (terme.isEmpty) return _developpeurs;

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

  @override
  Widget build(BuildContext context) {
    final resultats = _developpeursFiltres;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: RefreshIndicator(
          onRefresh: _charger,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 24, 18, 28),
            children: [
              const Text(
                'ESPACE ORGANISATION',
                style: TextStyle(
                  color: AppColors.violet,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Rechercher des développeurs',
                style: TextStyle(
                  color: AppColors.nuit,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Découvrez les profils et les compétences des développeurs inscrits sur DevOnDeck.',
                style: TextStyle(
                  color: AppColors.secondaire,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _rechercheController,
                 onChanged: (value) {
                   setState(() => _recherche = value);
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
              setState(() => _recherche = '');
            },
            icon: const Icon(Icons.close),
          ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
    ),
  ),
),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                   onPressed: _loading ? null : _rechercher,
                   icon: const Icon(Icons.search),
                   label: const Text('Rechercher'),
                   ),
                   ),
              const SizedBox(height: 12),
              const SizedBox(height: 20),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _error!,
                        style: const TextStyle(color: AppColors.erreur),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _charger,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              else if (_developpeurs.isEmpty)
                const AppCard(
                  child: Text(
                    'Aucun développeur inscrit pour le moment.',
                  ),
                )
              else if (resultats.isEmpty)
                const AppCard(
                  child: Text(
                    'Aucun profil ne correspond à votre recherche.',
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
    );
  }

  Widget _carteDeveloppeur(DeveloperSearchProfile developpeur) {
    final nomComplet =
        '${developpeur.prenom} ${developpeur.nom}'.trim();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: AppColors.violet.withValues(alpha: 0.12),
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
                      nomComplet.isEmpty ? 'Développeur' : nomComplet,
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
          if (developpeur.competencesPrincipales.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: developpeur.competencesPrincipales
                  .map((competence) => AppTag(texte: competence))
                  .toList(),
            ),
          ],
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
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
             onPressed: () {
                Navigator.push(
                context,
                MaterialPageRoute(
                   builder: (_) => DeveloppeurDetailsScreen(
                   developpeurId: developpeur.id,
                   session: widget.session,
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
