
import 'package:flutter/material.dart';

import 'package:devondeck_mobile/config/api_config.dart';
import 'package:devondeck_mobile/models/developer/developer_search_profile.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/services/developpeur_recherche_service.dart';
import 'package:devondeck_mobile/theme/app_theme.dart';
import 'package:devondeck_mobile/widgets/app_widgets.dart';
import 'package:devondeck_mobile/services/notification_service.dart';

import '../shared/messages_screen.dart';

class DeveloppeurDetailsScreen extends StatefulWidget {
  final int developpeurId;
  final UserSession session;
  final DeveloppeurRechercheService? service;

  const DeveloppeurDetailsScreen({
    super.key,
    required this.developpeurId,
    required this.session,
    this.service,
  });

  @override
  State<DeveloppeurDetailsScreen> createState() =>
      _DeveloppeurDetailsScreenState();
}

class _DeveloppeurDetailsScreenState extends State<DeveloppeurDetailsScreen> {
  late final DeveloppeurRechercheService _service =
      widget.service ?? DeveloppeurRechercheService();

  DeveloperSearchProfile? _developpeur;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  // Charger les informations du développeur depuis le backend.
  Future<void> _charger() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final resultat = await _service.obtenirDeveloppeur(
        widget.developpeurId,
        widget.session,
      );

