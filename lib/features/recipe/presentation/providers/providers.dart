import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:context_aware_recipe_discovery/core/network/dio_client.dart';
import 'package:context_aware_recipe_discovery/core/network/network_info.dart';
import 'package:context_aware_recipe_discovery/core/services/location_service.dart';
import 'package:context_aware_recipe_discovery/features/recipe/data/datasources/recipe_local_datasource.dart';
import 'package:context_aware_recipe_discovery/features/recipe/data/datasources/recipe_remote_datasource.dart';
import 'package:context_aware_recipe_discovery/features/recipe/data/repositories/recipe_repository_impl.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/repositories/recipe_repository.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/usecases/get_contextual_recipes.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/usecases/get_favorites.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/usecases/get_recipe_detail.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/usecases/get_recipes_by_area.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/usecases/search_recipes.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/usecases/toggle_favorite.dart';
import 'detail_provider.dart';
import 'favorites_provider.dart';
import 'home_provider.dart';
import 'search_provider.dart';

// Infrastructure
final connectivityProvider = Provider<Connectivity>((_) => Connectivity());

final networkInfoProvider = Provider<NetworkInfo>(
  (ref) => NetworkInfoImpl(ref.watch(connectivityProvider)),
);

final dioClientProvider = Provider<DioClient>((_) => DioClient());

final locationServiceProvider = Provider<LocationService>(
  (_) => LocationService(),
);

// Data sources
final remoteDatasourceProvider = Provider<RecipeRemoteDatasource>(
  (ref) => RecipeRemoteDatasourceImpl(ref.watch(dioClientProvider).dio),
);

final localDatasourceProvider = Provider<RecipeLocalDatasource>(
  (_) => RecipeLocalDatasourceImpl(),
);

// Repository
final recipeRepositoryProvider = Provider<RecipeRepository>(
  (ref) => RecipeRepositoryImpl(
    remote: ref.watch(remoteDatasourceProvider),
    local: ref.watch(localDatasourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  ),
);

// Use cases
final getContextualRecipesProvider = Provider<GetContextualRecipes>(
  (ref) => GetContextualRecipes(ref.watch(recipeRepositoryProvider)),
);

final getRecipesByAreaProvider = Provider<GetRecipesByArea>(
  (ref) => GetRecipesByArea(ref.watch(recipeRepositoryProvider)),
);

final searchRecipesUseCaseProvider = Provider<SearchRecipes>(
  (ref) => SearchRecipes(ref.watch(recipeRepositoryProvider)),
);

final getRecipeDetailUseCaseProvider = Provider<GetRecipeDetail>(
  (ref) => GetRecipeDetail(ref.watch(recipeRepositoryProvider)),
);

final toggleFavoriteUseCaseProvider = Provider<ToggleFavorite>(
  (ref) => ToggleFavorite(ref.watch(recipeRepositoryProvider)),
);

final getFavoritesUseCaseProvider = Provider<GetFavorites>(
  (ref) => GetFavorites(ref.watch(recipeRepositoryProvider)),
);

// Connectivity stream
final isConnectedProvider = StreamProvider<bool>(
  (ref) => ref.watch(networkInfoProvider).onConnectivityChanged,
);

// Feature state
final homeNotifierProvider =
    StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  final notifier = HomeNotifier(
    getContextualRecipes: ref.watch(getContextualRecipesProvider),
    getRecipesByArea: ref.watch(getRecipesByAreaProvider),
    locationService: ref.watch(locationServiceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
  notifier.initialize();
  return notifier;
});

final searchNotifierProvider =
    StateNotifierProvider<SearchNotifier, SearchState>(
  (ref) => SearchNotifier(ref.watch(searchRecipesUseCaseProvider)),
);

final favoritesNotifierProvider =
    StateNotifierProvider<FavoritesNotifier, FavoritesState>((ref) {
  final notifier = FavoritesNotifier(
    ref.watch(getFavoritesUseCaseProvider),
    ref.watch(toggleFavoriteUseCaseProvider),
  );
  notifier.loadFavorites();
  return notifier;
});

final detailNotifierProvider =
    StateNotifierProvider.family<DetailNotifier, DetailState, String>(
  (ref, id) {
    final notifier = DetailNotifier(
      getDetail: ref.watch(getRecipeDetailUseCaseProvider),
      toggleFavorite: ref.watch(toggleFavoriteUseCaseProvider),
      repository: ref.watch(recipeRepositoryProvider),
      onFavoriteToggled: () =>
          ref.read(favoritesNotifierProvider.notifier).loadFavorites(),
    );
    notifier.load(id);
    return notifier;
  },
);
