import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_recipe_app/controllers/recipe_controller.dart';
import 'package:flutter_recipe_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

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
    Get.put(RecipeController());
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('home shows title and recipes', (tester) async {
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    expect(find.text('What to cook today?'), findsOneWidget);
    expect(find.text('Chicken Biryani'), findsOneWidget);
    expect(find.text('Pasta Alfredo'), findsOneWidget);
  });

  testWidgets('category filter shows only matching recipes', (tester) async {
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italian'));
    await tester.pumpAndSettle();
    expect(find.text('Pasta Alfredo'), findsOneWidget);
    expect(find.text('Chicken Biryani'), findsNothing);
  });

  testWidgets('search filters recipes by name', (tester) async {
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'biryani');
    await tester.pumpAndSettle();
    expect(find.text('Chicken Biryani'), findsOneWidget);
    expect(find.text('Pasta Alfredo'), findsNothing);
  });

  testWidgets('Favorites filter shows only favorited recipes', (tester) async {
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken Biryani'), findsOneWidget);
    expect(find.text('Pasta Alfredo'), findsNothing);
  });

  testWidgets('tapping a recipe opens its detail screen', (tester) async {
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chicken Biryani'));
    await tester.pumpAndSettle();
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Steps'), findsOneWidget);
    expect(find.text('Chicken 500g'), findsOneWidget);
    expect(
      find.text('Marinate the chicken with yogurt and spices.'),
      findsOneWidget,
    );
    expect(find.text('45 min'), findsOneWidget);
    expect(find.text('4 servings'), findsOneWidget);
  });

  testWidgets('favorite survives a restart', (tester) async {
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    // Restart: a new controller reads the same saved favorites.
    Get.reset();
    Get.put(RecipeController());
    await tester.pumpWidget(const RecipeApp());
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.text('Chicken Biryani'), findsOneWidget);
  });
}
