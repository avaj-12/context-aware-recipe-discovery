import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:context_aware_recipe_discovery/core/utils/context_helper.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/entities/recipe_summary.dart';
import 'package:context_aware_recipe_discovery/features/recipe/presentation/providers/home_provider.dart';
import 'package:context_aware_recipe_discovery/features/recipe/presentation/providers/providers.dart';
import 'package:context_aware_recipe_discovery/features/recipe/presentation/widgets/no_internet_banner.dart';
import 'package:context_aware_recipe_discovery/features/recipe/presentation/widgets/recipe_card.dart';
import 'package:context_aware_recipe_discovery/features/recipe/presentation/widgets/shimmer_card.dart';
import 'recipe_detail_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeNotifierProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.read(homeNotifierProvider.notifier).loadTimeBasedRecipes();
          ref.read(homeNotifierProvider.notifier).loadLocationBasedRecipes();
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 120,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  '${ContextHelper.getMealEmoji()} Recipe Discovery',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.primaryContainer,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const NoInternetBanner(),
                  _GreetingHeader(homeState: homeState),
                  _VegFilterChips(homeState: homeState),
                  _RecipeSection(
                    sectionId: 'time',
                    title:
                        '${homeState.mealTimeLabel} Recipes ${ContextHelper.getMealEmoji()}',
                    subtitle: 'Perfect for right now',
                    recipes: homeState.filteredTimeBasedRecipes,
                    isLoading: homeState.isLoadingTimeBased,
                    error: homeState.timeBasedError,
                    onRetry: () => ref
                        .read(homeNotifierProvider.notifier)
                        .loadTimeBasedRecipes(),
                  ),
                  _RecipeSection(
                    sectionId: 'location',
                    title: homeState.locationCuisine != null
                        ? '${homeState.locationCuisine} Cuisine Near You 📍'
                        : 'Local Cuisine Near You 📍',
                    subtitle: 'Based on your location',
                    recipes: homeState.filteredLocationBasedRecipes,
                    isLoading: homeState.isLoadingLocation,
                    error: homeState.locationError,
                    onRetry: () => ref
                        .read(homeNotifierProvider.notifier)
                        .loadLocationBasedRecipes(),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VegFilterChips extends ConsumerWidget {
  final HomeState homeState;
  const _VegFilterChips({required this.homeState});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Row(
        children: [
          _chip(context, ref, VegFilter.all, 'All', Icons.restaurant_menu),
          const SizedBox(width: 8),
          _chip(context, ref, VegFilter.veg, 'Veg', Icons.eco),
          const SizedBox(width: 8),
          _chip(context, ref, VegFilter.nonVeg, 'Non-Veg', Icons.set_meal),
        ],
      ),
    );
  }

  Widget _chip(
    BuildContext context,
    WidgetRef ref,
    VegFilter filter,
    String label,
    IconData icon,
  ) {
    final selected = homeState.vegFilter == filter;
    Color chipColor;
    if (filter == VegFilter.veg) {
      chipColor = Colors.green;
    } else if (filter == VegFilter.nonVeg) {
      chipColor = Colors.red.shade600;
    } else {
      chipColor = Theme.of(context).colorScheme.primary;
    }

    return FilterChip(
      selected: selected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14,
              color: selected ? Colors.white : chipColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : chipColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
      selectedColor: chipColor,
      backgroundColor: chipColor.withValues(alpha: 0.1),
      side: BorderSide(color: chipColor.withValues(alpha: 0.4)),
      checkmarkColor: Colors.white,
      showCheckmark: false,
      onSelected: (_) =>
          ref.read(homeNotifierProvider.notifier).setVegFilter(filter),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  final HomeState homeState;
  const _GreetingHeader({required this.homeState});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ContextHelper.getGreeting(),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  "What would you like to cook?",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeSection extends ConsumerWidget {
  final String sectionId;
  final String title;
  final String subtitle;
  final List<RecipeSummary> recipes;
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;

  const _RecipeSection({
    required this.sectionId,
    required this.title,
    required this.subtitle,
    required this.recipes,
    required this.isLoading,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade500,
                    ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 200,
          child: isLoading
              ? _buildShimmer()
              : error != null && recipes.isEmpty
                  ? _buildError(context)
                  : recipes.isEmpty
                      ? _buildEmpty(context)
                      : _buildList(context, ref),
        ),
      ],
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 4,
      itemBuilder: (context, index) => const ShimmerRecipeCard(),
    );
  }

  Widget _buildError(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: Colors.grey.shade400),
          const SizedBox(height: 8),
          Text(
            error!,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            textAlign: TextAlign.center,
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Text(
        'No recipes found',
        style: TextStyle(color: Colors.grey.shade500),
      ),
    );
  }

  Widget _buildList(BuildContext context, WidgetRef ref) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: recipes.length,
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        final tag = '${sectionId}_recipe_${recipe.id}';
        return RecipeCard(
          recipe: recipe,
          heroTag: tag,
          onTap: () => Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  RecipeDetailPage(recipeId: recipe.id, recipe: recipe, heroTag: tag),
              transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          ),
        );
      },
    );
  }
}