      if (mounted) {
        setState(() => _developpeur = resultat);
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

  // Transformer une date en mois et année.
  String _formaterDate(DateTime? date) {
    if (date == null) return '';

    const mois = [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre',
    ];

    return '${mois[date.month - 1]} ${date.year}';
  }

  // Construire l'URL complète de la photo du développeur.
  ImageProvider<Object>? _photoImage(String? photoUrl) {
    if (photoUrl == null || photoUrl.trim().isEmpty) {
      return null;
    }

    try {
      final uri = Uri.parse(photoUrl.trim());

      // Si le backend retourne une URL complète, on la conserve.
      if (uri.hasScheme) {
        return NetworkImage(uri.toString());
      }

      // Si le backend retourne un chemin relatif, on ajoute l'adresse API.
      final baseUri = Uri.parse(ApiConfig.baseUrl);
      final imageUri = baseUri.resolve(
        photoUrl.startsWith('/') ? photoUrl : '/$photoUrl',
      );

      return NetworkImage(imageUri.toString());
    } catch (_) {
      return null;
    }
  }

  // Afficher une section avec son titre et son contenu.
  Widget _section(String titre, Widget contenu) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titre,
            style: const TextStyle(
              color: AppColors.nuit,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          contenu,
        ],
      ),
    );
  }

  // Afficher une valeur ou un message si elle est absente.
  Widget _texteOuIndisponible(String? valeur) {
    if (valeur == null || valeur.trim().isEmpty) {
      return const Text(
        'Non renseigné.',
        style: TextStyle(color: AppColors.secondaire),
      );
    }

    return Text(
      valeur,
      style: const TextStyle(height: 1.5),
    );
  }

  // Afficher les compétences sous forme de tags.
  Widget _competences(List<String> competences) {
    if (competences.isEmpty) {
      return const Text(
        'Aucune compétence renseignée.',
        style: TextStyle(color: AppColors.secondaire),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: competences
          .map((competence) => AppTag(texte: competence))
          .toList(),
    );
  }

  // Afficher une expérience professionnelle.
  Widget _experience(ExperienceProfessionnelle experience) {
    final debut = _formaterDate(experience.dateDebut);

    final fin = experience.posteActuel
        ? 'Aujourd’hui'
        : _formaterDate(experience.dateFin);

    final periode = [
      debut,
      fin,
    ].where((element) => element.isNotEmpty).join(' – ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.work_outline,
            color: AppColors.violet,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  experience.poste.isEmpty
                      ? 'Poste non précisé'
                      : experience.poste,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.nuit,
                  ),
                ),
                if (experience.entreprise.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(experience.entreprise),
                ],
                if (experience.typeContrat.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    experience.typeContrat,
                    style: const TextStyle(
                      color: AppColors.secondaire,
                      fontSize: 13,
                    ),
                  ),
                ],
                if (periode.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    periode,
                    style: const TextStyle(
                      color: AppColors.secondaire,
                      fontSize: 13,
                    ),
                  ),
                ],
                if (experience.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    experience.description,
                    style: const TextStyle(height: 1.4),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Envoyer une notification au développeur.
  Future<void> _notifier(int id) async {
    final contenu = await showDialog<String>(
      context: context,
      builder: (context) => const _NotificationDialog(),
    );

    if (!mounted || contenu == null || contenu.trim().isEmpty) return;

    try {
      await NotificationService().envoyer(
        widget.session,
        id,
        contenu.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notification envoyée.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  // Construire la fiche complète du développeur.
  Widget _construireFiche(DeveloperSearchProfile developpeur) {
    final nomComplet = '${developpeur.prenom} ${developpeur.nom}'.trim();

    final photo = _photoImage(developpeur.photoUrl);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
      children: [
        AppCard(
          child: Column(
            children: [
              // Photo de profil avec initiale en cas d'absence de photo.
              CircleAvatar(
                radius: 42,
                backgroundColor: AppColors.violet.withValues(alpha: 0.12),
                backgroundImage: photo,
                child: photo == null
                    ? Text(
                        developpeur.prenom.isNotEmpty
                            ? developpeur.prenom[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: AppColors.violet,
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),

              const SizedBox(height: 14),

              Text(
                nomComplet.isEmpty ? 'Développeur' : nomComplet,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.nuit,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              if (developpeur.titreProfessionnel.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  developpeur.titreProfessionnel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.secondaire,
                  ),
                ),
              ],

              if (developpeur.ville.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 17,
                      color: AppColors.secondaire,
                    ),
                    const SizedBox(width: 4),
                    Text(developpeur.ville),
                  ],
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Les boutons de contact sont réservés aux organisations.
        if (widget.session.role == UserRole.organisation &&
            developpeur.utilisateurId != null) ...[
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.violet,
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MessagesScreen(
                  session: widget.session,
                  destinataireId: developpeur.utilisateurId,
                  destinataireNom: nomComplet,
                ),
              ),
            ),
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('Envoyer un message'),
          ),

          const SizedBox(height: 10),

          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              foregroundColor: AppColors.violet,
              side: const BorderSide(color: AppColors.violet),
              backgroundColor: Colors.white,
            ),
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () => _notifier(developpeur.utilisateurId!),
            label: const Text('Notifier'),
          ),

          const SizedBox(height: 14),
        ],

        _section(
          'Biographie',
          _texteOuIndisponible(developpeur.bio),
        ),

        const SizedBox(height: 14),

        _section(
          'Description',
          _texteOuIndisponible(developpeur.description),
        ),

        const SizedBox(height: 14),

        _section(
          'Compétences principales',
          _competences(developpeur.competencesPrincipales),
        ),

        const SizedBox(height: 14),

        _section(
          'Compétences supplémentaires',
          _competences(developpeur.competencesSupplementaires),
        ),

        const SizedBox(height: 14),

        _section(
          'Expériences professionnelles',
          developpeur.experiencesProfessionnelles.isEmpty
              ? const Text(
                  'Aucune expérience renseignée.',
                  style: TextStyle(color: AppColors.secondaire),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: developpeur.experiencesProfessionnelles
                      .map(_experience)
                      .toList(),
                ),
        ),

        const SizedBox(height: 14),

        _section(
          'Portfolio',
          _texteOuIndisponible(developpeur.portfolioUrl),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil du développeur'),
        backgroundColor: AppColors.violet,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _error!,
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
                    )
                  : _developpeur == null
                      ? const Center(
                          child: Text('Profil introuvable.'),
                        )
                      : _construireFiche(_developpeur!),
        ),
      ),
    );
  }
}

// Dialogue pour saisir le contenu d'une notification.
class _NotificationDialog extends StatefulWidget {
  const _NotificationDialog();

  @override
  State<_NotificationDialog> createState() => _NotificationDialogState();
}

class _NotificationDialogState extends State<_NotificationDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Envoyer une notification'),
      content: TextField(
        controller: _controller,
        maxLength: 400,
        maxLines: 3,
        decoration: const InputDecoration(
          labelText: 'Votre notification',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Envoyer'),
        ),
      ],
    );
  }
}
