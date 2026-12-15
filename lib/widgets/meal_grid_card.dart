import 'package:material_ui/material_ui.dart';

import '../models/meal_summary.dart';
import 'recipe_image.dart';

class MealGridCard extends StatelessWidget {
  const MealGridCard({super.key, required this.meal, this.onTap});

  final MealSummary meal;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Expanded(child: RecipeImage(url: meal.thumbnail)),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                meal.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}