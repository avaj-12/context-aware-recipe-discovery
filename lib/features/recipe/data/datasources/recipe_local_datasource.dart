import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:context_aware_recipe_discovery/core/constants/app_constants.dart';
import 'package:context_aware_recipe_discovery/core/error/exceptions.dart';
import '../models/recipe_detail_model.dart';
import '../models/recipe_summary_model.dart';

abstract class RecipeLocalDatasource {
  Future<void> cacheRecipes(String key, List<RecipeSummaryModel> recipes);
  Future<List<RecipeSummaryModel>> getCachedRecipes(String key);
  Future<void> cacheRecipeDetail(RecipeDetailModel detail);
  Future<RecipeDetailModel?> getCachedRecipeDetail(String id);
  Future<List<RecipeDetailModel>> getFavorites();
  Future<void> saveFavorite(RecipeDetailModel detail);
  Future<void> removeFavorite(String id);
  Future<bool> isFavorite(String id);
}

class RecipeLocalDatasourceImpl implements RecipeLocalDatasource {
  Box<String> get _favoritesBox =>
      Hive.box<String>(AppConstants.favoritesBox);
  Box<String> get _cacheBox => Hive.box<String>(AppConstants.cacheBox);

  @override
  Future<void> cacheRecipes(
      String key, List<RecipeSummaryModel> recipes) async {
    try {
      await _cacheBox.put(key, jsonEncode(recipes.map((r) => r.toJson()).toList()));
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  @override
  Future<List<RecipeSummaryModel>> getCachedRecipes(String key) async {
    try {
      final jsonString = _cacheBox.get(key);
      if (jsonString == null) return [];
      final List<dynamic> list = jsonDecode(jsonString) as List;
      return list
          .map((j) => RecipeSummaryModel.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  @override
  Future<void> cacheRecipeDetail(RecipeDetailModel detail) async {
    try {
      await _cacheBox.put('detail_${detail.id}', detail.toJsonString());
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  @override
  Future<RecipeDetailModel?> getCachedRecipeDetail(String id) async {
    try {
      final jsonString = _cacheBox.get('detail_$id');
      if (jsonString == null) return null;
      return RecipeDetailModel.fromJsonString(jsonString);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<RecipeDetailModel>> getFavorites() async {
    try {
      return _favoritesBox.values
          .map(RecipeDetailModel.fromJsonString)
          .toList();
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  @override
  Future<void> saveFavorite(RecipeDetailModel detail) async {
    try {
      await _favoritesBox.put(detail.id, detail.toJsonString());
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  @override
  Future<void> removeFavorite(String id) async {
    try {
      await _favoritesBox.delete(id);
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  @override
  Future<bool> isFavorite(String id) async =>
      _favoritesBox.containsKey(id);
}
