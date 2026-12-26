import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:devondeck_mobile/config/api_config.dart';
import 'package:devondeck_mobile/models/developer/developer_profile.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/services/api_exception.dart';
import 'package:devondeck_mobile/services/profile_service.dart';
import 'package:devondeck_mobile/theme/app_theme.dart';
import 'package:devondeck_mobile/widgets/app_widgets.dart';

// US-08 : création et modification du profil développeur.
// Gestion des informations personnelles, compétences et photo de profil.
class CreateProfileScreen extends StatefulWidget {
  final UserSession session;
  final bool modeDemo;
  final ProfileService? profileService;

  const CreateProfileScreen({
    super.key,
    required this.session,
    required this.modeDemo,
    this.profileService,
  });

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs des champs du formulaire.
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _titreController = TextEditingController();
  final TextEditingController _villeController = TextEditingController();
  final TextEditingController _portfolioController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _additionalSkillController =
      TextEditingController();

  // Langages proposés pour les compétences principales.
  static const List<String> _availableLanguages = [
    'JavaScript',
    'TypeScript',
    'Python',
    'Java',
    'C',
    'C++',
    'C#',
    'PHP',
    'Go',
    'Rust',
    'Kotlin',
    'Swift',
    'Dart',
    'Ruby',
    'SQL',
    'HTML/CSS',
  ];

  // Listes des compétences.
  final List<String> _mainSkills = [];
  final List<String> _additionalSkills = [];

  // États du formulaire.
  bool _isLoading = false;
  bool _profileExists = false;
  bool _loadingProfile = false;

  // Gestion de la photo de profil.
  final ImagePicker _imagePicker = ImagePicker();

  // Photo choisie localement, avant son envoi au backend.
  XFile? _photoSelectionnee;
  Uint8List? _photoBytes;

  // URL de la photo déjà enregistrée sur le serveur.
  String? _photoUrl;

