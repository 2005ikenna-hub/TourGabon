// lib/models/evenement.dart
class Evenement {
  final String id;
  final String idSite;
  final String nomSite;
  final String titre;
  final String description;
  final String dateDebut;
  final String dateFin;

  const Evenement({
    required this.id,
    required this.idSite,
    required this.nomSite,
    required this.titre,
    required this.description,
    required this.dateDebut,
    required this.dateFin,
  });

  factory Evenement.fromJson(Map<String, dynamic> json) {
    return Evenement(
      id: (json['id_evenement'] ?? json['id'] ?? '0').toString(),
      idSite: (json['id_site'] ?? '1').toString(),
      nomSite: json['nom_site'] as String? ?? 'Site touristique',
      titre: json['titre'] as String? ?? '',
      description: json['description'] as String? ?? '',
      dateDebut: json['date_debut']?.toString() ?? '',
      dateFin: json['date_fin']?.toString() ?? '',
    );
  }
}
