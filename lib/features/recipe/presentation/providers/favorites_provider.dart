import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/entities/recipe_detail.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/usecases/get_favorites.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/usecases/toggle_favorite.dart';
import 'home_provider.dart';

class FavoritesState {
  final List<RecipeDetail> favorites;
  final bool isLoading;
  final String? error;
  final VegFilter vegFilter;

  const FavoritesState({
    this.favorites = const [],
    this.isLoading = false,
    this.error,
    this.vegFilter = VegFilter.all,
  });

  static const _vegCats = {
    'Vegetarian', 'Vegan', 'Side', 'Dessert',
    'Pasta', 'Miscellaneous', 'Starter', 'Breakfast',
  };
  static const _nonVegCats = {
    'Beef', 'Chicken', 'Seafood', 'Pork', 'Lamb', 'Goat', 'Turkey',
  };

  List<RecipeDetail> get filteredFavorites {
    if (vegFilter == VegFilter.all) return favorites;
    return favorites.where((r) {
      final cat = r.category;
      // Favorites always have category from full detail API.
      // Unknown category: hide in both filtered modes to avoid misclassification.
      if (cat == null) return false;
      if (vegFilter == VegFilter.veg) return _vegCats.contains(cat);
      return _nonVegCats.contains(cat);
    }).toList();
  }

  FavoritesState copyWith({
    List<RecipeDetail>? favorites,
    bool? isLoading,
    String? error,
    VegFilter? vegFilter,
  }) {
    return FavoritesState(
      favorites: favorites ?? this.favorites,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      vegFilter: vegFilter ?? this.vegFilter,
    );
  }
}

class FavoritesNotifier extends StateNotifier<FavoritesState> {
  final GetFavorites _getFavorites;
  final ToggleFavorite _toggleFavorite;

  FavoritesNotifier(this._getFavorites, this._toggleFavorite)
      : super(const FavoritesState());

  Future<void> loadFavorites() async {
    state = state.copyWith(isLoading: true);
    final result = await _getFavorites();
    if (!mounted) return;
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (favorites) =>
          state = state.copyWith(isLoading: false, favorites: favorites),
    );
  }

  Future<void> remove(RecipeDetail recipe) async {
    // Optimistic update: remove immediately so the UI doesn't flash a loader
    state = state.copyWith(
      favorites: state.favorites.where((r) => r.id != recipe.id).toList(),
    );
    final result = await _toggleFavorite(recipe);
    if (!mounted) return;
    result.fold(
      // On failure, revert by reloading the real list
      (failure) {
        state = state.copyWith(error: failure.message);
        loadFavorites();
      },
      (_) => null,
    );
  }

  void setVegFilter(VegFilter filter) {
    state = state.copyWith(vegFilter: filter);
  }
}
