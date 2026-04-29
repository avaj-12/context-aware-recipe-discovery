class RecipeSummary {
  final String id;
  final String name;
  final String thumbnailUrl;
  final String? category;
  final String? area;

  const RecipeSummary({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    this.category,
    this.area,
  });

  @override
  bool operator ==(Object other) => other is RecipeSummary && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
