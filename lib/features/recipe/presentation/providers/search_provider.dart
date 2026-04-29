import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:context_aware_recipe_discovery/core/utils/debouncer.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/entities/recipe_summary.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/usecases/search_recipes.dart';

enum SearchStatus { initial, loading, loaded, error }

class SearchState {
  final SearchStatus status;
  final List<RecipeSummary> results;
  final String query;
  final String? error;

  const SearchState({
    this.status = SearchStatus.initial,
    this.results = const [],
    this.query = '',
    this.error,
  });

  SearchState copyWith({
    SearchStatus? status,
    List<RecipeSummary>? results,
    String? query,
    String? error,
  }) {
    return SearchState(
      status: status ?? this.status,
      results: results ?? this.results,
      query: query ?? this.query,
      error: error,
    );
  }
}

class SearchNotifier extends StateNotifier<SearchState> {
  final SearchRecipes _searchRecipes;
  final Debouncer _debouncer;

  SearchNotifier(this._searchRecipes)
      : _debouncer = Debouncer(delay: const Duration(milliseconds: 500)),
        super(const SearchState());

  void onQueryChanged(String query) {
    if (query.isEmpty) {
      _debouncer.dispose();
      state = const SearchState();
      return;
    }
    state = state.copyWith(query: query, status: SearchStatus.loading);
    _debouncer(() => _performSearch(query));
  }

  Future<void> _performSearch(String query) async {
    if (query != state.query) return;
    final result = await _searchRecipes(query);
    if (!mounted) return;
    result.fold(
      (failure) => state = state.copyWith(
        status: SearchStatus.error,
        error: failure.message,
      ),
      (recipes) => state = state.copyWith(
        status: SearchStatus.loaded,
        results: recipes,
      ),
    );
  }

  void clear() {
    state = const SearchState();
  }

  @override
  void dispose() {
    _debouncer.dispose();
    super.dispose();
  }
}
