import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import '../widgets/meal_grid_item.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  _FavoritesScreenState createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FirebaseService firebaseService = FirebaseService();
  final userId = FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Favorites')),
      body: StreamBuilder(
        stream: firebaseService.getFavorites(userId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
          final favorites = snapshot.data!;
          if (favorites.isEmpty) return Center(child: Text('No favorites yet'));
          return GridView.builder(
            padding: EdgeInsets.all(8),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.78,
            ),
            itemCount: favorites.length,
            itemBuilder: (ctx, i) {
              final meal = favorites[i];
              return MealGridItem(
                meal: meal,
                isFavorite: true,
                onTap: () {},
                onFavoriteToggle: () {
                  firebaseService.removeFavorite(userId, meal.id);
                },
              );
            },
          );
        },
      ),
    );
  }
}
