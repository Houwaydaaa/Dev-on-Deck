
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/api_config.dart';

class InscriptionDeveloppeurScreen extends StatefulWidget {
  const InscriptionDeveloppeurScreen({super.key});

  @override
  State<InscriptionDeveloppeurScreen> createState() =>
      _InscriptionDeveloppeurScreenState();
}

class _InscriptionDeveloppeurScreenState
    extends State<InscriptionDeveloppeurScreen> {
  final _formKey = GlobalKey<FormState>();

  final _prenomCtrl = TextEditingController();
  final _nomCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _adresseCtrl = TextEditingController();
  final _villeCtrl = TextEditingController();
  final _mdpCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  // Photo sélectionnée et ses données pour l'aperçu.
  XFile? _photoSelectionnee;
  Uint8List? _photoBytes;

  String? _region;
  String? _emailError;

  bool _loading = false;
  bool _obscure = true;

  final List<String> _gouvernorats = const [
    'Ariana',
    'Béja',
    'Ben Arous',
    'Bizerte',
    'Gabès',
    'Gafsa',
    'Jendouba',
    'Kairouan',
    'Kasserine',
    'Kébili',
    'Le Kef',
    'Mahdia',
    'La Manouba',
    'Médenine',
    'Monastir',
    'Nabeul',
    'Sfax',
    'Sidi Bouzid',
    'Siliana',
    'Sousse',
    'Tataouine',
    'Tozeur',
    'Tunis',
    'Zaghouan',
  ];

  // URL du backend définie dans api_config.dart.
  String get _apiUrl => '${ApiConfig.baseUrl}/inscription/developpeur';

  @override
  void dispose() {
    _prenomCtrl.dispose();
    _nomCtrl.dispose();
    _emailCtrl.dispose();
    _adresseCtrl.dispose();
    _villeCtrl.dispose();
    _mdpCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  // Réinitialise le formulaire et la photo.
  void _reset() {
    _formKey.currentState?.reset();

    _prenomCtrl.clear();
    _nomCtrl.clear();
    _emailCtrl.clear();
    _adresseCtrl.clear();
    _villeCtrl.clear();
    _mdpCtrl.clear();
    _confirmCtrl.clear();

    setState(() {
      _region = null;
      _emailError = null;
      _photoSelectionnee = null;
      _photoBytes = null;
    });
  }

  // Ouvre la galerie pour sélectionner une photo.
  Future<void> _choisirPhoto() async {
    try {
      final XFile? fichier = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (fichier == null || !mounted) return;

      final extension = fichier.name.split('.').last.toLowerCase();

      const extensionsAutorisees = [
        'jpg',
        'jpeg',
        'png',
        'webp',
      ];

      if (!extensionsAutorisees.contains(extension)) {
        _afficherMessage(
          'Format non accepté. Choisissez une image JPG, PNG ou WebP.',
        );
        return;
      }

      final bytes = await fichier.readAsBytes();

      // Limite maximale : 5 Mo.
      if (bytes.length > 5 * 1024 * 1024) {
        _afficherMessage(
          'La photo ne doit pas dépasser 5 Mo.',
        );
        return;
      }

      setState(() {
        _photoSelectionnee = fichier;
        _photoBytes = bytes;
      });
    } catch (e) {
      if (mounted) {
        _afficherMessage(
          'Impossible de sélectionner cette photo.',
        );
      }
    }
  }

  // Supprime uniquement la photo sélectionnée localement.
  void _supprimerPhoto() {
    setState(() {
      _photoSelectionnee = null;
      _photoBytes = null;
    });
  }

  // Affiche un message temporaire.
  void _afficherMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Construit les informations envoyées au backend.
  Map<String, dynamic> _construireDonnees() {
    return {
      'prenom': _prenomCtrl.text.trim(),
      'nom': _nomCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'adresse': _adresseCtrl.text.trim(),
      'ville': _villeCtrl.text.trim(),
      'region': _region,
      'motDePasse': _mdpCtrl.text,
    };
  }

  // Détermine le type MIME à partir de l'extension.
  MediaType _typeMime(String nomFichier) {
    final extension = nomFichier.split('.').last.toLowerCase();

    switch (extension) {
      case 'png':
        return MediaType('image', 'png');
      case 'webp':
        return MediaType('image', 'webp');
      case 'jpg':
      case 'jpeg':
      default:
        return MediaType('image', 'jpeg');
    }
  }

  // Envoie les données en JSON si aucune photo n'est sélectionnée.
  // Sinon, utilise multipart/form-data avec donnees et photo.
  Future<http.Response> _envoyerInscription() async {
    final donnees = _construireDonnees();

    if (_photoSelectionnee == null || _photoBytes == null) {
      return http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(donnees),
      );
    }

    final requete = http.MultipartRequest(
      'POST',
      Uri.parse(_apiUrl),
    );

    requete.headers['Accept'] = 'application/json';

    // Partie JSON attendue par InscriptionController.
    requete.files.add(
      http.MultipartFile.fromString(
        'donnees',
        jsonEncode(donnees),
        contentType: MediaType('application', 'json'),
      ),
    );

    // Partie image facultative.
    requete.files.add(
      http.MultipartFile.fromBytes(
        'photo',
        _photoBytes!,
        filename: _photoSelectionnee!.name,
        contentType: _typeMime(_photoSelectionnee!.name),
      ),
    );

    final streamedResponse = await requete.send();

    return http.Response.fromStream(streamedResponse);
  }

  // Traite l'inscription.
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _emailError = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final response = await _envoyerInscription();

      // Certains retours d'erreur peuvent ne pas être du JSON.
      Map<String, dynamic> data = {};

      try {
        final decoded = jsonDecode(
          utf8.decode(response.bodyBytes),
        );

        if (decoded is Map<String, dynamic>) {
          data = decoded;
        }
      } catch (_) {
        // Le corps de réponse n'est pas un JSON valide.
      }

      if (!mounted) return;

      if (response.statusCode == 201) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            title: const Text('Inscription enregistrée !'),
            content: Text(
              'Bienvenue ${_prenomCtrl.text.trim()}, '
              'votre compte développeur a bien été créé.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _reset();
                  Navigator.pushReplacementNamed(
                    context,
                    '/login',
                  );
                },
                child: const Text('Se connecter'),
              ),
            ],
          ),
        );
      } else {
        final message = data['message']?.toString() ??
            'Erreur lors de l’inscription. Code : ${response.statusCode}';

        setState(() {
          _emailError = message;
        });

        _formKey.currentState!.validate();

        _afficherMessage(message);
      }
    } catch (e) {
      if (mounted) {
        _afficherMessage(
          'Impossible de contacter le serveur Spring Boot. '
          'Vérifiez que le backend fonctionne sur le port 8081.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // Style commun des champs.
  InputDecoration _dec(String hint, {Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFF9A93A8),
        fontSize: 14,
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFD9D0E8),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFD9D0E8),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFF7B2D8E),
          width: 1.5,
        ),
      ),
    );
  }

  // Widget réutilisable pour les champs du formulaire.
  Widget _field(
    String label,
    TextEditingController ctrl,
    String hint, {
    TextInputType type = TextInputType.text,
    bool obscure = false,
    Widget? suffix,
    String? Function(String?)? val,
    void Function(String)? onChanged,
    bool last = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E1B2E),
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: ctrl,
            keyboardType: type,
            obscureText: obscure,
            textInputAction:
                last ? TextInputAction.done : TextInputAction.next,
            onFieldSubmitted: last ? (_) => _submit() : null,
            onChanged: onChanged,
            decoration: _dec(hint, suffix: suffix),
            validator: val,
          ),
        ],
      ),
    );
  }

  // Section de sélection et d'aperçu de la photo.
  Widget _construireSectionPhoto() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2D9EC),
        ),
      ),
      child: Column(
        children: [
          const Text(
            'Photo de profil',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E1B2E),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Ajoutez une photo pour personnaliser votre profil.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF6B6280),
            ),
          ),
          const SizedBox(height: 16),

          // Aperçu circulaire.
          CircleAvatar(
            radius: 52,
            backgroundColor: const Color(0xFFE9E3F1),
            backgroundImage: _photoBytes != null
                ? MemoryImage(_photoBytes!)
                : null,
            child: _photoBytes == null
                ? const Icon(
                    Icons.person,
                    size: 58,
                    color: Color(0xFF7B2D8E),
                  )
                : null,
          ),

          const SizedBox(height: 14),

          if (_photoSelectionnee != null)
            Text(
              _photoSelectionnee!.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF6B6280),
              ),
            ),

          const SizedBox(height: 12),

          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _loading ? null : _choisirPhoto,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(
                  _photoSelectionnee == null
                      ? 'Choisir une photo'
                      : 'Changer la photo',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF7B2D8E),
                  side: const BorderSide(
                    color: Color(0xFF7B2D8E),
                  ),
                ),
              ),

              if (_photoSelectionnee != null)
                TextButton.icon(
                  onPressed: _loading ? null : _supprimerPhoto,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Retirer'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 4),

          const Text(
            'Facultatif • JPG, PNG ou WebP • 5 Mo maximum',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF9A93A8),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F2F9),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // En-tête DevOnDeck.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF2A1450),
                    Color(0xFF4A1F7A),
                    Color(0xFF7B2D8E),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        width: 42,
                        height: 42,
                      ),
                      const SizedBox(width: 10),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                          children: [
                            TextSpan(text: 'DevOn'),
                            TextSpan(
                              text: 'Deck',
                              style: TextStyle(
                                color: Color(0xFFFF9E8A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Connect • Build • Launch',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Trouvez le bon profil.\nLancez votre projet.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),

            // Formulaire d'inscription.
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Navigation entre les profils.
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9E3F1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Développeur',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF5B2D8E),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pushReplacementNamed(
                                context,
                                '/inscription/organisation',
                              );
                            },
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                'Organisation',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF5B4A78),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Créer mon profil développeur',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E1B2E),
                    ),
                  ),

                  const SizedBox(height: 4),

                  const Text(
                    'Quelques informations, puis vous choisirez vos compétences.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: Color(0xFF6B6280),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Nouvelle section photo.
                        _construireSectionPhoto(),

                        _field(
                          'Prénom',
                          _prenomCtrl,
                          'Votre prénom',
                          val: (v) => v!.trim().isEmpty
                              ? 'Prénom obligatoire'
                              : null,
                        ),

                        _field(
                          'Nom',
                          _nomCtrl,
                          'Votre nom',
                          val: (v) => v!.trim().isEmpty
                              ? 'Nom obligatoire'
                              : null,
                        ),

                        _field(
                          'Adresse e-mail',
                          _emailCtrl,
                          'vous@exemple.com',
                          type: TextInputType.emailAddress,
                          onChanged: (_) {
                            setState(() {
                              _emailError = null;
                            });
                          },
                          val: (v) {
                            if (v!.trim().isEmpty) {
                              return 'E-mail obligatoire';
                            }

                            if (!RegExp(
                              r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                            ).hasMatch(v.trim())) {
                              return 'E-mail invalide';
                            }

                            return _emailError;
                          },
                        ),

                        _field(
                          'Adresse',
                          _adresseCtrl,
                          'Rue, numéro',
                          val: (v) => v!.trim().isEmpty
                              ? 'Adresse obligatoire'
                              : null,
                        ),

                        _field(
                          'Ville',
                          _villeCtrl,
                          'Tunis',
                          val: (v) => v!.trim().isEmpty
                              ? 'Ville obligatoire'
                              : null,
                        ),

                        const Text(
                          'État / Région',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E1B2E),
                          ),
                        ),

                        const SizedBox(height: 6),

                        DropdownButtonFormField<String>(
                          initialValue: _region,
                          decoration: _dec('-- Choisir --'),
                          items: _gouvernorats.map((g) {
                            return DropdownMenuItem(
                              value: g,
                              child: Text(g),
                            );
                          }).toList(),
                          onChanged: (v) {
                            setState(() {
                              _region = v;
                            });
                          },
                          validator: (v) => v == null
                              ? 'Choisissez une région'
                              : null,
                        ),

                        const SizedBox(height: 14),

                        _field(
                          'Mot de passe',
                          _mdpCtrl,
                          '8 caractères, majuscule, minuscule, chiffre',
                          obscure: _obscure,
                          suffix: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscure = !_obscure;
                              });
                            },
                          ),
                          val: (v) {
                            final mdp = v ?? '';

                            if (mdp.length < 8) {
                              return 'Minimum 8 caractères';
                            }

                            if (!RegExp(r'[A-Z]').hasMatch(mdp) ||
                                !RegExp(r'[a-z]').hasMatch(mdp) ||
                                !RegExp(r'[0-9]').hasMatch(mdp)) {
                              return 'Majuscule, minuscule et chiffre requis';
                            }

                            if (utf8.encode(mdp).length > 72) {
                              return 'Mot de passe trop long';
                            }

                            return null;
                          },
                        ),

                        _field(
                          'Confirmer le mot de passe',
                          _confirmCtrl,
                          'Répétez le mot de passe',
                          obscure: _obscure,
                          last: true,
                          val: (v) => v != _mdpCtrl.text
                              ? 'Les mots de passe diffèrent'
                              : null,
                        ),

                        const SizedBox(height: 8),

                        // Bouton d'inscription.
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF5B2D8E),
                                Color(0xFFC0394F),
                              ],
                            ),
                          ),
                          child: ElevatedButton(
                            onPressed: _loading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                vertical: 15,
                              ),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    "S'inscrire",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),

                        // Réinitialisation.
                        Center(
                          child: TextButton(
                            onPressed: _loading ? null : _reset,
                            child: const Text(
                              'Réinitialiser',
                              style: TextStyle(
                                color: Color(0xFF6B6280),
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 4),

                        // Connexion.
                        Center(
                          child: GestureDetector(
                            onTap: () => Navigator.pushReplacementNamed(
                              context,
                              '/login',
                            ),
                            child: RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF6B6280),
                                ),
                                children: [
                                  TextSpan(text: 'Déjà inscrit ? '),
                                  TextSpan(
                                    text: 'Se connecter',
                                    style: TextStyle(
                                      color: Color(0xFF5B2D8E),
                                      fontWeight: FontWeight.w700,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
