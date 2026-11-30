import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:tour_gabon/controllers/auth_controller.dart';
import 'package:tour_gabon/main.dart';
import 'package:tour_gabon/models/data_sources/api_client.dart';
import 'package:tour_gabon/models/repositories/utilisateur_repository.dart';

Future<void> ouvrirApplication(WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('affiche et filtre les lieux touristiques', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    await tester.scrollUntilVisible(
      find.text('Parc national de Loango'),
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('discover-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Explorez le Gabon'), findsOneWidget);
    expect(find.text('Parc national de Loango'), findsOneWidget);
    expect(find.text('Pointe-Denis'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Loango');
    await tester.pumpAndSettle();

    expect(find.text('Parc national de Loango'), findsOneWidget);
    expect(find.text('Pointe-Denis'), findsNothing);
  });

  testWidgets('affiche les principales villes avec l’ambiance Ville', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    await tester.tap(find.text('Ville'));
    await tester.pumpAndSettle();

    expect(find.text('5 lieux'), findsOneWidget);
    final scrollable = find
        .descendant(
          of: find.byKey(const ValueKey('discover-scroll')),
          matching: find.byType(Scrollable),
        )
        .first;
    for (final city in [
      'Libreville',
      'Port-Gentil',
      'Franceville',
      'Lambaréné',
      'Oyem',
    ]) {
      await tester.scrollUntilVisible(
        find.text(city),
        300,
        scrollable: scrollable,
      );
      expect(find.text(city), findsOneWidget);
    }
  });

  testWidgets('charge et fait défiler les photos de Libreville', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    await tester.tap(find.text('Ville'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('site-card-7')),
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('discover-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(find.byKey(const ValueKey('site-photo-carousel-7')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'images/libreville/baie1.jpg',
      ),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 700));
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'images/libreville/baie2.jpg',
      ),
      findsOneWidget,
    );
  });

  testWidgets('affiche et fait défiler la galerie de culture gabonaise', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    await tester.tap(find.text('Culture'));
    await tester.pumpAndSettle();

    final cultureCard = find.byKey(const ValueKey('site-card-11'));
    await tester.scrollUntilVisible(
      cultureCard,
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('discover-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(
      find.byKey(const ValueKey('site-photo-carousel-11')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('site-photo-carousel-11')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  'images/culture/culture1.jpg',
        ),
      ),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 700));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('site-photo-carousel-11')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  'images/culture/culture2.jpg',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('affiche et fait défiler la galerie des hôtels', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    await tester.tap(find.text('Hôtel'));
    await tester.pumpAndSettle();

    final hotelCard = find.byKey(const ValueKey('site-card-12'));
    await tester.scrollUntilVisible(
      hotelCard,
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('discover-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    final carousel = find.byKey(const ValueKey('site-photo-carousel-12'));
    expect(carousel, findsOneWidget);
    expect(
      find.descendant(
        of: carousel,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  'images/hotels/hotel1.jpg',
        ),
      ),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 700));
    expect(
      find.descendant(
        of: carousel,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  'images/hotels/hotel2.jpg',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('fait défiler les photos du parc de la Lopé', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    final lopeCard = find.byKey(const ValueKey('site-card-3'));
    await tester.scrollUntilVisible(
      lopeCard,
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('discover-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(find.byKey(const ValueKey('lopez-hover-video')), findsOneWidget);
    expect(find.byKey(const ValueKey('lope-photo-carousel')), findsOneWidget);
    expect(find.text('Survole ou appuie pour lancer la vidéo'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == 'images/lopé1.jpg',
      ),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 700));
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == 'images/lopé2.jpg',
      ),
      findsOneWidget,
    );
  });

  testWidgets('fait défiler les photos du Cap Estérias', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    final capCard = find.byKey(const ValueKey('site-card-6'));
    await tester.scrollUntilVisible(
      capCard,
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('discover-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(find.byKey(const ValueKey('site-photo-carousel-6')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == 'images/cap1.jpg',
      ),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 700));
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == 'images/cap2.png',
      ),
      findsOneWidget,
    );
  });

  testWidgets('charge et fait défiler les photos de Pointe-Denis', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    final siteCard = find.byKey(const ValueKey('site-card-2'));
    await tester.scrollUntilVisible(
      siteCard,
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('discover-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(find.byKey(const ValueKey('site-photo-carousel-2')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'images/Pointe-Denis/Pointe-Denis1.jpg',
      ),
      findsOneWidget,
    );
  });

  testWidgets('charge et fait défiler les photos de Lambaréné', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    await tester.tap(find.text('Ville'));
    await tester.pumpAndSettle();

    final siteCard = find.byKey(const ValueKey('site-card-4'));
    await tester.scrollUntilVisible(
      siteCard,
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('discover-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(find.byKey(const ValueKey('site-photo-carousel-4')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('site-photo-carousel-4')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  'images/Lambarene/Lambarene1.jpg',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('charge et fait défiler les photos de Port-Gentil', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    await tester.tap(find.text('Ville'));
    await tester.pumpAndSettle();

    final siteCard = find.byKey(const ValueKey('site-card-8'));
    await tester.scrollUntilVisible(
      siteCard,
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('discover-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(find.byKey(const ValueKey('site-photo-carousel-8')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'images/Port-Gentil/Port-Gentil1.jpg',
      ),
      findsOneWidget,
    );
  });

  testWidgets('charge et fait défiler les photos de Franceville', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    await tester.tap(find.text('Ville'));
    await tester.pumpAndSettle();

    final siteCard = find.byKey(const ValueKey('site-card-9'));
    await tester.scrollUntilVisible(
      siteCard,
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('discover-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(find.byKey(const ValueKey('site-photo-carousel-9')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'images/Franceville/Franceville1.jpg',
      ),
      findsOneWidget,
    );
  });

  testWidgets('charge et fait défiler les photos d’Oyem', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    await tester.tap(find.text('Ville'));
    await tester.pumpAndSettle();

    final siteCard = find.byKey(const ValueKey('site-card-10'));
    await tester.scrollUntilVisible(
      siteCard,
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('discover-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(
      find.byKey(const ValueKey('site-photo-carousel-10')),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == 'images/Oyem/Oyem1.jpg',
      ),
      findsOneWidget,
    );
  });

  testWidgets('charge et fait défiler les photos du parc national de Pongara', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    final siteCard = find.byKey(const ValueKey('site-card-5'));
    await tester.scrollUntilVisible(
      siteCard,
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('discover-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(find.byKey(const ValueKey('site-photo-carousel-5')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'images/parc national de pongara/Pongara1.jpg',
      ),
      findsOneWidget,
    );
  });

  testWidgets('ouvre la fiche du lieu sélectionné', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    final siteCard = find.byKey(const ValueKey('site-card-1'));
    await tester.scrollUntilVisible(
      siteCard,
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('discover-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(siteCard);
    await tester.pumpAndSettle();

    expect(find.text('Photos du parc'), findsOneWidget);
    expect(
      find.text('Un gorille dans la végétation de la forêt tropicale.'),
      findsOneWidget,
    );
    expect(find.text('Localisation'), findsOneWidget);
    expect(find.text('Latitude'), findsOneWidget);
  });

  testWidgets('ouvre la carte interactive du Gabon', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    await tester.tap(find.text('Carte'));
    await tester.pumpAndSettle();

    expect(find.text('Carte du Gabon'), findsOneWidget);
    expect(find.byKey(const ValueKey('map-site-marker-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('map-site-selector-8')), findsOneWidget);
    expect(
      find.text('Position de Parc national de Loango : -2.2500, 9.6167'),
      findsOneWidget,
    );
    expect(find.text('Me localiser'), findsOneWidget);
    expect(
      find.text('Itinéraire vers Parc national de Loango'),
      findsOneWidget,
    );
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);

    final portGentil = find.byKey(const ValueKey('map-site-selector-8'));
    await tester.ensureVisible(portGentil);
    await tester.tap(portGentil);
    await tester.pumpAndSettle();

    expect(
      find.text('Position de Port-Gentil : -0.7193, 8.7815'),
      findsOneWidget,
    );
    expect(find.text('Itinéraire vers Port-Gentil'), findsOneWidget);
  });

  testWidgets('navigue entre la connexion et l’inscription', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp(startWithLogin: true));
    await tester.pumpAndSettle();

    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Pas encore de compte ? S’inscrire'), findsOneWidget);

    final registerLink = find.text('Pas encore de compte ? S’inscrire');
    await tester.ensureVisible(registerLink);
    await tester.tap(registerLink);
    await tester.pumpAndSettle();

    expect(find.text('INSCRIPTION'), findsOneWidget);
    expect(find.text('Nom complet'), findsOneWidget);
    expect(find.text('Déjà un compte ? Se connecter'), findsOneWidget);
  });

  testWidgets('ouvre la page de profil utilisateur depuis le catalogue', (
    WidgetTester tester,
  ) async {
    await ouvrirApplication(tester);

    final profileBtn = find.byKey(const ValueKey('user-profile-button'));
    expect(profileBtn, findsOneWidget);

    await tester.tap(profileBtn);
    await tester.pumpAndSettle();

    expect(find.text('Mon Profil Voyageur'), findsOneWidget);
    expect(find.text('Vous naviguez en mode invité'), findsOneWidget);
  });

  testWidgets('maintient le compte utilisateur connecté après connexion', (
    WidgetTester tester,
  ) async {
    final api = ApiClient(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'token': 'test-token',
            'user': {
              'id': '2',
              'nom': 'Marie-Claire Mboumba',
              'email': 'mc.mboumba@tourgabon.example',
              'type': 'Local',
              'langue_preference': 'fr',
            },
          }),
          200,
        ),
      ),
      baseUrl: 'http://localhost:3000',
    );
    final authController = AuthController(
      repository: UtilisateurRepository(api: api),
    );
    await tester.pumpWidget(
      MyApp(startWithLogin: true, authController: authController),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'mc.mboumba@tourgabon.example',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'motdepasse123');
    final loginButton = find.text('Se connecter');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    final profileBtn = find.byKey(const ValueKey('user-profile-button'));
    expect(profileBtn, findsOneWidget);

    await tester.tap(profileBtn);
    await tester.pumpAndSettle();

    expect(find.text('Mon Profil Voyageur'), findsOneWidget);
    expect(find.text('Vous naviguez en mode invité'), findsNothing);
  });
}
