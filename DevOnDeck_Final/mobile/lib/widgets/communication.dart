import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

String dateCourte(DateTime? date) {
  if (date == null) return '';
  final d = date.toLocal(), now = DateTime.now();
  String deux(int i) => i.toString().padLeft(2, '0');
  if (DateUtils.isSameDay(d, now)) return '${deux(d.hour)}:${deux(d.minute)}';
  final jour = '${deux(d.day)}/${deux(d.month)}';
  return d.year == now.year ? jour : '$jour/${d.year}';
}

class FiltresLecture extends StatelessWidget {
  final int nombre;
  final bool filtre;
  final ValueChanged<bool> changer;
  const FiltresLecture(
      {super.key,
      required this.nombre,
      required this.filtre,
      required this.changer});
  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, children: [
        for (final actif in [false, true])
          ChoiceChip(
              showCheckmark: false,
              selected: filtre == actif,
              onSelected: (_) => changer(actif),
              selectedColor: AppColors.violet,
              labelStyle: TextStyle(
                  color: filtre == actif ? Colors.white : AppColors.violet,
                  fontWeight: FontWeight.w600),
              label: Text(actif ? 'Non lus · $nombre' : 'Tout'))
      ]);
}

class AvatarContact extends StatelessWidget {
  final String nom;
  const AvatarContact(this.nom, {super.key});
  @override
  Widget build(BuildContext context) => CircleAvatar(
      backgroundColor: AppColors.violetClair,
      foregroundColor: AppColors.violet,
      child: Text(
          nom.trim().isEmpty
              ? '?'
              : nom
                  .trim()
                  .split(RegExp(r'\s+'))
                  .take(2)
                  .map((s) => s.characters.first)
                  .join()
                  .toUpperCase(),
          style: const TextStyle(fontWeight: FontWeight.bold)));
}
