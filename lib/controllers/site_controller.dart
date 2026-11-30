import '../models/repositories/site_catalog.dart';
import '../models/site_touristique.dart';

class SiteController {
  const SiteController(this._catalog, {this.langue = 'fr'});

  final SiteCatalog _catalog;
  final String langue;

  SiteCatalog get catalog => _catalog;

  Future<List<SiteTouristique>> obtenirSites() {
    return _catalog.obtenirSitesParLangue(langue);
  }

  Future<void> ajouterSite({
    required String nomFr,
    required String descriptionFr,
    required String categorie,
    required double latitude,
    required double longitude,
    required String urlPhotos,
  }) {
    return _catalog.creerSite(
      nomFr: nomFr,
      descriptionFr: descriptionFr,
      categorie: categorie,
      latitude: latitude,
      longitude: longitude,
      urlPhotos: urlPhotos,
    );
  }

  Future<void> supprimerSite(String id) {
    return _catalog.supprimerSite(id);
  }

  List<SiteTouristique> filtrerSites(
    List<SiteTouristique> sites, {
    String recherche = '',
    String categorie = 'Tout',
  }) {
    final normalizedQuery = recherche.trim().toLowerCase();

    return sites.where((site) {
      final matchesCategory =
          categorie == 'Tout' || site.categorie == categorie;
      final matchesQuery =
          normalizedQuery.isEmpty ||
          site.nom.toLowerCase().contains(normalizedQuery) ||
          site.description.toLowerCase().contains(normalizedQuery) ||
          site.categorie.toLowerCase().contains(normalizedQuery);

      return matchesCategory && matchesQuery;
    }).toList();
  }
}
