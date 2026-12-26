import 'package:devondeck_mobile/theme/app_theme.dart';
import 'package:devondeck_mobile/widgets/communication.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:devondeck_mobile/models/auth/user_session.dart';
import 'package:devondeck_mobile/models/shared/message_model.dart';
import 'package:devondeck_mobile/services/message_service.dart';

class MessagesScreen extends StatefulWidget {
  final UserSession session;
  final int? destinataireId;
  final String? destinataireNom;
  final bool showAppBar;
  final bool modeDemo;
  final MessageService? service;

  const MessagesScreen(
      {super.key,
      required this.session,
      this.service,
      this.destinataireId,
      this.destinataireNom,
      this.showAppBar = true,
      this.modeDemo = false});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  late final MessageService _service = widget.service ?? MessageService();
  final TextEditingController _texte = TextEditingController();
  List<MessageModel> _messages = [];
  int? get _contact => widget.destinataireId;
  String _recherche = '';
  bool _filtre = false;
  bool _recharger = false;
  String? _erreur;
  bool _chargement = true;
  bool _envoi = false;
  bool _actualisation = false;
  Timer? _timer;

  int? get _monId => int.tryParse(widget.session.id);

  @override
  void initState() {
    super.initState();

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
    if (widget.modeDemo || !mounted) return;
    if (_actualisation) {
      _recharger = true;
      return;
    }
    _actualisation = true;
    try {
      final resultat = await _service.lister(widget.session);
      if (!mounted) return;
      setState(() {
        _messages = resultat
          ..sort((a, b) {
            final ordre = b.dateCreation.compareTo(a.dateCreation);
            return ordre == 0 ? b.id.compareTo(a.id) : ordre;
          });
        _erreur = null;
      });
    } catch (e) {
      if (mounted) setState(() => _erreur = e.toString());
    } finally {
      _actualisation = false;
      if (_recharger) {
        _recharger = false;
        _charger();
      }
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

  Widget _liste() {
    final derniers = <int, MessageModel>{};
    final nonLus = <int, int>{};
    for (final m in _messages) {
      final id = m.expediteurId == _monId ? m.destinataireId : m.expediteurId;
      derniers.putIfAbsent(id, () => m);
      if (m.destinataireId == _monId && !m.lue) {
        nonLus[id] = (nonLus[id] ?? 0) + 1;
      }
    }
    String nom(MessageModel m) =>
        m.expediteurId == _monId ? m.destinataireNom : m.expediteurNom;
    final lignes = derniers.entries
        .where((e) =>
            (!_filtre || nonLus.containsKey(e.key)) &&
            nom(e.value).toLowerCase().contains(_recherche))
        .toList();
    return RefreshIndicator(
        onRefresh: _charger,
        child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(14),
            children: [
              Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      gradient: AppColors.heroDegrade,
                      borderRadius: BorderRadius.circular(22)),
                  child: TextField(
                      onChanged: (v) =>
                          setState(() => _recherche = v.trim().toLowerCase()),
                      decoration: const InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Rechercher un contact'))),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                    child: FiltresLecture(
                        nombre: nonLus.values.fold<int>(0, (a, b) => a + b),
                        filtre: _filtre,
                        changer: (v) => setState(() => _filtre = v))),
                IconButton(
                    onPressed: _charger,
                    tooltip: 'Actualiser',
                    icon: const Icon(Icons.refresh))
              ]),
              if (lignes.isEmpty && !_chargement)
                Padding(
                    padding: const EdgeInsets.all(28),
                    child: Center(
                        child: Text(_recherche.isNotEmpty
                            ? 'Aucun résultat'
                            : _filtre
                                ? 'Aucun message non lu'
                                : 'Aucune conversation'))),
              for (final e in lignes)
                Card(
                    elevation: 0,
                    color: Colors.white,
                    child: ListTile(
                        leading: AvatarContact(nom(e.value)),
                        title: Text(nom(e.value),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontWeight: nonLus.containsKey(e.key)
                                    ? FontWeight.bold
                                    : FontWeight.w500)),
                        subtitle: Text(
                            '${e.value.expediteurId == _monId ? "Vous : " : ""}${e.value.contenu}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        trailing:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(
                              dateCourte(
                                  DateTime.tryParse(e.value.dateCreation)),
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.secondaire)),
                          if (nonLus.containsKey(e.key))
                            Badge.count(
                                count: nonLus[e.key]!,
                                backgroundColor: AppColors.violet)
                        ]),
                        onTap: () async {
                          FocusScope.of(context).unfocus();
                          _timer?.cancel();
                          await Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => MessagesScreen(
                                  session: widget.session,
                                  service: _service,
                                  destinataireId: e.key,
                                  destinataireNom: nom(e.value))));
                          if (!mounted) return;
                          _charger();
                          _timer = Timer.periodic(
                              const Duration(seconds: 10), (_) => _charger());
                        }))
            ]));
  }

  Widget _discussion() {
    final messages = _messages
        .where(
            (m) => m.expediteurId == _contact || m.destinataireId == _contact)
        .toList();
    return Column(children: [
      Expanded(
          child: messages.isEmpty
              ? Center(
                  child: Text(_chargement ? '' : 'Envoyez le premier message'))
              : ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(14),
                  itemCount: messages.length,
                  itemBuilder: (context, i) {
                    final m = messages[i], moi = m.expediteurId == _monId;
                    final date = DateTime.tryParse(m.dateCreation)?.toLocal();
                    return Align(
                        alignment:
                            moi ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                            constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.sizeOf(context).width * .78),
                            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                                color: moi ? AppColors.violet : Colors.white,
                                borderRadius: BorderRadius.circular(19)
                                    .copyWith(
                                        bottomRight:
                                            Radius.circular(moi ? 4 : 19),
                                        bottomLeft:
                                            Radius.circular(moi ? 19 : 4))),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(m.contenu,
                                      style: TextStyle(
                                          color: moi
                                              ? Colors.white
                                              : AppColors.nuit,
                                          fontSize: 16)),
                                  const SizedBox(height: 4),
                                  Text(
                                      [
                                        dateCourte(date),
                                        if (date != null &&
                                            !DateUtils.isSameDay(
                                                date, DateTime.now()))
                                          MaterialLocalizations.of(context)
                                              .formatTimeOfDay(
                                                  TimeOfDay.fromDateTime(date),
                                                  alwaysUse24HourFormat: true),
                                        if (moi) m.lue ? 'Lu' : 'Envoyé'
                                      ].join(' · '),
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: moi
                                              ? Colors.white70
                                              : AppColors.secondaire)),
                                  if (!moi && !m.lue)
                                    TextButton(
                                        onPressed: () => _lire(m.id),
                                        child: const Text('Marquer comme lu'))
                                ])));
                  })),
      Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(
                child: TextField(
                    controller: _texte,
                    readOnly: _envoi,
                    maxLength: 2000,
                    minLines: 1,
                    maxLines: 3,
                    decoration: const InputDecoration(
                        hintText: 'Votre message',
                        counterText: '',
                        filled: true,
                        fillColor: Colors.white))),
            const SizedBox(width: 8),
            ValueListenableBuilder(
                valueListenable: _texte,
                builder: (context, v, child) => IconButton.filled(
                    tooltip: 'Envoyer',
                    onPressed:
                        _envoi || v.text.trim().isEmpty ? null : _envoyer,
                    icon: const Icon(Icons.send_rounded)))
          ]))
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final contenu = widget.modeDemo
        ? const Center(
            child: Text('Connectez-vous pour utiliser les messages.'))
        : Column(children: [
            if (_chargement) const LinearProgressIndicator(),
            if (_erreur != null)
              TextButton(
                  onPressed: _charger, child: Text('$_erreur · Réessayer')),
            Expanded(child: _contact == null ? _liste() : _discussion())
          ]);
    final nom = widget.destinataireNom ?? 'Contact';
    return widget.showAppBar
        ? Scaffold(
            backgroundColor: AppColors.lavande,
            appBar: AppBar(
                backgroundColor: AppColors.violet,
                foregroundColor: Colors.white,
                title: _contact == null
                    ? const Text('Messages')
                    : Row(children: [
                        AvatarContact(nom),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text(nom,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white)))
                      ])),
            body: SafeArea(child: contenu))
        : contenu;
  }
}
