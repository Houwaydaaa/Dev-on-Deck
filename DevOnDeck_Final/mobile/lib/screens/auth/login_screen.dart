
import 'package:flutter/material.dart';

import '../../config/api_config.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import '../../services/api_exception.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';
import '../role_home_screen.dart';
import '../../services/device_token_service.dart';

// US-07-T06 : connexion, puis ouverture de l'espace correspondant au rôle reçu.
// En-tête violet dégradé, formulaire sur fond lavande et bouton violet.
class LoginScreen extends StatefulWidget {
  final bool modeDemo;
  final AuthService? authService;

  const LoginScreen({
    super.key,
    this.modeDemo = ApiConfig.modeDemo,
    this.authService,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _hidePassword = true;

  // Ne pas revenir à la connexion avec le bouton Retour.
  void _ouvrirEspace(UserSession session) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => RoleHomeScreen(
          session: session,
          modeDemo: widget.modeDemo,
        ),
      ),
      (route) => false,
    );
  }

  // Retourner vers la page d'accueil publique.
  void _retourAccueil() {
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/',
      (route) => false,
    );
  }

  // Appelle le backend Spring Boot : POST /api/auth/login.
  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final service = widget.authService ?? AuthService();

      final session = await service.seConnecter(
        _emailController.text,
        _passwordController.text,
      );

      if (!mounted) return;

      // Enregistrement FCM sans bloquer la connexion.
      if (!widget.modeDemo) {
        await DeviceTokenService().enregistrer(session);
      }

      if (!mounted) return;

      _ouvrirEspace(session);
    } on ApiException catch (erreur) {
      if (!mounted) return;
      _showErrorDialog(erreur.message);
    } catch (_) {
      if (!mounted) return;
      _showErrorDialog('Une erreur inattendue est survenue.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Uniquement pour la démo. Ce n'est pas une vraie connexion.
  void _testerRole(UserRole role) {
    final session = UserSession(
      id: 'demo-${role.name}',
      email: '${role.name}@demo.local',
      token: 'DEMO_NON_VALIDE',
      role: role,
      prenom: role == UserRole.developpeur
          ? 'Alex'
          : role == UserRole.organisation
              ? 'Studio Digital'
              : 'Administrateur',
    );

    _ouvrirEspace(session);
  }

  // Afficher les erreurs de connexion.
  void _showErrorDialog(String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: const Text('Erreur de connexion'),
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
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lavande,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _entete(),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 490),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _formulaireConnexion(),

                      if (widget.modeDemo) ...[
                        const SizedBox(height: 28),
                        _vueDemo(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // EN-TÊTE AVEC BOUTON ACCUEIL
  // ------------------------------------------------------------

  Widget _entete() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 25, 24, 28),
      decoration: const BoxDecoration(
        gradient: AppColors.heroDegrade,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 490),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Bouton pour retourner à la page d'accueil.
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _retourAccueil,
                  icon: const Icon(
                    Icons.home_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  label: const Text(
                    'Accueil',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.15),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // Logo et nom de la plateforme.
              Row(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 42,
                    height: 42,
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox(
                      width: 42,
                      height: 42,
                    ),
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
                            color: AppColors.peche,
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
                'Heureux de vous revoir.\nReprenez votre projet.',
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
      ),
    );
  }

  // ------------------------------------------------------------
  // FORMULAIRE DE CONNEXION
  // ------------------------------------------------------------

  Widget _formulaireConnexion() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Connexion',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: AppColors.nuit,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Entrez vos informations pour accéder à votre compte.',
            style: TextStyle(
              fontSize: 14.5,
              height: 1.5,
              color: AppColors.secondaire,
            ),
          ),

          const SizedBox(height: 24),

          // Champ adresse e-mail.
          AppChamp(
            label: 'Adresse email',
            child: TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [
                AutofillHints.email,
              ],
              decoration: AppChamp.decoration(
                'vous@exemple.com',
              ),
              validator: (value) {
                final texte = value?.trim() ?? '';

                if (texte.isEmpty) {
                  return 'Veuillez saisir votre adresse e-mail !';
                }

                if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                    .hasMatch(texte)) {
                  return "Le format de l'adresse e-mail est invalide !";
                }

                return null;
              },
            ),
          ),

          // Champ mot de passe avec affichage/masquage.
          AppChamp(
            label: 'Mot de passe',
            child: TextFormField(
              controller: _passwordController,
              obscureText: _hidePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) {
                if (!_isLoading) {
                  _handleLogin();
                }
              },
              autofillHints: const [
                AutofillHints.password,
              ],
              decoration: AppChamp.decoration(
                'Votre mot de passe',
                suffix: IconButton(
                  tooltip: _hidePassword ? 'Afficher' : 'Masquer',
                  onPressed: () {
                    setState(() {
                      _hidePassword = !_hidePassword;
                    });
                  },
                  icon: Icon(
                    _hidePassword
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: AppColors.violet,
                    size: 20,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez saisir votre mot de passe !';
                }

                return null;
              },
            ),
          ),

          const SizedBox(height: 8),

          // Bouton de connexion.
          AppPrimaryButton(
            texte: 'Se connecter',
            chargement: _isLoading,
            onPressed: _isLoading ? null : _handleLogin,
          ),

          const SizedBox(height: 18),

          // Lien vers l'inscription développeur.
          Center(
            child: GestureDetector(
              key: const Key('lien_inscription'),
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/inscription/developpeur',
                );
              },
              child: RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 14.5,
                    color: AppColors.secondaire,
                  ),
                  children: [
                    TextSpan(
                      text: 'Pas encore de compte ? ',
                    ),
                    TextSpan(
                      text: 'Créer un compte',
                      style: TextStyle(
                        color: AppColors.violet,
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
    );
  }

  // ------------------------------------------------------------
  // MODE DÉMONSTRATION
  // ------------------------------------------------------------

  // US-07-T05 / US-07-T06 : choix du rôle pour la démonstration.
  Widget _vueDemo() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Découvrir les espaces',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.nuit,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Mode démonstration',
            style: TextStyle(
              color: AppColors.secondaire,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 18),

          for (final role in UserRole.values) ...[
            _boutonDemo(role),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  // Bouton de démonstration selon le rôle.
  Widget _boutonDemo(UserRole role) {
    final Color fond;
    final Color texte;

    switch (role) {
      case UserRole.developpeur:
        fond = AppColors.demoDeveloppeur;
        texte = AppColors.violet;
        break;

      case UserRole.organisation:
        fond = AppColors.demoOrganisation;
        texte = AppColors.demoOrganisationTexte;
        break;

      case UserRole.administrateur:
        fond = AppColors.demoAdministrateur;
        texte = AppColors.demoAdministrateurTexte;
        break;
    }

    return Material(
      color: fond,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: Key('demo_${role.name}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => _testerRole(role),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: 56,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 14,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Tester : ${nomDuRole(role)}',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: texte,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 23,
                  color: texte,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
