import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// Composants réutilisables : logo, cartes, boutons et étiquettes.
// Comme pour les composants CSS du site web, le style est centralisé.
class AppLogo extends StatelessWidget {
  final double hauteur;

  const AppLogo({super.key, this.hauteur = 54});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/devondeck-logo.png',
      height: hauteur,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => const Text(
        'DevOnDeck',
        style: TextStyle(
          color: AppColors.violet,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.bordure),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.violet.withValues(alpha: 0.07),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class AppTag extends StatelessWidget {
  final String texte;
  final IconData? icone;

  const AppTag({super.key, required this.texte, this.icone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.violetClair,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icone != null) ...[
            Icon(icone, size: 14, color: AppColors.violet),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              texte,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.violet,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AppPrimaryButton extends StatelessWidget {
  final String texte;
  final IconData? icone;
  final VoidCallback? onPressed;
  final bool chargement;

  const AppPrimaryButton({
    super.key,
    required this.texte,
    required this.onPressed,
    this.icone,
    this.chargement = false,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.accentDegrade,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.violet.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: chargement ? null : onPressed,
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: Center(
              child: chargement
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icone != null) ...[
                          Icon(icone, size: 19, color: Colors.white),
                          const SizedBox(width: 9),
                        ],
                        Flexible(
                          child: Text(
                            texte,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

// Champ de formulaire : label au-dessus, bordure #D9D0E8, focus violet.
// Même rendu que les écrans d'inscription (Projet_DevOnDeck).
class AppChamp extends StatelessWidget {
  final String label;
  final Widget child;

  const AppChamp({super.key, required this.label, required this.child});

  static InputDecoration decoration(String hint, {Widget? suffix}) {
    OutlineInputBorder bordure(Color couleur, [double largeur = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: couleur, width: largeur),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9A93A8), fontSize: 14),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      border: bordure(AppColors.bordure),
      enabledBorder: bordure(AppColors.bordure),
      focusedBorder: bordure(AppColors.violetVif, 1.5),
      errorBorder: bordure(AppColors.erreur),
      focusedErrorBorder: bordure(AppColors.erreur, 1.5),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              color: AppColors.nuit,
            ),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}
