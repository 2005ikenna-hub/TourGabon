import '../models/repositories/utilisateur_repository.dart';
import '../models/utilisateur.dart';

class AuthController {
  AuthController({UtilisateurRepository? repository})
      : _repository = repository ?? UtilisateurRepository();

  final UtilisateurRepository _repository;

  Utilisateur? utilisateur;

  /// Langue d'affichage : celle du profil connecté, sinon le français.
  String get langue => utilisateur?.langue ?? 'fr';

  bool get estConnecte => utilisateur != null;

  Future<void> inscrire({
    required String nom,
    required String email,
    required String motDePasse,
    required String type,
    required String langue,
  }) async {
    await _repository.inscrire(
      nom: nom.trim(),
      email: email.trim(),
      motDePasse: motDePasse,
      type: type,
      langue: langue,
    );
  }

  Future<Utilisateur> connecter(String email, String motDePasse) async {
    utilisateur = await _repository.connecter(email.trim(), motDePasse);
    return utilisateur!;
  }

  Future<Utilisateur> rafraichirProfil() async {
    if (!estConnecte) throw StateError('Utilisateur non connecté');
    utilisateur = await _repository.obtenirProfil();
    return utilisateur!;
  }

  Future<Utilisateur> modifierProfil({
    required String nom,
    required String langue,
  }) async {
    if (!estConnecte) throw StateError('Utilisateur non connecté');
    utilisateur = await _repository.modifierProfil(nom: nom.trim(), langue: langue);
    return utilisateur!;
  }

  void deconnecter() {
    _repository.deconnecter();
    utilisateur = null;
  }
}
