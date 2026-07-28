import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_constants.dart';
import '../models/recipe_model.dart';

class StorageService {
  Future<void> saveFavorites(List<Recipe> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = json.encode(
      favorites.map((recipe) => recipe.toJson()).toList(),
    );
    await prefs.setString(AppConstants.favoritesKey, encodedData);
  }

  Future<List<Recipe>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encodedData = prefs.getString(AppConstants.favoritesKey);
    if (encodedData == null) return [];
    
    final List<dynamic> decodedData = json.decode(encodedData);
    return decodedData.map((json) => Recipe.fromJson(json)).toList();
  }

  Future<void> saveThemeMode(bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.themeKey, isDarkMode);
  }

  Future<bool> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.themeKey) ?? false;
  }
}
