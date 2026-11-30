import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../site_touristique.dart';
import 'site_catalog.dart';

class CachedSiteCatalog implements SiteCatalog {
  CachedSiteCatalog(this.remote, this.fallback);

  final SiteCatalog remote;
  final SiteCatalog fallback;

  @override
  Future<List<SiteTouristique>> obtenirSitesParLangue(String codeLangue) async {
    final cacheKey = 'tourgabon_sites_$codeLangue';
    try {
      final sites = await remote.obtenirSitesParLangue(codeLangue);
      if (sites.isNotEmpty) {
        final preferences = await SharedPreferences.getInstance();
        await preferences.setString(
          cacheKey,
          jsonEncode(sites.map((site) => site.toJson()).toList()),
        );
        return sites;
      }
    } catch (_) {
      // Use the last successful response when the API is unavailable.
    }

    final preferences = await SharedPreferences.getInstance();
    final cached = preferences.getString(cacheKey);
    if (cached != null) {
      final decoded = jsonDecode(cached);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(SiteTouristique.fromJson)
            .toList();
      }
    }
    return fallback.obtenirSitesParLangue(codeLangue);
  }

  @override
  Future<void> creerSite({
    required String nomFr,
    required String descriptionFr,
    required String categorie,
    required double latitude,
    required double longitude,
    required String urlPhotos,
  }) async {
    await remote.creerSite(
      nomFr: nomFr,
      descriptionFr: descriptionFr,
      categorie: categorie,
      latitude: latitude,
      longitude: longitude,
      urlPhotos: urlPhotos,
    );
    await _clearCache();
  }

  @override
  Future<void> supprimerSite(String id) async {
    await remote.supprimerSite(id);
    await _clearCache();
  }

  Future<void> _clearCache() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove('tourgabon_sites_fr');
    await preferences.remove('tourgabon_sites_en');
  }
}
