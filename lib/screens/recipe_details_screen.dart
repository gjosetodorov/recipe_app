import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../main.dart';
import '../models/meal.dart';
import '../services/meal_service.dart';

class RecipeDetailsScreen extends StatefulWidget {
  final String? mealId;

  const RecipeDetailsScreen({super.key, this.mealId});

  @override
  State<RecipeDetailsScreen> createState() => _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends State<RecipeDetailsScreen> {
  final MealService _mealService = MealService();

  Meal? _meal;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMeal();
  }

  Future<void> _loadMeal() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final Meal meal;
      if (widget.mealId == null) {
        meal = await _mealService.getRandomMeal();
      } else {
        meal = await _mealService.getMealDetails(widget.mealId!);
      }
      if (!mounted) return;
      setState(() {
        _meal = meal;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not load the recipe. Check your internet connection.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openYoutube(String url) async {
    final bool opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the video.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mealId == null ? 'Recipe of the Day' : 'Recipe'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadMeal,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    final meal = _meal!;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.network(
            meal.imageUrl,
            width: double.infinity,
            height: 250,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox(height: 250, child: Icon(Icons.broken_image, size: 80)),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.name,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                if (meal.category.isNotEmpty)
                  Text(
                    meal.category,
                    style: const TextStyle(fontSize: 16, color: RecipeApp.orange),
                  ),
                const SizedBox(height: 24),

                _buildHeading('Ingredients'),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        for (int i = 0; i < meal.ingredients.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                const Icon(Icons.circle, size: 8, color: RecipeApp.orange),
                                const SizedBox(width: 10),
                                Expanded(child: Text(meal.ingredients[i])),
                                Text(
                                  meal.measures[i],
                                  style: TextStyle(color: Colors.grey[700]),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                _buildHeading('Instructions'),
                Text(
                  meal.instructions,
                  style: const TextStyle(fontSize: 15, height: 1.5),
                ),

                if (meal.youtubeUrl.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _buildHeading('Video'),
                  InkWell(
                    onTap: () => _openYoutube(meal.youtubeUrl),
                    child: const Row(
                      children: [
                        Icon(Icons.play_circle_fill, color: Colors.red, size: 32),
                        SizedBox(width: 8),
                        Text(
                          'Watch on YouTube',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeading(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }
}
