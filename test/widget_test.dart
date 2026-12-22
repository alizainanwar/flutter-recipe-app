import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_recipe_app/controllers/recipe_controller.dart';
import 'package:flutter_recipe_app/main.dart';
import 'package:flutter_recipe_app/services/mealdb_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Pretends to be TheMealDB so the search test never hits the live API.
Future<http.Response> _fakeMealDb(http.Request request) async {
  final query = request.url.queryParameters['s']?.toLowerCase() ?? '';
  if (query.contains('biryani')) {
    return http.Response(
      '{"meals": [{"idMeal": "52805", "strMeal": "Chicken Biryani", '
      '"strCategory": "Chicken", "strArea": "Indian", '
      '"strInstructions": "Mix the spices.", '
      '"strMealThumb": "https://example.com/biryani.jpg", '
      '"strYoutube": "", "strIngredient1": "Chicken", '
      '"strMeasure1": "500g"}]}',
      200,
    );
  }
  return http.Response('{"meals": null}', 200);
}

void main() {
  setUpAll(() async {
    // GetStorage needs path_provider mocked in tests.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (MethodCall methodCall) async {
            if (methodCall.method == 'getApplicationDocumentsDirectory') {
              final dir = await Directory.systemTemp.createTemp();
              return dir.path;
            }
            return null;
          },
        );
    await GetStorage.init();
  });

  setUp(() {
    GetStorage().remove('favorite_recipe_ids');
    GetStorage().remove('favorite_mealdb_recipes');
    Get.put(
      RecipeController(
        mealDbService: MealDbService(client: MockClient(_fakeMealDb)),
      ),
    );
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('home shows greeting, headline and 50+ recipes', (tester) async {
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    expect(find.text('Ali Zain Anwar'), findsOneWidget);
    expect(find.text('59 recipes'), findsOneWidget);
    expect(find.text('Chicken Biryani'), findsWidgets);
  });

  testWidgets('category results show directly below the categories', (
    tester,
  ) async {
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();
    expect(find.text('8 recipes'), findsOneWidget);
    expect(find.text('Creamy Alfredo Pasta'), findsOneWidget);
    expect(find.text('Beef Nihari'), findsNothing);
  });

  testWidgets('search filters local recipes and dedupes live matches', (
    tester,
  ) async {
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'biryani');
    // Live search is debounced (500ms) — let the timer fire, then settle.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    // 4 local biryanis; the live Chicken Biryani is a duplicate name.
    expect(find.text('4 recipes'), findsOneWidget);
    expect(find.text('Chicken Biryani'), findsWidgets);
    expect(find.text('Creamy Alfredo Pasta'), findsNothing);
  });

  testWidgets('detail shows facts, servings stepper scales ingredients', (
    tester,
  ) async {
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Chicken Biryani').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chicken Biryani').first);
    await tester.pumpAndSettle();
    expect(find.text('🧺 Ingredients'), findsOneWidget);
    expect(find.text('500 g'), findsOneWidget);
    expect(find.text('4 log'), findsOneWidget);
    await tester.tap(find.text('+'));
    await tester.pumpAndSettle();
    expect(find.text('5 log'), findsOneWidget);
    expect(find.text('625 g'), findsOneWidget);
  });

  testWidgets('cooking mode walks through the steps', (tester) async {
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Chicken Biryani').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chicken Biryani').first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('🍳 Cooking mode shuru karo'),
      300,
    );
    await tester.tap(find.text('🍳 Cooking mode shuru karo'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 1 / 5'), findsOneWidget);
    await tester.tap(find.text('Ho gaya, agla step →'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 2 / 5'), findsOneWidget);
  });

  testWidgets('heart saves to the Saved tab and survives a restart', (
    tester,
  ) async {
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Meri pasandeeda ❤️'), findsOneWidget);
    expect(find.text('Chicken Biryani'), findsOneWidget);

    // Restart: a new controller reads the same saved favorites.
    Get.reset();
    Get.put(RecipeController());
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsWidgets);
  });

  testWidgets('surprise tab shows a recipe and rerolls', (tester) async {
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Surprise'));
    await tester.pumpAndSettle();
    expect(find.text('Qismat azmao 🎲'), findsOneWidget);
    await tester.tap(find.text('🎲 Ek aur recipe do'));
    await tester.pumpAndSettle();
    expect(find.text('🎲 Ek aur recipe do'), findsOneWidget);
  });
}
