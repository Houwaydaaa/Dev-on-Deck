
/// Modèle d'une offre d'emploi renvoyée par le backend Spring Boot.
/// Compatible avec les noms français du DTO et les anciens noms anglais.

class Offer {
  final int id;
  final String title;
  final String description;
  final String details;
  final String company;
  final String companyDescription;
  final String location;
  final String contractType;
  final String workMode;
  final String duration;
  final String experience;
  final String salary;
  final String status;
  final String publishedDate;
  final String deadline;
  final List<String> skills;
  final List<String> missions;
  final List<String> profile;
  final List<String> advantages;

  const Offer({
    required this.id,
    required this.title,
    required this.description,
    required this.details,
    required this.company,
    required this.companyDescription,
    required this.location,
    required this.contractType,
    required this.workMode,
    required this.duration,
    required this.experience,
    required this.salary,
    required this.status,
    required this.publishedDate,
    required this.deadline,
    required this.skills,
    required this.missions,
    required this.profile,
    required this.advantages,
  });

  /// Récupère une valeur en acceptant les deux formats de noms.
  factory Offer.fromJson(Map<String, dynamic> json) {
    String texte(String francais, [String? anglais]) {
      final valeur = json[francais] ?? (anglais == null ? null : json[anglais]);
      return valeur?.toString() ?? '';
    }

    /// Convertit une chaîne multilignes OU une liste JSON en List<String>.
    List<String> liste(String francais, [String? anglais]) {
      final valeur = json[francais] ?? (anglais == null ? null : json[anglais]);

      if (valeur == null) return [];

      if (valeur is List) {
        return valeur
            .map((element) => element.toString().trim())
            .where((element) => element.isNotEmpty)
            .toList();
      }

      return valeur
          .toString()
          .split(RegExp(r'[\r\n]+'))
          .map((element) => element.trim())
          .where((element) => element.isNotEmpty)
          .toList();
    }

    return Offer(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: texte('titre', 'title'),
      description: texte('descriptionCourte', 'description'),
      details: texte('descriptionDetaillee', 'details'),
      company: texte('entreprise', 'company'),
      companyDescription: texte('descriptionEntreprise', 'companyDescription'),
      location: texte('lieu', 'location'),
      contractType: texte('typeContrat', 'contractType'),
      workMode: texte('modeTravail', 'workMode'),
      duration: texte('duree', 'duration'),
      experience: texte('experience'),
      salary: texte('salaire', 'salary'),
      status: texte('statut', 'status'),
      publishedDate: texte('datePublication', 'publishedDate'),
      deadline: texte('dateLimite', 'deadline'),
      skills: liste('competences', 'skills'),
      missions: liste('missions'),
      profile: liste('profilRecherche', 'profile'),
      advantages: liste('avantages', 'advantages'),
    );
  }
}
