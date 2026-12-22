import '../models/recipe.dart';

/// The bundled recipe catalogue — works fully offline.
/// Ratings and kcal are sample display data.
const _categoryColors = <String, int>{
  'Chicken': 0xFFEA580C,
  'Beef': 0xFF991B1B,
  'Seafood': 0xFF0284C7,
  'Pasta': 0xFFD97706,
  'Dessert': 0xFFDB2777,
  'Vegetarian': 0xFF16A34A,
};

const _badges = [
  '🔥 No.1',
  '⭐ Famous',
  '⚡ Jaldi bane',
  '👑 Shahi',
  '😋 Mazedaar',
  '💪 Healthy',
];

int _seed = 0;

Recipe _r(
  String name,
  String category,
  String area,
  int minutes,
  String emoji, {
  List<Ingredient>? ingredients,
  List<String>? steps,
  int? kcal,
  int? servings,
}) {
  final i = _seed++;
  final items = ingredients ?? _templateIngredients[category]!;
  return Recipe(
    id: 'local-$i',
    name: name,
    category: category,
    area: area,
    timeMinutes: minutes,
    servings: servings ?? 2 + (i % 5),
    level: minutes <= 25 ? 'Easy' : (minutes <= 55 ? 'Medium' : 'Hard'),
    emoji: emoji,
    colorValue: _categoryColors[category]!,
    kcal: kcal ?? 220 + ((i * 37) % 560),
    rating: 4.5 + ((i * 7) % 6) / 10,
    badge: _badges[i % _badges.length],
    ingredientItems: items,
    ingredients: items.map((e) => '${e.scaled(1)} ${e.name}').toList(),
    steps: steps ?? _templateSteps[category]!,
  );
}

const _templateIngredients = <String, List<Ingredient>>{
  'Chicken': [
    Ingredient('Chicken', 600, 'g'),
    Ingredient('Onion', 2),
    Ingredient('Tomato', 2),
    Ingredient('Ginger garlic paste', 2, 'tbsp'),
    Ingredient('Green chillies', 4),
    Ingredient('Cooking oil', 4, 'tbsp'),
  ],
  'Beef': [
    Ingredient('Beef', 700, 'g'),
    Ingredient('Onion', 2),
    Ingredient('Tomato', 2),
    Ingredient('Ginger', 30, 'g'),
    Ingredient('Green chillies', 4),
    Ingredient('Cooking oil', 4, 'tbsp'),
  ],
  'Seafood': [
    Ingredient('Seafood', 500, 'g'),
    Ingredient('Lemon', 1),
    Ingredient('Garlic', 3, 'cloves'),
    Ingredient('Butter', 2, 'tbsp'),
    Ingredient('Black pepper', 1, 'tsp'),
  ],
  'Pasta': [
    Ingredient('Pasta / noodles', 250, 'g'),
    Ingredient('Cream / sauce', 200, 'ml'),
    Ingredient('Cheese', 50, 'g'),
    Ingredient('Garlic', 3, 'cloves'),
    Ingredient('Butter', 2, 'tbsp'),
  ],
  'Dessert': [
    Ingredient('Flour / base', 200, 'g'),
    Ingredient('Sugar', 150, 'g'),
    Ingredient('Milk', 250, 'ml'),
    Ingredient('Butter', 80, 'g'),
    Ingredient('Eggs', 2),
  ],
  'Vegetarian': [
    Ingredient('Sabzi / daal', 400, 'g'),
    Ingredient('Onion', 1),
    Ingredient('Tomato', 2),
    Ingredient('Green chillies', 3),
    Ingredient('Cooking oil', 3, 'tbsp'),
  ],
};

const _templateSteps = <String, List<String>>{
  'Chicken': [
    'Chicken dho kar masalay laga kar 20 minute rakho.',
    'Pyaz golden fry karo, chicken daal kar bhuno.',
    'Tamatar aur masalay daal kar dhak kar pakao.',
    'Tel alag ho jaye to hara dhania chhidko aur pesh karo.',
  ],
  'Beef': [
    'Gosht ko masalon ke saath marinate karo.',
    'Pyaz fry kar ke gosht bhuno.',
    'Pani daal kar halki aanch par galne tak pakao.',
    'Aakhir mein adrak aur hari mirch daal kar pesh karo.',
  ],
  'Seafood': [
    'Seafood saaf kar ke leemoo aur masala lagao.',
    '15 minute marinate karo.',
    'Garam tawa par dono taraf se sek lo.',
    'Leemoo nichod kar garam garam pesh karo.',
  ],
  'Pasta': [
    'Pasta namak walay pani mein ubalo, thoda pasta water bacha lo.',
    'Makhan mein lehsan halka fry karo.',
    'Sauce daal kar garha karo.',
    'Pasta mila kar cheese chhidko aur pesh karo.',
  ],
  'Dessert': [
    'Sab cheezein room temperature par le aao.',
    'Khushk aur geeli cheezein alag alag mila kar jodo.',
    'Recipe ke hisaab se bake ya thanda karo.',
    'Saja kar thanda ya garam pesh karo.',
  ],
  'Vegetarian': [
    'Sabzi / daal dho kar kaat lo.',
    'Pyaz tamatar ka masala bhuno.',
    'Sabzi daal kar dhak kar galao.',
    'Hara dhania aur leemoo ke saath pesh karo.',
  ],
};

