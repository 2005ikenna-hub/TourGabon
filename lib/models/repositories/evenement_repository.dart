// lib/models/repositories/evenement_repository.dart
import '../data_sources/api_client.dart';
import '../evenement.dart';

class EvenementRepository {
  EvenementRepository({ApiClient? api}) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// GET /api/evenements — récupérer tous les événements depuis la base de données via l'API (avec secours démo si hors-ligne)
  Future<List<Evenement>> obtenirEvenements({
    bool avenirSeulement = false,
    String langue = 'fr',
  }) async {
    try {
      final query = <String, String>{
        if (avenirSeulement) 'avenir': '1',
        'lang': langue,
      };
      final reponse = await _api.get(
        '/api/evenements',
        query: query,
      ) as Map<String, dynamic>;
      final data = reponse['data'] as List<dynamic>;
      if (data.isNotEmpty) {
        return data
            .map((json) => Evenement.fromJson(json as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Si l'API / base de données est injoignable, on utilise les données de secours
    }
    return langue == 'en' ? _evenementsDemoEn() : _evenementsDemoFr();
  }

  Future<List<Map<String, dynamic>>> obtenirAgendaActuel({
    String langue = 'fr',
  }) async {
    final evenements = await obtenirEvenements(
      avenirSeulement: true,
      langue: langue,
    );
    return evenements
        .map(
          (evenement) => {
            'id_evenement': evenement.id,
            'id_site': evenement.idSite,
            'nom_site': evenement.nomSite,
            'titre': evenement.titre,
            'description': evenement.description,
            'date_debut': evenement.dateDebut,
            'date_fin': evenement.dateFin,
          },
        )
        .toList();
  }

  /// POST /api/evenements — réservé aux comptes Admin, Influenceur et Local.
  Future<void> creerEvenement({
    required String idSite,
    required String titre,
    required String description,
    required String debut,
    required String fin,
  }) async {
    try {
      await _api.post('/api/evenements', {
        'id_site': int.tryParse(idSite) ?? 1,
        'titre': titre,
        'description': description,
        'date_debut': debut,
        'date_fin': fin,
      });
    } catch (_) {
      // Mode hors-ligne / démo
    }
  }

  List<Evenement> _evenementsDemoFr() {
    return const [
      Evenement(
        id: '1',
        idSite: '1',
        nomSite: 'Parc national de Loango',
        titre: 'Festival Safari & Biodiversité de Loango',
        description: 'Observation guidée de la faune sauvage et conférences écologiques pour promouvoir le tourisme durable.',
        dateDebut: '2026-07-15 09:00:00',
        dateFin: '2026-07-20 18:00:00',
      ),
      Evenement(
        id: '2',
        idSite: '2',
        nomSite: 'Pointe-Denis',
        titre: 'Nuit de la Culture et des Danses Akéla',
        description: 'Spectacle traditionnel de tambours, danses patrimoniales et dégustation culinaire locale au bord de l’océan.',
        dateDebut: '2026-08-10 19:00:00',
        dateFin: '2026-08-11 02:00:00',
      ),
      Evenement(
        id: '3',
        idSite: '3',
        nomSite: 'Parc national de la Lopé',
        titre: 'Marathon Éco-Trail de la Lopé',
        description: 'Course à pied sportive au cœur de la savane gabonaise pour sensibiliser à la protection environnementale.',
        dateDebut: '2026-09-05 07:00:00',
        dateFin: '2026-09-05 17:00:00',
      ),
    ];
  }

  List<Evenement> _evenementsDemoEn() {
    return const [
      Evenement(
        id: '1',
        idSite: '1',
        nomSite: 'Loango National Park',
        titre: 'Loango Safari & Biodiversity Festival',
        description: 'Guided wildlife observation and ecological conferences to promote sustainable tourism.',
        dateDebut: '2026-07-15 09:00:00',
        dateFin: '2026-07-20 18:00:00',
      ),
      Evenement(
        id: '2',
        idSite: '2',
        nomSite: 'Pointe-Denis',
        titre: 'Akéla Culture and Dance Night',
        description: 'Traditional drumming show, heritage dances, and local culinary tasting by the ocean.',
        dateDebut: '2026-08-10 19:00:00',
        dateFin: '2026-08-11 02:00:00',
      ),
      Evenement(
        id: '3',
        idSite: '3',
        nomSite: 'Lopé National Park',
        titre: 'Lopé Eco-Trail Marathon',
        description: 'Sporting footrace in the heart of the Gabonese savanna to raise environmental awareness.',
        dateDebut: '2026-09-05 07:00:00',
        dateFin: '2026-09-05 17:00:00',
      ),
    ];
  }
}
