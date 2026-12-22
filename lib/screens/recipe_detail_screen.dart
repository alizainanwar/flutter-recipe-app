import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/recipe_controller.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';
import '../widgets/recipe_card.dart';
import 'cooking_screen.dart';

class RecipeDetailScreen extends StatelessWidget {
  final Recipe recipe;
  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<RecipeController>();
    final d = Get.find<RecipeDetailController>(tag: recipe.id);
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
          children: [
            Row(
              children: [
                _roundButton(Icons.chevron_left, () => Get.back()),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    recipe.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.brown,
                    ),
                  ),
                ),
                Obx(
                  () => _roundButton(
                    c.isFavorite(recipe.id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    () => c.toggleFavorite(recipe.id),
                    color: c.isFavorite(recipe.id)
                        ? AppColors.red
                        : const Color(0xFFD6D3D1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 250,
              child: RecipeTile(recipe: recipe, emojiSize: 118),
            ),
            const SizedBox(height: 16),
            _facts(),
            if (recipe.servings > 0) ...[
              const _Heading('👥 Kitne logon ke liye?'),
              Row(
                children: [
                  _stepButton('−', () => d.changeServings(-1)),
                  Obx(
                    () => SizedBox(
                      width: 80,
                      child: Text(
                        '${d.servings.value} log',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.brown,
                        ),
                      ),
                    ),
                  ),
                  _stepButton('+', () => d.changeServings(1)),
                ],
              ),
            ],
            const _Heading('🧺 Ingredients'),
            Obx(() {
              final scale = d.scale;
              if (recipe.ingredientItems.isNotEmpty) {
                return Column(
                  children: [
                    for (var i = 0; i < recipe.ingredientItems.length; i++)
                      _ingredientRow(
                        d,
                        i,
                        recipe.ingredientItems[i].name,
                        recipe.ingredientItems[i].scaled(scale),
                      ),
                  ],
                );
              }
              return Column(
                children: [
                  for (var i = 0; i < recipe.ingredients.length; i++)
                    _ingredientRow(d, i, recipe.ingredients[i], ''),
                ],
              );
            }),
            const _Heading('👨‍🍳 Banane ka tareeqa'),
            for (var i = 0; i < recipe.steps.length; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7C2D12).withValues(alpha: 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Transform.rotate(
                      angle: -0.07,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.red,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Text(
                          recipe.steps[i],
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.55,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF7C2D12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (recipe.youtubeUrl != null) ...[
              OutlinedButton.icon(
                onPressed: () => launchUrl(Uri.parse(recipe.youtubeUrl!)),
                icon: const Icon(Icons.play_circle_fill),
                label: const Text('Watch on YouTube'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.red,
                  side: const BorderSide(color: AppColors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            ElevatedButton(
              onPressed: () {
                d.cookStep.value = 0;
                Get.to(() => CookingScreen(recipe: recipe));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              child: const Text('🍳 Cooking mode shuru karo'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _facts() {
    final facts = <(String, String)>[
      if (recipe.timeMinutes > 0) ('⏱ ${recipe.timeMinutes} min', 'Time'),
      (recipe.level, 'Level'),
      if (recipe.kcal > 0) ('${recipe.kcal}', 'Kcal'),
      if (recipe.rating > 0)
        ('⭐ ${recipe.rating.toStringAsFixed(1)}', 'Rating'),
      if (recipe.servings > 0) ('${recipe.servings}', 'Servings'),
    ];
    return Row(
      children: [
        for (final fact in facts) ...[
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7C2D12).withValues(alpha: 0.09),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    fact.$1,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppColors.brown,
                    ),
                  ),
                  Text(
                    fact.$2.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 9,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFC2410C),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (fact != facts.last) const SizedBox(width: 10),
        ],
      ],
    );
  }

  Widget _ingredientRow(
    RecipeDetailController d,
    int index,
    String name,
    String qty,
  ) {
    final done = d.checked.contains(index);
    return GestureDetector(
      onTap: () => d.toggleIngredient(index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C2D12).withValues(alpha: 0.07),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: done ? AppColors.green : AppColors.peach,
                borderRadius: BorderRadius.circular(9),
              ),
              child: done
                  ? const Icon(Icons.check, size: 15, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: done ? const Color(0xFFC4B5A5) : AppColors.brown,
                  decoration: done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            if (qty.isNotEmpty)
              Text(
                qty,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.red,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _roundButton(IconData icon, VoidCallback onTap, {Color? color}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Icon(icon, size: 24, color: color ?? AppColors.brown),
        ),
      ),
    );
  }

  Widget _stepButton(String label, VoidCallback onTap) {
    return Material(
      color: AppColors.brown,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;
  const _Heading(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: AppColors.brown,
        ),
      ),
    );
  }
}
