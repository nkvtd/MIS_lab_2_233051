class MealSummary {
  const MealSummary({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.category,
  });

  final String id;
  final String name;
  final String thumbnail;

  final String? category;

  factory MealSummary.fromJson(Map<String, dynamic> json) => MealSummary(
        id: json['idMeal'] as String? ?? '',
        name: json['strMeal'] as String? ?? '',
        thumbnail: json['strMealThumb'] as String? ?? '',
        category: json['strCategory'] as String?,
      );
}