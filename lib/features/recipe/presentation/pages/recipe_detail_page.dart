import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:context_aware_recipe_discovery/features/recipe/domain/entities/recipe_summary.dart';
import 'package:context_aware_recipe_discovery/features/recipe/presentation/providers/detail_provider.dart';
import 'package:context_aware_recipe_discovery/features/recipe/presentation/providers/providers.dart';
import 'package:context_aware_recipe_discovery/features/recipe/presentation/widgets/error_view.dart';
import 'package:context_aware_recipe_discovery/features/recipe/presentation/widgets/favorite_button.dart';
import 'package:context_aware_recipe_discovery/features/recipe/presentation/widgets/shimmer_card.dart';

class RecipeDetailPage extends ConsumerWidget {
  final String recipeId;
  final RecipeSummary? recipe;
  final String? heroTag;

  const RecipeDetailPage({
    super.key,
    required this.recipeId,
    this.recipe,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailState = ref.watch(detailNotifierProvider(recipeId));

    return Scaffold(
      body: detailState.isLoading
          ? _buildSkeleton(context)
          : detailState.error != null
              ? Scaffold(
                  appBar: AppBar(),
                  body: ErrorView(
                    message: detailState.error!,
                    onRetry: () => ref
                        .read(detailNotifierProvider(recipeId).notifier)
                        .load(recipeId),
                  ),
                )
              : _buildDetail(context, ref, detailState),
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: recipe != null
                ? Hero(
                    tag: heroTag ?? 'recipe_${recipe!.id}',
                    child: CachedNetworkImage(
                      imageUrl: recipe!.thumbnailUrl,
                      fit: BoxFit.cover,
                    ),
                  )
                : const ShimmerBox(height: 280),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(height: 24, width: 200),
                const SizedBox(height: 12),
                ShimmerBox(height: 16, width: 120),
                const SizedBox(height: 24),
                ShimmerBox(height: 14, width: double.infinity),
                const SizedBox(height: 8),
                ShimmerBox(height: 14, width: double.infinity),
                const SizedBox(height: 8),
                ShimmerBox(height: 14, width: 180),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetail(BuildContext context, WidgetRef ref, DetailState detailState) {
    final detail = detailState.recipe!;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FavoriteButton(
                isFavorite: detailState.isFavorite,
                onToggle: () {
                  ref
                      .read(detailNotifierProvider(recipeId).notifier)
                      .toggleFavorite();
                  ref
                      .read(favoritesNotifierProvider.notifier)
                      .loadFavorites();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        detailState.isFavorite
                            ? 'Removed from favorites'
                            : 'Added to favorites!',
                      ),
                      duration: const Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Hero(
              tag: heroTag ?? 'recipe_${detail.id}',
              child: CachedNetworkImage(
                imageUrl: detail.thumbnailUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => const ShimmerBox(height: 280),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.restaurant, size: 80),
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    if (detail.category != null)
                      _Tag(
                        label: detail.category!,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    if (detail.area != null)
                      _Tag(
                        label: detail.area!,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                _SectionTitle(title: 'Ingredients'),
                const SizedBox(height: 8),
                ...List.generate(
                  detail.ingredients.length,
                  (i) => _IngredientRow(
                    ingredient: detail.ingredients[i],
                    measure: detail.measures[i],
                  ),
                ),
                const SizedBox(height: 20),
                _SectionTitle(title: 'Instructions'),
                const SizedBox(height: 8),
                Text(
                  detail.instructions ?? 'No instructions available.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.6,
                      ),
                ),
                if (detail.youtubeUrl != null &&
                    detail.youtubeUrl!.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.play_circle_outline),
                    label: const Text('Watch on YouTube'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ],
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;

  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  final String ingredient;
  final String measure;

  const _IngredientRow({required this.ingredient, required this.measure});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            Icons.fiber_manual_record,
            size: 8,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              ingredient,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Text(
            measure,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
          ),
        ],
      ),
    );
  }
}
