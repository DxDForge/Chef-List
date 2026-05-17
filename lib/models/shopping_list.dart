// lib/models/shopping_list.dart

import 'item.dart';

enum ListType {
  rb, // Restaurant Bill / Restaurant Bazar
  sb, // Stuff Bill / Stuff Bazar
}

extension ListTypeExtension on ListType {
  String get displayName {
    switch (this) {
      case ListType.rb:
        return 'R.B';
      case ListType.sb:
        return 'S.B';
    }
  }

  String get fullName {
    switch (this) {
      case ListType.rb:
        return 'Restaurant Bazar';
      case ListType.sb:
        return 'Stuff Bazar';
    }
  }

  String get description {
    switch (this) {
      case ListType.rb:
        return 'Restaurant ingredients & food items';
      case ListType.sb:
        return 'Staff supplies & non-food items';
    }
  }
}

class ShoppingList {
  final String id;
  String title;
  final ListType type;
  final DateTime createdAt;
  List<ShoppingItem> selectedItems;

  ShoppingList({
    required this.id,
    required this.title,
    required this.type,
    required this.createdAt,
    this.selectedItems = const [],
  });

  List<ItemCategory> get usedCategories {
    return selectedItems
        .map((item) => item.category)
        .toSet()
        .toList()
      ..sort((a, b) => a.displayName.compareTo(b.displayName));
  }

  List<ShoppingItem> itemsByCategory(ItemCategory category) {
    return selectedItems.where((item) => item.category == category).toList();
  }
}
