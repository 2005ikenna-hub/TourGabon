import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tour_gabon/models/data_sources/api_client.dart';
import 'package:tour_gabon/models/repositories/utilisateur_repository.dart';

void main() {
  test('l’inscription échoue si l’API est inaccessible', () async {
    final api = ApiClient(
      client: MockClient(
        (_) async => throw http.ClientException('Connection refused'),
      ),
      baseUrl: 'http://localhost:3000',
    );
    final repository = UtilisateurRepository(api: api);

    await expectLater(
      repository.inscrire(
        nom: 'Test',
        email: 'test@example.com',
        motDePasse: 'secret123',
        type: 'Local',
        langue: 'fr',
      ),
      throwsA(isA<ApiException>()),
    );
  });
}
