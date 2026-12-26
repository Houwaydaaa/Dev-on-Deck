
import 'package:flutter/material.dart';

import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/models/shared/offer.dart';
import 'package:devondeck_mobile/models/developer/recherche_sauvegardee.dart';
import 'package:devondeck_mobile/services/recherche_sauvegardee_service.dart';
import 'package:devondeck_mobile/theme/app_theme.dart';
import 'package:devondeck_mobile/widgets/app_widgets.dart';
import '../shared/offer_details_screen.dart';

class SavedSearchesScreen extends StatefulWidget {
  final UserSession session;

  const SavedSearchesScreen({
    super.key,
    required this.session,
  });

  @override
  State<SavedSearchesScreen> createState() =>
      _SavedSearchesScreenState();
}

class _SavedSearchesScreenState extends State<SavedSearchesScreen> {
  final RechercheSauvegardeeService _service =
      RechercheSauvegardeeService();

  List<RechercheSauvegardee> _recherches = [];
  List<Offer> _offres = [];

  bool _chargement = true;
  bool _chargementRelance = false;
  int? _rechercheActive;
  int? _actionEnCours;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _chargerRecherches();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  Future<void> _chargerRecherches() async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });

    try {
      final resultat = await _service.lister(widget.session);

      if (!mounted) return;

      setState(() {
        _recherches = resultat;
        _chargement = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _erreur = e.toString();
        _chargement = false;
      });
    }
  }

  Future<void> _relancer(RechercheSauvegardee recherche) async {
    setState(() {
      _chargementRelance = true;
      _rechercheActive = recherche.id;
      _offres = [];
      _erreur = null;
    });

    try {
      final resultat = await _service.relancer(
        recherche.id,
        widget.session,
      );

      if (!mounted) return;

      setState(() {
        _offres = resultat;
        _chargementRelance = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _erreur = e.toString();
        _chargementRelance = false;
      });
    }
  }

  Future<void> _supprimer(RechercheSauvegardee recherche) async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la recherche'),
        content: Text(
          'Voulez-vous vraiment supprimer "${recherche.nom}" ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmation != true || !mounted) return;

    setState(() {
      _actionEnCours = recherche.id;
    });

    try {
      await _service.supprimer(recherche.id, widget.session);

      if (!mounted) return;

      setState(() {
        _recherches.removeWhere((r) => r.id == recherche.id);

        if (_rechercheActive == recherche.id) {
          _rechercheActive = null;
          _offres = [];
        }

        _actionEnCours = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recherche supprimée avec succès.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _actionEnCours = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  void _ouvrirDetails(Offer offre) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OfferDetailsScreen(
          offerId: offre.id,
          session: widget.session,
        ),
      ),
    );
  }

  Widget _carteRecherche(RechercheSauvegardee recherche) {
    final enCours = _actionEnCours == recherche.id;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            recherche.nom,
            style: const TextStyle(
              color: AppColors.nuit,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _information(
            Icons.search,
            'Mot-clé',
            recherche.motCle.isEmpty
                ? 'Tous les mots-clés'
                : recherche.motCle,
          ),
          const SizedBox(height: 8),
          _information(
            Icons.code,
            'Compétence',
            recherche.competence.isEmpty
                ? 'Toutes les compétences'
                : recherche.competence,
          ),
          const SizedBox(height: 8),
          _information(
            Icons.calendar_today_outlined,
            'Créée le',
            recherche.dateCreation.isEmpty
                ? 'Date indisponible'
                : recherche.dateCreation,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: enCours || _chargementRelance
                    ? null
                    : () => _relancer(recherche),
                icon: const Icon(Icons.refresh),
                label: const Text('Relancer'),
              ),
              OutlinedButton.icon(
                onPressed: enCours
                    ? null
                    : () => _supprimer(recherche),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Supprimer'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                ),
              ),
            ],
          ),
          if (enCours)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: LinearProgressIndicator(),
            ),
        ],
      ),
    );
  }

  Widget _information(
    IconData icone,
    String titre,
    String valeur,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icone,
          size: 18,
          color: AppColors.violet,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$titre : $valeur',
            style: const TextStyle(
              color: AppColors.secondaire,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _resultats() {
    if (_rechercheActive == null) {
      return const SizedBox.shrink();
    }

    if (_chargementRelance) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(),
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Résultats de la recherche',
            style: TextStyle(
              color: AppColors.nuit,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (_offres.isEmpty)
            const Text(
              'Aucune offre correspondante trouvée.',
              style: TextStyle(color: AppColors.secondaire),
            )
          else
            ..._offres.map(
              (offre) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEDE5FA),
                    child: Icon(
                      Icons.work_outline,
                      color: AppColors.violet,
                    ),
                  ),
                  title: Text(
                    offre.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.nuit,
                    ),
                  ),
                  subtitle: Text(
                    '${offre.company} • ${offre.location}',
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: AppColors.violet,
                  ),
                  onTap: () => _ouvrirDetails(offre),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _chargerRecherches,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'MES RECHERCHES SAUVEGARDÉES',
            style: TextStyle(
              color: AppColors.violet,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Retrouvez vos recherches et relancez-les facilement.',
            style: TextStyle(
              color: AppColors.nuit,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          if (_chargement)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_erreur != null && _recherches.isEmpty)
            AppCard(
              child: Column(
                children: [
                  Text(
                    _erreur!,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _chargerRecherches,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            )
          else if (_recherches.isEmpty)
            const AppCard(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Vous n’avez aucune recherche sauvegardée.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            )
          else ...[
            Text(
              '${_recherches.length} recherche(s) sauvegardée(s)',
              style: const TextStyle(
                color: AppColors.secondaire,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ..._recherches.map(_carteRecherche),
          ],
          if (_erreur != null && _recherches.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                _erreur!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          const SizedBox(height: 16),
          _resultats(),
        ],
      ),
    );
  }
}
