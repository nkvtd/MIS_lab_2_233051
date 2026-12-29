import 'package:material_ui/material_ui.dart';

import '../models/meal_summary.dart';
import '../services/favorites_service.dart';
import 'meal_grid_card.dart';

/// Shared 2-column grid of meal cards with live favorite toggles.
class MealGrid extends StatelessWidget {
  const MealGrid({
    super.key,
    required this.meals,
    required this.favorites,
    required this.onMealTap,
  });

  final List<MealSummary> meals;
  final FavoritesService favorites;
  final ValueChanged<MealSummary> onMealTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: favorites,
      builder: (context, _) {
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.75,
          ),
          itemCount: meals.length,
          itemBuilder: (context, index) {
            final meal = meals[index];
            return MealGridCard(
              meal: meal,
              isFavorite: favorites.isFavorite(meal.id),
              onFavoriteTap: () => favorites.toggle(meal),
              onTap: () => onMealTap(meal),
            );
          },
        );
      },
    );
  }
}