  // Construire une URL complète à partir de l'URL du backend.
  String? get _urlPhoto {
    final valeur = _photoUrl?.trim();

    if (valeur == null || valeur.isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(valeur);

    // Si le backend renvoie déjà une URL complète, la conserver.
    if (uri != null && uri.hasScheme) {
      return valeur;
    }

    // Sinon, construire l'URL à partir de l'adresse de l'API.
    return Uri.parse(ApiConfig.baseUrl).resolve(valeur).toString();
  }

  // Récupérer les informations du formulaire.
  DeveloperProfile _lireProfil() {
    return DeveloperProfile(
      prenom: _prenomController.text,
      nom: _nomController.text,
      titreProfessionnel: _titreController.text,
      ville: _villeController.text,
      portfolioUrl: _portfolioController.text,
      bio: _bioController.text,
      description: _descriptionController.text,
      photoUrl: _photoUrl ?? '',
      competencesPrincipales: List.unmodifiable(_mainSkills),
      competencesSupplementaires: List.unmodifiable(_additionalSkills),
    );
  }

  // Actualiser l'aperçu après chaque modification.
  void _actualiserApercu(String valeur) {
    setState(() {});
  }

  // Ajouter une compétence supplémentaire sans doublon.
  void _ajouterCompetence() {
    final valeur = _additionalSkillController.text.trim();

    if (valeur.isEmpty ||
        _additionalSkills.any(
          (item) => item.toLowerCase() == valeur.toLowerCase(),
        )) {
      return;
    }

    setState(() {
      _additionalSkills.add(valeur);
    });

    _additionalSkillController.clear();
  }

  // Sélectionner une photo depuis la galerie.
  // readAsBytes permet de fonctionner sur Android et Flutter Web.
  Future<void> _choisirPhoto() async {
    try {
      final fichier = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (fichier == null) return;

      // Vérifier la taille maximale de 5 Mo.
      final taille = await fichier.length();

      if (taille > 5 * 1024 * 1024) {
        if (!mounted) return;

        await _showMessage(
          'Photo trop volumineuse',
          'La taille maximale autorisée est de 5 Mo.',
        );
        return;
      }

      // Vérifier le format de l'image.
      final nom = fichier.name.toLowerCase();

      final extensionAutorisee = nom.endsWith('.jpg') ||
          nom.endsWith('.jpeg') ||
          nom.endsWith('.png') ||
          nom.endsWith('.webp');

      if (!extensionAutorisee) {
        if (!mounted) return;

        await _showMessage(
          'Format non accepté',
          'Choisissez une image JPG, PNG ou WebP.',
        );
        return;
      }

      // Lire les données de l'image pour afficher l'aperçu.
      final octets = await fichier.readAsBytes();

      if (!mounted) return;

      setState(() {
        _photoSelectionnee = fichier;
        _photoBytes = octets;
      });
    } catch (_) {
      if (!mounted) return;

      await _showMessage(
        'Erreur',
        'Impossible de sélectionner cette photo.',
      );
    }
  }

  // Supprimer la photo de profil.
  Future<void> _supprimerPhoto() async {
    // Si seule une nouvelle photo locale est sélectionnée,
    // il suffit de l'annuler.
    if (_photoSelectionnee != null) {
      setState(() {
        _photoSelectionnee = null;
        _photoBytes = null;
      });

      // S'il n'y avait pas de photo distante, rien d'autre à faire.
      if (_photoUrl == null || _photoUrl!.isEmpty) {
        return;
      }
    }

    // En mode démonstration, la suppression reste locale.
    if (widget.modeDemo || !_profileExists) {
      setState(() {
        _photoSelectionnee = null;
        _photoBytes = null;
        _photoUrl = null;
      });
      return;
    }

    if (_photoUrl == null || _photoUrl!.isEmpty) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final service = widget.profileService ?? ProfileService();

      await service.deleteProfilePhoto(widget.session);

      if (!mounted) return;

      setState(() {
        _photoSelectionnee = null;
        _photoBytes = null;
        _photoUrl = null;
      });

      await _showMessage(
        'Photo supprimée',
        'Votre photo de profil a été supprimée.',
      );
    } on ApiException catch (error) {
      if (mounted) {
        await _showMessage('Erreur', error.message);
      }
    } catch (_) {
      if (mounted) {
        await _showMessage(
          'Erreur',
          'Impossible de supprimer la photo.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Construire l'avatar : photo locale, photo distante ou icône par défaut.
  Widget _construireAvatar(double taille) {
    // Priorité à la photo qui vient d'être sélectionnée.
    if (_photoBytes != null) {
      return ClipOval(
        child: Image.memory(
          _photoBytes!,
          width: taille,
          height: taille,
          fit: BoxFit.cover,
        ),
      );
    }

    final url = _urlPhoto;

    // Afficher la photo déjà enregistrée sur le backend.
    if (url != null) {
      return ClipOval(
        child: Image.network(
          url,
          width: taille,
          height: taille,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _avatarParDefaut(taille);
          },
        ),
      );
    }

    return _avatarParDefaut(taille);
  }

  // Avatar affiché lorsqu'aucune photo n'est disponible.
  Widget _avatarParDefaut(double taille) {
    return Container(
      width: taille,
      height: taille,
      decoration: const BoxDecoration(
        gradient: AppColors.accentDegrade,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.person_outline,
        color: Colors.white,
        size: taille * 0.55,
      ),
    );
  }

  // Récupérer les informations du profil depuis Spring Boot.
  Future<void> _chargerProfil() async {
    if (widget.modeDemo) return;

    setState(() => _loadingProfile = true);

    try {
      final service = widget.profileService ?? ProfileService();

      final profil = await service.lireProfil(widget.session);

      if (!mounted || profil == null) return;

      _prenomController.text = profil.prenom;
      _nomController.text = profil.nom;
      _titreController.text = profil.titreProfessionnel;
      _villeController.text = profil.ville;
      _portfolioController.text = profil.portfolioUrl;
      _bioController.text = profil.bio;
      _descriptionController.text = profil.description;

      // Récupérer l'URL de la photo enregistrée.
      _photoUrl = profil.photoUrl;

      _mainSkills
        ..clear()
        ..addAll(profil.competencesPrincipales.take(5));

      _additionalSkills
        ..clear()
        ..addAll(profil.competencesSupplementaires);

      setState(() {
        _profileExists = true;
      });
    } on ApiException catch (error) {
      if (!mounted || error.statusCode == 404) return;

      await _showMessage(
        'Chargement du profil',
        error.message,
      );
    } catch (_) {
      if (mounted) {
        await _showMessage(
          'Chargement du profil',
          'Impossible de récupérer votre profil.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loadingProfile = false);
      }
    }
  }

  // Enregistrer les informations et envoyer la photo au serveur.
  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.session.role != UserRole.developpeur) {
      await _showMessage(
        'Erreur',
        'Accès réservé aux développeurs.',
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final envoyerAuServeur = !widget.modeDemo;

      // Conserver l'état initial pour afficher le bon message.
      final profilEtaitDejaCree = _profileExists;

      if (envoyerAuServeur) {
        final service = widget.profileService ?? ProfileService();

        // Créer ou modifier les informations du profil.
        if (_profileExists) {
          await service.modifierProfil(
            _lireProfil(),
            widget.session,
          );
        } else {
          await service.creerProfil(
            _lireProfil(),
            widget.session,
          );

          _profileExists = true;
        }

        // Envoyer la photo uniquement après l'enregistrement du profil.
        if (_photoSelectionnee != null) {
          await service.uploadProfilePhoto(
            _photoSelectionnee!,
            widget.session,
          );

          // Récupérer l'URL définitive de la photo depuis le backend.
          final profilActualise = await service.lireProfil(widget.session);

          if (profilActualise != null) {
            _photoUrl = profilActualise.photoUrl;
          }

          _photoSelectionnee = null;
          _photoBytes = null;
        }
      }

      if (!mounted) return;

      setState(() {});

      await _showMessage(
        envoyerAuServeur
            ? (profilEtaitDejaCree ? 'Profil enregistré' : 'Profil créé')
            : 'Simulation réussie',
        envoyerAuServeur
            ? 'Votre profil a été enregistré${_photoUrl != null ? ' avec sa photo.' : '.'}'
            : 'Le formulaire est valide. Aucune donnée n’a été enregistrée dans PostgreSQL.',
      );
    } on ApiException catch (erreur) {
      if (!mounted) return;

      await _showMessage(
        'Erreur d’enregistrement',
        erreur.message,
      );

      if (!mounted) return;

      if (erreur.statusCode == 401 && !widget.modeDemo) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/login',
          (route) => false,
        );
      }
    } catch (_) {
      if (!mounted) return;

      await _showMessage(
        'Erreur',
        'Une erreur inattendue est survenue.',
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Afficher un message à l'utilisateur.
  Future<void> _showMessage(String titre, String message) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titre),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    // Préremplir les informations déjà connues du compte.
    _prenomController.text = widget.session.prenom;
    _nomController.text = widget.session.nom;
    _villeController.text = widget.session.ville;

    _chargerProfil();
  }

  @override
  void dispose() {
    _prenomController.dispose();
    _nomController.dispose();
    _titreController.dispose();
    _villeController.dispose();
    _portfolioController.dispose();
    _bioController.dispose();
    _descriptionController.dispose();
    _additionalSkillController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profil = _lireProfil();
    final nomComplet = '${profil.prenom} ${profil.nom}'.trim();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AppTag(
                    texte: 'ESPACE DÉVELOPPEUR / PROFIL',
                    icone: Icons.person_outline,
                  ),
                ),

                const SizedBox(height: 13),

                const Text(
                  'Mon profil',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.nuit,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Présentez-vous aux organisations avec des informations claires et à jour.',
                  style: TextStyle(
                    color: AppColors.secondaire,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 20),

                // -------------------------------------------------
                // INFORMATIONS PERSONNELLES ET PHOTO DE PROFIL
                // -------------------------------------------------
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Informations personnelles',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: AppColors.nuit,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Photo de profil.
                      Center(
                        child: Column(
                          children: [
                            _construireAvatar(110),
                            const SizedBox(height: 12),
                            const Text(
                              'Photo de profil',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.nuit,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: _isLoading ? null : _choisirPhoto,
                                  icon: const Icon(
                                    Icons.photo_library_outlined,
                                  ),
                                  label: Text(
                                    _photoUrl != null ||
                                            _photoSelectionnee != null
                                        ? 'Modifier la photo'
                                        : 'Choisir une photo',
                                  ),
                                ),
                                if (_photoUrl != null ||
                                    _photoSelectionnee != null)
                                  TextButton.icon(
                                    onPressed:
                                        _isLoading ? null : _supprimerPhoto,
                                    icon: const Icon(
                                      Icons.delete_outline,
                                    ),
                                    label: const Text('Supprimer'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.red,
                                    ),
                                  ),
                              ],
                            ),
                            const Text(
                              'JPG, PNG ou WebP – 5 Mo maximum.',
                              style: TextStyle(
                                color: AppColors.secondaire,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'Les champs marqués d’un astérisque sont obligatoires.',
                        style: TextStyle(
                          color: AppColors.secondaire,
                        ),
                      ),

                      const SizedBox(height: 22),

                      // Prénom.
                      TextFormField(
                        key: const Key('champ_prenom'),
                        controller: _prenomController,
                        onChanged: _actualiserApercu,
                        decoration: const InputDecoration(
                          labelText: 'Prénom *',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => ProfileValidator.champObligatoire(
                          v,
                          'le prénom',
                          80,
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Nom.
                      TextFormField(
                        key: const Key('champ_nom'),
                        controller: _nomController,
                        onChanged: _actualiserApercu,
                        decoration: const InputDecoration(
                          labelText: 'Nom *',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        validator: (v) => ProfileValidator.champObligatoire(
                          v,
                          'le nom',
                          80,
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Titre professionnel.
                      TextFormField(
                        key: const Key('champ_titre'),
                        controller: _titreController,
                        onChanged: _actualiserApercu,
                        decoration: const InputDecoration(
                          labelText: 'Titre professionnel *',
                          prefixIcon: Icon(Icons.work_outline),
                        ),
                        validator: (v) => ProfileValidator.champObligatoire(
                          v,
                          'le titre professionnel',
                          100,
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Ville.
                      TextFormField(
                        key: const Key('champ_ville'),
                        controller: _villeController,
                        onChanged: _actualiserApercu,
                        decoration: const InputDecoration(
                          labelText: 'Ville *',
                          prefixIcon: Icon(
                            Icons.location_on_outlined,
                          ),
                        ),
                        validator: (v) => ProfileValidator.champObligatoire(
                          v,
                          'la ville',
                          100,
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Portfolio.
                      TextFormField(
                        key: const Key('champ_portfolio'),
                        controller: _portfolioController,
                        onChanged: _actualiserApercu,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'Portfolio ou GitHub (facultatif)',
                          prefixIcon: Icon(Icons.link),
                          hintText: 'https://github.com/...',
                        ),
                        validator: ProfileValidator.lienPortfolio,
                      ),

                      const SizedBox(height: 15),

                      // Adresse e-mail en lecture seule.
                      TextFormField(
                        initialValue: widget.session.email,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'E-mail du compte (non modifiable)',
                          prefixIcon: Icon(Icons.email_outlined),
                          suffixIcon: Icon(
                            Icons.lock_outline,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // -------------------------------------------------
                // DESCRIPTION, BIOGRAPHIE ET COMPÉTENCES
                // -------------------------------------------------
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: AppColors.nuit,
                        ),
                      ),

                      const SizedBox(height: 8),

                      TextFormField(
                        key: const Key('champ_description'),
                        controller: _descriptionController,
                        maxLength: 2000,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          hintText: 'Décrivez vos expériences et vos projets…',
                        ),
                        validator: ProfileValidator.description,
                      ),

                      const SizedBox(height: 15),

                      const Text(
                        'Biographie',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: AppColors.nuit,
                        ),
                      ),

                      const SizedBox(height: 8),

                      TextFormField(
                        key: const Key('champ_bio'),
                        controller: _bioController,
                        maxLength: 500,
                        maxLines: 4,
                        onChanged: _actualiserApercu,
                        decoration: const InputDecoration(
                          hintText:
                              'Présentez votre parcours et vos objectifs…',
                        ),
                        validator: ProfileValidator.bio,
                      ),

                      const SizedBox(height: 12),

                      // Compétences principales : maximum 5.
                      Text(
                        'Compétences principales (${_mainSkills.length}/5)',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.nuit,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Sélectionnez jusqu’à 5 langages de programmation.',
                        style: TextStyle(
                          color: AppColors.secondaire,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: _availableLanguages.map((skill) {
                          return FilterChip(
                            label: Text(skill),
                            selected: _mainSkills.contains(skill),
                            onSelected: (selected) {
                              setState(() {
                                if (selected && _mainSkills.length < 5) {
                                  _mainSkills.add(skill);
                                } else {
                                  _mainSkills.remove(skill);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 20),

                      // Compétences supplémentaires.
                      const Text(
                        'Compétences supplémentaires',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.nuit,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _additionalSkillController,
                              decoration: const InputDecoration(
                                hintText: 'Ex. React, Docker…',
                              ),
                              onSubmitted: (_) => _ajouterCompetence(),
                            ),
                          ),
                          IconButton(
                            onPressed: _ajouterCompetence,
                            icon: const Icon(
                              Icons.add_circle_outline,
                              color: AppColors.violet,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: _additionalSkills.map((skill) {
                          return InputChip(
                            label: Text(skill),
                            onDeleted: () {
                              setState(() {
                                _additionalSkills.remove(skill);
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // -------------------------------------------------
                // APERÇU DU PROFIL
                // -------------------------------------------------
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: 5,
                        decoration: const BoxDecoration(
                          gradient: AppColors.accentDegrade,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(18),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(21),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'APERÇU DU PROFIL',
                              style: TextStyle(
                                color: AppColors.violet,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                                letterSpacing: 1.3,
                              ),
                            ),
                            const SizedBox(height: 17),
                            Row(
                              children: [
                                // Photo réelle ou avatar par défaut.
                                _construireAvatar(48),

                                const SizedBox(width: 13),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        nomComplet.isEmpty
                                            ? 'Prénom Nom'
                                            : nomComplet,
                                        style: const TextStyle(
                                          color: AppColors.nuit,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        profil.titreProfessionnel.isEmpty
                                            ? 'Titre professionnel'
                                            : profil.titreProfessionnel,
                                        style: const TextStyle(
                                          color: AppColors.secondaire,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 17),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 18,
                                  color: AppColors.corail,
                                ),
                                const SizedBox(width: 7),
                                Flexible(
                                  child: Text(
                                    profil.ville.isEmpty
                                        ? 'Votre ville'
                                        : profil.ville,
                                    style: const TextStyle(
                                      color: AppColors.texte,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (profil.portfolioUrl.isNotEmpty) ...[
                              const SizedBox(height: 9),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.link,
                                    size: 18,
                                    color: AppColors.corail,
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      profil.portfolioUrl,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.violet,
                                      ),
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
                ),

                const SizedBox(height: 21),

                if (_loadingProfile) ...[
                  const SizedBox(height: 12),
                  const Center(
                    child: CircularProgressIndicator(),
                  ),
                ],

                // Bouton principal d'enregistrement.
                AppPrimaryButton(
                  key: const Key('enregistrer_profil'),
                  texte: _profileExists
                      ? 'Enregistrer les modifications'
                      : 'Enregistrer le profil',
                  icone: Icons.save_outlined,
                  chargement: _isLoading || _loadingProfile,
                  onPressed:
                      (_isLoading || _loadingProfile) ? null : _handleSave,
                ),

                if (widget.modeDemo) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Mode démonstration : enregistrement simulé uniquement.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.secondaire,
                      fontSize: 12,
                    ),
                  ),
                ],

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
