
import 'package:flutter/material.dart';

import 'package:devondeck_mobile/models/shared/candidature.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/services/api_exception.dart';
import 'package:devondeck_mobile/services/candidature_service.dart';
import 'package:devondeck_mobile/theme/app_theme.dart';
import 'package:devondeck_mobile/widgets/app_widgets.dart';

class MyApplicationsScreen extends StatefulWidget {
  final UserSession session;

  const MyApplicationsScreen({
    super.key,
    required this.session,
  });

  @override
  State<MyApplicationsScreen> createState() =>
      _MyApplicationsScreenState();
}

class _MyApplicationsScreenState extends State<MyApplicationsScreen> {
  late final CandidatureService _service;

  List<Candidature> _candidatures = [];
  bool _chargement = true;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _service = CandidatureService();
    _chargerCandidatures();
  }

  Future<void> _chargerCandidatures() async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });

    try {
      final result = await _service.mesCandidatures(
        session: widget.session,
      );

      if (!mounted) return;

      setState(() {
        _candidatures = result;
        _chargement = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        _erreur = e.message;
        _chargement = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _erreur = 'Une erreur inattendue est survenue.';
        _chargement = false;
      });
    }
  }

  Color _couleurStatut(String statut) {
    switch (statut.toUpperCase()) {
      case 'ACCEPTEE':
        return Colors.green;
      case 'REFUSEE':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  IconData _iconeStatut(String statut) {
    switch (statut.toUpperCase()) {
      case 'ACCEPTEE':
        return Icons.check_circle_outline;
      case 'REFUSEE':
        return Icons.cancel_outlined;
      default:
        return Icons.hourglass_empty;
    }
  }

  String _formaterDate(DateTime date) {
    final local = date.toLocal();
    final jour = local.day.toString().padLeft(2, '0');
    final mois = local.month.toString().padLeft(2, '0');
    final annee = local.year;
    final heure = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$jour/$mois/$annee à $heure:$minute';
  }

  Widget _carteCandidature(Candidature candidature) {
    final couleur = _couleurStatut(candidature.statut);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.violetClair,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.work_outline,
                  color: AppColors.violet,
                  size: 25,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  candidature.titreOffre,
                  style: const TextStyle(
                    color: AppColors.nuit,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 17,
                color: AppColors.secondaire,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Envoyée le ${_formaterDate(candidature.dateCandidature)}',
                  style: const TextStyle(
                    color: AppColors.secondaire,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Icon(
                _iconeStatut(candidature.statut),
                color: couleur,
                size: 19,
              ),
              const SizedBox(width: 8),
              Text(
                candidature.statutLisible,
                style: TextStyle(
                  color: couleur,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _contenu() {
    if (_chargement) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.violet,
        ),
      );
    }

    if (_erreur != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 55,
                color: AppColors.secondaire,
              ),
              const SizedBox(height: 15),
              Text(
                _erreur!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.texte),
              ),
              const SizedBox(height: 15),
              AppPrimaryButton(
                texte: 'Réessayer',
                icone: Icons.refresh,
                onPressed: _chargerCandidatures,
              ),
            ],
          ),
        ),
      );
    }

    if (_candidatures.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.assignment_outlined,
                size: 65,
                color: AppColors.violet,
              ),
              const SizedBox(height: 15),
              const Text(
                'Aucune candidature pour le moment',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.nuit,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Vos candidatures apparaîtront ici après avoir postulé à une offre.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.secondaire),
              ),
              const SizedBox(height: 18),
              AppPrimaryButton(
                texte: 'Actualiser',
                icone: Icons.refresh,
                onPressed: _chargerCandidatures,
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.violet,
      onRefresh: _chargerCandidatures,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
        children: [
          Text(
            '${_candidatures.length} candidature(s)',
            style: const TextStyle(
              color: AppColors.violet,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 15),
          for (final candidature in _candidatures) ...[
            _carteCandidature(candidature),
            const SizedBox(height: 13),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Mes candidatures',
                  style: TextStyle(
                    color: AppColors.nuit,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: _chargement ? null : _chargerCandidatures,
                icon: const Icon(Icons.refresh),
                tooltip: 'Actualiser',
              ),
            ],
          ),
        ),
        Expanded(child: _contenu()),
      ],
    );
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}
