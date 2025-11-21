class MealDetail {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final String? youtube;
  final List<Ingredient> ingredients;

  MealDetail({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnail,
    required this.youtube,
    required this.ingredients,
  });

  factory MealDetail.fromJson(Map<String, dynamic> json) {
    List<Ingredient> ing = [];
    for (var i = 1; i <= 20; i++) {
      final ingName = json['strIngredient$i'];
      final measure = json['strMeasure$i'];
      if (ingName != null && ingName.toString().trim().isNotEmpty) {
        ing.add(Ingredient(name: ingName.toString(), measure: measure?.toString() ?? ''));
      }
    }

    return MealDetail(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      category: json['strCategory'] ?? '',
      area: json['strArea'] ?? '',
      instructions: json['strInstructions'] ?? '',
      thumbnail: json['strMealThumb'] ?? '',
      youtube: (json['strYoutube'] != null && json['strYoutube'].toString().trim().isNotEmpty)
          ? json['strYoutube'].toString().replaceAll("\\/", "/")
          : null,
      ingredients: ing,
    );
  }
}

class Ingredient {
  final String name;
  final String measure;
  Ingredient({required this.name, required this.measure});
}