List<Recipe> buildCatalogue() {
  _seed = 0;
  return [
    // Chicken (12)
    _r(
      'Chicken Biryani',
      'Chicken',
      'Pakistani',
      60,
      '🍛',
      kcal: 640,
      servings: 4,
      ingredients: const [
        Ingredient('Chicken', 500, 'g'),
        Ingredient('Basmati rice', 400, 'g'),
        Ingredient('Onion', 3),
        Ingredient('Tomato', 2),
        Ingredient('Yogurt', 200, 'g'),
        Ingredient('Green chillies', 4),
      ],
      steps: const [
        'Chawal 70% ubal kar chaan lo.',
        'Pyaz golden fry karo, chicken aur masalay daal kar bhuno.',
        'Dahi aur tamatar daal kar qorma tayyar karo.',
        'Deg mein teh lagao — chawal, qorma, phir chawal.',
        'Dum par 20 minute rakho, raita ke saath pesh karo.',
      ],
    ),
    _r(
      'Chicken Karahi',
      'Chicken',
      'Pakistani',
      40,
      '🥘',
      kcal: 520,
      servings: 4,
      ingredients: const [
        Ingredient('Chicken', 800, 'g'),
        Ingredient('Tomato', 4),
        Ingredient('Ginger', 30, 'g'),
        Ingredient('Green chillies', 5),
        Ingredient('Ghee', 4, 'tbsp'),
      ],
      steps: const [
        'Ghee garam kar ke chicken tez aanch par bhuno.',
        'Tamatar daal kar dhak do, 15 minute pakao.',
        'Adrak aur hari mirch daal kar bhuno jab tak tel alag ho.',
        'Hara dhania chhidak kar naan ke saath khao.',
      ],
    ),
    _r('Chicken Tikka', 'Chicken', 'Pakistani', 35, '🍗'),
    _r('Butter Chicken', 'Chicken', 'Indian', 45, '🧈'),
    _r('Chicken Handi', 'Chicken', 'Pakistani', 40, '🍲'),
    _r('Chicken Pulao', 'Chicken', 'Pakistani', 50, '🍚'),
    _r('Chicken Shawarma', 'Chicken', 'Arabic', 30, '🌯'),
    _r('Chicken Wings', 'Chicken', 'American', 35, '🍖'),
    _r('Chicken Soup', 'Chicken', 'Chinese', 30, '🍜'),
    _r('Chicken Pakora', 'Chicken', 'Pakistani', 25, '🍤'),
    _r('Chicken Korma', 'Chicken', 'Pakistani', 50, '🥘'),
    _r('Grilled Chicken', 'Chicken', 'Continental', 30, '🍗'),
    // Beef (11)
    _r(
      'Beef Nihari',
      'Beef',
      'Pakistani',
      180,
      '🍲',
      kcal: 690,
      servings: 6,
      ingredients: const [
        Ingredient('Beef shank', 1000, 'g'),
        Ingredient('Wheat flour', 4, 'tbsp'),
        Ingredient('Ginger', 50, 'g'),
        Ingredient('Red chillies', 6),
        Ingredient('Cooking oil', 6, 'tbsp'),
      ],
      steps: const [
        'Gosht masalon ke saath halki aanch par 3 ghante pakao.',
        'Aata ghol kar shorba garha karo.',
        'Adrak, hari mirch aur leemoo ke saath pesh karo.',
      ],
    ),
    _r(
      'Beef Smash Burger',
      'Beef',
      'American',
      20,
      '🍔',
      kcal: 780,
      servings: 2,
      ingredients: const [
        Ingredient('Beef mince', 300, 'g'),
        Ingredient('Burger buns', 2),
        Ingredient('Cheese slices', 2),
        Ingredient('Lettuce', 2, 'leaves'),
        Ingredient('Tomato', 1),
      ],
      steps: const [
        'Qeema ke gole bana kar garam tawa par dabao.',
        'Namak kali mirch lagao, palat kar cheese rakho.',
        'Bun toast kar ke sab teh lagao.',
      ],
    ),
    _r('Beef Haleem', 'Beef', 'Pakistani', 240, '🥣'),
    _r('Beef Seekh Kebab', 'Beef', 'Pakistani', 30, '🍢'),
    _r('Beef Pulao', 'Beef', 'Pakistani', 70, '🍚'),
    _r('Beef Steak', 'Beef', 'Continental', 25, '🥩'),
    _r('Beef Curry', 'Beef', 'Indian', 60, '🍛'),
    _r('Beef Kofta', 'Beef', 'Pakistani', 45, '🧆'),
    _r('Beef Biryani', 'Beef', 'Pakistani', 75, '🍛'),
    _r('Beef Chilli Dry', 'Beef', 'Chinese', 30, '🌶️'),
    _r('Beef Karahi', 'Beef', 'Pakistani', 55, '🥘'),
    // Seafood (8)
    _r('Grilled Fish', 'Seafood', 'Mediterranean', 30, '🐟'),
    _r('Fish Biryani', 'Seafood', 'Pakistani', 55, '🍛'),
    _r('Prawn Karahi', 'Seafood', 'Pakistani', 30, '🍤'),
    _r('Fish and Chips', 'Seafood', 'British', 35, '🍟'),
    _r('Garlic Prawns', 'Seafood', 'Spanish', 20, '🦐'),
    _r('Fish Curry', 'Seafood', 'Indian', 40, '🍛'),
    _r('Tuna Salad', 'Seafood', 'American', 15, '🥗'),
    _r('Fried Fish', 'Seafood', 'Pakistani', 25, '🐠'),
    // Pasta (8)
    _r(
      'Creamy Alfredo Pasta',
      'Pasta',
      'Italian',
      25,
      '🍝',
      kcal: 710,
      servings: 2,
      ingredients: const [
        Ingredient('Pasta', 250, 'g'),
        Ingredient('Cream', 200, 'ml'),
        Ingredient('Parmesan', 50, 'g'),
        Ingredient('Garlic', 3, 'cloves'),
        Ingredient('Butter', 2, 'tbsp'),
      ],
      steps: const [
        'Pasta namak walay pani mein ubalo.',
        'Makhan mein lehsan halka fry karo.',
        'Cream aur cheese daal kar sauce garha karo.',
        'Pasta mila kar kali mirch chhidko.',
      ],
    ),
    _r('Spaghetti Bolognese', 'Pasta', 'Italian', 40, '🍝'),
    _r('Chicken Pasta', 'Pasta', 'Italian', 30, '🍝'),
    _r('Mac and Cheese', 'Pasta', 'American', 25, '🧀'),
    _r('Pesto Pasta', 'Pasta', 'Italian', 20, '🌿'),
    _r('Lasagna', 'Pasta', 'Italian', 60, '🧀'),
    _r('Garlic Butter Noodles', 'Pasta', 'Asian', 15, '🍜'),
    _r('Hakka Noodles', 'Pasta', 'Chinese', 20, '🍜'),
    // Dessert (9)
    _r(
      'Chocolate Cake',
      'Dessert',
      'French',
      55,
      '🍰',
      kcal: 450,
      servings: 8,
      ingredients: const [
        Ingredient('Cocoa powder', 60, 'g'),
        Ingredient('Flour', 200, 'g'),
        Ingredient('Sugar', 200, 'g'),
        Ingredient('Eggs', 3),
        Ingredient('Butter', 120, 'g'),
      ],
      steps: const [
        'Khushk cheezein chaan kar milao.',
        'Anday aur makhan phent kar shamil karo.',
        '180°C par 35 minute bake karo.',
        'Thanda kar ke chocolate ganache lagao.',
      ],
    ),
    _r('Gulab Jamun', 'Dessert', 'Pakistani', 45, '🍡'),
    _r('Kheer', 'Dessert', 'Pakistani', 50, '🍮'),
    _r('Cheesecake', 'Dessert', 'American', 70, '🍰'),
    _r('Brownie', 'Dessert', 'American', 35, '🍫'),
    _r('Ice Cream Sundae', 'Dessert', 'American', 10, '🍨'),
    _r('Falooda', 'Dessert', 'Pakistani', 20, '🥤'),
    _r('Fruit Chaat', 'Dessert', 'Pakistani', 15, '🍓'),
    _r('Pancakes', 'Dessert', 'American', 20, '🥞'),
    // Vegetarian (10)
    _r('Garden Salad', 'Vegetarian', 'Greek', 15, '🥗'),
    _r('Daal Tadka', 'Vegetarian', 'Pakistani', 35, '🍲'),
    _r('Aloo Paratha', 'Vegetarian', 'Pakistani', 30, '🫓'),
    _r('Palak Paneer', 'Vegetarian', 'Indian', 35, '🥬'),
    _r('Chana Chaat', 'Vegetarian', 'Pakistani', 20, '🥙'),
    _r('Vegetable Biryani', 'Vegetarian', 'Pakistani', 50, '🍛'),
    _r('Mix Sabzi', 'Vegetarian', 'Pakistani', 30, '🥦'),
    _r('Daal Chawal', 'Vegetarian', 'Pakistani', 40, '🍚'),
    _r('Pakora Platter', 'Vegetarian', 'Pakistani', 25, '🧆'),
    _r('French Fries', 'Vegetarian', 'American', 20, '🍟'),
    _r('Samosa', 'Vegetarian', 'Pakistani', 40, '🥟'),
  ];
}
