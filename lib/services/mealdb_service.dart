import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/recipe.dart';

/// TheMealDB free API — no key needed.
/// https://www.themealdb.com/api/json/v1/1/search.php?s=chicken
class MealDbService {
  final http.Client _client;
  static const _base = 'https://www.themealdb.com/api/json/v1/1';

  MealDbService({http.Client? client}) : _client = client ?? http.Client();

  /// Searches live recipes by name. Returns an empty list when nothing
  /// matches (TheMealDB answers {"meals": null} then).
  Future<List<Recipe>> searchMeals(String query) async {
    final uri = Uri.parse(
      '$_base/search.php?s=${Uri.encodeQueryComponent(query)}',
    );
    final res = await _client.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Recipe search failed (${res.statusCode})');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final meals = data['meals'] as List?;
    if (meals == null) return [];
    return meals
        .map((m) => Recipe.fromMealDb(m as Map<String, dynamic>))
        .toList();
  }
}
