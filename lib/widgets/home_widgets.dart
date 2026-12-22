import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/recipe_controller.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';
import 'recipe_card.dart';

/// Colourful category tile; the selected one tilts with a dark outline.
class CategoryTile extends StatelessWidget {
  final String category;
  const CategoryTile({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<RecipeController>();
    return Obx(() {
      final selected = c.selectedCategory.value == category;
      return GestureDetector(
        onTap: () => c.selectCategory(category),
        child: SizedBox(
          width: 66,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 62,
                height: 62,
                transform: Matrix4.rotationZ(selected ? -0.07 : 0)
                  ..scaleByDouble(
                    selected ? 1.06 : 1.0,
                    selected ? 1.06 : 1.0,
                    1,
                    1,
                  ),
                transformAlignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.categoryTile[category],
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: selected ? AppColors.brown : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: Center(
                  child: Text(
                    AppColors.categoryEmoji[category] ?? '🍽️',
                    style: const TextStyle(fontSize: 30),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                category,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF7C2D12),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

/// The red "Meetha khane ka dil kar raha hai?" promo card.
class PromoCard extends StatelessWidget {
  final Recipe recipe;
  const PromoCard({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openRecipe(recipe),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Container(
          color: AppColors.red,
          padding: const EdgeInsets.all(20),
          child: Stack(
            children: [
              Positioned(
                right: -40,
                top: -60,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Meetha khane ka\ndil kar raha hai?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Chocolate Cake sirf 55 minute mein →',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ],
              ),
              const Positioned(
                right: 0,
                bottom: 0,
                child: Text('🍰', style: TextStyle(fontSize: 56)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Floating dark-brown pill bottom bar; selected tab is a yellow pill.
class FloatingNav extends StatelessWidget {
  const FloatingNav({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<RecipeController>();
    const tabs = [('🏠', 'Home'), ('🎲', 'Surprise'), ('❤️', 'Saved')];
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.brown,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.brown.withValues(alpha: 0.4),
            blurRadius: 36,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Obx(
        () => Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (var i = 0; i < tabs.length; i++)
              GestureDetector(
                onTap: () => c.selectTab(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: c.selectedTab.value == i
                        ? AppColors.yellow
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(tabs[i].$1, style: const TextStyle(fontSize: 20)),
                      Text(
                        tabs[i].$2,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: c.selectedTab.value == i
                              ? const Color(0xFF713F12)
                              : const Color(0xFFFDBA74),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Section heading with an optional trailing widget (count pill / link).
class SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const SectionTitle({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppColors.brown,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
