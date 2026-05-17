// lib/models/shopping_provider.dart

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'item.dart';
import 'shopping_list.dart';
import '../data/default_items.dart';

class ShoppingProvider extends ChangeNotifier {
  final _uuid = const Uuid();

  List<ShoppingItem> _catalogItems = [];
  ShoppingList? _currentList;
  final List<ShoppingList> _listHistory = [];
  String _searchQuery = '';
  ItemCategory? _activeCategory;
  bool _isPdfGenerating = false;

  ShoppingProvider() {
    _catalogItems = defaultItems.map((item) => item.copyWith()).toList();
  }

  // ── Getters ─────────────────────────────────────────────────────────────────
  List<ShoppingItem> get catalogItems => _catalogItems;
  ShoppingList? get currentList => _currentList;
  List<ShoppingList> get listHistory => _listHistory;
  String get searchQuery => _searchQuery;
  ItemCategory? get activeCategory => _activeCategory;
  bool get isPdfGenerating => _isPdfGenerating;

  List<ShoppingItem> get filteredCatalog {
    List<ShoppingItem> items = _catalogItems;
    if (_activeCategory != null) {
      items = items.where((i) => i.category == _activeCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      items = items
          .where((i) => i.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }
    return items;
  }

  bool isItemSelected(String itemId) {
    if (_currentList == null) return false;
    return _currentList!.selectedItems.any((i) => i.id == itemId);
  }

  ShoppingItem? getSelectedItem(String itemId) {
    if (_currentList == null) return null;
    try {
      return _currentList!.selectedItems.firstWhere((i) => i.id == itemId);
    } catch (_) {
      return null;
    }
  }

  // ── Search & Filter ─────────────────────────────────────────────────────────
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setActiveCategory(ItemCategory? category) {
    _activeCategory = category;
    notifyListeners();
  }

  // ── List management ──────────────────────────────────────────────────────────
  void createNewList(ListType type, String title) {
    if (_currentList != null && _currentList!.selectedItems.isNotEmpty) {
      _listHistory.insert(0, _currentList!);
    }
    for (var item in _catalogItems) {
      item.isSelected = false;
      item.quantity = 1;
      item.note = null;
    }
    _currentList = ShoppingList(
      id: _uuid.v4(),
      title: title,
      type: type,
      createdAt: DateTime.now(),
      selectedItems: [],
    );
    notifyListeners();
  }

  void toggleItemSelection(String itemId) {
    if (_currentList == null) return;
    final catalogIdx = _catalogItems.indexWhere((i) => i.id == itemId);
    if (catalogIdx < 0) return;
    final catalogItem = _catalogItems[catalogIdx];

    if (isItemSelected(itemId)) {
      _currentList!.selectedItems.removeWhere((i) => i.id == itemId);
      catalogItem.isSelected = false;
    } else {
      final selectedItem = catalogItem.copyWith(isSelected: true, quantity: 1);
      _currentList!.selectedItems.add(selectedItem);
      catalogItem.isSelected = true;
    }
    notifyListeners();
  }

  void updateItemQuantity(String itemId, double quantity) {
    if (_currentList == null) return;
    final idx = _currentList!.selectedItems.indexWhere((i) => i.id == itemId);
    if (idx >= 0) {
      final item = _currentList!.selectedItems[idx];
      _currentList!.selectedItems[idx] = item.copyWith(quantity: quantity);
      notifyListeners();
    }
  }

  void updateItemNote(String itemId, String note) {
    if (_currentList == null) return;
    final idx = _currentList!.selectedItems.indexWhere((i) => i.id == itemId);
    if (idx >= 0) {
      final item = _currentList!.selectedItems[idx];
      _currentList!.selectedItems[idx] =
          item.copyWith(note: note.isEmpty ? null : note);
      notifyListeners();
    }
  }

  void addCustomItem(ShoppingItem item) {
    _catalogItems.add(item);
    if (_currentList != null) {
      final selectedItem = item.copyWith(isSelected: true);
      _currentList!.selectedItems.add(selectedItem);
    }
    notifyListeners();
  }

  void removeItemFromList(String itemId) {
    if (_currentList == null) return;
    _currentList!.selectedItems.removeWhere((i) => i.id == itemId);
    final catalogIdx = _catalogItems.indexWhere((i) => i.id == itemId);
    if (catalogIdx >= 0) _catalogItems[catalogIdx].isSelected = false;
    notifyListeners();
  }

  void clearCurrentList() {
    if (_currentList == null) return;
    for (var item in _catalogItems) {
      item.isSelected = false;
    }
    _currentList!.selectedItems.clear();
    notifyListeners();
  }

  /// Permanently delete any item from catalog (removes from active list too).
  void deleteCatalogItem(String itemId) {
    removeItemFromList(itemId);
    _catalogItems.removeWhere((i) => i.id == itemId);
    notifyListeners();
  }

  /// Update or clear a catalog item's image path.
  void updateItemImage(String itemId, String? newPath) {
    final idx = _catalogItems.indexWhere((i) => i.id == itemId);
    if (idx >= 0) {
      _catalogItems[idx] = newPath == null
          ? _catalogItems[idx].copyWith(clearImagePath: true)
          : _catalogItems[idx].copyWith(imagePath: newPath);
    }
    if (_currentList != null) {
      final si = _currentList!.selectedItems.indexWhere((i) => i.id == itemId);
      if (si >= 0) {
        _currentList!.selectedItems[si] = newPath == null
            ? _currentList!.selectedItems[si].copyWith(clearImagePath: true)
            : _currentList!.selectedItems[si].copyWith(imagePath: newPath);
      }
    }
    notifyListeners();
  }

  /// PDF loading state — used to show/hide overlay in ListScreen.
  void setPdfGenerating(bool value) {
    _isPdfGenerating = value;
    notifyListeners();
  }
}
