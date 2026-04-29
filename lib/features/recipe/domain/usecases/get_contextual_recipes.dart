import 'package:dartz/dartz.dart';
import 'package:context_aware_recipe_discovery/core/error/failures.dart';
import '../entities/recipe_summary.dart';
import '../repositories/recipe_repository.dart';

class GetContextualRecipes {
  final RecipeRepository repository;
  GetContextualRecipes(this.repository);

  Future<Either<Failure, List<RecipeSummary>>> call(String category) =>
      repository.getRecipesByCategory(category);
}
