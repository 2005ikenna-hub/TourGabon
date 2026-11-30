import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tour_gabon/models/data_sources/api_client.dart';
import 'package:tour_gabon/models/repositories/evenement_repository.dart';

void main() {
  test('envoie la langue demandée pour charger les événements', () async {
    String? requestedLanguage;
    final api = ApiClient(
      client: MockClient((request) async {
        requestedLanguage = request.url.queryParameters['lang'];
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id_evenement': '1',
                'id_site': '7',
                'nom_site': 'Libreville',
                'titre': 'Festival',
                'description': 'Description',
                'date_debut': '2026-12-01 09:00:00',
                'date_fin': '2026-12-01 18:00:00',
              },
            ],
          }),
          200,
        );
      }),
      baseUrl: 'http://localhost:3000',
    );

    final events = await EvenementRepository(api: api)
        .obtenirEvenements(langue: 'en');

    expect(requestedLanguage, 'en');
    expect(events.single.nomSite, 'Libreville');
  });
}
