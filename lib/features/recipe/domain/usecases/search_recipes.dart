import 'package:dartz/dartz.dart';
import 'package:context_aware_recipe_discovery/core/error/failures.dart';
import '../entities/recipe_summary.dart';
import '../repositories/recipe_repository.dart';

class SearchRecipes {
  final RecipeRepository repository;
  SearchRecipes(this.repository);

  Future<Either<Failure, List<RecipeSummary>>> call(String query) =>
      repository.searchRecipes(query);
}
