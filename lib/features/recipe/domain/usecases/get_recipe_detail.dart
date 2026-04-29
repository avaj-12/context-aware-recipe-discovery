import 'package:dartz/dartz.dart';
import 'package:context_aware_recipe_discovery/core/error/failures.dart';
import '../entities/recipe_detail.dart';
import '../repositories/recipe_repository.dart';

class GetRecipeDetail {
  final RecipeRepository repository;
  GetRecipeDetail(this.repository);

  Future<Either<Failure, RecipeDetail>> call(String id) =>
      repository.getRecipeDetail(id);
}
