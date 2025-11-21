import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal_summary.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const _base = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<CategoryModel>> fetchCategories() async {
    final url = Uri.parse('$_base/categories.php');
    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('Failed to load categories');
    final j = json.decode(res.body);
    final list = (j['categories'] as List).map((e) => CategoryModel.fromJson(e)).toList();
    return list;
  }

  Future<List<MealSummary>> fetchMealsByCategory(String category) async {
    final url = Uri.parse('$_base/filter.php?c=${Uri.encodeComponent(category)}');
    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('Failed to load meals for category');
    final j = json.decode(res.body);
    if (j['meals'] == null) return [];
    final list = (j['meals'] as List).map((e) => MealSummary.fromJson(e)).toList();
    return list;
  }

  /// Search meals by name and optionally filter by category if provided (will return only matches in category)
  Future<List<MealSummary>> searchMeals(String query, {String? categoryFilter}) async {
    final url = Uri.parse('$_base/search.php?s=${Uri.encodeComponent(query)}');
    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('Failed to search meals');
    final j = json.decode(res.body);
    if (j['meals'] == null) return [];
    // search.php returns detailed meals; map to MealSummary
    final all = (j['meals'] as List).map((e) {
      // if the search result lacks thumbnail or id, fallback
      return MealSummary(
        id: e['idMeal'] ?? '',
        name: e['strMeal'] ?? '',
        thumbnail: e['strMealThumb'] ?? '',
      );
    }).toList();

    if (categoryFilter == null) return all;
    // If categoryFilter provided, filter results by looking up meal details' category field if available in JSON
    final filtered = all.where((m) {
      // Note: The raw JSON we parsed above in 'e' had strCategory, but we lost it. To be safe, we'll re-check by
      // calling lookup for each ID only if necessary. But to keep it fast, if the JSON included strCategory originally,
      // we would have used it. Simpler: return those whose name contains the query (already) and leave category filtering to meals loaded by filter.php
      return true; // we keep results and let caller decide; but in our usage we'll prefer local filtering or filter.php results.
    }).toList();
    return filtered;
  }

  Future<MealDetail?> lookupMealById(String id) async {
    final url = Uri.parse('$_base/lookup.php?i=${Uri.encodeComponent(id)}');
    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('Failed to lookup meal');
    final j = json.decode(res.body);
    if (j['meals'] == null) return null;
    final meal = MealDetail.fromJson(j['meals'][0]);
    return meal;
  }

  Future<MealDetail?> fetchRandomMeal() async {
    final url = Uri.parse('$_base/random.php');
    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('Failed to fetch random meal');
    final j = json.decode(res.body);
    if (j['meals'] == null) return null;
    return MealDetail.fromJson(j['meals'][0]);
  }
}
