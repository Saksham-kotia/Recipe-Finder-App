import 'package:flutter/material.dart';
import '../models/recipe_model.dart';
import '../models/category_model.dart';
import '../services/api_service.dart';

class RecipeProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<RecipeCategory> _categories = [];
  List<Recipe> _trendingRecipes = [];
  bool _isLoading = false;
  String? _error;

  List<RecipeCategory> get categories => _categories;
  List<Recipe> get trendingRecipes => _trendingRecipes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchInitialData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final categoriesFuture = _apiService.fetchCategories();
      final trendingFuture = _apiService.fetchRandomRecipes();

      final results = await Future.wait([categoriesFuture, trendingFuture]);
      
      _categories = results[0] as List<RecipeCategory>;
      _trendingRecipes = results[1] as List<Recipe>;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Recipe>> searchRecipes(String query) async {
    return await _apiService.searchRecipes(query);
  }

  Future<List<Recipe>> fetchRecipesByCategory(String category) async {
    return await _apiService.fetchRecipesByCategory(category);
  }

  Future<Recipe?> fetchRecipeDetails(String id) async {
    return await _apiService.fetchRecipeDetails(id);
  }
}
