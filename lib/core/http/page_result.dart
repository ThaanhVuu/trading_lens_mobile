/// Wrapper for `java-core:1.0.27` `PageResult<T>` JSON shape.
class PageResult<T> {
  const PageResult({
    required this.items,
    required this.totalElements,
    required this.totalPages,
    required this.page,
    required this.limit,
  });

  final List<T> items;
  final int totalElements;
  final int totalPages;
  final int page;
  final int limit;

  bool get hasMore => page + 1 < totalPages;

  factory PageResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemFromJson,
  ) {
    final rawItems = (json['items'] ?? json['content'] ?? const []) as List;
    return PageResult(
      items: rawItems
          .whereType<Map>()
          .map((e) => itemFromJson(Map<String, dynamic>.from(e)))
          .toList(),
      totalElements: (json['totalElements'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      page: (json['page'] ?? json['number'] as num?)?.toInt() ?? 0,
      limit:
          (json['limit'] ?? json['size'] as num?)?.toInt() ?? rawItems.length,
    );
  }
}
