
import 'package:flutter/material.dart';

import 'package:devondeck_mobile/models/organization/candidature_recue.dart';
import 'package:devondeck_mobile/models/shared/offer.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/services/candidature_service.dart';
import 'package:devondeck_mobile/services/offer_service.dart';
import 'package:devondeck_mobile/services/api_exception.dart';
import 'package:devondeck_mobile/theme/app_theme.dart';
import 'package:devondeck_mobile/widgets/app_widgets.dart';

class ReceivedApplicationsScreen extends StatefulWidget {
  final UserSession session;

  const ReceivedApplicationsScreen({
    super.key,
    required this.session,
  });

  @override
  State<ReceivedApplicationsScreen> createState() =>
      _ReceivedApplicationsScreenState();
}

class _ReceivedApplicationsScreenState
    extends State<ReceivedApplicationsScreen> {
  final OfferService _offerService = OfferService();
  final CandidatureService _candidatureService = CandidatureService();

  List<CandidatureRecue> _candidatures = [];
  bool _loading = true;
  String? _error;
  int? _miseAJourId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final List<Offer> offres =
          await _offerService.getMyOffers(widget.session);

      final Map<int, String> offresMap = {
        for (final offre in offres) offre.id: offre.title,
      };

      final candidatures =
          await _candidatureService.candidaturesRecues(
        session: widget.session,
        offres: offresMap,
      );

      if (mounted) {
        setState(() => _candidatures = candidatures);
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

  Future<void> _modifierStatut(
    CandidatureRecue candidature,
    String statut,
  ) async {
    final bool accepter = statut == 'ACCEPTEE';

    final confirmation = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(accepter
            ? 'Accepter cette candidature ?'
            : 'Refuser cette candidature ?'),
        content: Text(
          accepter
              ? 'Voulez-vous accepter la candidature de '
                  '${candidature.profil.prenom} ${candidature.profil.nom} ?'
              : 'Voulez-vous refuser la candidature de '
                  '${candidature.profil.prenom} ${candidature.profil.nom} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(accepter ? 'Accepter' : 'Refuser'),
          ),
        ],
      ),
    );

    if (confirmation != true || !mounted) return;

    setState(() => _miseAJourId = candidature.id);

    try {
      await _candidatureService.modifierStatut(
        candidatureId: candidature.id,
        statut: statut,
        session: widget.session,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            accepter
                ? 'Candidature acceptée avec succès.'
                : 'Candidature refusée avec succès.',
          ),
          backgroundColor: accepter
              ? Colors.green
              : AppColors.erreur,
        ),
      );

      await _load();
    } on ApiException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.erreur,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Une erreur est survenue : $e'),
          backgroundColor: AppColors.erreur,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _miseAJourId = null);
      }
    }
  }

  @override
  void dispose() {
    _candidatureService.dispose();
    super.dispose();
  }

  Color _statusColor(String statut) {
    switch (statut.toUpperCase()) {
      case 'ACCEPTEE':
        return Colors.green;
      case 'REFUSEE':
        return AppColors.erreur;
      default:
        return AppColors.violet;
    }
  }

  Widget _card(CandidatureRecue candidature) {
    final profil = candidature.profil;
    final enAttente = candidature.statut.toUpperCase() == 'EN_ATTENTE';
    final enCours = _miseAJourId == candidature.id;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            candidature.titreOffre,
            style: const TextStyle(
              color: AppColors.violet,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${profil.prenom} ${profil.nom}',
            style: const TextStyle(
              color: AppColors.nuit,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (profil.titreProfessionnel.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(profil.titreProfessionnel),
          ],
          if (profil.ville.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              profil.ville,
              style: const TextStyle(color: AppColors.secondaire),
            ),
          ],
          const SizedBox(height: 12),
          if (profil.competencesPrincipales.isNotEmpty)
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: profil.competencesPrincipales
                  .map((competence) => Chip(label: Text(competence)))
                  .toList(),
            ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                candidature.statutLisible,
                style: TextStyle(
                  color: _statusColor(candidature.statut),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${candidature.dateCandidature.day.toString().padLeft(2, '0')}/'
                '${candidature.dateCandidature.month.toString().padLeft(2, '0')}/'
                '${candidature.dateCandidature.year}',
                style: const TextStyle(
                  color: AppColors.secondaire,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          if (enAttente) ...[
            const SizedBox(height: 17),
            if (enCours)
              const Center(
                child: CircularProgressIndicator(),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _modifierStatut(
                        candidature,
                        'REFUSEE',
                      ),
                      icon: const Icon(Icons.close),
                      label: const Text('Refuser'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.erreur,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _modifierStatut(
                        candidature,
                        'ACCEPTEE',
                      ),
                      icon: const Icon(Icons.check),
                      label: const Text('Accepter'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: RefreshIndicator(
          onRefresh: _load,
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
                'Candidatures reçues',
                style: TextStyle(
                  color: AppColors.nuit,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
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
                        onPressed: _load,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              else if (_candidatures.isEmpty)
                const AppCard(
                  child: Text(
                    'Aucune candidature reçue pour le moment.',
                  ),
                )
              else ...[
                Text(
                  '${_candidatures.length} candidature(s) reçue(s)',
                  style: const TextStyle(
                    color: AppColors.secondaire,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                for (final candidature in _candidatures) ...[
                  _card(candidature),
                  const SizedBox(height: 13),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

