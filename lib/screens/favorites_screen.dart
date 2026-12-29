import 'package:material_ui/material_ui.dart';

import '../models/meal_summary.dart';
import '../services/favorites_service.dart';
import '../services/meal_api_service.dart';
import '../widgets/meal_grid.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.api,
    required this.favorites,
  });

  final MealApiService api;
  final FavoritesService favorites;

  void _openMeal(BuildContext context, MealSummary meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MealDetailScreen(
          api: api,
          favorites: favorites,
          mealId: meal.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Recipes')),
      body: ListenableBuilder(
        listenable: favorites,
        builder: (context, _) {
          final items = favorites.items;
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 48,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No favorite recipes yet.',
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap the heart icon on any recipe to add it here.',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.only(top: 12),
            child: MealGrid(
              meals: items,
              favorites: favorites,
              onMealTap: (meal) => _openMeal(context, meal),
            ),
          );
        },
      ),
    );
  }
}
