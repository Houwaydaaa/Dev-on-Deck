import 'package:flutter/material.dart';

import 'package:devondeck_mobile/models/auth/user_session.dart';
import '../../services/admin_service.dart';
import '../../services/api_exception.dart';

/// Écran de gestion des offres d'emploi réservé à l'administrateur.
class AdminOffresScreen extends StatefulWidget {
  final UserSession session;

  const AdminOffresScreen({
    super.key,
    required this.session,
  });

  @override
  State<AdminOffresScreen> createState() => _AdminOffresScreenState();
}

class _AdminOffresScreenState extends State<AdminOffresScreen> {
  late final AdminService _adminService;

  List<Map<String, dynamic>> _offres = [];
  bool _chargement = true;
  String? _erreur;

  final Set<int> _actionsEnCours = {};

  @override
  void initState() {
    super.initState();
    _adminService = AdminService(session: widget.session);
    _chargerOffres();
  }

  /// Charge les offres depuis le backend.
  Future<void> _chargerOffres() async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });

    try {
      final resultat = await _adminService.listerOffres(
        page: 0,
        size: 50,
      );

      final contenu = resultat['content'];

      if (contenu is! List) {
        throw const FormatException(
          'Format inattendu lors du chargement des offres.',
        );
      }

      if (!mounted) return;

      setState(() {
        _offres = contenu
            .map((element) => Map<String, dynamic>.from(element as Map))
            .toList();
        _chargement = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _erreur = e.message;
        _chargement = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erreur = 'Impossible de charger les offres. Vérifiez la connexion au serveur.';
        _chargement = false;
      });
    }
  }

  /// Confirme le changement de statut avant d'appeler le backend.
  Future<void> _confirmerStatut(Map<String, dynamic> offre) async {
    final int? id = int.tryParse(offre['id'].toString());

    if (id == null) {
      _message('Identifiant de l’offre invalide.');
      return;
    }

    final String statut = offre['status']?.toString() ?? 'FERMEE';
    final bool estOuverte = statut == 'OUVERTE';
    final String nouveauStatut = estOuverte ? 'FERMEE' : 'OUVERTE';

    final bool? confirmation = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(estOuverte ? 'Fermer cette offre ?' : 'Publier cette offre ?'),
        content: Text(
          estOuverte
              ? 'L’offre "${offre['title'] ?? ''}" ne sera plus ouverte aux candidatures.'
              : 'L’offre "${offre['title'] ?? ''}" sera de nouveau ouverte.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(estOuverte ? 'Fermer' : 'Publier'),
          ),
        ],
      ),
    );

    if (confirmation != true || !mounted) return;

    await _modifierStatut(id, nouveauStatut);
  }

  /// Modifie le statut de l'offre dans le backend.
  Future<void> _modifierStatut(int id, String statut) async {
    setState(() => _actionsEnCours.add(id));

    try {
      await _adminService.modifierStatutOffre(id, statut);

      if (!mounted) return;

      _message(
        statut == 'OUVERTE'
            ? 'Offre publiée avec succès.'
            : 'Offre fermée avec succès.',
      );

      await _chargerOffres();
    } on ApiException catch (e) {
      if (!mounted) return;
      _message(e.message);
    } catch (e) {
      if (!mounted) return;
      _message('Une erreur est survenue lors de la modification.');
    } finally {
      if (mounted) {
        setState(() => _actionsEnCours.remove(id));
      }
    }
  }

  /// Demande confirmation avant la suppression d'une offre.
  Future<void> _confirmerSuppression(Map<String, dynamic> offre) async {
    final int? id = int.tryParse(offre['id'].toString());

    if (id == null) {
      _message('Identifiant de l’offre invalide.');
      return;
    }

    final bool? confirmation = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer cette offre ?'),
        content: Text(
          'Voulez-vous vraiment supprimer "${offre['title'] ?? 'cette offre'}" ?\n\n'
          'Si des candidatures existent, le backend peut fermer l’offre au lieu de la supprimer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirmation != true || !mounted) return;

    await _supprimerOffre(id);
  }

  /// Supprime ou ferme l'offre selon les règles du backend.
  Future<void> _supprimerOffre(int id) async {
    setState(() => _actionsEnCours.add(id));

    try {
      await _adminService.supprimerOffre(id);

      if (!mounted) return;

      _message('Opération effectuée. Actualisation des offres...');
      await _chargerOffres();
    } on ApiException catch (e) {
      if (!mounted) return;
      _message(e.message);
    } catch (e) {
      if (!mounted) return;
      _message('Une erreur est survenue lors de la suppression.');
    } finally {
      if (mounted) {
        setState(() => _actionsEnCours.remove(id));
      }
    }
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texte)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FA),
      appBar: AppBar(
        title: const Text(
          'Gestion des offres',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E1B2E),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: _chargement ? null : _chargerOffres,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _construireContenu(),
    );
  }

  Widget _construireContenu() {
    if (_chargement && _offres.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_erreur != null && _offres.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(_erreur!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _chargerOffres,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _chargerOffres,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _construireResume(),
          const SizedBox(height: 18),
          if (_offres.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('Aucune offre trouvée.')),
            )
          else
            ..._offres.map(_construireCarteOffre),
        ],
      ),
    );
  }

  /// Résumé des offres ouvertes et fermées.
  Widget _construireResume() {
    final ouvertes = _offres
        .where((o) => o['status']?.toString() == 'OUVERTE')
        .length;

    final fermees = _offres
        .where((o) => o['status']?.toString() == 'FERMEE')
        .length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Vue d’ensemble',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E1B2E),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _indicateur('Total', _offres.length, Colors.deepPurple),
              _indicateur('Ouvertes', ouvertes, Colors.green),
              _indicateur('Fermées', fermees, Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _indicateur(String titre, int nombre, Color couleur) {
    return Expanded(
      child: Column(
        children: [
          Text(
            nombre.toString(),
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: couleur,
            ),
          ),
          const SizedBox(height: 4),
          Text(titre, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }

  /// Carte d'une offre avec ses informations et ses actions.
  Widget _construireCarteOffre(Map<String, dynamic> offre) {
    final int? id = int.tryParse(offre['id'].toString());
    final String statut = offre['status']?.toString() ?? 'INCONNU';
    final bool estOuverte = statut == 'OUVERTE';
    final bool enCours = id != null && _actionsEnCours.contains(id);
    final Color couleur = estOuverte ? Colors.green : Colors.red;

    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFF0E8F5),
                  child: Icon(
                    Icons.work_outline,
                    color: Color(0xFF7B2D8E),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    offre['title']?.toString() ?? 'Sans titre',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: couleur.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statut,
                    style: TextStyle(
                      color: couleur,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _ligne(Icons.business_outlined, offre['company']),
            _ligne(Icons.location_on_outlined, offre['location']),
            _ligne(Icons.description_outlined, offre['contractType']),
            _ligne(Icons.calendar_today_outlined, offre['publishedDate']),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: enCours || id == null
                        ? null
                        : () => _confirmerStatut(offre),
                    icon: enCours
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            estOuverte ? Icons.lock_outline : Icons.publish,
                          ),
                    label: Text(
                      enCours
                          ? 'Traitement...'
                          : estOuverte
                              ? 'Fermer'
                              : 'Publier',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: estOuverte ? Colors.red : Colors.green,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Supprimer',
                  onPressed: enCours || id == null
                      ? null
                      : () => _confirmerSuppression(offre),
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _ligne(IconData icone, dynamic valeur) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icone, size: 17, color: Colors.black54),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              valeur?.toString().isNotEmpty == true
                  ? valeur.toString()
                  : 'Non renseigné',
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
