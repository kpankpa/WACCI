class ProductFilters {
  final String? category;
  final String? query;
  final bool? featured;
  final String? sortBy;
  final bool? ascending;

  ProductFilters({
    this.category,
    this.query,
    this.featured,
    this.sortBy,
    this.ascending,
  });

  ProductFilters copyWith({
    String? category,
    String? query,
    bool? featured,
    String? sortBy,
    bool? ascending,
  }) {
    return ProductFilters(
      category: category ?? this.category,
      query: query ?? this.query,
      featured: featured ?? this.featured,
      sortBy: sortBy ?? this.sortBy,
      ascending: ascending ?? this.ascending,
    );
  }
}
