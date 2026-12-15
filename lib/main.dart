import 'package:material_ui/material_ui.dart';

import 'screens/categories_screen.dart';
import 'services/meal_api_service.dart';

void main() {
  runApp(const RecipeApp());
}

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipe App',
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: CategoriesScreen(api: MealApiService()),
    );
  }
}