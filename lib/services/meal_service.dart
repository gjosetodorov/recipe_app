import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class MealService {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<Map<String, dynamic>> _get(String url) async {
    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception('Request failed with status ${response.statusCode}');
    }

    return jsonDecode(response.body);
  }

  Future<List<Category>> getCategories() async {
    final data = await _get('$baseUrl/categories.php');
    final List list = data['categories'] ?? [];
    return list.map((json) => Category.fromJson(json)).toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final data = await _get('$baseUrl/filter.php?c=${Uri.encodeComponent(category)}');
    final List list = data['meals'] ?? [];
    return list.map((json) => Meal.fromJson(json)).toList();
  }

  Future<List<Meal>> searchMealsInCategory(String query, String category) async {
    final data = await _get('$baseUrl/search.php?s=${Uri.encodeComponent(query)}');
    final List list = data['meals'] ?? [];
    final List<Meal> allMeals = list.map((json) => Meal.fromJson(json)).toList();

    return allMeals
        .where((meal) => meal.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  Future<Meal> getMealDetails(String id) async {
    final data = await _get('$baseUrl/lookup.php?i=$id');
    final List list = data['meals'] ?? [];
    if (list.isEmpty) {
      throw Exception('Meal not found');
    }
    return Meal.fromJson(list[0]);
  }

  Future<Meal> getRandomMeal() async {
    final data = await _get('$baseUrl/random.php');
    final List list = data['meals'] ?? [];
    if (list.isEmpty) {
      throw Exception('No random meal returned');
    }
    return Meal.fromJson(list[0]);
  }
}
