import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_recipe_app/controllers/recipe_controller.dart';
import 'package:flutter_recipe_app/main.dart';
import 'package:flutter_recipe_app/models/recipe.dart';
import 'package:flutter_recipe_app/services/mealdb_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _biryaniMealJson = '''
{
  "idMeal": "52805",
  "strMeal": "Chicken Biryani",
  "strCategory": "Chicken",
  "strArea": "Indian",
  "strInstructions": "Mix the spices.\\r\\nCook the rice.\\r\\nServe hot.",
  "strMealThumb": "https://www.themealdb.com/images/media/meals/biryani.jpg",
  "strYoutube": "https://www.youtube.com/watch?v=abc123",
  "strIngredient1": "Chicken",
  "strMeasure1": "500g",
  "strIngredient2": "Rice",
  "strMeasure2": "2 cups",
  "strIngredient3": "",
  "strMeasure3": "",
  "strIngredient4": null,
  "strMeasure4": null
}
''';

const _pastaMealJson = '''
{
  "idMeal": "52772",
  "strMeal": "Pasta Alfredo",
  "strCategory": "Pasta",
  "strArea": "Italian",
  "strInstructions": "Boil the pasta.\\r\\nMake the sauce.",
  "strMealThumb": "https://www.themealdb.com/images/media/meals/pasta.jpg",
  "strYoutube": "",
  "strIngredient1": "Pasta",
  "strMeasure1": "250g"
}
''';

/// Pretends to be TheMealDB: answers by the "s" query param.
Future<http.Response> _fakeMealDb(http.Request request) async {
  final query = request.url.queryParameters['s']?.toLowerCase() ?? '';
  if (query.contains('biryani')) {
    return http.Response('{"meals": [$_biryaniMealJson]}', 200);
  }
  if (query.contains('pasta')) {
    return http.Response('{"meals": [$_pastaMealJson]}', 200);
  }
  return http.Response('{"meals": null}', 200);
}

MealDbService _fakeService() => MealDbService(client: MockClient(_fakeMealDb));

void main() {
  setUpAll(() async {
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
  });

  tearDown(() {
    Get.reset();
  });

  group('Recipe.fromMealDb', () {
    test('parses name, area, ingredients, steps, image and youtube', () {
      final meal = jsonDecode(_biryaniMealJson) as Map<String, dynamic>;
      final recipe = Recipe.fromMealDb(meal);
      expect(recipe.id, '52805');
      expect(recipe.name, 'Chicken Biryani');
      expect(recipe.category, 'Indian');
      expect(recipe.ingredients, ['500g Chicken', '2 cups Rice']);
      expect(
        recipe.steps,
        ['Mix the spices.', 'Cook the rice.', 'Serve hot.'],
      );
      expect(
        recipe.imageUrl,
        'https://www.themealdb.com/images/media/meals/biryani.jpg',
      );
      expect(recipe.youtubeUrl, 'https://www.youtube.com/watch?v=abc123');
    });

    test('empty youtube and missing fields stay null/empty', () {
      final meal = jsonDecode(_pastaMealJson) as Map<String, dynamic>;
      final recipe = Recipe.fromMealDb(meal);
      expect(recipe.youtubeUrl, isNull);
      expect(recipe.ingredients, ['250g Pasta']);
    });
  });

  group('MealDbService', () {
    test('search returns recipes, null meals means empty list', () async {
      final service = _fakeService();
      final found = await service.searchMeals('biryani');
      expect(found.length, 1);
      expect(found.first.name, 'Chicken Biryani');

      final none = await service.searchMeals('zzzznothing');
      expect(none, isEmpty);
    });

    test('server error throws', () async {
      final service = MealDbService(
        client: MockClient((_) async => http.Response('error', 500)),
      );
      expect(() => service.searchMeals('biryani'), throwsException);
    });
  });

  group('RecipeController live search', () {
    test('search fills liveResults, no match clears them', () async {
      final c = RecipeController(
        mealDbService: _fakeService(),
        debounceDuration: Duration.zero,
      );
      c.setSearchQuery('biryani');
      await Future.delayed(const Duration(milliseconds: 200));
      expect(c.isSearching.value, isFalse);
      expect(c.liveError.value, isEmpty);
      expect(c.liveResults.length, 1);
      expect(c.filtered.length, 1);
      expect(c.filtered.first.name, 'Chicken Biryani');

      c.setSearchQuery('zzzznothing');
      await Future.delayed(const Duration(milliseconds: 200));
      expect(c.liveResults, isEmpty);
      expect(c.filtered, isEmpty);
    });

    test('server error shows an error message, not a crash', () async {
      final c = RecipeController(
        mealDbService: MealDbService(
          client: MockClient((_) async => http.Response('error', 500)),
        ),
        debounceDuration: Duration.zero,
      );
      c.setSearchQuery('biryani');
      await Future.delayed(const Duration(milliseconds: 200));
      expect(c.liveResults, isEmpty);
      expect(c.liveError.value, isNotEmpty);
      expect(c.isSearching.value, isFalse);
    });

    test('clearing the query shows the demo list again', () async {
      final c = RecipeController(
        mealDbService: _fakeService(),
        debounceDuration: Duration.zero,
      );
      c.setSearchQuery('biryani');
      await Future.delayed(const Duration(milliseconds: 200));
      expect(c.filtered.length, 1);
      c.setSearchQuery('');
      expect(c.liveResults, isEmpty);
      expect(c.filtered.length, 5);
    });

    test('a live favorite survives a restart', () async {
      final c = RecipeController(
        mealDbService: _fakeService(),
        debounceDuration: Duration.zero,
      );
      c.setSearchQuery('biryani');
      await Future.delayed(const Duration(milliseconds: 200));
      c.toggleFavorite('52805');
      expect(c.liveFavorites.length, 1);

      // Restart: a new controller reads the same saved live favorites.
      final c2 = RecipeController(
        mealDbService: _fakeService(),
        debounceDuration: Duration.zero,
      );
      c2.onInit();
      expect(c2.liveFavorites.length, 1);
      expect(c2.liveFavorites.first.name, 'Chicken Biryani');
      expect(c2.isFavorite('52805'), isTrue);
      c2.toggleFavoritesOnly();
      expect(
        c2.filtered.map((r) => r.name),
        contains('Chicken Biryani'),
      );

      // Unfavorite from the saved list removes it.
      c2.toggleFavorite('52805');
      expect(c2.liveFavorites, isEmpty);
      expect(c2.isFavorite('52805'), isFalse);
    });
  });

  testWidgets('live search shows results with photo and detail', (
    tester,
  ) async {
    Get.put(
      RecipeController(
        mealDbService: _fakeService(),
        debounceDuration: Duration.zero,
      ),
    );
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'biryani');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('Chicken Biryani'), findsOneWidget);
    expect(find.text('Pasta Alfredo'), findsNothing);
    expect(find.byType(Image), findsWidgets);

    await tester.tap(find.text('Chicken Biryani'));
    await tester.pumpAndSettle();
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('500g Chicken'), findsOneWidget);
    expect(find.text('Watch on YouTube'), findsOneWidget);
  });
}
