import 'package:context_aware_recipe_discovery/features/recipe/data/models/recipe_summary_model.dart';
import 'package:dartz/dartz.dart';
import 'package:context_aware_recipe_discovery/core/error/exceptions.dart';
import 'package:context_aware_recipe_discovery/core/error/failures.dart';
import 'package:context_aware_recipe_discovery/core/network/network_info.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/entities/recipe_detail.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/entities/recipe_summary.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/repositories/recipe_repository.dart';
import '../datasources/recipe_local_datasource.dart';
import '../datasources/recipe_remote_datasource.dart';
import '../models/recipe_detail_model.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  final RecipeRemoteDatasource remote;
  final RecipeLocalDatasource local;
  final NetworkInfo networkInfo;

  RecipeRepositoryImpl({
    required this.remote,
    required this.local,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<RecipeSummary>>> getRecipesByCategory(
      String category) async {
    if (await networkInfo.isConnected) {
      try {
        final recipes = await remote.getRecipesByCategory(category);
        // MealDB filter endpoint omits strCategory — inject it so veg/non-veg filtering works
        final tagged = recipes
            .map((r) => RecipeSummaryModel(
                  id: r.id,
                  name: r.name,
                  thumbnailUrl: r.thumbnailUrl,
                  category: r.category ?? category,
                  area: r.area,
                ))
            .toList();
        await local.cacheRecipes('category_$category', tagged);
        return Right(tagged);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      try {
        final cached = await local.getCachedRecipes('category_$category');
        return Right(cached);
      } on CacheException catch (e) {
        return Left(CacheFailure(e.message));
      }
    }
  }

  @override
  Future<Either<Failure, List<RecipeSummary>>> getRecipesByArea(
      String area) async {
    if (await networkInfo.isConnected) {
      try {
        final recipes = await remote.getRecipesByArea(area);
        await local.cacheRecipes('area_$area', recipes);
        return Right(recipes);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      try {
        final cached = await local.getCachedRecipes('area_$area');
        return Right(cached);
      } on CacheException catch (e) {
        return Left(CacheFailure(e.message));
      }
    }
  }

  @override
  Future<Either<Failure, List<RecipeSummary>>> searchRecipes(
      String query) async {
    if (await networkInfo.isConnected) {
      try {
        final recipes = await remote.searchRecipes(query);
        return Right(recipes);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(NetworkFailure('No internet connection for search'));
    }
  }

  @override
  Future<Either<Failure, RecipeDetail>> getRecipeDetail(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final detail = await remote.getRecipeDetail(id);
        await local.cacheRecipeDetail(detail);
        return Right(detail);
      } on ServerException catch (e) {
        final cached = await local.getCachedRecipeDetail(id);
        if (cached != null) return Right(cached);
        return Left(ServerFailure(e.message));
      }
    } else {
      final cached = await local.getCachedRecipeDetail(id);
      if (cached != null) return Right(cached);
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<RecipeDetail>>> getFavorites() async {
    try {
      return Right(await local.getFavorites());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> toggleFavorite(RecipeDetail recipe) async {
    try {
      if (await local.isFavorite(recipe.id)) {
        await local.removeFavorite(recipe.id);
      } else {
        await local.saveFavorite(RecipeDetailModel.fromEntity(recipe));
      }
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<bool> isFavorite(String recipeId) => local.isFavorite(recipeId);
}
