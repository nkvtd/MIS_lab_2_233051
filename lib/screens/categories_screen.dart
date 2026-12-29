import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../services/favorites_service.dart';
import '../services/meal_api_service.dart';
import '../widgets/category_card.dart';
import 'favorites_screen.dart';
import 'meal_detail_screen.dart';
import 'meals_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({
    super.key,
    required this.api,
    required this.favorites,
  });

  final MealApiService api;
  final FavoritesService favorites;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<Category> _categories = [];
  bool _loading = true;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final categories = await widget.api.fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load categories. Check your connection.';
        _loading = false;
      });
    }
  }

  List<Category> get _visibleCategories {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return _categories;
    return _categories
        .where((category) => category.name.toLowerCase().contains(query))
        .toList();
  }

  void _openCategory(BuildContext context, Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MealsScreen(
          api: widget.api,
          favorites: widget.favorites,
          category: category.name,
        ),
      ),
    );
  }

  void _openFavorites(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FavoritesScreen(
          api: widget.api,
          favorites: widget.favorites,
        ),
      ),
    );
  }

  void _openRandomMeal(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MealDetailScreen(
          api: widget.api,
          favorites: widget.favorites,
          isRandom: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = _visibleCategories;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe App'),
        actions: [
          ListenableBuilder(
            listenable: widget.favorites,
            builder: (context, _) {
              final count = widget.favorites.items.length;
              return IconButton(
                tooltip: 'Favorite Recipes',
                onPressed: () => _openFavorites(context),
                icon: Badge.count(
                  count: count,
                  isLabelVisible: count > 0,
                  child: const Icon(Icons.favorite),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Random Recipe of the Day',
            onPressed: () => _openRandomMeal(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search categories...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(child: _buildBody(categories)),
        ],
      ),
    );
  }

  Widget _buildBody(List<Category> categories) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: _loadCategories,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (categories.isEmpty) {
      return Center(
        child: Text(
          _query.isEmpty ? 'No categories found.' : 'No categories match "$_query".',
        ),
      );
    }
    return ListView.builder(
      itemCount: categories.length,
      itemBuilder: (context, index) => CategoryCard(
        category: categories[index],
        onTap: () => _openCategory(context, categories[index]),
      ),
    );
  }
}