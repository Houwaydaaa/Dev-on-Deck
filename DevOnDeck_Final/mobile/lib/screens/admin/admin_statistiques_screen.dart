import 'package:flutter/material.dart';

import 'package:devondeck_mobile/models/auth/user_session.dart';
import '../../services/admin_service.dart';
import '../../services/api_exception.dart';

/// Écran des statistiques globales de DevOnDeck.
class AdminStatistiquesScreen extends StatefulWidget {
  final UserSession session;

  const AdminStatistiquesScreen({
    super.key,
    required this.session,
  });

  @override
  State<AdminStatistiquesScreen> createState() =>
      _AdminStatistiquesScreenState();
}

class _AdminStatistiquesScreenState extends State<AdminStatistiquesScreen> {
  late final AdminService _adminService;

  Map<String, dynamic> _statistiques = {};
  bool _chargement = true;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _adminService = AdminService(session: widget.session);
    _chargerStatistiques();
  }

  /// Récupère les statistiques depuis le backend.
  Future<void> _chargerStatistiques() async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });

    try {
      final resultat = await _adminService.obtenirStatistiques();

      if (!mounted) return;

      setState(() {
        _statistiques = resultat;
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
        _erreur = 'Impossible de charger les statistiques. Vérifiez la connexion au serveur.';
        _chargement = false;
      });
    }
  }

  /// Convertit une valeur numérique reçue du backend en entier.
  int _nombre(String cle) {
    final valeur = _statistiques[cle];

    if (valeur is num) return valeur.toInt();

    return int.tryParse(valeur?.toString() ?? '') ?? 0;
  }

  /// Récupère les inscriptions mensuelles.
  List<Map<String, dynamic>> _inscriptionsMensuelles() {
    final donnees = _statistiques['monthlyRegistrations'];

    if (donnees is! List) return [];

    return donnees
        .whereType<Map>()
        .map((element) => Map<String, dynamic>.from(element))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FA),
      appBar: AppBar(
        title: const Text(
          'Statistiques',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E1B2E),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: _chargement ? null : _chargerStatistiques,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _construireContenu(),
    );
  }

  Widget _construireContenu() {
    if (_chargement && _statistiques.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_erreur != null && _statistiques.isEmpty) {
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
                onPressed: _chargerStatistiques,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _chargerStatistiques,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _titreSection('Vue générale'),
          const SizedBox(height: 12),
          _grilleStatistiques([
            _CarteDonnee(
              titre: 'Utilisateurs',
              valeur: _nombre('totalUsers'),
              icone: Icons.people_outline,
              couleur: const Color(0xFF7B2D8E),
            ),
            _CarteDonnee(
              titre: 'Développeurs',
              valeur: _nombre('developers'),
              icone: Icons.code,
              couleur: Colors.blue,
            ),
            _CarteDonnee(
              titre: 'Organisations',
              valeur: _nombre('organizations'),
              icone: Icons.business_outlined,
              couleur: Colors.orange,
            ),
            _CarteDonnee(
              titre: 'Administrateurs',
              valeur: _nombre('administrators'),
              icone: Icons.admin_panel_settings_outlined,
              couleur: Colors.teal,
            ),
          ]),
          const SizedBox(height: 24),

          _titreSection('Offres d’emploi'),
          const SizedBox(height: 12),
          _grilleStatistiques([
            _CarteDonnee(
              titre: 'Total des offres',
              valeur: _nombre('totalOffers'),
              icone: Icons.work_outline,
              couleur: const Color(0xFF7B2D8E),
            ),
            _CarteDonnee(
              titre: 'Publiées',
              valeur: _nombre('publishedOffers'),
              icone: Icons.check_circle_outline,
              couleur: Colors.green,
            ),
            _CarteDonnee(
              titre: 'Suspendues',
              valeur: _nombre('suspendedOffers'),
              icone: Icons.pause_circle_outline,
              couleur: Colors.red,
            ),
            _CarteDonnee(
              titre: 'Candidatures',
              valeur: _nombre('totalApplications'),
              icone: Icons.description_outlined,
              couleur: Colors.indigo,
            ),
          ]),
          const SizedBox(height: 24),

          _titreSection('Évolution des inscriptions'),
          const SizedBox(height: 12),
          _construireGraphique(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _titreSection(String titre) {
    return Text(
      titre,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1E1B2E),
      ),
    );
  }

  /// Présente les indicateurs dans une grille de deux colonnes.
  Widget _grilleStatistiques(List<_CarteDonnee> donnees) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: donnees.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.45,
      ),
      itemBuilder: (context, index) {
        final donnee = donnees[index];

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(donnee.icone, color: donnee.couleur, size: 25),
              Text(
                donnee.valeur.toString(),
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: donnee.couleur,
                ),
              ),
              Text(
                donnee.titre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Construit un graphique simple à partir des inscriptions mensuelles.
  Widget _construireGraphique() {
    final inscriptions = _inscriptionsMensuelles();

    if (inscriptions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Center(
          child: Text('Aucune donnée mensuelle disponible.'),
        ),
      );
    }

    final valeurs = inscriptions.map((element) {
      final valeur = element['users'];
      if (valeur is num) return valeur.toDouble();
      return double.tryParse(valeur?.toString() ?? '') ?? 0;
    }).toList();

    final double maximum = valeurs.isEmpty
        ? 1
        : valeurs.reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nouveaux utilisateurs par mois',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E1B2E),
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 190,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(inscriptions.length, (index) {
                final valeur = valeurs[index];
                final double hauteur = maximum <= 0
                    ? 0
                    : (valeur / maximum) * 125;

                final mois = inscriptions[index]['month']?.toString() ?? '';

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          valeur.toInt().toString(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          height: hauteur < 4 ? 4 : hauteur,
                          decoration: BoxDecoration(
                            color: const Color(0xFF7B2D8E),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          mois,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 9,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

/// Modèle local utilisé pour afficher une carte statistique.
class _CarteDonnee {
  final String titre;
  final int valeur;
  final IconData icone;
  final Color couleur;

  const _CarteDonnee({
    required this.titre,
    required this.valeur,
    required this.icone,
    required this.couleur,
  });
}
