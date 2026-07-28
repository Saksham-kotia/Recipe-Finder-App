import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/app_constants.dart';
import '../models/recipe_model.dart';
import '../models/category_model.dart';

class ApiService {
  Future<List<RecipeCategory>> fetchCategories() async {
    final response = await http.get(Uri.parse('${AppConstants.apiBaseUrl}/categories.php'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['categories'] as List)
          .map((json) => RecipeCategory.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  Future<List<Recipe>> searchRecipes(String query) async {
    final response = await http.get(Uri.parse('${AppConstants.apiBaseUrl}/search.php?s=$query'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['meals'] == null) return [];
      return (data['meals'] as List)
          .map((json) => Recipe.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to search recipes');
    }
  }

  Future<List<Recipe>> fetchRecipesByCategory(String category) async {
    final response = await http.get(Uri.parse('${AppConstants.apiBaseUrl}/filter.php?c=$category'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['meals'] == null) return [];
      // Note: filter.php only returns basic info (id, name, thumb), we might need detail fetch
      return (data['meals'] as List)
          .map((json) => Recipe.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to load recipes by category');
    }
  }

  Future<Recipe?> fetchRecipeDetails(String id) async {
    final response = await http.get(Uri.parse('${AppConstants.apiBaseUrl}/lookup.php?i=$id'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['meals'] == null) return null;
      return Recipe.fromJson(data['meals'][0]);
    } else {
      throw Exception('Failed to load recipe details');
    }
  }

  Future<List<Recipe>> fetchRandomRecipes() async {
    // TheMealDB doesn't have a "multi-random" endpoint in free tier
    // We can fetch a few random ones or use latest (if available)
    // For "Trending", let's just search for a common letter like 'c'
    final response = await http.get(Uri.parse('${AppConstants.apiBaseUrl}/search.php?f=c'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['meals'] == null) return [];
      return (data['meals'] as List)
          .take(10)
          .map((json) => Recipe.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to load random recipes');
    }
  }
}
