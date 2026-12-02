class PropertyFilterModel {
  static const double defaultMinPrice = 0;
  static const double defaultMaxPrice = 50000000;

  final String purpose;
  final String propertyType;
  final String search;
  final double minPrice;
  final double maxPrice;
  final int? minBeds;
  final List<String> features;
  final String sortBy;

  const PropertyFilterModel({
    this.purpose = 'All',
    this.propertyType = 'All',
    this.search = '',
    this.minPrice = defaultMinPrice,
    this.maxPrice = defaultMaxPrice,
    this.minBeds,
    this.features = const [],
    this.sortBy = 'newest',
  });

  PropertyFilterModel copyWith({
    String? purpose,
    String? propertyType,
    String? search,
    double? minPrice,
    double? maxPrice,
    int? minBeds,
    bool clearMinBeds = false,
    List<String>? features,
    String? sortBy,
  }) {
    return PropertyFilterModel(
      purpose: purpose ?? this.purpose,
      propertyType: propertyType ?? this.propertyType,
      search: search ?? this.search,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minBeds: clearMinBeds ? null : (minBeds ?? this.minBeds),
      features: features ?? this.features,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  int get activeAdvancedFilterCount {
    int count = 0;
    if (propertyType != 'All') count++;
    if (minPrice > defaultMinPrice || maxPrice < defaultMaxPrice) count++;
    if (minBeds != null) count++;
    if (features.isNotEmpty) count += features.length;
    if (sortBy != 'newest') count++;
    return count;
  }

  bool get hasAnyFilter =>
      purpose != 'All' ||
      propertyType != 'All' ||
      search.trim().isNotEmpty ||
      minPrice > defaultMinPrice ||
      maxPrice < defaultMaxPrice ||
      minBeds != null ||
      features.isNotEmpty ||
      sortBy != 'newest';

  Map<String, dynamic> toQueryParams({
    required int page,
    int limit = 10,
  }) {
    final Map<String, dynamic> params = {
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
    };

    if (purpose != 'All') {
      params['purpose'] = _purposeToApiValue(purpose);
    }
    if (propertyType != 'All') {
      params['type'] = propertyType.toLowerCase();
    }
    if (search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (minPrice > defaultMinPrice) {
      params['minPrice'] = minPrice.round();
    }
    if (maxPrice < defaultMaxPrice) {
      params['maxPrice'] = maxPrice.round();
    }
    if (minBeds != null) {
      params['minBeds'] = minBeds;
    }
    if (features.isNotEmpty) {
      params['features'] = features.join(',');
    }

    return params;
  }

  static String _purposeToApiValue(String value) {
    switch (value) {
      case 'Buy':
      case 'Sell':
        return 'sale';
      case 'Rent':
        return 'rent';
      default:
        return value.toLowerCase();
    }
  }
}
