// Offre d'emploi renvoyée par GET /api/job-offers (mêmes champs que le web).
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

  factory Offer.fromJson(Map<String, dynamic> json) {
    List<String> liste(String cle) =>
        List<String>.from((json[cle] as List?) ?? const []);
    String texte(String cle) => (json[cle] ?? '').toString();

    return Offer(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: texte('title'),
      description: texte('description'),
      details: texte('details'),
      company: texte('company'),
      companyDescription: texte('companyDescription'),
      location: texte('location'),
      contractType: texte('contractType'),
      workMode: texte('workMode'),
      duration: texte('duration'),
      experience: texte('experience'),
      salary: texte('salary'),
      status: texte('status'),
      publishedDate: texte('publishedDate'),
      deadline: texte('deadline'),
      skills: liste('skills'),
      missions: liste('missions'),
      profile: liste('profile'),
      advantages: liste('advantages'),
    );
  }
}
