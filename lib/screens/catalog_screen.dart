// lib/screens/catalog_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shopping_provider.dart';
import '../models/item.dart';
import '../models/shopping_list.dart';
import '../theme/app_theme.dart';
import '../widgets/item_card.dart';
import '../widgets/add_item_dialog.dart';
import 'list_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();
    final list = provider.currentList;
    final color = list?.type == ListType.rb ? AppTheme.rbColor : AppTheme.sbColor;
    final selectedCount = list?.selectedItems.length ?? 0;

    return Scaffold(
      backgroundColor: AppTheme.warmWhite,
      appBar: AppBar(
        backgroundColor: color,
        title: Column(children: [
          Text(
            list?.title ?? 'Shopping Catalog',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          if (list != null)
            Text(list.type.fullName,
                style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ]),
        actions: [
          if (selectedCount > 0)
            GestureDetector(
              onTap: () => Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => const ListScreen())),
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Row(children: [
                  Text('$selectedCount',
                      style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(width: 4),
                  Icon(Icons.shopping_cart, color: color, size: 16),
                ]),
              ),
            ),
        ],
      ),
      body: Column(children: [
        // Search bar
        Container(
          color: color,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: TextField(
            controller: _searchController,
            onChanged: provider.setSearchQuery,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search items…',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
              prefixIcon: Icon(Icons.search, color: Colors.white.withOpacity(0.8)),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.white70),
                      onPressed: () { _searchController.clear(); provider.setSearchQuery(''); })
                  : null,
              filled: true,
              fillColor: Colors.white.withOpacity(0.2),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),

        // Category chips
        _CategoryFilter(activeColor: color),

        // Hint: long-press to delete
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(children: [
            Icon(Icons.info_outline, size: 13, color: Colors.grey.shade400),
            const SizedBox(width: 6),
            Text('Tap to select  •  Long-press to delete or change photo',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
          ]),
        ),

        // Items
        Expanded(child: _ItemsGrid(color: color)),
      ]),

      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (selectedCount > 0)
            FloatingActionButton.extended(
              heroTag: 'view_list',
              onPressed: () => Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => const ListScreen())),
              backgroundColor: Colors.white,
              foregroundColor: color,
              icon: const Icon(Icons.list_alt),
              label: Text('View List ($selectedCount)',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'add_item',
            onPressed: () => showDialog(context: context, builder: (_) => const AddItemDialog()),
            backgroundColor: color,
            tooltip: 'Add custom item',
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

// ── Category Filter ────────────────────────────────────────────────────────────
class _CategoryFilter extends StatelessWidget {
  final Color activeColor;
  const _CategoryFilter({required this.activeColor});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();
    final active = provider.activeCategory;

    return Container(
      height: 48,
      color: Colors.white,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        children: [
          _chip('All', null, active == null, activeColor, provider),
          ...ItemCategory.values
              .map((cat) => _chip('${cat.emoji} ${cat.displayName}', cat, active == cat, activeColor, provider)),
        ],
      ),
    );
  }

  Widget _chip(String label, ItemCategory? cat, bool isSelected, Color color, ShoppingProvider provider) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => provider.setActiveCategory(isSelected ? null : cat),
        selectedColor: color,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppTheme.textDark,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        backgroundColor: AppTheme.softGrey,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
    );
  }
}

// ── Items Grid ─────────────────────────────────────────────────────────────────
class _ItemsGrid extends StatelessWidget {
  final Color color;
  const _ItemsGrid({required this.color});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();
    final items = provider.filteredCatalog;

    if (items.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🔍', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          const Text('No items found',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textGrey)),
          const SizedBox(height: 6),
          const Text('Try a different search or add a custom item',
              style: TextStyle(color: AppTheme.textGrey, fontSize: 13)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () =>
                showDialog(context: context, builder: (_) => const AddItemDialog()),
            icon: const Icon(Icons.add),
            label: const Text('Add Custom Item'),
            style: ElevatedButton.styleFrom(backgroundColor: color),
          ),
        ]),
      );
    }

    // Group by category
    final grouped = <ItemCategory, List<ShoppingItem>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      itemCount: grouped.length,
      itemBuilder: (context, idx) {
        final category = grouped.keys.elementAt(idx);
        final categoryItems = grouped[category]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category header
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 10),
              child: Row(children: [
                Text(category.emoji, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Text(category.displayName.toUpperCase(),
                    style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w800, color: color, letterSpacing: 1.5)),
                const SizedBox(width: 8),
                Expanded(child: Divider(color: color.withOpacity(0.25), thickness: 1)),
                const SizedBox(width: 8),
                Text('${categoryItems.length}',
                    style: TextStyle(
                        fontSize: 11, color: color.withOpacity(0.7), fontWeight: FontWeight.w600)),
              ]),
            ),

            // 2-column grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: categoryItems.length,
              itemBuilder: (_, i) =>
                  ItemCard(item: categoryItems[i], activeColor: color),
            ),
            const SizedBox(height: 4),
          ],
        );
      },
    );
  }
}
