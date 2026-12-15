import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/meal_summary.dart';
import '../services/meal_api_service.dart';
import '../widgets/meal_grid_card.dart';
import 'meal_detail_screen.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({super.key, required this.api, required this.category});

  final MealApiService api;
  final String category;

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  static const _searchDebounce = Duration(milliseconds: 400);

  List<MealSummary> _categoryMeals = [];
  List<MealSummary> _visibleMeals = [];
  bool _loading = true;
  String? _error;
  Timer? _debounce;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadMeals() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final meals = await widget.api.fetchMealsByCategory(widget.category);
      if (!mounted) return;
      setState(() {
        _categoryMeals = meals;
        _visibleMeals = meals;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load meals. Check your connection.';
        _loading = false;
      });
    }
  }

  void _onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(_searchDebounce, () => _runSearch(query));
  }

  Future<void> _runSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _requestId++;
      setState(() {
        _visibleMeals = _categoryMeals;
        _loading = false;
        _error = null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final id = ++_requestId;
    try {
      final results = await widget.api.searchMeals(trimmed);
      if (!mounted || id != _requestId) return;
      final category = widget.category.toLowerCase();
      setState(() {
        _visibleMeals =
            results.where((meal) => meal.category?.toLowerCase() == category).toList();
        _loading = false;
      });
    } catch (_) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _error = 'Search failed. Check your connection.';
        _loading = false;
      });
    }
  }

  void _openMeal(BuildContext context, MealSummary meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MealDetailScreen(api: widget.api, mealId: meal.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search within ${widget.category}...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: _onQueryChanged,
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: _loadMeals,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (_visibleMeals.isEmpty) return const Center(child: Text('No meals found.'));
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.75,
      ),
      itemCount: _visibleMeals.length,
      itemBuilder: (context, index) => MealGridCard(
        meal: _visibleMeals[index],
        onTap: () => _openMeal(context, _visibleMeals[index]),
      ),
    );
  }
}