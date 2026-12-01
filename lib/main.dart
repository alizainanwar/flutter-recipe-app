import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/recipe_controller.dart';
import 'screens/home_screen.dart';

void main() {
  Get.put(RecipeController());
  runApp(const RecipeApp());
}

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Recipe App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0F19),
      ),
      home: const HomeScreen(),
    );
  }
}
