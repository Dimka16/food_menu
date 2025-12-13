import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/meal_summary.dart';
import '../widgets/meal_grid_item.dart';
import 'meal_detail_screen.dart';
import '../services/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MealsScreen extends StatefulWidget {
  final String category;
  const MealsScreen({required this.category, super.key});

  @override
  _MealsScreenState createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final FirebaseService firebaseService = FirebaseService();
  final userId = FirebaseAuth.instance.currentUser!.uid;
  Set<String> favoriteIds = {};
  final ApiService api = ApiService();
  List<MealSummary> meals = [];
  List<MealSummary> filtered = [];
  bool loading = true;
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMeals();
    firebaseService.getFavorites(userId).listen((favList) {
      setState(() {
        favoriteIds = favList.map((e) => e.id).toSet();
      });
    });
  }

  Future<void> _loadMeals() async {
    setState(() => loading = true);
    try {
      final list = await api.fetchMealsByCategory(widget.category);
      setState(() {
        meals = list;
        filtered = list;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load meals')));
    } finally {
      setState(() => loading = false);
    }
  }

  void _onSearchChanged(String q) {
    setState(() {
      if (q.trim().isEmpty) {
        filtered = meals;
      } else {
        filtered = meals.where((m) => m.name.toLowerCase().contains(q.toLowerCase())).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(56),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: TextField(
              controller: searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search meals in ${widget.category}...',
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
        onRefresh: _loadMeals,
        child: filtered.isEmpty
            ? ListView(
          children: [SizedBox(height: 120), Center(child: Text('No meals found'))],
        )
            : Padding(
          padding: EdgeInsets.all(8),
          child: GridView.builder(
            itemCount: filtered.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (ctx, i) {
              final meal = filtered[i];
              return MealGridItem(
                meal: meal,
                isFavorite: favoriteIds.contains(meal.id),
                onTap: () {
                  Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => MealDetailScreen(mealId: meal.id))
                  );
                },
                onFavoriteToggle: () async {
                  if (favoriteIds.contains(meal.id)) {
                    await firebaseService.removeFavorite(userId, meal.id);
                  } else {
                    await firebaseService.addFavorite(userId, meal);
                  }
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
