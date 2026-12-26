import 'package:flutter/material.dart';

import 'package:devondeck_mobile/models/shared/offer.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/services/offer_service.dart';
import 'package:devondeck_mobile/theme/app_theme.dart';
import 'package:devondeck_mobile/widgets/app_widgets.dart';

/// Formulaire partagé pour la création et la modification d'une offre.
class OfferFormScreen extends StatefulWidget {
  final UserSession session;
  final Offer? offer;
  final OfferService? service;
  final bool showAppBar;

  const OfferFormScreen({
    super.key,
    required this.session,
    this.offer,
    this.service,
    this.showAppBar = true,
  });

  @override
  State<OfferFormScreen> createState() => _OfferFormScreenState();
}

class _OfferFormScreenState extends State<OfferFormScreen> {
  late final OfferService _service = widget.service ?? OfferService();
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  String _contractType = '';
  String _workMode = '';
  DateTime? _deadline;
  bool _saving = false;
  String? _error;

  bool get _editing => widget.offer != null;

  @override
  void initState() {
    super.initState();
    final offer = widget.offer;
    _contractType = offer?.contractType ?? '';
    _workMode = offer?.workMode ?? '';
    _deadline = _parseDate(offer?.deadline ?? '');
    _init('title', offer?.title ?? '');
    _init('location', offer?.location ?? '');
    _init('experience', offer?.experience ?? '');
    _init('duration', offer?.duration ?? '');
    _init('salary', offer?.salary ?? '');
    _init('description', offer?.description ?? '');
    _init('companyDescription', offer?.companyDescription ?? '');
    _init('details', offer?.details ?? '');
    _init('missions', offer?.missions.join('\n') ?? '');
    _init('profile', offer?.profile.join('\n') ?? '');
    _init('skills', offer?.skills.join('\n') ?? '');
    _init('advantages', offer?.advantages.join('\n') ?? '');
  }

  void _init(String key, String value) {
    _controllers[key] = TextEditingController(text: value);
  }

