import 'package:dartz/dartz.dart';
import 'package:context_aware_recipe_discovery/core/error/failures.dart';
import '../entities/recipe_summary.dart';
import '../repositories/recipe_repository.dart';

class GetRecipesByArea {
  final RecipeRepository repository;
  GetRecipesByArea(this.repository);

  Future<Either<Failure, List<RecipeSummary>>> call(String area) =>
      repository.getRecipesByArea(area);
}
