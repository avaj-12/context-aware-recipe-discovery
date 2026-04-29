import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:context_aware_recipe_discovery/core/network/network_info.dart';
import 'package:context_aware_recipe_discovery/core/services/location_service.dart';
import 'package:context_aware_recipe_discovery/core/utils/context_helper.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/entities/recipe_summary.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/usecases/get_contextual_recipes.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/usecases/get_recipes_by_area.dart';

enum VegFilter { all, veg, nonVeg }

const _vegCats = {
  'Vegetarian', 'Vegan', 'Side', 'Dessert',
  'Pasta', 'Miscellaneous', 'Starter', 'Breakfast',
};
const _nonVegCats = {
  'Beef', 'Chicken', 'Seafood', 'Pork', 'Lamb', 'Goat', 'Turkey',
};

class HomeState {
  final List<RecipeSummary> timeBasedRecipes;
  final List<RecipeSummary> locationBasedRecipes;
  final bool isLoadingTimeBased;
  final bool isLoadingLocation;
  final String? timeBasedError;
  final String? locationError;
  final String mealTimeLabel;
  final String mealTimeCategory;
  final String? locationCuisine;
  final bool isOffline;
  final VegFilter vegFilter;

  const HomeState({
    this.timeBasedRecipes = const [],
    this.locationBasedRecipes = const [],
    this.isLoadingTimeBased = true,
    this.isLoadingLocation = true,
    this.timeBasedError,
    this.locationError,
    this.mealTimeLabel = 'Breakfast',
    this.mealTimeCategory = 'Breakfast',
    this.locationCuisine,
    this.isOffline = false,
    this.vegFilter = VegFilter.all,
  });

  // These are already the correctly-fetched data for the active filter,
  // but we double-check via the category field as a safety net.
  List<RecipeSummary> get filteredTimeBasedRecipes =>
      _applyFilter(timeBasedRecipes);
  List<RecipeSummary> get filteredLocationBasedRecipes =>
      _applyFilter(locationBasedRecipes);

  List<RecipeSummary> _applyFilter(List<RecipeSummary> list) {
    if (vegFilter == VegFilter.all) return list;
    return list.where((r) {
      final cat = r.category;
      // null category: hide in Veg mode (unverified), show in Non-Veg mode (area recipes are mostly meat)
      if (cat == null) return vegFilter == VegFilter.nonVeg;
      if (vegFilter == VegFilter.veg) return _vegCats.contains(cat);
      return _nonVegCats.contains(cat);
    }).toList();
  }