  DateTime? _parseDate(String value) {
    if (value.isEmpty) return null;
    final parts = value.split('/');
    if (parts.length == 3) {
      return DateTime.tryParse('${parts[2]}-${parts[1]}-${parts[0]}');
    }
    return DateTime.tryParse(value);
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _dateIso(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  String _lines(String key) => _controllers[key]!.text.trim();

  Map<String, dynamic> _payload() => {
        'titre': _lines('title'),
        'lieu': _lines('location'),
        'descriptionCourte': _lines('description'),
        'descriptionEntreprise': _lines('companyDescription'),
        'typeContrat': _contractType,
        'modeTravail': _workMode,
        'experience': _lines('experience'),
        'duree': _lines('duration'),
        'salaire': _lines('salary'),
        'dateLimite': _deadline == null ? null : _dateIso(_deadline!),
        'descriptionDetaillee': _lines('details'),
        'missions': _lines('missions'),
        'profilRecherche': _lines('profile'),
        'competences': _lines('skills'),
        'avantages': _lines('advantages'),
      };

  Future<void> _choisirDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 10),
      helpText: 'Date limite de candidature',
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    if (_contractType.isEmpty) {
      setState(() => _error = 'Veuillez choisir un type de contrat.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (_editing) {
        await _service.updateOffer(widget.offer!.id, _payload(), widget.session);
      } else {
        await _service.createOffer(_payload(), widget.session);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_editing
            ? 'Offre modifiée avec succès.'
            : 'Offre publiée avec succès.'),
      ));
      if (widget.showAppBar) {
        Navigator.of(context).pop(true);
      } else {
        for (final controller in _controllers.values) {
          controller.clear();
        }
        setState(() {
          _contractType = '';
          _workMode = '';
          _deadline = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _champ(String key, String label, String hint,
      {int lignes = 1, bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: _controllers[key],
        minLines: lignes == 1 ? 1 : lignes,
        maxLines: lignes,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: label, hintText: hint),
        validator: required
            ? (value) => value == null || value.trim().isEmpty
                ? 'Ce champ est obligatoire.'
                : null
            : null,
      ),
    );
  }

  Widget _section(String title, String description, List<Widget> children) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(
                color: AppColors.nuit, fontSize: 18, fontWeight: FontWeight.bold,
              )),
              const SizedBox(height: 6),
              Text(description, style: const TextStyle(
                color: AppColors.secondaire, height: 1.4,
              )),
              const SizedBox(height: 18),
              ...children,
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(title: Text(_editing ? 'Modifier une offre' : 'Publier une offre'))
          : null,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.fondDegrade),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    Text(_editing ? 'Modifier votre annonce' : 'Publier une nouvelle offre',
                      style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: AppColors.nuit)),
                    const SizedBox(height: 8),
                    const Text('Présentez clairement le poste et le profil recherché.',
                      style: TextStyle(color: AppColors.secondaire)),
                    const SizedBox(height: 20),
                    _section('1. Informations générales', 'Présentez le poste et les conditions proposées.', [
                      _champ('title', 'Titre du poste *', 'Ex. : Développeur Full Stack', required: true),
                      _champ('location', 'Lieu de travail *', 'Ex. : Bizerte, Tunis...', required: true),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: DropdownButtonFormField<String>(
                          initialValue: _contractType.isEmpty ? null : _contractType,
                          decoration: const InputDecoration(labelText: 'Type de contrat *'),
                          items: const ['CDI', 'CDD', 'Stage', 'Freelance', 'Alternance']
                              .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                          onChanged: (v) => setState(() => _contractType = v ?? ''),
                        ),
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: _workMode.isEmpty ? null : _workMode,
                        decoration: const InputDecoration(labelText: 'Mode de travail'),
                        items: const ['Présentiel', 'Distanciel', 'Hybride']
                            .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                        onChanged: (v) => setState(() => _workMode = v ?? ''),
                      ),
                      const SizedBox(height: 14),
                      _champ('experience', 'Expérience demandée', 'Ex. : Débutant, 2 ans...'),
                      _champ('duration', 'Durée', 'Ex. : 6 mois'),
                      _champ('salary', 'Salaire', 'Ex. : Selon le profil'),
                      OutlinedButton.icon(
                        onPressed: _choisirDate,
                        icon: const Icon(Icons.calendar_month),
                        label: Text(_deadline == null
                            ? 'Choisir la date limite (facultatif)'
                            : 'Date limite : ${_deadline!.day.toString().padLeft(2, '0')}/${_deadline!.month.toString().padLeft(2, '0')}/${_deadline!.year}'),
                      ),
                      if (_deadline != null)
                        Align(alignment: Alignment.centerRight,
                          child: TextButton(onPressed: () => setState(() => _deadline = null), child: const Text('Effacer la date'))),
                    ]),
                    _section('2. Description de l’offre', 'Donnez aux développeurs une vision claire de l’opportunité.', [
                      _champ('description', 'Description courte *', 'Présentez brièvement le poste...', lignes: 3, required: true),
                      _champ('companyDescription', 'Présentation de l’entreprise', 'Présentez votre entreprise...', lignes: 4),
                      _champ('details', 'Description détaillée', 'Informations complémentaires...', lignes: 5),
                    ]),
                    _section('3. Missions et responsabilités', 'Une mission par ligne.', [
                      _champ('missions', 'Missions principales', 'Développer des applications...\nParticiper aux réunions...', lignes: 5),
                    ]),
                    _section('4. Profil recherché', 'Précisez les compétences et qualifications souhaitées.', [
                      _champ('skills', 'Compétences techniques', 'Java, React, SQL, Python...', lignes: 4),
                      _champ('profile', 'Qualifications et profil demandé', 'Formation en informatique...\nEsprit d’équipe...', lignes: 4),
                    ]),
                    _section('5. Avantages proposés', 'Présentez les avantages liés à cette opportunité.', [
                      _champ('advantages', 'Avantages', 'Formation continue...\nTélétravail...', lignes: 4),
                    ]),
                    if (_error != null) ...[
                      Padding(padding: const EdgeInsets.only(bottom: 14),
                        child: Text(_error!, style: const TextStyle(color: AppColors.erreur))),
                    ],
                    AppPrimaryButton(
                      texte: _saving ? 'Enregistrement...' : (_editing ? 'Enregistrer les modifications' : 'Publier mon offre'),
                      icone: _editing ? Icons.save_outlined : Icons.send_outlined,
                      chargement: _saving,
                      onPressed: _enregistrer,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
