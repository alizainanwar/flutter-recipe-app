import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/recipe_controller.dart';
import '../models/recipe.dart';
import '../screens/recipe_detail_screen.dart';
import '../theme/app_theme.dart';

void openRecipe(Recipe recipe) {
  Get.to(
    () => RecipeDetailScreen(recipe: recipe),
    binding: BindingsBuilder(() {
      Get.put(RecipeDetailController(recipe), tag: recipe.id);
    }),
  );
}

/// Colourful tile with the big food emoji (or the live photo), a rotated
/// yellow badge and the heart button.
class RecipeTile extends StatelessWidget {
  final Recipe recipe;
  final double emojiSize;
  const RecipeTile({super.key, required this.recipe, this.emojiSize = 52});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<RecipeController>();
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        color: Color(recipe.colorValue),
        child: Stack(
          children: [
            Positioned(right: -35, top: -45, child: _bubble(110)),
            Positioned(left: -20, bottom: -35, child: _bubble(70)),
            if (recipe.imageUrl != null)
              Positioned.fill(
                child: Image.network(
                  recipe.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _emoji(),
                ),
              )
            else
              Center(child: _emoji()),
            if (recipe.badge.isNotEmpty)
              Positioned(
                left: 10,
                top: 10,
                child: Transform.rotate(
                  angle: -0.05,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.yellow,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      recipe.badge,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF713F12),
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              right: 8,
              top: 8,
              child: Obx(
                () => Material(
                  color: Colors.white.withValues(alpha: 0.96),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => c.toggleFavorite(recipe.id),
                    child: Padding(
                      padding: const EdgeInsets.all(7),
                      child: Icon(
                        c.isFavorite(recipe.id)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 18,
                        color: c.isFavorite(recipe.id)
                            ? AppColors.red
                            : const Color(0xFFD6D3D1),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(double size) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.18),
      shape: BoxShape.circle,
    ),
  );

  Widget _emoji() => Text(recipe.emoji, style: TextStyle(fontSize: emojiSize));
}

/// Grid card used in the results / Saved grids.
class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  const RecipeCard({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openRecipe(recipe),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C2D12).withValues(alpha: 0.10),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 96, child: RecipeTile(recipe: recipe)),
            const SizedBox(height: 10),
            Text(
              recipe.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: AppColors.brown,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              _metaLine(recipe),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.softBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Wider card used in the horizontal Trending row.
class TrendingCard extends StatelessWidget {
  final Recipe recipe;
  const TrendingCard({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openRecipe(recipe),
      child: Container(
        width: 216,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C2D12).withValues(alpha: 0.13),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 128,
              child: RecipeTile(recipe: recipe, emojiSize: 66),
            ),
            const SizedBox(height: 12),
            Text(
              recipe.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: AppColors.brown,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '★★★★★ ${_metaLine(recipe)}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.softBrown,
              ),
            ),
            Text(
              '${recipe.area} · ${recipe.level}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.softBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _metaLine(Recipe r) {
  final parts = <String>[
    if (r.rating > 0) '⭐ ${r.rating.toStringAsFixed(1)}',
    if (r.timeMinutes > 0) '⏱ ${r.timeMinutes} min',
  ];
  return parts.join(' · ');
}
