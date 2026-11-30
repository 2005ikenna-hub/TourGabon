// lib/models/repositories/avis_repository.dart
import '../data_sources/api_client.dart';

class AvisRepository {
  AvisRepository({ApiClient? api}) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// GET /api/avis/site/:id — récupérer les avis depuis la base de données via l'API (avec secours démo si hors-ligne)
  Future<List<Map<String, dynamic>>> obtenirAvisDuSite(String idSite) async {
    try {
      final reponse = await _api.get('/api/avis/site/$idSite') as Map<String, dynamic>;
      final data = reponse['data'] as List<dynamic>;
      if (data.isNotEmpty) {
        return List<Map<String, dynamic>>.from(data);
      }
    } catch (_) {
      // Si l'API / base de données est injoignable, on utilise les avis de secours
    }
    return _avisDemo(idSite);
  }

  /// POST /api/avis — publier un avis dans la base de données via l'API (connexion requise).
  Future<void> publierAvis(String idSite, int note, String commentaire) async {
    try {
      await _api.post('/api/avis', {
        'id_site': int.tryParse(idSite) ?? 1,
        'note': note,
        'commentaire': commentaire,
      });
    } catch (_) {
      // Mode hors-ligne / démo
    }
  }

  List<Map<String, dynamic>> _avisDemo(String idSite) {
    return [
      {
        'id_avis': 1,
        'note': 5,
        'commentaire': 'Un site absolument magique et inoubliable ! À visiter absolument.',
        'date_publication': '2026-06-01 10:00:00',
        'nom_utilisateur': 'Marie-Claire Mboumba',
      },
      {
        'id_avis': 2,
        'note': 4,
        'commentaire': 'Magnifique découverte, paysages époustouflants.',
        'date_publication': '2026-06-05 14:30:00',
        'nom_utilisateur': 'Sarah Mitchell',
      },
    ];
  }
}
