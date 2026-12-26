import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Jauge circulaire : l'arc suit le dégradé violet -> corail de DevOnDeck.
class MatchingGauge extends StatelessWidget {
  final int valeur;
  final double taille;

  const MatchingGauge({super.key, required this.valeur, this.taille = 76});

  @override
  Widget build(BuildContext context) {
    final pourcentage = valeur.clamp(0, 100);

    return Semantics(
      label: 'Matching $pourcentage %',
      excludeSemantics: true,
      child: SizedBox(
        width: taille,
        height: taille,
        child: CustomPaint(
          painter: _GaugePainter(pourcentage / 100, taille / 11),
          child: Center(
            child: Text(
              '$pourcentage %',
              style: TextStyle(
                color: AppColors.nuit,
                fontWeight: FontWeight.bold,
                fontSize: taille / 4.6,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double fraction;
  final double epaisseur;

  _GaugePainter(this.fraction, this.epaisseur);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(epaisseur / 2);

    final piste = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = epaisseur
      ..color = AppColors.violetClair;
    canvas.drawArc(rect, 0, 2 * math.pi, false, piste);

    if (fraction <= 0) return;

    final angle = 2 * math.pi * fraction;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = epaisseur
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.max(angle, 0.01),
        colors: const [AppColors.violet, AppColors.corail],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);
    canvas.drawArc(rect, -math.pi / 2, angle, false, arc);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter ancien) =>
      ancien.fraction != fraction || ancien.epaisseur != epaisseur;
}

/// Barre de progression au dégradé de la marque.
class MatchingBar extends StatelessWidget {
  final int valeur;

  const MatchingBar({super.key, required this.valeur});

  @override
  Widget build(BuildContext context) {
    final fraction = valeur.clamp(0, 100) / 100;

    return Semantics(
      label: 'Compétences possédées : $valeur %',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: Container(
          height: 8,
          color: AppColors.violetClair,
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: fraction,
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.accentDegrade,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Badge de compétence : pleine si le développeur la possède, en pointillé rose sinon.
class MatchingSkillChip extends StatelessWidget {
  final String texte;
  final bool possedee;
  final bool surFondSombre;

  const MatchingSkillChip({
    super.key,
    required this.texte,
    this.possedee = true,
    this.surFondSombre = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color fond;
    final Color couleurTexte;
    final Border? bordure;

    if (surFondSombre) {
      fond = Colors.white.withValues(alpha: 0.14);
      couleurTexte = Colors.white;
      bordure = Border.all(color: Colors.white.withValues(alpha: 0.3));
    } else if (possedee) {
      fond = AppColors.violetClair;
      couleurTexte = AppColors.violet;
      bordure = null;
    } else {
      fond = Colors.white;
      couleurTexte = AppColors.corail;
      bordure = Border.all(color: AppColors.corail);
    }

    return Semantics(
      label: surFondSombre
          ? 'Compétence demandée : $texte'
          : (possedee
                ? 'Compétence possédée : $texte'
                : 'Compétence manquante : $texte'),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: fond,
          border: bordure,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!surFondSombre && possedee) ...[
              Icon(Icons.check, size: 14, color: couleurTexte),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                texte,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: couleurTexte,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
