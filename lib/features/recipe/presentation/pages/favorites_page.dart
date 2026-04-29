import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:context_aware_recipe_discovery/features/recipe/presentation/providers/favorites_provider.dart';
import 'package:context_aware_recipe_discovery/features/recipe/presentation/providers/home_provider.dart';
import 'package:context_aware_recipe_discovery/features/recipe/presentation/providers/providers.dart';
import 'package:context_aware_recipe_discovery/features/recipe/presentation/widgets/shimmer_card.dart';
import 'recipe_detail_page.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(favoritesNotifierProvider);
    final filtered = state.filteredFavorites;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _VegFilterBar(state: state),
          Expanded(
            child: state.isLoading
                ? ListView.builder(
                    itemCount: 5,
                    itemBuilder: (context, index) => const ShimmerListTile(),
                  )
                : state.favorites.isEmpty
                    ? _buildEmptyState(context)
                    : filtered.isEmpty
                        ? _buildNoMatchState(context, state.vegFilter)
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final recipe = filtered[index];
                              return Dismissible(
                                key: ValueKey(recipe.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  color: Colors.red.shade400,
                                  child: const Icon(Icons.delete,
                                      color: Colors.white),
                                ),
                                onDismissed: (_) {
                                  ref
                                      .read(favoritesNotifierProvider.notifier)
                                      .remove(recipe);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('${recipe.name} removed'),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 6),
                                  leading: Hero(
                                    tag: 'fav_recipe_${recipe.id}',
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: CachedNetworkImage(
                                        imageUrl: recipe.thumbnailUrl,
                                        width: 64,
                                        height: 64,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) =>
                                            const ShimmerBox(
                                                height: 64, width: 64),
                                        errorWidget: (context, url, error) =>
                                            const Icon(Icons.restaurant),
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    recipe.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: _buildSubtitle(context, recipe),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      pageBuilder: (context, animation,
                                              secondaryAnimation) =>
                                          RecipeDetailPage(
                                        recipeId: recipe.id,
                                        recipe: recipe.toSummary(),
                                        heroTag: 'fav_recipe_${recipe.id}',
                                      ),
                                      transitionsBuilder: (context, animation,
                                              secondaryAnimation, child) =>
                                          FadeTransition(
                                              opacity: animation, child: child),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Widget? _buildSubtitle(BuildContext context, recipe) {
    final parts = <String>[];
    if (recipe.area != null) parts.add(recipe.area!);
    if (recipe.category != null) parts.add(recipe.category!);
    if (parts.isEmpty) return null;
    return Text(
      parts.join(' • '),
      style: TextStyle(
        color: Theme.of(context).colorScheme.primary,
        fontSize: 12,
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.favorite_border, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No favorites yet',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: Colors.grey.shade500),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the heart on any recipe to save it here',
            style:
                TextStyle(color: Colors.grey.shade400, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoMatchState(BuildContext context, VegFilter filter) {
    final label = filter == VegFilter.veg ? 'vegetarian' : 'non-vegetarian';
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            filter == VegFilter.veg ? Icons.eco : Icons.set_meal,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'No $label favorites',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}

class _VegFilterBar extends ConsumerWidget {
  final FavoritesState state;
  const _VegFilterBar({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
    final selected = state.vegFilter == filter;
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
          Icon(icon, size: 14, color: selected ? Colors.white : chipColor),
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
          ref.read(favoritesNotifierProvider.notifier).setVegFilter(filter),
    );
  }
}
