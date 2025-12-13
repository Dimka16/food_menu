import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/meal_summary.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addFavorite(String userId, MealSummary meal) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(meal.id)
        .set({
      'name': meal.name,
      'thumbnail': meal.thumbnail,
    });
  }

  // Remove a meal from favorites
  Future<void> removeFavorite(String userId, String mealId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(mealId)
        .delete();
  }

  // Get stream of favorites
  Stream<List<MealSummary>> getFavorites(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
      return MealSummary(
        id: doc.id,
        name: doc['name'] ?? '',
        thumbnail: doc['thumbnail'] ?? '',
      );
    }).toList());
  }
}
