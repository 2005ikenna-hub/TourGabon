import '../models/repositories/utilisateur_repository.dart';
import '../models/utilisateur.dart';

class AuthController {
  AuthController({UtilisateurRepository? repository})
    : _repository = repository ?? UtilisateurRepository();

  final UtilisateurRepository _repository;
  Utilisateur? _utilisateur;

  Utilisateur? get utilisateur => _utilisateur;
  bool get estConnecte => _utilisateur != null;
  String get langue => _utilisateur?.langue ?? 'fr';

  Future<void> inscrire({
    required String nom,
    required String email,
    required String motDePasse,
    required String type,
    required String langue,
  }) {
    return _repository.inscrire(
      nom: nom,
      email: email,
      motDePasse: motDePasse,
      type: type,
      langue: langue,
    );
  }

  Future<Utilisateur> connecter(String email, String motDePasse) async {
    final user = await _repository.connecter(email, motDePasse);
    _utilisateur = user;
    return user;
  }

  Future<Utilisateur> modifierProfil({
    required String nom,
    required String langue,
  }) async {
    final user = await _repository.modifierProfil(nom: nom, langue: langue);
    _utilisateur = user;
    return user;
  }

  void deconnecter() {
    _repository.deconnecter();
    _utilisateur = null;
  }
}
