import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab_2_233051/models/category.dart';
import 'package:lab_2_233051/models/meal_detail.dart';
import 'package:lab_2_233051/models/meal_summary.dart';
import 'package:lab_2_233051/screens/categories_screen.dart';
import 'package:lab_2_233051/screens/favorites_screen.dart';
import 'package:lab_2_233051/screens/meals_screen.dart';
import 'package:lab_2_233051/services/favorites_service.dart';
import 'package:lab_2_233051/services/meal_api_service.dart';

const _categoryJson = {
  'idCategory': '1',
  'strCategory': 'Beef',
  'strCategoryThumb': 'https://example.com/beef.png',
  'strCategoryDescription': 'Beef is the culinary name for meat from cattle.',
};

void main() {
  group('Category', () {
    test('parses id, name, thumbnail and description', () {
      final category = Category.fromJson(_categoryJson);
      expect(category.id, '1');
      expect(category.name, 'Beef');
      expect(category.thumbnail, 'https://example.com/beef.png');
      expect(category.description, contains('culinary'));
    });
  });

  group('MealSummary', () {
    test('parses id, name and thumbnail without category', () {
      final meal = MealSummary.fromJson({
        'idMeal': '52804',
        'strMeal': 'Pouding Chomeur',
        'strMealThumb': 'https://example.com/p.jpg',
      });
      expect(meal.id, '52804');
      expect(meal.name, 'Pouding Chomeur');
      expect(meal.category, isNull);
    });

    test('reads category when present (search.php results)', () {
      final meal = MealSummary.fromJson({
        'idMeal': '1',
        'strMeal': 'Chicken Handi',
        'strMealThumb': 'x',
        'strCategory': 'Chicken',
      });
      expect(meal.category, 'Chicken');
    });

    test('round-trips toMap/fromMap and compares equality by id', () {
      const meal = MealSummary(
        id: '42',
        name: 'Pasta',
        thumbnail: 'https://example.com/p.jpg',
        category: 'Pasta',
      );
      final copy = MealSummary.fromMap(meal.toMap());
      expect(copy, meal);
      expect(copy.name, meal.name);
      expect(copy.thumbnail, meal.thumbnail);
      expect(copy.category, meal.category);
      expect(
        const MealSummary(id: '42', name: 'Other', thumbnail: 'y'),
        meal,
      );
    });
  });

  group('MealDetail toSummary', () {
    test('converts detail to MealSummary and omits empty category', () {
      const withCategory = MealDetail(
        id: '10',
        name: 'Lasagne',
        category: 'Pasta',
        thumbnail: 'https://example.com/l.jpg',
        instructions: 'Bake.',
        ingredients: [],
      );
      final summary = withCategory.toSummary();
      expect(summary.id, '10');
      expect(summary.name, 'Lasagne');
      expect(summary.thumbnail, 'https://example.com/l.jpg');
      expect(summary.category, 'Pasta');

      const withoutCategory = MealDetail(
        id: '11',
        name: 'Mystery',
        category: '',
        thumbnail: 'x',
        instructions: 'Cook.',
        ingredients: [],
      );
      expect(withoutCategory.toSummary().category, isNull);
    });
  });

  group('FavoritesService', () {
    test('toggles and notifies listeners', () async {
      final service = FavoritesService.inMemory();
      var notifications = 0;
      service.addListener(() => notifications++);

      const meal = MealSummary(id: '1', name: 'Beef Stew', thumbnail: 'b');
      await service.toggle(meal);

      expect(service.isFavorite('1'), isTrue);
      expect(service.items, [meal]);
      expect(notifications, 1);

      await service.toggle(meal);
      expect(service.isFavorite('1'), isFalse);
      expect(service.items, isEmpty);
      expect(notifications, 2);
    });
  });

  group('MealDetail ingredient extraction', () {
    MealDetail parse(Map<String, dynamic> extra) => MealDetail.fromJson({
          'idMeal': '1',
          'strMeal': 'Teriyaki Chicken',
          'strCategory': 'Chicken',
          'strMealThumb': 'https://example.com/t.jpg',
          'strInstructions': 'Cook it.',
          ...extra,
        });

    test('pairs ingredients with measures and skips empty/null names', () {
      final meal = parse({
        'strIngredient1': 'Soy Sauce',
        'strMeasure1': '3 tbs',
        'strIngredient2': '',
        'strIngredient3': 'Chicken Thighs',
        'strMeasure3': '450g',
        'strIngredient4': 'Sugar',
      });

      expect(meal.ingredients, hasLength(3));
      expect(meal.ingredients[0], (name: 'Soy Sauce', measure: '3 tbs'));
      expect(meal.ingredients[1], (name: 'Chicken Thighs', measure: '450g'));
      // No strMeasure4 in the JSON: the measure is kept as an empty string.
      expect(meal.ingredients[2], (name: 'Sugar', measure: ''));
    });

    test('returns an empty list when the API has no ingredients', () {
      expect(parse({}).ingredients, isEmpty);
    });

    test('keeps the YouTube url when present, null when missing', () {
      expect(parse({'strYoutube': ' https://youtu.be/abc '}).youtubeUrl, 'https://youtu.be/abc');
      expect(parse({}).youtubeUrl, isNull);
    });
  });

  group('MealApiService', () {
    test('fetchCategories hits categories.php and parses the list', () async {
      final api = MealApiService(
        client: MockClient((request) async {
          expect(
            request.url.toString(),
            'https://www.themealdb.com/api/json/v1/1/categories.php',
          );
          return http.Response(jsonEncode({'categories': [_categoryJson]}), 200);
        }),
      );
      final categories = await api.fetchCategories();
      expect(categories, hasLength(1));
      expect(categories.single.name, 'Beef');
    });

    test('fetchMealsByCategory encodes the category and handles null meals', () async {
      final api = MealApiService(
        client: MockClient((request) async {
          expect(request.url.queryParameters['c'], 'Side Dish');
          return http.Response(jsonEncode({'meals': null}), 200);
        }),
      );
      expect(await api.fetchMealsByCategory('Side Dish'), isEmpty);
    });

    test('searchMeals parses returned meals with their category', () async {
      final api = MealApiService(
        client: MockClient((request) async {
          expect(request.url.path, '/api/json/v1/1/search.php');
          expect(request.url.queryParameters['s'], 'chicken');
          return http.Response(
            jsonEncode({
              'meals': [
                {
                  'idMeal': '1',
                  'strMeal': 'Chicken Handi',
                  'strMealThumb': 'x',
                  'strCategory': 'Chicken',
                },
              ],
            }),
            200,
          );
        }),
      );
      final meals = await api.searchMeals('chicken');
      expect(meals.single.name, 'Chicken Handi');
      expect(meals.single.category, 'Chicken');
    });

    test('fetchMealById parses the first meal from lookup.php', () async {
      final api = MealApiService(
        client: MockClient((request) async {
          expect(request.url.queryParameters['i'], '52772');
          return http.Response(
            jsonEncode({
              'meals': [
                {'idMeal': '52772', 'strMeal': 'Teriyaki Chicken', 'strInstructions': 'Cook.'},
              ],
            }),
            200,
          );
        }),
      );
      expect((await api.fetchMealById('52772')).name, 'Teriyaki Chicken');
    });

    test('fetchRandomMeal parses random.php', () async {
      final api = MealApiService(
        client: MockClient((request) async {
          expect(request.url.path, '/api/json/v1/1/random.php');
          return http.Response(
            jsonEncode({
              'meals': [
                {'idMeal': '9', 'strMeal': 'Random Meal', 'strInstructions': 'Do things.'},
              ],
            }),
            200,
          );
        }),
      );
      expect((await api.fetchRandomMeal()).name, 'Random Meal');
    });

    test('throws on non-200 responses', () async {
      final api = MealApiService(
        client: MockClient((_) async => http.Response('oops', 500)),
      );
      expect(api.fetchCategories(), throwsA(isA<http.ClientException>()));
    });
  });

  group('Screens with FakeMealApiService', () {
    final beef = Category(
      id: '1',
      name: 'Beef',
      thumbnail: 'b',
      description: 'Beef dishes.',
    );
    final chicken = Category(
      id: '2',
      name: 'Chicken',
      thumbnail: 'c',
      description: 'Chicken dishes.',
    );

    FavoritesService newFavorites() => FavoritesService.inMemory();

    testWidgets('CategoriesScreen shows categories and filters locally', (tester) async {
      final api = FakeMealApiService(categories: [beef, chicken]);
      final favorites = newFavorites();
      await tester.pumpWidget(
        MaterialApp(home: CategoriesScreen(api: api, favorites: favorites)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Beef'), findsOneWidget);
      expect(find.text('Chicken'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'chick');
      await tester.pump();

      expect(find.text('Chicken'), findsOneWidget);
      expect(find.text('Beef'), findsNothing);
    });

    testWidgets('CategoriesScreen AppBar favorite button opens FavoritesScreen',
        (tester) async {
      final api = FakeMealApiService(categories: [beef]);
      final favorites = newFavorites();
      await tester.pumpWidget(
        MaterialApp(home: CategoriesScreen(api: api, favorites: favorites)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Favorite Recipes'));
      await tester.pumpAndSettle();

      expect(find.text('Favorite Recipes'), findsOneWidget);
      expect(find.text('No favorite recipes yet.'), findsOneWidget);
    });

    testWidgets('MealsScreen search keeps only meals of the selected category', (tester) async {
      final api = FakeMealApiService(
        categoryMeals: [
          const MealSummary(id: '1', name: 'Chicken Handi', thumbnail: 'h'),
        ],
        searchResults: const [
          MealSummary(id: '1', name: 'Chicken Handi', thumbnail: 'h', category: 'Chicken'),
          MealSummary(id: '2', name: 'Beef Wellington', thumbnail: 'w', category: 'Beef'),
        ],
      );
      final favorites = newFavorites();
      await tester.pumpWidget(
        MaterialApp(
          home: MealsScreen(api: api, favorites: favorites, category: 'Chicken'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chicken Handi'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'chicken');
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      expect(find.text('Chicken Handi'), findsOneWidget);
      expect(find.text('Beef Wellington'), findsNothing);
    });

    testWidgets('MealsScreen ignores a stale search response after clearing the query',
        (tester) async {
      final completer = Completer<List<MealSummary>>();
      final api = FakeMealApiService(
        categoryMeals: [const MealSummary(id: '1', name: 'Chicken Handi', thumbnail: 'h')],
        searchCompleter: (_) => completer,
      );
      final favorites = newFavorites();
      await tester.pumpWidget(
        MaterialApp(
          home: MealsScreen(api: api, favorites: favorites, category: 'Chicken'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'slow');
      await tester.pump(const Duration(milliseconds: 450));
      await tester.enterText(find.byType(TextField), '');
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.text('Chicken Handi'), findsOneWidget);

      completer.complete(const [
        MealSummary(id: '2', name: 'Beef Wellington', thumbnail: 'w', category: 'Beef'),
      ]);
      await tester.pumpAndSettle();

      expect(find.text('Beef Wellington'), findsNothing);
      expect(find.text('Chicken Handi'), findsOneWidget);
    });

    testWidgets('MealsScreen toggles favorite and updates FavoritesService',
        (tester) async {
      const meal = MealSummary(id: '1', name: 'Chicken Handi', thumbnail: 'h');
      final api = FakeMealApiService(categoryMeals: const [meal]);
      final favorites = newFavorites();
      await tester.pumpWidget(
        MaterialApp(
          home: MealsScreen(api: api, favorites: favorites, category: 'Chicken'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      await tester.tap(find.byTooltip('Add to favorites'));
      await tester.pump();

      expect(favorites.isFavorite('1'), isTrue);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });

    testWidgets('FavoritesScreen shows saved meals and removes them when unfavorited',
        (tester) async {
      const meal = MealSummary(id: '1', name: 'Chicken Handi', thumbnail: 'h');
      final api = FakeMealApiService();
      final favorites = newFavorites();
      await favorites.toggle(meal);

      await tester.pumpWidget(
        MaterialApp(home: FavoritesScreen(api: api, favorites: favorites)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chicken Handi'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove from favorites'));
      await tester.pumpAndSettle();

      expect(find.text('Chicken Handi'), findsNothing);
      expect(find.text('No favorite recipes yet.'), findsOneWidget);
    });
  });
}

/// Offline stand-in for [MealApiService] used by the widget tests.
class FakeMealApiService implements MealApiService {
  FakeMealApiService({
    this.categories = const [],
    this.categoryMeals = const [],
    this.searchResults = const [],
    this.searchCompleter,
  });

  final List<Category> categories;
  final List<MealSummary> categoryMeals;
  final List<MealSummary> searchResults;
  final Completer<List<MealSummary>>? Function(String query)? searchCompleter;

  @override
  Future<List<Category>> fetchCategories() async => categories;

  @override
  Future<List<MealSummary>> fetchMealsByCategory(String category) async => categoryMeals;

  @override
  Future<List<MealSummary>> searchMeals(String query) {
    final pending = searchCompleter?.call(query);
    return pending?.future ?? Future.value(searchResults);
  }

  @override
  Future<MealDetail> fetchMealById(String id) async =>
      throw UnimplementedError('No detail configured for this test.');

  @override
  Future<MealDetail> fetchRandomMeal() async =>
      throw UnimplementedError('No detail configured for this test.');
}