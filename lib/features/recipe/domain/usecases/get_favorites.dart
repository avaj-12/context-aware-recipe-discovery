import 'package:dartz/dartz.dart';
import 'package:context_aware_recipe_discovery/core/error/failures.dart';
import '../entities/recipe_detail.dart';
import '../repositories/recipe_repository.dart';

class GetFavorites {
  final RecipeRepository repository;
  GetFavorites(this.repository);

  Future<Either<Failure, List<RecipeDetail>>> call() =>
      repository.getFavorites();
}
