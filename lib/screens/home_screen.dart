import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/recipe_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/home_widgets.dart';
import '../widgets/recipe_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<RecipeController>();
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        bottom: false,
        child: Obx(
          () => IndexedStack(
            index: c.selectedTab.value,
            children: const [_HomePage(), _SurprisePage(), _SavedPage()],
          ),
        ),
      ),
      bottomNavigationBar: const FloatingNav(),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) {
    final c = Get.find<RecipeController>();
    final cake = c.recipes.firstWhere(
      (r) => r.name == 'Chocolate Cake',
      orElse: () => c.recipes.first,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      children: [
        // Header
        Row(
          children: [
            Transform.rotate(
              angle: -0.07,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.red,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Text('👨‍🍳', style: TextStyle(fontSize: 24)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Assalam-o-Alaikum',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.softBrown,
                  ),
                ),
                Text(
                  'Ali Zain Anwar',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: AppColors.brown,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Stack(
              children: [
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Get.snackbar(
                      '🔔',
                      'Aaj Biryani ka din hai!',
                      snackPosition: SnackPosition.BOTTOM,
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(11),
                      child: Text('🔔', style: TextStyle(fontSize: 20)),
                    ),
                  ),
                ),
                Positioned(
                  right: 9,
                  top: 9,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: AppColors.red,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        // Headline with yellow highlight
        const Text.rich(
          TextSpan(
            style: TextStyle(
              fontSize: 31,
              height: 1.12,
              letterSpacing: -0.6,
              fontWeight: FontWeight.w800,
              color: AppColors.brown,
            ),
            children: [
              TextSpan(text: 'Aaj kuch\n'),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: _Highlight('mazedaar'),
              ),
              TextSpan(text: ' pakayein? 😋'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Search
        TextField(
          onChanged: c.setSearchQuery,
          decoration: InputDecoration(
            hintText: '🔍 Biryani, pasta, cake... jo dil kare',
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 18),
        // Categories
        SizedBox(
          height: 108,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: c.categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => CategoryTile(category: c.categories[i]),
          ),
        ),
        // Results directly below the categories
        Obx(() {
          final query = c.searchQuery.value.trim();
          final title = query.isNotEmpty
              ? '🔍 “$query” ke results'
              : c.selectedCategory.value == 'All'
              ? '🍽️ Sab recipes'
              : '🍽️ ${c.selectedCategory.value} recipes';
          final results = c.filtered;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle(
                title: title,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brown,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${results.length} recipes',
                    style: const TextStyle(
                      color: AppColors.yellow,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              if (c.isSearching.value)
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Live recipes bhi dhund raha hoon...',
                    style: TextStyle(
                      color: AppColors.softBrown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (c.liveError.value.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    c.liveError.value,
                    style: const TextStyle(
                      color: AppColors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (results.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Koi recipe nahi mili 😢 kuch aur dhundo',
                    style: TextStyle(
                      color: AppColors.softBrown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: results.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 13,
                    crossAxisSpacing: 13,
                    mainAxisExtent: 214,
                  ),
                  itemBuilder: (_, i) => RecipeCard(recipe: results[i]),
                ),
            ],
          );
        }),
        const SizedBox(height: 18),
        // Promo, then Trending last
        PromoCard(recipe: cake),
        SectionTitle(
          title: '🔥 Trending recipes',
          trailing: GestureDetector(
            onTap: () {
              c.selectCategory('All');
              c.setSearchQuery('');
            },
            child: const Text(
              'Sab dekho',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.red,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 268,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: c.trending.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (_, i) => TrendingCard(recipe: c.trending[i]),
          ),
        ),
      ],
    );
  }
}

class _Highlight extends StatelessWidget {
  final String text;
  const _Highlight(this.text);

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.026,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.yellow,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 31,
            height: 1.12,
            letterSpacing: -0.6,
            fontWeight: FontWeight.w900,
            color: AppColors.brown,
          ),
        ),
      ),
    );
  }
}

class _SurprisePage extends StatelessWidget {
  const _SurprisePage();

  @override
  Widget build(BuildContext context) {
    final c = Get.find<RecipeController>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      children: [
        const Text(
          'Qismat azmao 🎲',
          style: TextStyle(
            fontSize: 31,
            fontWeight: FontWeight.w900,
            color: AppColors.brown,
          ),
        ),
        const SizedBox(height: 16),
        Obx(() {
          final recipe = c.randomRecipe.value;
          if (recipe == null) return const SizedBox.shrink();
          return TrendingCard(recipe: recipe);
        }),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: c.reroll,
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
          child: const Text('🎲 Ek aur recipe do'),
        ),
      ],
    );
  }
}

class _SavedPage extends StatelessWidget {
  const _SavedPage();

  @override
  Widget build(BuildContext context) {
    final c = Get.find<RecipeController>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      children: [
        const Text(
          'Meri pasandeeda ❤️',
          style: TextStyle(
            fontSize: 31,
            fontWeight: FontWeight.w900,
            color: AppColors.brown,
          ),
        ),
        const SizedBox(height: 16),
        Obx(() {
          final favorites = c.favorites;
          if (favorites.isEmpty) {
            return const Text(
              'Abhi koi saved recipe nahi — kisi par ❤️ dabao',
              style: TextStyle(
                color: AppColors.softBrown,
                fontWeight: FontWeight.w600,
              ),
            );
          }
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: favorites.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 13,
              crossAxisSpacing: 13,
              mainAxisExtent: 214,
            ),
            itemBuilder: (_, i) => RecipeCard(recipe: favorites[i]),
          );
        }),
      ],
    );
  }
}
