import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal_detail.dart';
import '../services/favorites_service.dart';
import '../services/meal_api_service.dart';
import '../widgets/recipe_image.dart';

class MealDetailScreen extends StatefulWidget {
  const MealDetailScreen({
    super.key,
    required this.api,
    required this.favorites,
    this.mealId,
    this.isRandom = false,
  }) : assert(mealId != null || isRandom, 'Provide mealId or set isRandom.');

  final MealApiService api;
  final FavoritesService favorites;
  final String? mealId;
  final bool isRandom;

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late final Future<MealDetail> _meal = widget.isRandom
      ? widget.api.fetchRandomMeal()
      : widget.api.fetchMealById(widget.mealId!);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<MealDetail>(
      future: _meal,
      builder: (context, snapshot) {
        final meal = snapshot.data;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Recipe'),
            actions: [
              if (meal != null)
                ListenableBuilder(
                  listenable: widget.favorites,
                  builder: (context, _) {
                    final isFav = widget.favorites.isFavorite(meal.id);
                    return IconButton(
                      tooltip: isFav
                          ? 'Remove from favorites'
                          : 'Add to favorites',
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav
                            ? Theme.of(context).colorScheme.error
                            : null,
                      ),
                      onPressed: () => widget.favorites.toggle(meal.toSummary()),
                    );
                  },
                ),
            ],
          ),
          body: _buildBody(snapshot, meal),
        );
      },
    );
  }

  Widget _buildBody(AsyncSnapshot<MealDetail> snapshot, MealDetail? meal) {
    if (snapshot.hasError) {
      return const _MessageView('Failed to load recipe. Check your connection.');
    }
    if (meal == null) return const Center(child: CircularProgressIndicator());
    return _RecipeView(meal: meal);
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}

class _RecipeView extends StatelessWidget {
  const _RecipeView({required this.meal});

  final MealDetail meal;

  Future<void> _openYoutube(BuildContext context) async {
    final url = meal.youtubeUrl;
    if (url == null || url.isEmpty) return;
    final launched = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the video.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context)
        .textTheme
        .titleMedium
        ?.copyWith(fontWeight: FontWeight.bold);
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        RecipeImage(url: meal.thumbnail),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                meal.name,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                meal.category,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(height: 16),
              Text('Ingredients', style: titleStyle),
              const SizedBox(height: 8),
              for (final ingredient in meal.ingredients)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('•  '),
                      Expanded(
                        child: Text(
                          ingredient.measure.isEmpty
                              ? ingredient.name
                              : '${ingredient.name} — ${ingredient.measure}',
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Text('Instructions', style: titleStyle),
              const SizedBox(height: 8),
              Text(meal.instructions),
              if (meal.youtubeUrl != null && meal.youtubeUrl!.isNotEmpty) ...[
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _openYoutube(context),
                    icon: const Icon(Icons.play_circle_outline),
                    label: const Text('Watch on YouTube'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}