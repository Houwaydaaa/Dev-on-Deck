import 'package:flutter/material.dart';

import '../models/developer_profile.dart';
import '../models/user_session.dart';
import '../services/api_exception.dart';
import '../services/profile_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

// US-08-T05 : interface mobile de création du profil développeur.
// US-08-T06 : formulaire, validation et requête POST /profil avec JWT.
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
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _titreController = TextEditingController();
  final TextEditingController _villeController = TextEditingController();
  final TextEditingController _portfolioController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _additionalSkillController = TextEditingController();
  static const List<String> _availableLanguages = [
    'JavaScript', 'TypeScript', 'Python', 'Java', 'C', 'C++', 'C#',
    'PHP', 'Go', 'Rust', 'Kotlin', 'Swift', 'Dart', 'Ruby', 'SQL', 'HTML/CSS',
  ];
  final List<String> _mainSkills = [];
  final List<String> _additionalSkills = [];
  bool _isLoading = false;
  bool _profileExists = false;
  bool _loadingProfile = false;

  // Récupérer les informations du profil.
  DeveloperProfile _lireProfil() {
    return DeveloperProfile(
      prenom: _prenomController.text,
      nom: _nomController.text,
      titreProfessionnel: _titreController.text,
      ville: _villeController.text,
      portfolioUrl: _portfolioController.text,
      bio: _bioController.text,
      description: _descriptionController.text,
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
    if (valeur.isEmpty || _additionalSkills.any((item) => item.toLowerCase() == valeur.toLowerCase())) return;
    setState(() => _additionalSkills.add(valeur));
    _additionalSkillController.clear();
  }

  // Vérifier le formulaire puis appeler Spring Boot en mode réel.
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
      _mainSkills
        ..clear()
        ..addAll(profil.competencesPrincipales.take(5));
      _additionalSkills
        ..clear()
        ..addAll(profil.competencesSupplementaires);
      setState(() => _profileExists = true);
    } on ApiException catch (error) {
      if (!mounted || error.statusCode == 404) return;
      _showMessage('Chargement du profil', error.message);
    } catch (_) {
      if (mounted) _showMessage('Chargement du profil', 'Impossible de récupérer votre profil.');
    } finally {
      if (mounted) setState(() => _loadingProfile = false);
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.session.role != UserRole.developpeur) {
      _showMessage('Erreur', 'Accès réservé aux développeurs.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      // En démonstration : simple simulation. Sinon : envoi au backend.
      final envoyerAuServeur = !widget.modeDemo;
      if (envoyerAuServeur) {
        final service = widget.profileService ?? ProfileService();
        if (_profileExists) {
          await service.modifierProfil(_lireProfil(), widget.session);
        } else {
          await service.creerProfil(_lireProfil(), widget.session);
          _profileExists = true;
        }
      }
      if (!mounted) return;
      await _showMessage(
        envoyerAuServeur ? (_profileExists ? 'Profil enregistré' : 'Profil créé') : 'Simulation réussie',
        envoyerAuServeur
            ? 'Votre profil a été enregistré.'
            : 'Le formulaire est valide. Aucune donnée n’a été enregistrée dans PostgreSQL.',
      );
    } on ApiException catch (erreur) {
      if (!mounted) return;
      await _showMessage('Erreur d’enregistrement', erreur.message);
      if (!mounted) return;
      if (erreur.statusCode == 401 && !widget.modeDemo) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    } catch (_) {
      if (!mounted) return;
      _showMessage('Erreur', 'Une erreur inattendue est survenue.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Informer l’utilisateur du résultat.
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
                      const SizedBox(height: 6),
                      const Text(
                        'Les champs marqués d’un astérisque sont obligatoires.',
                        style: TextStyle(color: AppColors.secondaire),
                      ),
                      const SizedBox(height: 22),
                      TextFormField(
                        key: const Key('champ_prenom'),
                        controller: _prenomController,
                        onChanged: _actualiserApercu,
                        decoration: const InputDecoration(
                          labelText: 'Prénom *',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => ProfileValidator.champObligatoire(
                          v, 'le prénom', 80,
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        key: const Key('champ_nom'),
                        controller: _nomController,
                        onChanged: _actualiserApercu,
                        decoration: const InputDecoration(
                          labelText: 'Nom *',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        validator: (v) => ProfileValidator.champObligatoire(
                          v, 'le nom', 80,
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        key: const Key('champ_titre'),
                        controller: _titreController,
                        onChanged: _actualiserApercu,
                        decoration: const InputDecoration(
                          labelText: 'Titre professionnel *',
                          prefixIcon: Icon(Icons.work_outline),
                        ),
                        validator: (v) => ProfileValidator.champObligatoire(
                          v, 'le titre professionnel', 100,
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        key: const Key('champ_ville'),
                        controller: _villeController,
                        onChanged: _actualiserApercu,
                        decoration: const InputDecoration(
                          labelText: 'Ville *',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (v) => ProfileValidator.champObligatoire(
                          v, 'la ville', 100,
                        ),
                      ),
                      const SizedBox(height: 15),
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
                      // L'e-mail appartient au compte authentifié : lecture seule.
                      TextFormField(
                        initialValue: widget.session.email,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'E-mail du compte (non modifiable)',
                          prefixIcon: Icon(Icons.email_outlined),
                          suffixIcon: Icon(Icons.lock_outline, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Description', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: AppColors.nuit)),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const Key('champ_description'),
                        controller: _descriptionController,
                        maxLength: 2000,
                        maxLines: 5,
                        decoration: const InputDecoration(hintText: 'Décrivez vos expériences et vos projets…'),
                        validator: ProfileValidator.description,
                      ),
                      const SizedBox(height: 15),
                      const Text('Biographie', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: AppColors.nuit)),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const Key('champ_bio'),
                        controller: _bioController,
                        maxLength: 500,
                        maxLines: 4,
                        onChanged: _actualiserApercu,
                        decoration: const InputDecoration(hintText: 'Présentez votre parcours et vos objectifs…'),
                        validator: ProfileValidator.bio,
                      ),
                      const SizedBox(height: 12),
                      Text('Compétences principales (${_mainSkills.length}/5)', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.nuit)),
                      const SizedBox(height: 8),
                      const Text('Sélectionnez jusqu’à 5 langages de programmation.', style: TextStyle(color: AppColors.secondaire, fontSize: 12)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: _availableLanguages.map((skill) => FilterChip(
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
                        )).toList(),
                      ),
                      const SizedBox(height: 20),
                      const Text('Compétences supplémentaires', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.nuit)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: TextField(
                            controller: _additionalSkillController,
                            decoration: const InputDecoration(hintText: 'Ex. React, Docker…'),
                            onSubmitted: (_) => _ajouterCompetence(),
                          )),
                          IconButton(onPressed: _ajouterCompetence, icon: const Icon(Icons.add_circle_outline, color: AppColors.violet)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: _additionalSkills.map((skill) => InputChip(
                          label: Text(skill),
                          onDeleted: () => setState(() => _additionalSkills.remove(skill)),
                        )).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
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
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.accentDegrade,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Icon(
                                    Icons.person_outline,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        nomComplet.isEmpty ? 'Prénom Nom' : nomComplet,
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
                                const Icon(Icons.location_on_outlined,
                                    size: 18, color: AppColors.corail),
                                const SizedBox(width: 7),
                                Flexible(
                                  child: Text(
                                    profil.ville.isEmpty ? 'Votre ville' : profil.ville,
                                    style: const TextStyle(color: AppColors.texte),
                                  ),
                                ),
                              ],
                            ),
                            if (profil.portfolioUrl.isNotEmpty) ...[
                              const SizedBox(height: 9),
                              Row(
                                children: [
                                  const Icon(Icons.link,
                                      size: 18, color: AppColors.corail),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      profil.portfolioUrl,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: AppColors.violet),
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
                  const Center(child: CircularProgressIndicator()),
                ],
                AppPrimaryButton(
                  key: const Key('enregistrer_profil'),
                  texte: _profileExists ? 'Enregistrer les modifications' : 'Enregistrer le profil',
                  icone: Icons.save_outlined,
                  chargement: _isLoading || _loadingProfile,
                  onPressed: (_isLoading || _loadingProfile) ? null : _handleSave,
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
