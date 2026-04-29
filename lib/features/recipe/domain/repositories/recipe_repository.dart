import 'package:dartz/dartz.dart';
import 'package:context_aware_recipe_discovery/core/error/failures.dart';
import '../entities/recipe_detail.dart';
import '../entities/recipe_summary.dart';

abstract class RecipeRepository {
  Future<Either<Failure, List<RecipeSummary>>> getRecipesByCategory(
      String category);
  Future<Either<Failure, List<RecipeSummary>>> getRecipesByArea(String area);
  Future<Either<Failure, List<RecipeSummary>>> searchRecipes(String query);
  Future<Either<Failure, RecipeDetail>> getRecipeDetail(String id);
  Future<Either<Failure, List<RecipeDetail>>> getFavorites();
  Future<Either<Failure, void>> toggleFavorite(RecipeDetail recipe);
  Future<bool> isFavorite(String recipeId);
}
