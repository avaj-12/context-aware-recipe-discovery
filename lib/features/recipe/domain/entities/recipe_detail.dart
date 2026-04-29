import 'recipe_summary.dart';

class RecipeDetail {
  final String id;
  final String name;
  final String thumbnailUrl;
  final String? category;
  final String? area;
  final String? instructions;
  final String? youtubeUrl;
  final List<String> ingredients;
  final List<String> measures;
  final String? source;
  final String? tags;

  const RecipeDetail({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    this.category,
    this.area,
    this.instructions,
    this.youtubeUrl,
    required this.ingredients,
    required this.measures,
    this.source,
    this.tags,
  });

  RecipeSummary toSummary() => RecipeSummary(
        id: id,
        name: name,
        thumbnailUrl: thumbnailUrl,
        category: category,
        area: area,
      );

  @override
  bool operator ==(Object other) => other is RecipeDetail && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
