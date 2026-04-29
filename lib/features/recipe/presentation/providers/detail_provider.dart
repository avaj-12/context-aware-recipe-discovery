import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/entities/recipe_detail.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/repositories/recipe_repository.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/usecases/get_recipe_detail.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/usecases/toggle_favorite.dart';

class DetailState {
  final RecipeDetail? recipe;
  final bool isLoading;
  final String? error;
  final bool isFavorite;

  const DetailState({
    this.recipe,
    this.isLoading = true,
    this.error,
    this.isFavorite = false,
  });

  DetailState copyWith({
    RecipeDetail? recipe,
    bool? isLoading,
    String? error,
    bool? isFavorite,
  }) {
    return DetailState(
      recipe: recipe ?? this.recipe,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

class DetailNotifier extends StateNotifier<DetailState> {
  final GetRecipeDetail _getDetail;
  final ToggleFavorite _toggleFavorite;
  final RecipeRepository _repository;
  final VoidCallback? onFavoriteToggled;

  DetailNotifier({
    required GetRecipeDetail getDetail,
    required ToggleFavorite toggleFavorite,
    required RecipeRepository repository,
    this.onFavoriteToggled,
  })  : _getDetail = getDetail,
        _toggleFavorite = toggleFavorite,
        _repository = repository,
        super(const DetailState());

  Future<void> load(String id) async {
    state = const DetailState(isLoading: true);
    final result = await _getDetail(id);
    if (!mounted) return;
    await result.fold(
      (failure) async => state = DetailState(
        isLoading: false,
        error: failure.message,
      ),
      (recipe) async {
        final isFav = await _repository.isFavorite(id);
        if (!mounted) return;
        state = DetailState(recipe: recipe, isLoading: false, isFavorite: isFav);
      },
    );
  }

  Future<void> toggleFavorite() async {
    final recipe = state.recipe;
    if (recipe == null) return;
    final result = await _toggleFavorite(recipe);
    if (!mounted) return;
    result.fold(
      (failure) => null,
      (_) async {
        final isFav = await _repository.isFavorite(recipe.id);
        if (!mounted) return;
        state = state.copyWith(isFavorite: isFav);
        onFavoriteToggled?.call();
      },
    );
  }
}
