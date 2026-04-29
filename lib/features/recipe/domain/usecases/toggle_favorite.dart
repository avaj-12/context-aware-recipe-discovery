import 'package:dartz/dartz.dart';
import 'package:context_aware_recipe_discovery/core/error/failures.dart';
import '../entities/recipe_detail.dart';
import '../repositories/recipe_repository.dart';

class ToggleFavorite {
  final RecipeRepository repository;
  ToggleFavorite(this.repository);

  Future<Either<Failure, void>> call(RecipeDetail recipe) =>
      repository.toggleFavorite(recipe);
}
