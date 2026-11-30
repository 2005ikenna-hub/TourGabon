// lib/models/utilisateur.dart
class Utilisateur {
  final String id;
  final String nom;
  final String email;
  final String type; // 'Étranger', 'Local', 'Influenceur' ou 'Admin'
  final String langue; // code de langue : 'fr' ou 'en'

  Utilisateur({
    required this.id,
    required this.nom,
    required this.email,
    required this.type,
    required this.langue,
  });

  bool get estAdmin => type == 'Admin';
  bool get estInfluenceur => type == 'Influenceur';
  bool get estLocal => type == 'Local';
  bool get estEtranger => type == 'Étranger';

  /// Droits d'accès et d'action
  bool get peutAjouterSite => estAdmin || estInfluenceur;
  bool get peutAjouterEvenement => estAdmin || estInfluenceur || estLocal;
  bool get peutGererUtilisateurs => estAdmin;

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      id: json['id'].toString(),
      nom: json['nom'] as String,
      email: json['email'] as String,
      type: json['type'] as String,
      langue: (json['langue_preference'] ?? json['langue']) as String? ?? 'fr',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'email': email,
      'type': type,
      'langue_preference': langue,
    };
  }
}
