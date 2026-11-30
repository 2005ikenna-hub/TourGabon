// lib/models/repositories/evenement_repository.dart
import '../data_sources/api_client.dart';
import '../evenement.dart';

class EvenementRepository {
  EvenementRepository({ApiClient? api}) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// GET /api/evenements — récupérer tous les événements
  Future<List<Evenement>> obtenirEvenements({bool avenirSeulement = false}) async {
    try {
      final query = avenirSeulement ? {'avenir': '1'} : null;
      final reponse = await _api.get('/api/evenements', query: query) as Map<String, dynamic>;
      final data = reponse['data'] as List<dynamic>;
      return data.map((json) => Evenement.fromJson(json as Map<String, dynamic>)).toList();
    } on ApiException catch (e) {
      if (e.message.contains('injoignable') || e.message.contains('répond pas')) {
        return _evenementsDemo();
      }
      rethrow;
    } catch (_) {
      return _evenementsDemo();
    }
  }

  /// POST /api/evenements — réservé aux comptes Admin, Influenceur et Local.
  Future<void> creerEvenement({
    required String idSite,
    required String titre,
    required String description,
    required String debut,
    required String fin,
  }) async {
    await _api.post('/api/evenements', {
      'id_site': int.tryParse(idSite) ?? 1,
      'titre': titre,
      'description': description,
      'date_debut': debut,
      'date_fin': fin,
    });
  }

  List<Evenement> _evenementsDemo() {
    return const [
      Evenement(
        id: '1',
        idSite: '1',
        nomSite: 'Parc national de Loango',
        titre: 'Festival Safari & Biodiversité de Loango',
        description:
            'Observation guidée de la faune sauvage et conférences écologiques pour promouvoir le tourisme durable.',
        dateDebut: '2026-07-15 09:00:00',
        dateFin: '2026-07-20 18:00:00',
      ),
      Evenement(
        id: '2',
        idSite: '2',
        nomSite: 'Pointe-Denis',
        titre: 'Nuit de la Culture et des Danses Akéla',
        description:
            'Spectacle traditionnel de tambours, danses patrimoniales et dégustation culinaire locale au bord de l’océan.',
        dateDebut: '2026-08-10 19:00:00',
        dateFin: '2026-08-11 02:00:00',
      ),
      Evenement(
        id: '3',
        idSite: '3',
        nomSite: 'Parc national de la Lopé',
        titre: 'Marathon Éco-Trail de la Lopé',
        description:
            'Course à pied sportive au cœur de la savane gabonaise pour sensibiliser à la protection environnementale.',
        dateDebut: '2026-09-05 07:00:00',
        dateFin: '2026-09-05 17:00:00',
      ),
    ];
  }
}
