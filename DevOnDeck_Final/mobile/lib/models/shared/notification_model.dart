
class NotificationModel {
  final int id;
  final String titre;
  final String message;
  final String type;
  final bool lue;
  final DateTime? dateCreation;

  const NotificationModel({
    required this.id,
    required this.titre,
    required this.message,
    required this.type,
    required this.lue,
    this.dateCreation,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: (json['id'] as num).toInt(),
      titre: json['titre']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      lue: json['lue'] == true,
      dateCreation: json['dateCreation'] == null
          ? null
          : DateTime.tryParse(json['dateCreation'].toString()),
    );
  }
}