import 'package:sales_pilot_pro/core/network/masters_api.dart';

class ProductColor {
  final String id;
  final String name;
  ProductColor({required this.id, required this.name});

  factory ProductColor.fromJson(Map<String, dynamic> json) {
    return ProductColor(
      id: (json['id'] ?? '').toString(),
      name: json['name']?.toString().trim() ?? '',
    );
  }
}

class Product {
  final String id;
  final String name;
  final Category
  category; // reuses Category from masters_api.dart — no duplicate model
  final ProductColor? color;
  final double price;
  final String filterType;
  final String warranty;
  final bool isActive;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    this.color,
    required this.price,
    this.filterType = '',
    this.warranty = '',
    this.isActive = true,
  });

  // added
  Product copyWith({Category? category}) => Product(
    id: id,
    name: name,
    category: category ?? this.category,
    color: color,
    price: price,
    filterType: filterType,
    warranty: warranty,
    isActive: isActive,
  );
  // done

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawCategory = json['category'];
    final rawColor = json['color'];
    return Product(
      id: (json['id'] ?? '').toString(),
      name: json['name']?.toString().trim() ?? '',
      category: rawCategory is Map
          ? Category.fromJson(Map<String, dynamic>.from(rawCategory))
          : Category(id: (rawCategory ?? '').toString(), name: ''),
      color: rawColor == null
          ? null
          : rawColor is Map
          ? ProductColor.fromJson(Map<String, dynamic>.from(rawColor))
          : ProductColor(id: rawColor.toString(), name: ''),
      price: double.tryParse(json['price']?.toString() ?? '') ?? 0.0,
      filterType: json['filter_type']?.toString() ?? '',
      warranty: json['warranty']?.toString() ?? '',
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  static List<Product> catalog = [];
  static bool _loaded = false;

  static Future<void> loadCatalog({bool force = false}) async {
    print("loaded is $_loaded");
    print("force is $force");
    if (_loaded && !force) return;

    final products = await MastersApi.fetchProducts();
    final cats = await MastersApi.fetchCategories();
    final nameById = {for (final c in cats) c.id.toString(): c.name};

    // catalog = await MastersApi.fetchProducts();
    catalog = products
        .map(
          (p) => p.copyWith(
            category: Category(
              id: p.category.id,
              name: nameById[p.category.id.toString()] ?? '',
            ),
          ),
        )
        .toList();

    _loaded = true;
  }
}

class CategoryModel {
  static List<String> categories = [];
  static Future<void> loadCategories() async {
    final list = await MastersApi.fetchCategories();
    categories = list.map((c) => c.name).toList();
  }
}

class SuggestionModel {
  final String text;
  final int
  usageCount; // Optional: Track how many times this suggestion has been used
  SuggestionModel({required this.text, required this.usageCount});

  factory SuggestionModel.fromJson(Map<String, dynamic> json) {
    return SuggestionModel(
      text: json['suggestion']?.toString().trim() ?? '',
      usageCount: json['usage_count'] as int? ?? 0,
    );
  }
}
