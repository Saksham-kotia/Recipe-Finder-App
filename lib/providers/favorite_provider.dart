import 'package:flutter/material.dart';
import '../models/recipe_model.dart';
import '../services/storage_service.dart';

class FavoriteProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();
  List<Recipe> _favorites = [];

  List<Recipe> get favorites => _favorites;

  FavoriteProvider() {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    _favorites = await _storageService.loadFavorites();
    notifyListeners();
  }

  bool isFavorite(String id) {
    return _favorites.any((recipe) => recipe.id == id);
  }

  Future<void> toggleFavorite(Recipe recipe) async {
    final index = _favorites.indexWhere((r) => r.id == recipe.id);
    if (index >= 0) {
      _favorites.removeAt(index);
    } else {
      _favorites.add(recipe);
    }
    notifyListeners();
    await _storageService.saveFavorites(_favorites);
  }
}
