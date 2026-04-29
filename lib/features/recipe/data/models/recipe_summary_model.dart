import 'package:context_aware_recipe_discovery/features/recipe/domain/entities/recipe_summary.dart';

class RecipeSummaryModel extends RecipeSummary {
  const RecipeSummaryModel({
    required super.id,
    required super.name,
    required super.thumbnailUrl,
    super.category,
    super.area,
  });

  factory RecipeSummaryModel.fromJson(Map<String, dynamic> json) {
    return RecipeSummaryModel(
      id: json['idMeal'] as String,
      name: json['strMeal'] as String,
      thumbnailUrl: json['strMealThumb'] as String,
      category: json['strCategory'] as String?,
      area: json['strArea'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'idMeal': id,
        'strMeal': name,
        'strMealThumb': thumbnailUrl,
        'strCategory': category,
        'strArea': area,
      };

  factory RecipeSummaryModel.fromEntity(RecipeSummary entity) {
    return RecipeSummaryModel(
      id: entity.id,
      name: entity.name,
      thumbnailUrl: entity.thumbnailUrl,
      category: entity.category,
      area: entity.area,
    );
  }
}
