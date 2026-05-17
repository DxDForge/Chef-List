// lib/models/item.dart

enum ItemCategory {
  produce,
  meat,
  seafood,
  dairy,
  grocery,
  spices,
  sauces,
  pasta,
  bakery,
  beverages,
  frozen,
  cleaning,
  packaging,
  other,
}

extension ItemCategoryExtension on ItemCategory {
  String get displayName {
    switch (this) {
      case ItemCategory.produce:   return 'Fresh Produce';
      case ItemCategory.meat:      return 'Meat & Poultry';
      case ItemCategory.seafood:   return 'Seafood';
      case ItemCategory.dairy:     return 'Dairy & Eggs';
      case ItemCategory.grocery:   return 'Grocery';
      case ItemCategory.spices:    return 'Spices & Herbs';
      case ItemCategory.sauces:    return 'Sauces & Condiments';
      case ItemCategory.pasta:     return 'Pasta & Rice';
      case ItemCategory.bakery:    return 'Bakery & Bread';
      case ItemCategory.beverages: return 'Beverages';
      case ItemCategory.frozen:    return 'Frozen';
      case ItemCategory.cleaning:  return 'Cleaning';
      case ItemCategory.packaging: return 'Packaging';
      case ItemCategory.other:     return 'Other';
    }
  }

  String get emoji {
    switch (this) {
      case ItemCategory.produce:   return '🥬';
      case ItemCategory.meat:      return '🥩';
      case ItemCategory.seafood:   return '🐟';
      case ItemCategory.dairy:     return '🥛';
      case ItemCategory.grocery:   return '🛒';
      case ItemCategory.spices:    return '🌿';
      case ItemCategory.sauces:    return '🫙';
      case ItemCategory.pasta:     return '🍝';
      case ItemCategory.bakery:    return '🍞';
      case ItemCategory.beverages: return '🥤';
      case ItemCategory.frozen:    return '🧊';
      case ItemCategory.cleaning:  return '🧹';
      case ItemCategory.packaging: return '📦';
      case ItemCategory.other:     return '📋';
    }
  }
}

// Sentinel to detect "explicitly set to null" in copyWith
const _clearImage = Object();

class ShoppingItem {
  final String id;
  final String name;
  final ItemCategory category;
  final String imageEmoji;
  final String? imagePath;   // path to gallery/camera image
  final String unit;
  bool isSelected;
  double quantity;
  String? note;
  final bool isCustom;       // user-added vs built-in

  ShoppingItem({
    required this.id,
    required this.name,
    required this.category,
    required this.imageEmoji,
    this.imagePath,
    this.unit = 'kg',
    this.isSelected = false,
    this.quantity = 1,
    this.note,
    this.isCustom = false,
  });

  /// Use [clearImagePath: true] to explicitly set imagePath to null.
  ShoppingItem copyWith({
    String? id,
    String? name,
    ItemCategory? category,
    String? imageEmoji,
    Object? imagePath = _clearImage, // sentinel default
    String? unit,
    bool? isSelected,
    double? quantity,
    String? note,
    bool? isCustom,
    bool clearImagePath = false,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      imageEmoji: imageEmoji ?? this.imageEmoji,
      imagePath: clearImagePath
          ? null
          : (imagePath == _clearImage ? this.imagePath : imagePath as String?),
      unit: unit ?? this.unit,
      isSelected: isSelected ?? this.isSelected,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
      isCustom: isCustom ?? this.isCustom,
    );
  }
}
