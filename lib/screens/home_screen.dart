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
            SizedBox(
              height: 40,
              child: Obx(
                () {
                  // Read the observable here first — reading it only inside
                  // the ListView builder is the GetX "improper use" error.
                  final selected = c.selectedCategory.value;
                  final categories = c.categories;
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final category = categories[i];
                      final isSelected = selected == category;
                      return ChoiceChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (_) => c.selectCategory(category),
                        selectedColor: const Color(0xFFF97316),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF9AA5A0),
                        ),
                        backgroundColor: const Color(0xFF111827),
                        side: const BorderSide(color: Color(0xFF202B3D)),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Obx(
                () {
                  final list = c.filtered;
                  return ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => RecipeCard(recipe: list[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
