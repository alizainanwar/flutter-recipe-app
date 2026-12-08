class Recipe {
  final String id;
  final String name;
  final String category;
  final int timeMinutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  final bool isFavorite;
  final String? imageUrl;
  final String? youtubeUrl;

  const Recipe({
    required this.id,
    required this.name,
    required this.category,
    required this.timeMinutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
    this.imageUrl,
    this.youtubeUrl,
  });

  Recipe copyWith({bool? isFavorite}) {
    return Recipe(
      id: id,
      name: name,
      category: category,
      timeMinutes: timeMinutes,
      servings: servings,
      ingredients: ingredients,
      steps: steps,
      isFavorite: isFavorite ?? this.isFavorite,
      imageUrl: imageUrl,
      youtubeUrl: youtubeUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'timeMinutes': timeMinutes,
      'servings': servings,
      'ingredients': ingredients,
      'steps': steps,
      'isFavorite': isFavorite,
      'imageUrl': imageUrl,
      'youtubeUrl': youtubeUrl,
    };
  }

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      timeMinutes: json['timeMinutes'] as int,
      servings: json['servings'] as int,
      ingredients: List<String>.from(json['ingredients'] as List),
      steps: List<String>.from(json['steps'] as List),
      isFavorite: json['isFavorite'] as bool? ?? false,
      imageUrl: json['imageUrl'] as String?,
      youtubeUrl: json['youtubeUrl'] as String?,
    );
  }

  /// Builds a Recipe from one TheMealDB meal object. TheMealDB has no
  /// time/servings, so those stay 0 (the UI hides zero chips). Ingredients
  /// come from strIngredient1..20 paired with strMeasure1..20.
  factory Recipe.fromMealDb(Map<String, dynamic> json) {
    final ingredients = <String>[];
    for (var i = 1; i <= 20; i++) {
      final name = (json['strIngredient$i'] as String?)?.trim() ?? '';
      if (name.isEmpty) continue;
      final measure = (json['strMeasure$i'] as String?)?.trim() ?? '';
      ingredients.add(measure.isEmpty ? name : '$measure $name');
    }
    final instructions = (json['strInstructions'] as String?) ?? '';
    final steps = instructions
        .split(RegExp(r'\r?\n'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final area = (json['strArea'] as String?)?.trim() ?? '';
    final youtube = (json['strYoutube'] as String?)?.trim() ?? '';
    return Recipe(
      id: json['idMeal'] as String,
      name: (json['strMeal'] as String?) ?? 'Unknown recipe',
      category: area.isNotEmpty
          ? area
          : (json['strCategory'] as String?) ?? 'Other',
      timeMinutes: 0,
      servings: 0,
      ingredients: ingredients,
      steps: steps.isEmpty ? ['No steps listed for this recipe.'] : steps,
      imageUrl: json['strMealThumb'] as String?,
      youtubeUrl: youtube.isEmpty ? null : youtube,
    );
  }
}
