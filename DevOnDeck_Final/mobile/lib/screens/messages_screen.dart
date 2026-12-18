import 'dart:async';
import 'package:flutter/material.dart';
import '../models/user_session.dart';
import '../models/message_model.dart';
import '../services/message_service.dart';

class MessagesScreen extends StatefulWidget {
  final UserSession session;
  final int? destinataireId;
  final String? destinataireNom;
  final bool showAppBar;
  final bool modeDemo;

  const MessagesScreen({super.key, required this.session,
    this.destinataireId, this.destinataireNom,
    this.showAppBar = true, this.modeDemo = false});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final MessageService _service = MessageService();
  final TextEditingController _texte = TextEditingController();
  List<MessageModel> _messages = [];
  int? _contact;
  String? _erreur;
  bool _chargement = true;
  bool _envoi = false;
  bool _actualisation = false;
  Timer? _timer;

  int? get _monId => int.tryParse(widget.session.id);

  @override
  void initState() {
    super.initState();
    _contact = widget.destinataireId;
    if (!widget.modeDemo) {
      _charger();
      _timer = Timer.periodic(const Duration(seconds: 10), (_) => _charger());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _texte.dispose();
    super.dispose();
  }

  Future<void> _charger() async {
    if (_actualisation || widget.modeDemo) return;
    _actualisation = true;
    try {
      final resultat = await _service.lister(widget.session);
      if (!mounted) return;
      setState(() { _messages = resultat; _erreur = null; });
    } catch (e) {
      if (mounted) setState(() => _erreur = e.toString());
    } finally {
      _actualisation = false;
      if (mounted) setState(() => _chargement = false);
    }
  }

  Future<void> _envoyer() async {
    final contact = _contact;
    if (_envoi || contact == null || _texte.text.trim().isEmpty) return;
    setState(() => _envoi = true);
    try {
      await _service.envoyer(widget.session, contact, _texte.text.trim());
      if (!mounted) return;
      _texte.clear();
      await _charger();
    } catch (e) {
      if (mounted) setState(() => _erreur = e.toString());
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  Future<void> _lire(int id) async {
    try {
      await _service.lire(widget.session, id);
      await _charger();
    } catch (e) {
      if (mounted) setState(() => _erreur = e.toString());
    }
  }

  Widget _contenu() {
    if (widget.modeDemo) return const Center(child: Text('Connectez-vous pour utiliser les messages.'));
    final contacts = <int, String>{};
    if (widget.destinataireId != null) {
      contacts[widget.destinataireId!] = widget.destinataireNom ?? 'Développeur';
    }
    for (final m in _messages) {
      if (m.expediteurId == _monId) {
        contacts[m.destinataireId] = m.destinataireNom;
      } else {
        contacts[m.expediteurId] = m.expediteurNom;
      }
    }
    final historique = _messages.where((m) =>
      m.expediteurId == _contact || m.destinataireId == _contact).toList();
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Expanded(child: Text('Conversations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          IconButton(onPressed: _charger, tooltip: 'Actualiser', icon: const Icon(Icons.refresh)),
        ]),
        if (_erreur != null) Text(_erreur!, style: const TextStyle(color: Colors.red)),
        if (_chargement) const LinearProgressIndicator(),
        if (contacts.isEmpty && !_chargement) const Text('Aucune conversation.'),
        if (contacts.isNotEmpty)
          DropdownButton<int>(
            isExpanded: true, value: contacts.containsKey(_contact) ? _contact : null,
            hint: const Text('Sélectionner une conversation'),
            items: contacts.entries.map((c) {
              final nonLus = _messages.where((m) => m.expediteurId == c.key && !m.lue).length;
              return DropdownMenuItem(value: c.key, child: Text('${c.value}${nonLus > 0 ? " ($nonLus)" : ""}'));
            }).toList(),
            onChanged: (v) { setState(() => _contact = v); },
          ),
        Expanded(child: ListView.builder(
          itemCount: historique.length,
          itemBuilder: (context, index) {
            final m = historique[index];
            final moi = m.expediteurId == _monId;
            return Card(
              color: moi ? const Color(0xffeee8ff) : null,
              child: ListTile(
                title: Text(moi ? 'Vous' : m.expediteurNom),
                subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(m.contenu),
                  Text(m.dateCreation.replaceFirst('T', ' '), style: const TextStyle(fontSize: 11)),
                  if (moi) Text(m.lue ? 'Lu' : 'Envoyé'),
                  if (!moi && !m.lue) TextButton(onPressed: () => _lire(m.id), child: const Text('Marquer comme lu')),
                ]),
              ),
            );
          },
        )),
        if (_contact != null) ...[
          TextField(controller: _texte, maxLength: 2000, maxLines: 3,
            decoration: const InputDecoration(labelText: 'Votre message', border: OutlineInputBorder())),
          ElevatedButton(onPressed: _envoi ? null : _envoyer,
            child: Text(_envoi ? 'Envoi…' : 'Envoyer')),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contenu = _contenu();
    return widget.showAppBar
        ? Scaffold(appBar: AppBar(title: const Text('Messages')), body: contenu)
        : contenu;
  }
}
