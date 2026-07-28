class RecipeCategory {
  final String id;
  final String name;
  final String thumbnail;
  final String description;

  RecipeCategory({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.description,
  });

  factory RecipeCategory.fromJson(Map<String, dynamic> json) {
    return RecipeCategory(
      id: json['idCategory'],
      name: json['strCategory'],
      thumbnail: json['strCategoryThumb'],
      description: json['strCategoryDescription'],
    );
  }
}
