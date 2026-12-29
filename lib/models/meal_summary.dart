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

  factory MealSummary.fromMap(Map<String, Object?> map) => MealSummary(
        id: map['id'] as String,
        name: map['name'] as String,
        thumbnail: map['thumbnail'] as String,
        category: map['category'] as String?,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'thumbnail': thumbnail,
        'category': category,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealSummary && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
