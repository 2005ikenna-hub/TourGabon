// lib/models/data_sources/site_photo_service.dart
// Fournit une vraie photo du Gabon pour chaque site touristique.
//
// Source : l'image principale de l'article Wikipédia du site (images libres de
// Wikimedia Commons). Pour chaque site, on essaie plusieurs articles candidats
// (français / anglais, puis la ville ou la région proche) jusqu'à en trouver un
// qui possède une image. Rien n'est stocké en dur : si une photo change sur
// Wikipédia, l'application la reprend automatiquement.
//
// Si le champ url_photos d'un site est renseigné (base de données), il garde la
// priorité : ce service n'est utilisé que lorsque url_photos est vide.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class SitePhotoService {
  SitePhotoService._();

  static final SitePhotoService instance = SitePhotoService._();

  /// Largeur demandée pour les miniatures (taille standard acceptée par Wikimedia).
  static const int _largeurPx = 960;
  static const Duration _delaiReponse = Duration(seconds: 8);
  static const Duration _delaiNouvelEssai = Duration(minutes: 1);

  /// id du site (même numérotation que database/donnees.sql et demo_site_catalog.dart)
  /// -> articles candidats, au format 'langue:Titre de l'article'.
  static const Map<String, List<String>> _articles = {
    '1': ['en:Loango National Park', 'fr:Parc national de Loango'],
    '2': ['en:Lopé National Park', 'fr:Parc national de la Lopé'],
    '3': [
      'en:Kongou Falls',
      'en:Ivindo National Park',
      'fr:Parc national d\'Ivindo',
    ],
    '4': [
      'en:Moukalaba-Doudou National Park',
      'fr:Parc national de Moukalaba-Doudou',
    ],
    '5': ['en:Mayumba National Park', 'fr:Parc national de Mayumba'],
    '6': ['en:Pongara National Park', 'fr:Parc national de Pongara'],
    '7': [
      'en:Monts de Cristal National Park',
      'fr:Parc national des Monts de Cristal',
    ],
    '8': ['en:Minkébé National Park', 'fr:Parc national de Minkébé'],
    '9': ['en:Akanda National Park', 'fr:Parc national d\'Akanda'],
    '10': [
      'en:Albert Schweitzer Hospital',
      'fr:Hôpital Albert-Schweitzer de Lambaréné',
      'fr:Lambaréné',
    ],
    '11': [
      'fr:Musée national des arts et traditions du Gabon',
      'en:Libreville',
    ],
    '12': ['fr:Église Saint-Michel de Nkembo', 'en:Libreville'],
    '13': [
      'fr:Marché de Mont-Bouët',
      'fr:Marché Mont-Bouët',
      'fr:Mont-Bouët',
      'en:Libreville',
    ],
    '14': [
      'fr:Boulevard Triomphal Omar Bongo',
      'fr:Boulevard triomphal',
      'en:Libreville',
    ],
    '15': ['fr:Cap Estérias', 'en:Cap Estérias'],
    '16': ['en:Fernan Vaz Lagoon', 'fr:Lagune Fernan Vaz', 'fr:Omboué'],
    '17': ['fr:Cap Lopez', 'en:Cap Lopez', 'fr:Port-Gentil'],
    '18': ['fr:Pointe-Denis', 'en:Pointe-Denis'],
  };

  final Map<String, Future<String?>> _cache = {};
  final Map<String, DateTime> _derniersEchecs = {};

  /// URL de la photo du site, ou null si aucune n'a pu être trouvée
  /// (l'appelant affiche alors son image de secours).
  Future<String?> photoPour(String idSite) {
    if (!_articles.containsKey(idSite)) return Future.value(null);

    final echec = _derniersEchecs[idSite];
    if (echec != null && DateTime.now().difference(echec) < _delaiNouvelEssai) {
      return Future.value(null);
    }
    return _cache.putIfAbsent(idSite, () => _chargerSansErreur(idSite));
  }

  Future<String?> _chargerSansErreur(String idSite) async {
    try {
      return await _chargerPremierePhoto(_articles[idSite]!);
    } catch (e) {
      // Réseau coupé, délai dépassé... : on réessaiera plus tard.
      debugPrint('SitePhotoService: photo du site $idSite indisponible ($e)');
      _derniersEchecs[idSite] = DateTime.now();
      _cache.remove(idSite);
      return null;
    }
  }

  Future<String?> _chargerPremierePhoto(List<String> candidats) async {
    for (final candidat in candidats) {
      final separateur = candidat.indexOf(':');
      final langue = candidat.substring(0, separateur);
      final titre = candidat.substring(separateur + 1);
      final url = await _photoDeArticle(langue, titre);
      if (url != null) return url;
    }
    return null;
  }

  Future<String?> _photoDeArticle(String langue, String titre) async {
    final uri = Uri.https('$langue.wikipedia.org', '/w/api.php', {
      'action': 'query',
      'format': 'json',
      'prop': 'pageimages',
      'piprop': 'thumbnail',
      'pithumbsize': '$_largeurPx',
      'redirects': '1',
      'titles': titre,
      'origin': '*', // autorise l'appel depuis Flutter Web (CORS)
    });

    final reponse = await http
        .get(
          uri,
          headers: kIsWeb
              ? null
              : const {'User-Agent': 'TourGabon/1.0 (projet Flutter)'},
        )
        .timeout(_delaiReponse);

    if (reponse.statusCode != 200) {
      throw http.ClientException('HTTP ${reponse.statusCode}', uri);
    }

    final corps = jsonDecode(utf8.decode(reponse.bodyBytes));
    if (corps is! Map) return null;
    final requete = corps['query'];
    if (requete is! Map) return null;
    final pages = requete['pages'];
    if (pages is! Map) return null;

    for (final page in pages.values) {
      if (page is! Map) continue;
      final miniature = page['thumbnail'];
      if (miniature is Map && miniature['source'] is String) {
        return miniature['source'] as String;
      }
    }
    return null; // article introuvable ou sans image
  }
}
