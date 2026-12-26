
import 'package:flutter/material.dart';

import 'package:devondeck_mobile/models/shared/offer.dart';
import 'package:devondeck_mobile/models/organization/offer_dashboard.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/services/offer_service.dart';
import 'package:devondeck_mobile/theme/app_theme.dart';
import 'package:devondeck_mobile/widgets/app_widgets.dart';
import '../shared/offer_details_screen.dart';
import 'package:devondeck_mobile/screens/organization/offer_form_screen.dart';

/// Liste et gestion des offres publiées par l'organisation connectée.
class MyOffersScreen extends StatefulWidget {
  final UserSession session;
  final OfferService? service;

  const MyOffersScreen({
    super.key,
    required this.session,
    this.service,
  });

  @override
  State<MyOffersScreen> createState() => _MyOffersScreenState();
}

class _MyOffersScreenState extends State<MyOffersScreen> {
  late final OfferService _service = widget.service ?? OfferService();

  List<OfferDashboard> _offers = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final offers = await _service.getMyOffersDashboard(widget.session);

      if (mounted) {
        setState(() => _offers = offers);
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

  Future<void> _create() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => OfferFormScreen(
          session: widget.session,
          service: _service,
        ),
      ),
    );

    if (result == true) _load();
  }

  Future<void> _edit(Offer offer) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => OfferFormScreen(
          session: widget.session,
          service: _service,
          offer: offer,
        ),
      ),
    );

    if (result == true) _load();
  }

  Future<void> _delete(Offer offer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cette offre ?'),
        content: Text(
          'L’offre « ${offer.title} » sera définitivement supprimée.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.erreur,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _service.deleteOffer(offer.id, widget.session);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Offre supprimée avec succès.'),
        ),
      );

      _load();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  void _details(Offer offer) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OfferDetailsScreen(
          offerId: offer.id,
          session: widget.session,
          service: _service,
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
                'Mes offres',
                style: TextStyle(
                  color: AppColors.nuit,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Consultez, modifiez ou supprimez les annonces publiées par votre organisation.',
                style: TextStyle(
                  color: AppColors.secondaire,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              AppPrimaryButton(
                texte: 'Publier une nouvelle offre',
                icone: Icons.add,
                onPressed: _create,
              ),
              const SizedBox(height: 20),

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
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: AppColors.erreur,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _load,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              else if (_offers.isEmpty)
                const AppCard(
                  child: Text(
                    'Vous n’avez publié aucune offre pour le moment.',
                  ),
                )
              else ...[
                Text(
                  '${_offers.length} offre(s)',
                  style: const TextStyle(
                    color: AppColors.secondaire,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),

                for (final item in _offers) ...[
                  _offerCard(item),
                  const SizedBox(height: 13),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _offerCard(OfferDashboard item) {
    final Offer offer = item.offre;
    final int nombreCandidatures = item.nombreCandidatures;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  offer.title,
                  style: const TextStyle(
                    color: AppColors.nuit,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AppTag(
                texte: offer.status.isEmpty ? 'Offre' : offer.status,
              ),
            ],
          ),
          const SizedBox(height: 7),

          Text(
            offer.location,
            style: const TextStyle(
              color: AppColors.secondaire,
            ),
          ),
          const SizedBox(height: 8),

          Text(
            offer.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(height: 1.4),
          ),
          const SizedBox(height: 14),

          // Nombre réel de candidatures récupéré depuis l'API.
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: AppColors.violet.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.people_alt_outlined,
                  color: AppColors.violet,
                  size: 20,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    '$nombreCandidatures candidature(s) reçue(s)',
                    style: const TextStyle(
                      color: AppColors.nuit,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _details(offer),
                icon: const Icon(
                  Icons.visibility_outlined,
                  size: 17,
                ),
                label: const Text('Détails'),
              ),
              OutlinedButton.icon(
                onPressed: () => _edit(offer),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 17,
                ),
                label: const Text('Modifier'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.erreur,
                ),
                onPressed: () => _delete(offer),
                icon: const Icon(
                  Icons.delete_outline,
                  size: 17,
                ),
                label: const Text('Supprimer'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
