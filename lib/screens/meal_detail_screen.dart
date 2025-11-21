import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import '../models/meal_detail.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  final MealDetail? preloadedMeal;

  const MealDetailScreen({required this.mealId, this.preloadedMeal, Key? key}) : super(key: key);

  @override
  _MealDetailScreenState createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final ApiService api = ApiService();
  MealDetail? meal;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.preloadedMeal != null) {
      meal = widget.preloadedMeal;
      loading = false;
    } else {
      _loadDetail();
    }
  }

  Future<void> _loadDetail() async {
    setState(() => loading = true);
    try {
      final m = await api.lookupMealById(widget.mealId);
      setState(() => meal = m);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load meal details')));
    } finally {
      setState(() => loading = false);
    }
  }

  void _openYoutube() async {
    final url = meal?.youtube;
    if (url == null) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not open link')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(meal?.name ?? 'Recipe'),
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : meal == null
          ? Center(child: Text('Meal details not found'))
          : SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CachedNetworkImage(
              imageUrl: meal!.thumbnail,
              height: 240,
              fit: BoxFit.cover,
              placeholder: (c, u) => Container(height: 240, child: Center(child: CircularProgressIndicator())),
              errorWidget: (c, u, e) => Container(height: 240, color: Colors.grey[300], child: Icon(Icons.image_not_supported)),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(meal!.name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Row(
                    children: [
                      if (meal!.category.isNotEmpty) Chip(label: Text(meal!.category)),
                      SizedBox(width: 8),
                      if (meal!.area.isNotEmpty) Text(meal!.area),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text('Ingredients', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  SizedBox(height: 8),
                  ...meal!.ingredients.map((ing) => Padding(
                    padding: EdgeInsets.symmetric(vertical: 2),
                    child: Text('• ${ing.name} — ${ing.measure}'),
                  )),
                  SizedBox(height: 12),
                  Text('Instructions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  SizedBox(height: 8),
                  Text(meal!.instructions),
                  SizedBox(height: 16),
                  if (meal!.youtube != null)
                    ElevatedButton.icon(
                      onPressed: _openYoutube,
                      icon: Icon(Icons.play_arrow),
                      label: Text('Watch on YouTube'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
