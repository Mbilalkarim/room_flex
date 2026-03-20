enum Status { success, error, loading, onInternet }

class ApiResponse<T> {
  ApiResponse({this.status, this.data, this.message});

  Status? status;
  T? data;
  String? message;
}

class PaginatedEntity<T> {
  final List<T> items;
  final int perPage;
  final bool hasMorePages;
  final bool isOnFirstPage;
  final bool isOnLastPage;
  final String? previousPageUrl;
  final String? nextPageUrl;

  PaginatedEntity({
    required this.items,
    required this.perPage,
    required this.hasMorePages,
    required this.isOnFirstPage,
    required this.isOnLastPage,
    this.previousPageUrl,
    this.nextPageUrl,
  });

  factory PaginatedEntity.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJsonT,
  ) {
    // NetworkService might have already unwrapped 'data', so check where 'items' lives.
    final data = json.containsKey('data') && json['data'] is Map
        ? json['data']
        : json;
    final pagination = data['pagination'] ?? {};

    // Extracts first non-pagination/non-meta key (e.g. "products", "users", "items")
    final itemsKey = data.keys.firstWhere(
      (k) =>
          k != 'pagination' && k != 'meta' && k != 'links' && data[k] is List,
      orElse: () => 'items',
    );

    List<dynamic> rawItems = [];
    if (data.containsKey(itemsKey) && data[itemsKey] is List) {
      rawItems = data[itemsKey];
    } else if (data is List) {
      rawItems = data;
    }

    List<T> parsedItems = [];
    for (var rawItem in rawItems) {
      try {
        parsedItems.add(fromJsonT(rawItem));
      } catch (e, stack) {
        print('Error parsing item in PaginatedEntity: $e\n$stack');
        // Optionally rethrow or continue
      }
    }

    return PaginatedEntity<T>(
      items: parsedItems,
      perPage: pagination['perPage'] ?? 0,
      hasMorePages: pagination['has_more_pages'] ?? false,
      isOnFirstPage: pagination['is_on_first_page'] ?? true,
      isOnLastPage: pagination['is_on_last_page'] ?? true,
      previousPageUrl: pagination['previous_page_url'],
      nextPageUrl: pagination['next_page_url'],
    );
  }

  Map<String, dynamic> toJson(dynamic Function(T value) toJsonT) {
    return {
      'items': items.map((e) => toJsonT(e)).toList(),
      'pagination': {
        'perPage': perPage,
        'has_more_pages': hasMorePages,
        'is_on_first_page': isOnFirstPage,
        'is_on_last_page': isOnLastPage,
        'previous_page_url': previousPageUrl,
        'next_page_url': nextPageUrl,
      },
    };
  }

  @override
  String toString() {
    return 'PaginatedEntity(perPage: $perPage, hasMorePages: $hasMorePages, '
        'isOnFirstPage: $isOnFirstPage, isOnLastPage: $isOnLastPage, '
        'itemsCount: ${items.length})';
  }
}
