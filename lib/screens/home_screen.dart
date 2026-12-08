import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/recipe_controller.dart';
import '../widgets/recipe_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<RecipeController>();
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        title: const Text('Recipe App'),
        backgroundColor: const Color(0xFF0B0F19),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'What to cook today?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: c.setSearchQuery,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search recipes...',
                hintStyle: const TextStyle(color: Color(0xFF9AA5A0)),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF9AA5A0)),
                filled: true,
                fillColor: const Color(0xFF111827),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF202B3D)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF202B3D)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFF97316)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 40,
              child: Obx(() {
                // Read the observables here first — reading them only
                // inside the ListView builder is the GetX "improper use" error.
                final selected = c.selectedCategory.value;
                final showFavorites = c.showFavoritesOnly.value;
                final categories = c.categories;
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    if (i == 0) {
                      return ChoiceChip(
                        label: const Text('Favorites'),
                        selected: showFavorites,
                        onSelected: (_) => c.toggleFavoritesOnly(),
                        selectedColor: const Color(0xFFF97316),
                        labelStyle: TextStyle(
                          color: showFavorites
                              ? Colors.white
                              : const Color(0xFF9AA5A0),
                        ),
                        backgroundColor: const Color(0xFF111827),
                        side: const BorderSide(color: Color(0xFF202B3D)),
                      );
                    }
                    final category = categories[i - 1];
                    final isSelected = selected == category;
                    return ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (_) => c.selectCategory(category),
                      selectedColor: const Color(0xFFF97316),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF9AA5A0),
                      ),
                      backgroundColor: const Color(0xFF111827),
                      side: const BorderSide(color: Color(0xFF202B3D)),
                    );
                  },
                );
              }),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Obx(() {
                // Read the observables here first — reading them only
                // inside the ListView builder is the GetX "improper use" error.
                final list = c.filtered;
                final searching = c.isSearching.value;
                final error = c.liveError.value;
                final hasQuery = c.searchQuery.value.trim().isNotEmpty;
                if (hasQuery && searching) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFF97316),
                    ),
                  );
                }
                if (hasQuery && error.isNotEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        error,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF9AA5A0),
                          fontSize: 16,
                        ),
                      ),
                    ),
                  );
                }
                if (list.isEmpty) {
                  return const Center(
                    child: Text(
                      'No recipes found',
                      style: TextStyle(color: Color(0xFF9AA5A0), fontSize: 16),
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => RecipeCard(recipe: list[i]),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