  HomeState copyWith({
    List<RecipeSummary>? timeBasedRecipes,
    List<RecipeSummary>? locationBasedRecipes,
    bool? isLoadingTimeBased,
    bool? isLoadingLocation,
    String? timeBasedError,
    String? locationError,
    String? mealTimeLabel,
    String? mealTimeCategory,
    String? locationCuisine,
    bool? isOffline,
    VegFilter? vegFilter,
  }) {
    return HomeState(
      timeBasedRecipes: timeBasedRecipes ?? this.timeBasedRecipes,
      locationBasedRecipes: locationBasedRecipes ?? this.locationBasedRecipes,
      isLoadingTimeBased: isLoadingTimeBased ?? this.isLoadingTimeBased,
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
      timeBasedError: timeBasedError,
      locationError: locationError,
      mealTimeLabel: mealTimeLabel ?? this.mealTimeLabel,
      mealTimeCategory: mealTimeCategory ?? this.mealTimeCategory,
      locationCuisine: locationCuisine ?? this.locationCuisine,
      isOffline: isOffline ?? this.isOffline,
      vegFilter: vegFilter ?? this.vegFilter,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  final GetContextualRecipes _getContextualRecipes;
  final GetRecipesByArea _getRecipesByArea;
  final LocationService _locationService;
  final NetworkInfo _networkInfo;
  StreamSubscription<bool>? _connectivitySub;

  HomeNotifier({
    required GetContextualRecipes getContextualRecipes,
    required GetRecipesByArea getRecipesByArea,
    required LocationService locationService,
    required NetworkInfo networkInfo,
  })  : _getContextualRecipes = getContextualRecipes,
        _getRecipesByArea = getRecipesByArea,
        _locationService = locationService,
        _networkInfo = networkInfo,
        super(const HomeState());

  void initialize() {
    _listenToConnectivity();
    loadTimeBasedRecipes();
    loadLocationBasedRecipes();
  }

  void _listenToConnectivity() {
    _connectivitySub = _networkInfo.onConnectivityChanged.listen((isConnected) {
      state = state.copyWith(isOffline: !isConnected);
      if (isConnected && state.timeBasedRecipes.isEmpty) {
        loadTimeBasedRecipes();
      }
    });
  }

  Future<void> loadTimeBasedRecipes() async {
    final label = ContextHelper.getMealTimeLabel();
    final baseCategory = ContextHelper.getMealTimeCategory();

    // When Veg filter is active, always fetch Vegetarian regardless of time of day.
    // When Non-Veg filter is active, use the meal-time non-veg category.
    final fetchCategory =
        state.vegFilter == VegFilter.veg ? 'Vegetarian' : baseCategory;

    state = state.copyWith(
      isLoadingTimeBased: true,
      mealTimeLabel: label,
      mealTimeCategory: baseCategory,
    );
    final result = await _getContextualRecipes(fetchCategory);
    if (!mounted) return;
    result.fold(
      (failure) => state = state.copyWith(
        isLoadingTimeBased: false,
        timeBasedError: failure.message,
      ),
      (recipes) => state = state.copyWith(
        isLoadingTimeBased: false,
        timeBasedRecipes: recipes,
      ),
    );
  }

  Future<void> loadLocationBasedRecipes() async {
    state = state.copyWith(isLoadingLocation: true);
    final locationResult =
        await _locationService.getCuisineForCurrentLocation();
    locationResult.fold(
      (failure) {
        state = state.copyWith(locationCuisine: 'Italian');
        _loadAreaRecipes('Italian');
      },
      (cuisine) {
        state = state.copyWith(locationCuisine: cuisine);
        _loadAreaRecipes(cuisine);
      },
    );
  }

  Future<void> _loadAreaRecipes(String area) async {
    if (!mounted) return;

    if (state.vegFilter == VegFilter.veg) {
      // TheMealDB can't filter by area+category simultaneously.
      // Intersection approach: fetch both lists and keep recipes that appear in both.
      final areaFuture = _getRecipesByArea(area);
      final vegFuture = _getContextualRecipes('Vegetarian');
      final results = await Future.wait([areaFuture, vegFuture]);
      if (!mounted) return;

      final areaResult = results[0];
      final vegResult = results[1];

      areaResult.fold(
        (failure) => state = state.copyWith(
          isLoadingLocation: false,
          locationError: failure.message,
        ),
        (areaRecipes) {
          vegResult.fold(
            (failure) => state = state.copyWith(
              isLoadingLocation: false,
              locationBasedRecipes: const [],
            ),
            (vegRecipes) {
              final areaIds = areaRecipes.map((r) => r.id).toSet();
              final intersection =
                  vegRecipes.where((r) => areaIds.contains(r.id)).toList();
              state = state.copyWith(
                isLoadingLocation: false,
                locationBasedRecipes: intersection,
              );
            },
          );
        },
      );
      return;
    }

    // All / Non-Veg: fetch by area as usual
    final result = await _getRecipesByArea(area);
    if (!mounted) return;
    result.fold(
      (failure) => state = state.copyWith(
        isLoadingLocation: false,
        locationError: failure.message,
      ),
      (recipes) => state = state.copyWith(
        isLoadingLocation: false,
        locationBasedRecipes: recipes,
      ),
    );
  }

  void setVegFilter(VegFilter filter) {
    if (state.vegFilter == filter) return;
    state = state.copyWith(vegFilter: filter);
    // Re-fetch both sections so we get the right data for the new filter
    loadTimeBasedRecipes();
    // Re-use cached locationCuisine to avoid asking for location again
    final cuisine = state.locationCuisine;
    if (cuisine != null) {
      state = state.copyWith(isLoadingLocation: true);
      _loadAreaRecipes(cuisine);
    }
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }
}
