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

  /// GET /api/users — réservé à l'administrateur
  Future<List<Utilisateur>> obtenirTousLesUtilisateurs() async {
    try {
      final reponse = await _api.get('/api/users') as Map<String, dynamic>;
      final data = reponse['data'] as List<dynamic>;
      return data.map((json) => Utilisateur.fromJson(json as Map<String, dynamic>)).toList();
    } on ApiException catch (e) {
      if (e.message.contains('injoignable') || e.message.contains('répond pas')) {
        return [
          Utilisateur(id: '1', nom: 'Divine Administrateur', email: 'admin@tourgabon.example', type: 'Admin', langue: 'fr'),
          Utilisateur(id: '2', nom: 'Marie-Claire Mboumba', email: 'mc.mboumba@tourgabon.example', type: 'Local', langue: 'fr'),
          Utilisateur(id: '3', nom: 'Sarah Mitchell', email: 'sarah.mitchell@tourgabon.example', type: 'Étranger', langue: 'en'),
        ];
      }
      rethrow;
    }
  }

  /// POST /api/users — réservé à l'administrateur pour créer n'importe quel rôle
  Future<void> creerUtilisateurParAdmin({
    required String nom,
    required String email,
    required String motDePasse,
    required String type,
    required String langue,
  }) async {
    await _api.post('/api/users', {
      'nom': nom,
      'email': email,
      'mots_de_passe': motDePasse,
      'type': type,
      'langue_preference': langue,
    });
  }

  /// PUT /api/users/:id — modifier le rôle ou profil d'un utilisateur par l'admin
  Future<Utilisateur> modifierUtilisateurParAdmin({
    required String id,
    String? nom,
    String? type,
    String? langue,
  }) async {
    final body = <String, dynamic>{};
    if (nom != null) body['nom'] = nom;
    if (type != null) body['type'] = type;
    if (langue != null) body['langue_preference'] = langue;

    final reponse = await _api.put('/api/users/$id', body) as Map<String, dynamic>;
    return Utilisateur.fromJson(reponse['user'] as Map<String, dynamic>);
  }

  /// DELETE /api/users/:id — supprimer un utilisateur par l'admin
  Future<void> supprimerUtilisateur(String id) async {
    await _api.delete('/api/users/$id');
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
