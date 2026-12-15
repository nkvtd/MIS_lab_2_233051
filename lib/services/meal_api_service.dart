import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal_detail.dart';
import '../models/meal_summary.dart';

class MealApiService {
  MealApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Category>> fetchCategories() =>
      _fetchList('categories.php', 'categories', Category.fromJson);

  Future<List<MealSummary>> fetchMealsByCategory(String category) => _fetchList(
      'filter.php?c=${Uri.encodeQueryComponent(category)}', 'meals', MealSummary.fromJson);

  Future<List<MealSummary>> searchMeals(String query) => _fetchList(
      'search.php?s=${Uri.encodeQueryComponent(query)}', 'meals', MealSummary.fromJson);

  Future<MealDetail> fetchMealById(String id) =>
      _fetchSingle('lookup.php?i=${Uri.encodeQueryComponent(id)}');

  Future<MealDetail> fetchRandomMeal() => _fetchSingle('random.php');

  Future<List<T>> _fetchList<T>(
      String path, String key, T Function(Map<String, dynamic>) fromJson) async {
    final data = await _getJson(path);
    final items = data[key] as List<dynamic>?;

    if (items == null) return [];
    return [for (final item in items) fromJson(item as Map<String, dynamic>)];
  }

  Future<MealDetail> _fetchSingle(String path) async {
    final data = await _getJson(path);
    final items = data['meals'] as List<dynamic>?;
    if (items == null || items.isEmpty) throw StateError('Meal not found');
    return MealDetail.fromJson(items.first as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> _getJson(String path) async {
    final response = await _client.get(Uri.parse('$_baseUrl/$path'));
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}', Uri.parse('$_baseUrl/$path'));
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}