class Meal {
  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final String instructions;
  final String youtubeUrl;
  final List<String> ingredients;
  final List<String> measures;

  Meal({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.category = '',
    this.instructions = '',
    this.youtubeUrl = '',
    this.ingredients = const [],
    this.measures = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    final List<String> ingredients = [];
    final List<String> measures = [];

    for (int i = 1; i <= 20; i++) {
      final String ingredient = (json['strIngredient$i'] ?? '').toString().trim();
      final String measure = (json['strMeasure$i'] ?? '').toString().trim();

      if (ingredient.isNotEmpty) {
        ingredients.add(ingredient);
        measures.add(measure);
      }
    }

    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      imageUrl: json['strMealThumb'] ?? '',
      category: json['strCategory'] ?? '',
      instructions: json['strInstructions'] ?? '',
      youtubeUrl: json['strYoutube'] ?? '',
      ingredients: ingredients,
      measures: measures,
    );
  }
}
