class Recipe {
  final String id;
  final String name;
  final String? category;
  final String? area;
  final String instructions;
  final String thumbnail;
  final String? youtubeUrl;
  final List<Ingredient> ingredients;
  final String? sourceUrl;

  Recipe({
    required this.id,
    required this.name,
    this.category,
    this.area,
    required this.instructions,
    required this.thumbnail,
    this.youtubeUrl,
    required this.ingredients,
    this.sourceUrl,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    List<Ingredient> ingredientsList = [];
    for (int i = 1; i <= 20; i++) {
      String? ingredient = json['strIngredient$i'];
      String? measure = json['strMeasure$i'];

      if (ingredient != null && ingredient.trim().isNotEmpty) {
        ingredientsList.add(Ingredient(
          name: ingredient.trim(),
          measure: measure?.trim() ?? '',
        ));
      }
    }

    return Recipe(
      id: json['idMeal'],
      name: json['strMeal'],
      category: json['strCategory'],
      area: json['strArea'],
      instructions: json['strInstructions'],
      thumbnail: json['strMealThumb'],
      youtubeUrl: json['strYoutube'],
      ingredients: ingredientsList,
      sourceUrl: json['strSource'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idMeal': id,
      'strMeal': name,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'strMealThumb': thumbnail,
      'strYoutube': youtubeUrl,
      'strSource': sourceUrl,
      ..._ingredientsToJson(),
    };
  }

  Map<String, dynamic> _ingredientsToJson() {
    Map<String, dynamic> map = {};
    for (int i = 0; i < ingredients.length; i++) {
      map['strIngredient${i + 1}'] = ingredients[i].name;
      map['strMeasure${i + 1}'] = ingredients[i].measure;
    }
    return map;
  }
}

class Ingredient {
  final String name;
  final String measure;

  Ingredient({required this.name, required this.measure});
}
