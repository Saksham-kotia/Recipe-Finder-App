import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/recipe_model.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/recipe_provider.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  Recipe? _detailedRecipe;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  _fetchDetails() async {
    final recipeProvider = Provider.of<RecipeProvider>(context, listen: false);
    final details = await recipeProvider.fetchRecipeDetails(widget.recipe.id);
    if (mounted) {
      setState(() {
        _detailedRecipe = details ?? widget.recipe;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipe = _detailedRecipe ?? widget.recipe;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'recipe-${recipe.id}',
                child: CachedNetworkImage(
                  imageUrl: recipe.thumbnail,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            actions: [
              Consumer<FavoriteProvider>(
                builder: (context, favProvider, child) {
                  final isFav = favProvider.isFavorite(recipe.id);
                  return IconButton(
                    icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.red : Colors.white),
                    onPressed: () => favProvider.toggleFavorite(recipe),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                onPressed: () => Share.share('Check out this recipe: ${recipe.name}\n${recipe.sourceUrl ?? ""}'),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildChip(recipe.category ?? 'General', Icons.restaurant),
                      const SizedBox(width: 8),
                      _buildChip(recipe.area ?? 'International', Icons.public),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildSectionTitle('Ingredients'),
                  const SizedBox(height: 10),
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator())
                  else
                    ...recipe.ingredients.map((ing) => _buildIngredientItem(ing)),
                  const SizedBox(height: 20),
                  _buildSectionTitle('Instructions'),
                  const SizedBox(height: 10),
                  Text(
                    recipe.instructions,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                  const SizedBox(height: 30),
                  if (recipe.youtubeUrl != null && recipe.youtubeUrl!.isNotEmpty)
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      onPressed: () => launchUrl(Uri.parse(recipe.youtubeUrl!)),
                      icon: const Icon(Icons.play_circle_fill),
                      label: const Text('Watch on YouTube'),
                    ),
                  const SizedBox(height: 10),
                  if (recipe.sourceUrl != null && recipe.sourceUrl!.isNotEmpty)
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      onPressed: () => launchUrl(Uri.parse(recipe.sourceUrl!)),
                      icon: const Icon(Icons.language),
                      label: const Text('Source Website'),
                    ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, IconData icon) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
      backgroundColor: Colors.grey[200],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildIngredientItem(Ingredient ingredient) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, size: 20, color: Colors.green),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${ingredient.measure} ${ingredient.name}',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
