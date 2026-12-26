import 'package:flutter/material.dart';

import 'package:devondeck_mobile/models/auth/user_session.dart';
import '../../services/admin_service.dart';
import '../../services/api_exception.dart';

/// Écran de gestion des comptes réservé à l'administrateur.
class AdminComptesScreen extends StatefulWidget {
  final UserSession session;

  const AdminComptesScreen({
    super.key,
    required this.session,
  });

  @override
  State<AdminComptesScreen> createState() => _AdminComptesScreenState();
}

class _AdminComptesScreenState extends State<AdminComptesScreen> {
  late final AdminService _adminService;

  List<Map<String, dynamic>> _comptes = [];
  bool _chargement = true;
  String? _erreur;

  // Identifie les comptes dont le statut est en cours de modification.
  final Set<int> _comptesEnCours = {};

  @override
  void initState() {
    super.initState();
    _adminService = AdminService(session: widget.session);
    _chargerComptes();
  }

  /// Charge les comptes depuis le backend Spring Boot.
  Future<void> _chargerComptes() async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });

    try {
      final result = await _adminService.listerComptes();

      if (!mounted) return;

      setState(() {
        _comptes = result;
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
        _erreur = 'Impossible de charger les comptes. Vérifiez la connexion au serveur.';
        _chargement = false;
      });
    }
  }

  /// Demande confirmation avant de modifier le statut d'un compte.
  Future<void> _confirmerModification(
    Map<String, dynamic> compte,
  ) async {
    final int? id = int.tryParse(compte['id'].toString());

    if (id == null) {
      _afficherMessage('Identifiant du compte invalide.');
      return;
    }

    final String statutActuel = compte['status']?.toString() ?? 'ACTIF';
    final bool estActif = statutActuel == 'ACTIF';

    final String nouveauStatut = estActif ? 'SUSPENDU' : 'ACTIF';
    final String action = estActif ? 'suspendre' : 'réactiver';

    final bool? confirmation = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(estActif ? 'Suspendre le compte ?' : 'Réactiver le compte ?'),
        content: Text(
          'Voulez-vous vraiment $action le compte de ${compte['name'] ?? 'cet utilisateur'} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: estActif ? Colors.red : Colors.green,
              foregroundColor: Colors.white,
            ),
            child: Text(estActif ? 'Suspendre' : 'Réactiver'),
          ),
        ],
      ),
    );

    if (confirmation != true || !mounted) return;

    await _modifierStatut(id, nouveauStatut);
  }

  /// Envoie la modification au backend puis recharge la liste.
  Future<void> _modifierStatut(int id, String nouveauStatut) async {
    setState(() => _comptesEnCours.add(id));

    try {
      await _adminService.modifierStatutCompte(id, nouveauStatut);

      if (!mounted) return;

      _afficherMessage(
        nouveauStatut == 'SUSPENDU'
            ? 'Compte suspendu avec succès.'
            : 'Compte réactivé avec succès.',
      );

      await _chargerComptes();
    } on ApiException catch (e) {
      if (!mounted) return;
      _afficherMessage(e.message);
    } catch (e) {
      if (!mounted) return;
      _afficherMessage('Une erreur est survenue lors de la modification.');
    } finally {
      if (mounted) {
        setState(() => _comptesEnCours.remove(id));
      }
    }
  }

  /// Affiche un message temporaire en bas de l'écran.
  void _afficherMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formaterDate(dynamic valeur) {
    if (valeur == null || valeur.toString().isEmpty) {
      return 'Date inconnue';
    }

    try {
      final date = DateTime.parse(valeur.toString()).toLocal();
      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year}';
    } catch (_) {
      return valeur.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FA),
      appBar: AppBar(
        title: const Text(
          'Gestion des comptes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E1B2E),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: _chargement ? null : _chargerComptes,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _construireContenu(),
    );
  }

  Widget _construireContenu() {
    if (_chargement && _comptes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_erreur != null && _comptes.isEmpty) {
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
                onPressed: _chargerComptes,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _chargerComptes,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _construireResume(),
          const SizedBox(height: 20),

          if (_comptes.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text('Aucun compte trouvé.'),
              ),
            )
          else
            ..._comptes.map(_construireCarteCompte),
        ],
      ),
    );
  }

  /// Affiche le nombre total de comptes et les comptes actifs.
  Widget _construireResume() {
    final actifs = _comptes
        .where((c) => c['status']?.toString() == 'ACTIF')
        .length;

    final suspendus = _comptes
        .where((c) => c['status']?.toString() == 'SUSPENDU')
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
              _indicateur('Total', _comptes.length, Colors.deepPurple),
              _indicateur('Actifs', actifs, Colors.green),
              _indicateur('Suspendus', suspendus, Colors.red),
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
          Text(
            titre,
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  /// Construit une carte pour chaque développeur ou organisation.
  Widget _construireCarteCompte(Map<String, dynamic> compte) {
    final int? id = int.tryParse(compte['id'].toString());
    final String statut = compte['status']?.toString() ?? 'INCONNU';
    final bool estActif = statut == 'ACTIF';
    final bool enCours = id != null && _comptesEnCours.contains(id);

    final String role = compte['role']?.toString() ?? 'Utilisateur';
    final bool estOrganisation = role.toUpperCase().contains('ORGANISATION');

    final Color couleurStatut = estActif ? Colors.green : Colors.red;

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
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFF0E8F5),
                  child: Icon(
                    estOrganisation ? Icons.business : Icons.person,
                    color: const Color(0xFF7B2D8E),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    compte['name']?.toString() ?? 'Sans nom',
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
                    color: couleurStatut.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statut,
                    style: TextStyle(
                      color: couleurStatut,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _ligneInformation(Icons.email_outlined, compte['email']),
            _ligneInformation(
              Icons.badge_outlined,
              estOrganisation ? 'Organisation' : 'Développeur',
            ),
            _ligneInformation(
              Icons.location_on_outlined,
              compte['location'] ?? 'Ville non renseignée',
            ),
            _ligneInformation(
              Icons.calendar_today_outlined,
              'Inscrit le : ${_formaterDate(compte['joinedAt'])}',
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: enCours || id == null
                    ? null
                    : () => _confirmerModification(compte),
                icon: enCours
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        estActif ? Icons.block : Icons.check_circle_outline,
                      ),
                label: Text(
                  enCours
                      ? 'Traitement...'
                      : estActif
                          ? 'Suspendre le compte'
                          : 'Réactiver le compte',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: estActif ? Colors.red : Colors.green,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ligneInformation(IconData icone, dynamic valeur) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icone, size: 17, color: Colors.black54),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              valeur?.toString() ?? 'Non renseigné',
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
