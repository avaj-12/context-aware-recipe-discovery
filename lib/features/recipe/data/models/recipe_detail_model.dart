import 'dart:convert';
import 'package:context_aware_recipe_discovery/features/recipe/domain/entities/recipe_detail.dart';

class RecipeDetailModel extends RecipeDetail {
  const RecipeDetailModel({
    required super.id,
    required super.name,
    required super.thumbnailUrl,
    super.category,
    super.area,
    super.instructions,
    super.youtubeUrl,
    required super.ingredients,
    required super.measures,
    super.source,
    super.tags,
  });

  factory RecipeDetailModel.fromJson(Map<String, dynamic> json) {
    final ingredients = <String>[];
    final measures = <String>[];
    for (int i = 1; i <= 20; i++) {
      final ingredient = (json['strIngredient$i'] as String? ?? '').trim();
      final measure = (json['strMeasure$i'] as String? ?? '').trim();
      if (ingredient.isNotEmpty) {
        ingredients.add(ingredient);
        measures.add(measure);
      }
    }
    return RecipeDetailModel(
      id: json['idMeal'] as String,
      name: json['strMeal'] as String,
      thumbnailUrl: json['strMealThumb'] as String,
      category: json['strCategory'] as String?,
      area: json['strArea'] as String?,
      instructions: json['strInstructions'] as String?,
      youtubeUrl: json['strYoutube'] as String?,
      ingredients: ingredients,
      measures: measures,
      source: json['strSource'] as String?,
      tags: json['strTags'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': thumbnailUrl,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'strYoutube': youtubeUrl,
      'strSource': source,
      'strTags': tags,
    };
    for (int i = 0; i < ingredients.length; i++) {
      map['strIngredient${i + 1}'] = ingredients[i];
      map['strMeasure${i + 1}'] = measures[i];
    }
    return map;
  }

  String toJsonString() => jsonEncode(toJson());

  factory RecipeDetailModel.fromJsonString(String jsonString) =>
      RecipeDetailModel.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);

  factory RecipeDetailModel.fromEntity(RecipeDetail entity) {
    return RecipeDetailModel(
      id: entity.id,
      name: entity.name,
      thumbnailUrl: entity.thumbnailUrl,
      category: entity.category,
      area: entity.area,
      instructions: entity.instructions,
      youtubeUrl: entity.youtubeUrl,
      ingredients: entity.ingredients,
      measures: entity.measures,
      source: entity.source,
      tags: entity.tags,
    );
  }
}
