import 'package:dio/dio.dart';
import 'package:context_aware_recipe_discovery/core/constants/api_constants.dart';
import 'package:context_aware_recipe_discovery/core/error/exceptions.dart';
import '../models/recipe_detail_model.dart';
import '../models/recipe_summary_model.dart';

abstract class RecipeRemoteDatasource {
  Future<List<RecipeSummaryModel>> getRecipesByCategory(String category);
  Future<List<RecipeSummaryModel>> getRecipesByArea(String area);
  Future<List<RecipeSummaryModel>> searchRecipes(String query);
  Future<RecipeDetailModel> getRecipeDetail(String id);
}

class RecipeRemoteDatasourceImpl implements RecipeRemoteDatasource {
  final Dio _dio;

  RecipeRemoteDatasourceImpl(this._dio);

  @override
  Future<List<RecipeSummaryModel>> getRecipesByCategory(
      String category) async {
    try {
      final response = await _dio.get(
        ApiConstants.filterByCategory,
        queryParameters: {'c': category},
      );
      final meals = response.data['meals'] as List? ?? [];
      return meals
          .map((m) => RecipeSummaryModel.fromJson(m as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Request failed');
    }
  }

  @override
  Future<List<RecipeSummaryModel>> getRecipesByArea(String area) async {
    try {
      final response = await _dio.get(
        ApiConstants.filterByArea,
        queryParameters: {'a': area},
      );
      final meals = response.data['meals'] as List? ?? [];
      return meals
          .map((m) => RecipeSummaryModel.fromJson(m as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Request failed');
    }
  }

  @override
  Future<List<RecipeSummaryModel>> searchRecipes(String query) async {
    try {
      final response = await _dio.get(
        ApiConstants.searchByName,
        queryParameters: {'s': query},
      );
      final meals = response.data['meals'] as List? ?? [];
      return meals
          .map((m) => RecipeSummaryModel.fromJson(m as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Request failed');
    }
  }

  @override
  Future<RecipeDetailModel> getRecipeDetail(String id) async {
    try {
      final response = await _dio.get(
        ApiConstants.lookupById,
        queryParameters: {'i': id},
      );
      final meals = response.data['meals'] as List? ?? [];
      if (meals.isEmpty) throw const ServerException(message: 'Recipe not found');
      return RecipeDetailModel.fromJson(meals.first as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Request failed');
    }
  }
}
