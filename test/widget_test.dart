import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_recipe_app/controllers/recipe_controller.dart';
import 'package:flutter_recipe_app/main.dart';
import 'package:get/get.dart';

void main() {
  setUp(() {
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
}
