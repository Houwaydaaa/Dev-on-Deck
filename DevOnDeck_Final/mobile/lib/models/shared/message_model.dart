class MessageModel {
  final int id;
  final int expediteurId;
  final int destinataireId;
  final String expediteurNom;
  final String destinataireNom;
  final String contenu;
  final bool lue;
  final String dateCreation;

  MessageModel({
    required this.id, required this.expediteurId, required this.destinataireId,
    required this.expediteurNom, required this.destinataireNom,
    required this.contenu, required this.lue, required this.dateCreation,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: (json['id'] as num).toInt(),
      expediteurId: (json['expediteurId'] as num).toInt(),
      destinataireId: (json['destinataireId'] as num).toInt(),
      expediteurNom: json['expediteurNom'].toString(),
      destinataireNom: json['destinataireNom'].toString(),
      contenu: json['contenu'].toString(),
      lue: json['lue'] == true,
      dateCreation: json['dateCreation'].toString(),
    );
  }
}
