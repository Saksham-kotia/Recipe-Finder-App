import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/recipe_provider.dart';
import '../../widgets/recipe_card.dart';
import '../../models/recipe_model.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  String? _selectedCategory;
  List<Recipe> _recipes = [];
  bool _isLoadingRecipes = false;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecipeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        leading: _selectedCategory != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() {
                    _selectedCategory = null;
                    _recipes = [];
                  });
                },
              )
            : null,
      ),
      body: _selectedCategory == null
          ? _buildCategoryGrid(provider)
          : _buildRecipeGrid(),
    );
  }

  Widget _buildCategoryGrid(RecipeProvider provider) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: provider.categories.length,
      itemBuilder: (context, index) {
        final category = provider.categories[index];
        return GestureDetector(
          onTap: () => _fetchRecipesByCategory(category.name),
          child: Card(
            elevation: 4,
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: category.thumbnail,
                  fit: BoxFit.cover,
                ),
                Container(
                  color: Colors.black.withOpacity(0.4),
                  alignment: Alignment.center,
                  child: Text(
                    category.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecipeGrid() {
    if (_isLoadingRecipes) {
      return const Center(child: CircularProgressIndicator());
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _recipes.length,
      itemBuilder: (context, index) {
        return RecipeCard(recipe: _recipes[index]);
      },
    );
  }

  Future<void> _fetchRecipesByCategory(String category) async {
    setState(() {
      _selectedCategory = category;
      _isLoadingRecipes = true;
    });

    final recipes = await Provider.of<RecipeProvider>(context, listen: false)
        .fetchRecipesByCategory(category);

    setState(() {
      _recipes = recipes;
      _isLoadingRecipes = false;
    });
  }
}
