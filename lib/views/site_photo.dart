// lib/views/site_photo.dart
// Affiche la photo d'un site touristique :
//   1. url_photos si elle est renseignée (base de données),
//   2. sinon la photo du Gabon trouvée par SitePhotoService,
//   3. sinon l'image de secours fournie par l'appelant (par catégorie).
import 'package:flutter/material.dart';

import '../models/data_sources/site_photo_service.dart';
import '../models/site_touristique.dart';

class SitePhoto extends StatelessWidget {
  const SitePhoto({
    super.key,
    required this.site,
    required this.fallbackUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.errorBuilder,
  });

  /// null = pas de site précis (bandeau générique) : on affiche fallbackUrl.
  final SiteTouristique? site;
  final String fallbackUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final ImageErrorWidgetBuilder? errorBuilder;

  @override
  Widget build(BuildContext context) {
    final courant = site;
    if (courant == null) return _image(fallbackUrl);

    final photoFournie = courant.urlPhotos.trim();
    if (photoFournie.isNotEmpty) return _image(photoFournie);

    return FutureBuilder<String?>(
      future: SitePhotoService.instance.photoPour(courant.id),
      builder: (context, snapshot) => _image(snapshot.data ?? fallbackUrl),
    );
  }

  Widget _image(String url) {
    return Image.network(
      url,
      key: ValueKey(url),
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        // La photo n'a pas pu se charger : on retombe sur l'image de secours.
        if (url != fallbackUrl) return _image(fallbackUrl);
        final construire = errorBuilder;
        return construire == null
            ? const SizedBox.shrink()
            : construire(context, error, stackTrace);
      },
    );
  }
}
