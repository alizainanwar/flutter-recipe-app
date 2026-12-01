import 'package:get/get.dart';
import '../models/recipe.dart';

class RecipeController extends GetxController {
  final recipes = <Recipe>[
    const Recipe(
      id: '1',
      name: 'Chicken Biryani',
      category: 'Pakistani',
      timeMinutes: 45,
      servings: 4,
      ingredients: ['Chicken 500g', 'Basmati rice 2 cups', 'Onions 2', 'Yogurt 1 cup'],
      steps: ['Marinate the chicken with yogurt and spices.', 'Boil the rice until half cooked.', 'Layer rice and chicken, then steam on low heat for 20 minutes.'],
    ),
    const Recipe(
      id: '2',
      name: 'Pasta Alfredo',
      category: 'Italian',
      timeMinutes: 25,
      servings: 2,
      ingredients: ['Pasta 250g', 'Cream 1 cup', 'Parmesan 50g', 'Garlic 2 cloves'],
      steps: ['Boil the pasta until soft.', 'Cook garlic in butter, add cream and parmesan.', 'Mix the pasta into the sauce and serve hot.'],
    ),
    const Recipe(
      id: '3',
      name: 'Fluffy Pancakes',
      category: 'Breakfast',
      timeMinutes: 15,
      servings: 4,
      ingredients: ['Flour 1 cup', 'Milk 1 cup', 'Egg 1', 'Sugar 2 tbsp'],
      steps: ['Mix flour, milk, egg and sugar into a smooth batter.', 'Pour small rounds on a hot pan.', 'Flip when bubbles appear, serve with honey.'],
    ),
    const Recipe(
      id: '4',
      name: 'Caesar Salad',
      category: 'Salads',
      timeMinutes: 10,
      servings: 2,
      ingredients: ['Romaine lettuce', 'Croutons', 'Parmesan', 'Caesar dressing'],
      steps: ['Wash and chop the lettuce.', 'Add croutons and parmesan.', 'Toss with dressing and serve.'],
    ),
    const Recipe(
      id: '5',
      name: 'Beef Tacos',
      category: 'Mexican',
      timeMinutes: 20,
      servings: 4,
      ingredients: ['Beef mince 400g', 'Taco shells 8', 'Tomatoes 2', 'Cheese 100g'],
      steps: ['Cook the mince with taco seasoning.', 'Warm the shells.', 'Fill with beef, tomatoes and cheese.'],
    ),
  ].obs;

  final categories = ['All', 'Pakistani', 'Italian', 'Breakfast', 'Salads', 'Mexican'];
  final selectedCategory = 'All'.obs;

  List<Recipe> get filtered {
    if (selectedCategory.value == 'All') return recipes;
    return recipes.where((r) => r.category == selectedCategory.value).toList();
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void toggleFavorite(String id) {
    final index = recipes.indexWhere((r) => r.id == id);
    if (index == -1) return;
    recipes[index] = recipes[index].copyWith(
      isFavorite: !recipes[index].isFavorite,
    );
  }
}
