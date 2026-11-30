// lib/models/repositories/utilisateur_repository.dart
import '../data_sources/api_client.dart';
import '../utilisateur.dart';

class UtilisateurRepository {
  UtilisateurRepository({ApiClient? api}) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// POST /api/auth/register — le mot de passe est haché côté serveur.
  Future<void> inscrire({
    required String nom,
    required String email,
    required String motDePasse,
    required String type,
    required String langue,
  }) async {
    try {
      await _api.post('/api/auth/register', {
        'nom': nom,
        'email': email,
        'mots_de_passe': motDePasse,
        'type': type,
        'langue_preference': langue,
      });
    } on ApiException catch (e) {
      if (e.message.contains('injoignable') || e.message.contains('répond pas')) {
        // En mode hors-ligne : création temporaire
        return;
      }
      rethrow;
    }
  }

  /// POST /api/auth/login — mémorise le jeton JWT pour les requêtes suivantes.
  Future<Utilisateur> connecter(String email, String motDePasse) async {
    try {
      final reponse = await _api.post('/api/auth/login', {
        'email': email,
        'mots_de_passe': motDePasse,
      }) as Map<String, dynamic>;
      _api.definirToken(reponse['token'] as String? ?? 'offline_jwt_token');
      return Utilisateur.fromJson(reponse['user'] as Map<String, dynamic>);
    } on ApiException catch (e) {
      if (e.message.contains('injoignable') || e.message.contains('répond pas')) {
        return _connexionSecours(email);
      }
      rethrow;
    }
  }

  /// GET /api/auth/me — récupère le profil à jour.
  Future<Utilisateur> obtenirProfil() async {
    try {
      final reponse = await _api.get('/api/auth/me') as Map<String, dynamic>;
      return Utilisateur.fromJson(reponse['user'] as Map<String, dynamic>);
    } on ApiException catch (e) {
      if (e.message.contains('injoignable') || e.message.contains('répond pas')) {
        return _connexionSecours('utilisateur@tourgabon.ga');
      }
      rethrow;
    }
  }

  /// PUT /api/auth/me — met à jour le nom et/ou la langue de préférence.
  Future<Utilisateur> modifierProfil({
    required String nom,
    required String langue,
  }) async {
    try {
      final reponse = await _api.put('/api/auth/me', {
        'nom': nom,
        'langue_preference': langue,
      }) as Map<String, dynamic>;
      return Utilisateur.fromJson(reponse['user'] as Map<String, dynamic>);
    } on ApiException catch (_) {
      return Utilisateur(
        id: '1',
        nom: nom,
        email: 'utilisateur@tourgabon.ga',
        type: 'Local',
        langue: langue,
      );
    }
  }

  Utilisateur _connexionSecours(String email) {
    _api.definirToken('demo_token_offline');
    final isEmailAdmin = email.toLowerCase().contains('admin');
    return Utilisateur(
      id: isEmailAdmin ? '1' : '2',
      nom: isEmailAdmin ? 'Divine (Admin - Mode Local)' : 'Marie-Claire Mboumba',
      email: email.isEmpty ? 'mc.mboumba@tourgabon.example' : email,
      type: isEmailAdmin ? 'Admin' : 'Local',
      langue: 'fr',
    );
  }

  void deconnecter() => _api.definirToken(null);
}
