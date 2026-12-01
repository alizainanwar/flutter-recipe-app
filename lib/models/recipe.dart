class Recipe {
  final String id;
  final String name;
  final String category;
  final int timeMinutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  final bool isFavorite;

  const Recipe({
    required this.id,
    required this.name,
    required this.category,
    required this.timeMinutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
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
    );
  }
}
