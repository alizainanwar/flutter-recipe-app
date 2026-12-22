import 'dart:async';
import 'dart:math';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../data/recipes_data.dart';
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

  /// The bundled catalogue (50+ recipes, works offline).
  final recipes = buildCatalogue().obs;

  final categories = const [
    'All',
    'Chicken',
    'Beef',
    'Seafood',
    'Pasta',
    'Dessert',
    'Vegetarian',
  ];
  final selectedCategory = 'All'.obs;
  final searchQuery = ''.obs;
  final showFavoritesOnly = false.obs;

  /// Bottom nav: 0 Home, 1 Surprise, 2 Saved.
  final selectedTab = 0.obs;

  /// The recipe shown on the Surprise tab.
  final randomRecipe = Rxn<Recipe>();
  final _random = Random();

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
    reroll();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  void selectTab(int tab) => selectedTab.value = tab;

  void reroll() {
    if (recipes.isEmpty) return;
    var next = recipes[_random.nextInt(recipes.length)];
    while (recipes.length > 1 && next.id == randomRecipe.value?.id) {
      next = recipes[_random.nextInt(recipes.length)];
    }
    // Keep the heart in sync with the catalogue copy.
    randomRecipe.value = recipes.firstWhere((r) => r.id == next.id);
  }

  List<Recipe> get trending => recipes.take(6).toList();

  List<Recipe> get favorites => [
    ...recipes.where((r) => r.isFavorite),
    ...liveFavorites,
  ];

  /// Home list: local catalogue filtered by category, and while searching
  /// local matches first with live TheMealDB matches appended (deduped by
  /// name so the same dish never shows twice).
  List<Recipe> get filtered {
    final query = searchQuery.value.trim().toLowerCase();
    var list = recipes.toList();
    if (selectedCategory.value != 'All') {
      list = list.where((r) => r.category == selectedCategory.value).toList();
    }
    if (query.isEmpty) return list;
    list = list
        .where(
          (r) =>
              r.name.toLowerCase().contains(query) ||
              r.area.toLowerCase().contains(query),
        )
        .toList();
    final localNames = list.map((r) => r.name.toLowerCase()).toSet();
    final live = liveResults
        .where((r) => !localNames.contains(r.name.toLowerCase()))
        .toList();
    return [...list, ...live];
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
    if (debounceDuration == Duration.zero) {
      _runLiveSearch(trimmed);
    } else {
      _debounce = Timer(debounceDuration, () => _runLiveSearch(trimmed));
    }
  }

  Future<void> _runLiveSearch(String query) async {
    isSearching.value = true;
    liveError.value = '';
    try {
      final results = await _mealDb.searchMeals(query);
      final favoriteIds = liveFavorites.map((r) => r.id).toSet();
      liveResults.assignAll(
        results.map(
          (r) => favoriteIds.contains(r.id) ? r.copyWith(isFavorite: true) : r,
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
    final localIndex = recipes.indexWhere((r) => r.id == id);
    if (localIndex != -1) {
      recipes[localIndex] = recipes[localIndex].copyWith(
        isFavorite: !recipes[localIndex].isFavorite,
      );
      if (randomRecipe.value?.id == id) {
        randomRecipe.value = recipes[localIndex];
      }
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
    // A live recipe favorited earlier, now opened from Saved.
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

/// State for one recipe detail screen: servings + ingredient checklist.
class RecipeDetailController extends GetxController {
  final Recipe recipe;
  RecipeDetailController(this.recipe);

  late final servings = (recipe.servings > 0 ? recipe.servings : 2).obs;
  final checked = <int>{}.obs;
  final cookStep = 0.obs;

  double get scale =>
      recipe.servings > 0 ? servings.value / recipe.servings : 1;

  void changeServings(int delta) {
    final next = servings.value + delta;
    if (next >= 1 && next <= 20) servings.value = next;
  }

  void toggleIngredient(int index) {
    if (checked.contains(index)) {
      checked.remove(index);
    } else {
      checked.add(index);
    }
  }
}
