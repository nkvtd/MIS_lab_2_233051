import 'meal_summary.dart';

typedef Ingredient = ({String name, String measure});

class MealDetail {
  const MealDetail({
    required this.id,
    required this.name,
    required this.category,
    required this.thumbnail,
    required this.instructions,
    required this.ingredients,
    this.youtubeUrl,
  });

  final String id;
  final String name;
  final String category;
  final String thumbnail;
  final String instructions;
  final List<Ingredient> ingredients;
  final String? youtubeUrl;

  factory MealDetail.fromJson(Map<String, dynamic> json) => MealDetail(
        id: json['idMeal'] as String? ?? '',
        name: json['strMeal'] as String? ?? '',
        category: json['strCategory'] as String? ?? '',
        thumbnail: json['strMealThumb'] as String? ?? '',
        instructions: json['strInstructions'] as String? ?? '',
        ingredients: _extractIngredients(json),
        youtubeUrl: (json['strYoutube'] as String?)?.trim(),
      );

  MealSummary toSummary() => MealSummary(
        id: id,
        name: name,
        thumbnail: thumbnail,
        category: category.isEmpty ? null : category,
      );

  static List<Ingredient> _extractIngredients(Map<String, dynamic> json) {
    return [
      for (var i = 1; i <= 20; i++)
        if (((json['strIngredient$i'] as String?) ?? '').trim().isNotEmpty)
          (
            name: (json['strIngredient$i'] as String).trim(),
            measure: ((json['strMeasure$i'] as String?) ?? '').trim(),
          ),
    ];
  }
}