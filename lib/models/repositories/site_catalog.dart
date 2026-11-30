import '../site_touristique.dart';

abstract interface class SiteCatalog {
  Future<List<SiteTouristique>> obtenirSitesParLangue(String codeLangue);

  Future<void> creerSite({
    required String nomFr,
    required String descriptionFr,
    required String categorie,
    required double latitude,
    required double longitude,
    required String urlPhotos,
  });

  Future<void> supprimerSite(String id);
}
