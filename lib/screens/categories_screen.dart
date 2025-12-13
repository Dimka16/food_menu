import 'package:flutter/material.dart';
import 'package:homework2/screens/favorites_screen.dart';
import '../services/api_service.dart';
import '../models/category.dart';
import '../widgets/category_card.dart';
import 'meals_screen.dart';
import 'meal_detail_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  _CategoriesScreenState createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final ApiService api = ApiService();
  List<CategoryModel> categories = [];
  List<CategoryModel> filtered = [];
  bool loading = true;
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() => loading = true);
    try {
      final c = await api.fetchCategories();
      setState(() {
        categories = c;
        filtered = c;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading categories')));
    } finally {
      setState(() => loading = false);
    }
  }

  void _onSearchChanged(String q) {
    setState(() {
      filtered = categories.where((c) => c.name.toLowerCase().contains(q.toLowerCase())).toList();
    });
  }

  void _openRandomMeal() async {
    final meal = await api.fetchRandomMeal();
    if (meal != null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => MealDetailScreen(mealId: meal.id, preloadedMeal: meal)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Random meal not found')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Categories'),
        actions: [
          IconButton(icon: Icon(Icons.casino), onPressed: _openRandomMeal, tooltip: 'Random recipe'),
          IconButton(icon: Icon(Icons.favorite), onPressed: () {Navigator.of(context).push(MaterialPageRoute(builder: (_) => FavoritesScreen()));}, tooltip: 'Favorites',),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(56),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: TextField(
              controller: searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search categories...',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
            ),
          ),
        ),
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadCategories,
        child: ListView.builder(
          padding: EdgeInsets.only(top: 8, bottom: 12),
          itemCount: filtered.length,
          itemBuilder: (context, i) {
            final c = filtered[i];
            return CategoryCard(
              category: c,
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => MealsScreen(category: c.name)));
              },
            );
          },
        ),
      ),
    );
  }
}
