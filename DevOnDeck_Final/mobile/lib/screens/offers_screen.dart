import 'package:flutter/material.dart';

import '../models/offer.dart';
import '../models/user_session.dart';
import '../services/offer_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'offer_details_screen.dart';

// Rubrique « Rechercher des offres » de l'espace développeur (contenu de RoleHomeScreen).
class OffersScreen extends StatefulWidget {
  final UserSession session;
  final OfferService? service;

  const OffersScreen({super.key, required this.session, this.service});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  late final OfferService _service = widget.service ?? OfferService();
  final TextEditingController _recherche = TextEditingController();

  List<Offer> _offres = [];
  bool _chargement = true;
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
    _recherche.dispose();
    super.dispose();
  }

  Future<void> _charger() async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });
    try {
      final offres = await _service.getAllOffers(widget.session);
      if (!mounted) return;
      setState(() => _offres = offres);
    } catch (e) {
      if (!mounted) return;
      setState(() => _erreur = e.toString());
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  List<Offer> get _filtrees {
    if (_terme.isEmpty) return _offres;
    return _offres.where((o) {
      final champs = [
        o.title,
        o.company,
        o.contractType,
        o.location,
        o.description,
        o.workMode,
        o.experience,
        ...o.skills,
        ...o.missions,
        ...o.profile,
        ...o.advantages,
      ];
      final correspondRecherche = _terme.isEmpty ||
          champs.any((c) => c.toLowerCase().contains(_terme));
      final correspondContrat = _typeContrat == 'Tous' ||
          o.contractType.toLowerCase() == _typeContrat.toLowerCase();
      final correspondMode = _modeTravail == 'Tous' ||
          o.workMode.toLowerCase() == _modeTravail.toLowerCase();
      return correspondRecherche && correspondContrat && correspondMode;
    }).toList();
  }

  void _ouvrir(Offer offre) {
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

  @override
  Widget build(BuildContext context) {
    final offres = _filtrees;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 26, 18, 28),
          children: [
            const Text('DEVONDECK', style: TextStyle(
              fontSize: 12, color: AppColors.violet, fontWeight: FontWeight.bold,
            )),
            const SizedBox(height: 10),
            const Text('Découvrez nos offres d’emploi', style: TextStyle(
              color: AppColors.nuit, fontSize: 26, fontWeight: FontWeight.bold,
            )),
            const SizedBox(height: 10),
            const Text(
              'Trouvez l’opportunité qui correspond à vos compétences.',
              style: TextStyle(color: AppColors.secondaire, height: 1.5),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _recherche,
              textInputAction: TextInputAction.search,
              decoration: AppChamp.decoration(
                'Rechercher une offre ou une compétence...',
                suffix: IconButton(
                  icon: const Icon(Icons.search, color: AppColors.violet),
                  onPressed: () => setState(
                    () => _terme = _recherche.text.trim().toLowerCase(),
                  ),
                ),
              ),
              onChanged: (valeur) =>
                  setState(() => _terme = valeur.trim().toLowerCase()),
              onSubmitted: (valeur) =>
                  setState(() => _terme = valeur.trim().toLowerCase()),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _typeContrat,
                    decoration: const InputDecoration(labelText: 'Contrat'),
                    items: const ['Tous', 'CDI', 'CDD', 'Stage', 'Freelance', 'Alternance']
                        .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                    onChanged: (v) => setState(() => _typeContrat = v ?? 'Tous'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _modeTravail,
                    decoration: const InputDecoration(labelText: 'Mode'),
                    items: const ['Tous', 'Présentiel', 'Distanciel', 'Hybride']
                        .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                    onChanged: (v) => setState(() => _modeTravail = v ?? 'Tous'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (_chargement)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_erreur != null)
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_erreur!, style: const TextStyle(color: AppColors.erreur)),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _charger,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              )
            else if (_offres.isEmpty)
              const AppCard(child: Text('Aucune offre disponible pour le moment.'))
            else if (offres.isEmpty)
              const AppCard(
                child: Text('Aucune offre ne correspond à votre recherche.'),
              )
            else
              for (final offre in offres) ...[
                _carte(offre),
                const SizedBox(height: 14),
              ],
          ],
        ),
      ),
    );
  }

  Widget _carte(Offer offre) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(offre.title, style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.nuit,
                )),
              ),
              const SizedBox(width: 10),
              AppTag(texte: offre.contractType),
            ],
          ),
          const SizedBox(height: 6),
          Text(offre.company, style: const TextStyle(
            color: AppColors.corail, fontWeight: FontWeight.w700,
          )),
          const SizedBox(height: 6),
          Text(
            offre.workMode.isEmpty
                ? offre.location
                : '${offre.location} · ${offre.workMode}',
            style: const TextStyle(color: AppColors.secondaire),
          ),
          const SizedBox(height: 10),
          Text(offre.description, style: const TextStyle(height: 1.4)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final c in offre.skills) AppTag(texte: c)],
          ),
          const SizedBox(height: 16),
          AppPrimaryButton(
            texte: 'Voir les détails',
            icone: Icons.arrow_forward,
            onPressed: () => _ouvrir(offre),
          ),
        ],
      ),
    );
  }
}
