import 'dart:async';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/recipe.dart';
import '../services/mealdb_service.dart';

class RecipeController extends GetxController {
  final MealDbService _mealDb;
  final Duration debounceDuration;

  RecipeController({
    MealDbService? mealDbService,
    this.debounceDuration = const Duration(milliseconds: 500),
  }) : _mealDb = mealDbService ?? MealDbService();

  final _storage = GetStorage();
  static const _favoritesKey = 'favorite_recipe_ids';
  static const _liveFavoritesKey = 'favorite_mealdb_recipes';

  final recipes = <Recipe>[
    const Recipe(
      id: '1',
      name: 'Chicken Biryani',
      category: 'Pakistani',
      timeMinutes: 45,
      servings: 4,
      ingredients: [
        'Chicken 500g',
        'Basmati rice 2 cups',
        'Onions 2',
        'Yogurt 1 cup',
      ],
      steps: [
        'Marinate the chicken with yogurt and spices.',
        'Boil the rice until half cooked.',
        'Layer rice and chicken, then steam on low heat for 20 minutes.',
      ],
    ),
    const Recipe(
      id: '2',
      name: 'Pasta Alfredo',
      category: 'Italian',
      timeMinutes: 25,
      servings: 2,
      ingredients: [
        'Pasta 250g',
        'Cream 1 cup',
        'Parmesan 50g',
        'Garlic 2 cloves',
      ],
      steps: [
        'Boil the pasta until soft.',
        'Cook garlic in butter, add cream and parmesan.',
        'Mix the pasta into the sauce and serve hot.',
      ],
    ),
    const Recipe(
      id: '3',
      name: 'Fluffy Pancakes',
      category: 'Breakfast',
      timeMinutes: 15,
      servings: 4,
      ingredients: ['Flour 1 cup', 'Milk 1 cup', 'Egg 1', 'Sugar 2 tbsp'],
      steps: [
        'Mix flour, milk, egg and sugar into a smooth batter.',
        'Pour small rounds on a hot pan.',
        'Flip when bubbles appear, serve with honey.',
      ],
    ),
    const Recipe(
      id: '4',
      name: 'Caesar Salad',
      category: 'Salads',
      timeMinutes: 10,
      servings: 2,
      ingredients: [
        'Romaine lettuce',
        'Croutons',
        'Parmesan',
        'Caesar dressing',
      ],
      steps: [
        'Wash and chop the lettuce.',
        'Add croutons and parmesan.',
        'Toss with dressing and serve.',
      ],
    ),
    const Recipe(
      id: '5',
      name: 'Beef Tacos',
      category: 'Mexican',
      timeMinutes: 20,
      servings: 4,
      ingredients: [
        'Beef mince 400g',
        'Taco shells 8',
        'Tomatoes 2',
        'Cheese 100g',
      ],
      steps: [
        'Cook the mince with taco seasoning.',
        'Warm the shells.',
        'Fill with beef, tomatoes and cheese.',
      ],
    ),
  ].obs;

  final categories = [
    'All',
    'Pakistani',
    'Italian',
    'Breakfast',
    'Salads',
    'Mexican',
  ];
  final selectedCategory = 'All'.obs;
  final searchQuery = ''.obs;
  final showFavoritesOnly = false.obs;

  /// Live search results from TheMealDB (only when a query is active).
  final liveResults = <Recipe>[].obs;

  /// Live recipes the user favorited, kept in full so they survive restarts.
  final liveFavorites = <Recipe>[].obs;
  final isSearching = false.obs;
  final liveError = ''.obs;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    // Favorites saved earlier come back on restart.
    final saved = _storage.read<List>(_favoritesKey);
    if (saved != null && saved.isNotEmpty) {
      final ids = saved.map((e) => e.toString()).toSet();
      for (var i = 0; i < recipes.length; i++) {
        if (ids.contains(recipes[i].id)) {
          recipes[i] = recipes[i].copyWith(isFavorite: true);
        }
      }
    }
    final savedLive = _storage.read<List>(_liveFavoritesKey);
    if (savedLive != null && savedLive.isNotEmpty) {
      liveFavorites.assignAll(
        savedLive.map(
          (e) => Recipe.fromJson(Map<String, dynamic>.from(e as Map)),
        ),
      );
    }
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  /// While a search query is active the list is the live TheMealDB result.
  /// Otherwise it is the demo list (category + favorites as before).
  List<Recipe> get filtered {
    final query = searchQuery.value.trim();
    if (query.isNotEmpty) {
      var list = liveResults.toList();
      if (showFavoritesOnly.value) {
        list = list.where((r) => r.isFavorite).toList();
      }
      return list;
    }
    var list = recipes.toList();
    if (showFavoritesOnly.value) {
      list = list.where((r) => r.isFavorite).toList();
      return [...list, ...liveFavorites];
    }
    if (selectedCategory.value != 'All') {
      list = list.where((r) => r.category == selectedCategory.value).toList();
    }
    return list;
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
    _debounce?.cancel();
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      liveResults.clear();
      liveError.value = '';
      isSearching.value = false;
      return;
    }
    _debounce = Timer(debounceDuration, () => _runLiveSearch(trimmed));
  }

  Future<void> _runLiveSearch(String query) async {
    isSearching.value = true;
    liveError.value = '';
    try {
      final results = await _mealDb.searchMeals(query);
      final favoriteIds = liveFavorites.map((r) => r.id).toSet();
      liveResults.assignAll(
        results.map(
          (r) => favoriteIds.contains(r.id)
              ? r.copyWith(isFavorite: true)
              : r,
        ),
      );
    } catch (_) {
      liveResults.clear();
      liveError.value =
          'Couldn\'t reach the live recipe search. Check your connection.';
    }
    isSearching.value = false;
  }

  void toggleFavoritesOnly() {
    showFavoritesOnly.value = !showFavoritesOnly.value;
  }

  bool isFavorite(String id) {
    return recipes.any((r) => r.id == id && r.isFavorite) ||
        liveResults.any((r) => r.id == id && r.isFavorite) ||
        liveFavorites.any((r) => r.id == id);
  }

  void toggleFavorite(String id) {
    final demoIndex = recipes.indexWhere((r) => r.id == id);
    if (demoIndex != -1) {
      recipes[demoIndex] = recipes[demoIndex].copyWith(
        isFavorite: !recipes[demoIndex].isFavorite,
      );
      _saveFavorites();
      return;
    }
    final liveIndex = liveResults.indexWhere((r) => r.id == id);
    if (liveIndex != -1) {
      final updated = liveResults[liveIndex].copyWith(
        isFavorite: !liveResults[liveIndex].isFavorite,
      );
      liveResults[liveIndex] = updated;
      if (updated.isFavorite) {
        liveFavorites.add(updated);
      } else {
        liveFavorites.removeWhere((r) => r.id == id);
      }
      _saveLiveFavorites();
      return;
    }
    // A live recipe favorited earlier, now opened from Favorites.
    liveFavorites.removeWhere((r) => r.id == id);
    _saveLiveFavorites();
  }

  void _saveFavorites() {
    _storage.write(
      _favoritesKey,
      recipes.where((r) => r.isFavorite).map((r) => r.id).toList(),
    );
  }

  void _saveLiveFavorites() {
    _storage.write(
      _liveFavoritesKey,
      liveFavorites.map((r) => r.toJson()).toList(),
    );
  }
}
