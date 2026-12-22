import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/recipe_controller.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';

/// One step at a time, with progress dots and next/prev.
class CookingScreen extends StatelessWidget {
  final Recipe recipe;
  const CookingScreen({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    final d = Get.find<RecipeDetailController>(tag: recipe.id);
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
          child: Column(
            children: [
              Row(
                children: [
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Get.back(),
                      child: const Padding(
                        padding: EdgeInsets.all(9),
                        child: Icon(
                          Icons.chevron_left,
                          size: 24,
                          color: AppColors.brown,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      recipe.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppColors.brown,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Obx(() {
                  final total = recipe.steps.length;
                  final n = d.cookStep.value.clamp(0, total - 1);
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(recipe.emoji, style: const TextStyle(fontSize: 84)),
                      const SizedBox(height: 10),
                      Text(
                        'STEP ${n + 1} / $total',
                        style: const TextStyle(
                          fontSize: 13,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w900,
                          color: AppColors.red,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < total; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == n ? 28 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: i == n
                                    ? AppColors.red
                                    : const Color(0xFFFED7AA),
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 26,
                        ),
                        child: Text(
                          recipe.steps[n],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            height: 1.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brown,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (n < total - 1) {
                              d.cookStep.value++;
                            } else {
                              Get.back();
                              Get.snackbar(
                                '🎉',
                                'Wah! ${recipe.name} tayyar hai',
                                snackPosition: SnackPosition.BOTTOM,
                              );
                            }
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
                          child: Text(
                            n < total - 1
                                ? 'Ho gaya, agla step →'
                                : '🎉 Tayyar hai! Bismillah karo',
                          ),
                        ),
                      ),
                      if (n > 0)
                        TextButton(
                          onPressed: () => d.cookStep.value--,
                          child: const Text(
                            '← Pichla step',
                            style: TextStyle(
                              color: AppColors.softBrown,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
