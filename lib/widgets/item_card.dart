// lib/widgets/item_card.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/item.dart';
import '../models/shopping_provider.dart';
import '../theme/app_theme.dart';

class ItemCard extends StatelessWidget {
  final ShoppingItem item;
  final Color activeColor;

  const ItemCard({super.key, required this.item, required this.activeColor});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();
    final isSelected = provider.isItemSelected(item.id);
    final selectedItem = provider.getSelectedItem(item.id);

    return GestureDetector(
      onTap: () => provider.toggleItemSelection(item.id),
      onLongPress: () => _showItemOptions(context, provider),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? activeColor : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: activeColor.withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 3))]
              : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(children: [
            // Image: gallery photo or emoji
            _ItemImage(item: item, isSelected: isSelected, activeColor: activeColor),
            const SizedBox(width: 8),

            // Name + unit/qty
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : AppTheme.textDark,
                    ),
                  ),
                  Text(
                    isSelected && selectedItem != null
                        ? '${_fmt(selectedItem.quantity)} ${item.unit}'
                        : item.unit,
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected ? Colors.white70 : AppTheme.textGrey,
                    ),
                  ),
                ],
              ),
            ),

            // Check/add icon + optional badges
            Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: isSelected
                    ? const Icon(Icons.check_circle, color: Colors.white, size: 20, key: ValueKey('chk'))
                    : Icon(Icons.add_circle_outline, color: Colors.grey.shade400, size: 20, key: const ValueKey('add')),
              ),
              if (item.isCustom)
                Container(
                  margin: const EdgeInsets.only(top: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white24 : activeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text('custom',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white70 : activeColor,
                      )),
                ),
            ]),
          ]),
        ),
      ),
    );
  }

  void _showItemOptions(BuildContext context, ShoppingProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => _ItemOptionsSheet(
          item: item, provider: provider, activeColor: activeColor),
    );
  }

  String _fmt(double qty) {
    if (qty == qty.toInt()) return qty.toInt().toString();
    return qty.toStringAsFixed(1);
  }
}

// ── Item Image ─────────────────────────────────────────────────────────────────
class _ItemImage extends StatelessWidget {
  final ShoppingItem item;
  final bool isSelected;
  final Color activeColor;

  const _ItemImage({required this.item, required this.isSelected, required this.activeColor});

  @override
  Widget build(BuildContext context) {
    final hasPic = item.imagePath != null && item.imagePath!.isNotEmpty;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: isSelected ? Colors.white24 : activeColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: hasPic
          ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(File(item.imagePath!),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Center(child: Text(item.imageEmoji, style: const TextStyle(fontSize: 20)))))
          : Center(child: Text(item.imageEmoji, style: const TextStyle(fontSize: 20))),
    );
  }
}

// ── Options Bottom Sheet ───────────────────────────────────────────────────────
class _ItemOptionsSheet extends StatelessWidget {
  final ShoppingItem item;
  final ShoppingProvider provider;
  final Color activeColor;

  const _ItemOptionsSheet({
    required this.item,
    required this.provider,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = provider.isItemSelected(item.id);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 16),

          // Item header
          Row(children: [
            _ItemImage(item: item, isSelected: false, activeColor: activeColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('${item.category.emoji} ${item.category.displayName}  •  ${item.unit}',
                    style: const TextStyle(color: AppTheme.textGrey, fontSize: 12)),
                if (item.isCustom)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: activeColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text('Custom item',
                        style: TextStyle(fontSize: 10, color: activeColor, fontWeight: FontWeight.w600)),
                  ),
              ]),
            ),
          ]),

          const SizedBox(height: 16),
          Divider(color: Colors.grey.shade200),
          const SizedBox(height: 8),

          // List actions
          if (isSelected)
            _OptionTile(
              icon: Icons.remove_circle_outline,
              label: 'Remove from current list',
              subtitle: 'Item stays in catalog',
              color: Colors.orange,
              onTap: () { provider.removeItemFromList(item.id); Navigator.pop(context); },
            ),

          // Photo actions
          _OptionTile(
            icon: Icons.photo_library_outlined,
            label: 'Change photo — Gallery',
            subtitle: 'Pick an image from your photos',
            color: activeColor,
            onTap: () async {
              Navigator.pop(context);
              await _pickAndUpdateImage(context, ImageSource.gallery);
            },
          ),

          _OptionTile(
            icon: Icons.camera_alt_outlined,
            label: 'Take photo — Camera',
            subtitle: 'Snap a new photo for this item',
            color: activeColor,
            onTap: () async {
              Navigator.pop(context);
              await _pickAndUpdateImage(context, ImageSource.camera);
            },
          ),

          if (item.imagePath != null)
            _OptionTile(
              icon: Icons.hide_image_outlined,
              label: 'Remove photo',
              subtitle: 'Revert to emoji icon',
              color: Colors.grey,
              onTap: () {
                provider.updateItemImage(item.id, null);
                Navigator.pop(context);
              },
            ),

          // Divider before delete
          const SizedBox(height: 8),
          Divider(color: Colors.red.shade100),
          const SizedBox(height: 4),

          // Delete — available for ALL items
          _OptionTile(
            icon: Icons.delete_forever_outlined,
            label: 'Delete "${item.name}"',
            subtitle: item.isCustom
                ? 'Permanently removes from catalog'
                : 'Removes this item from your catalog',
            color: Colors.red,
            onTap: () { Navigator.pop(context); _confirmDelete(context); },
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndUpdateImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
        source: source, maxWidth: 400, maxHeight: 400, imageQuality: 85);
    if (picked != null && context.mounted) {
      provider.updateItemImage(item.id, picked.path);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Photo updated!'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.green.shade700,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 22),
          const SizedBox(width: 8),
          const Text('Delete Item?'),
        ]),
        content: Text(
          '"${item.name}" will be permanently removed from your catalog and any active list.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              provider.deleteCatalogItem(item.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('"${item.name}" deleted from catalog.'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: Colors.red.shade700,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            icon: const Icon(Icons.delete_forever),
            label: const Text('Delete'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          ),
        ],
      ),
    );
  }
}

// ── Option Tile ────────────────────────────────────────────────────────────────
class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _OptionTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color == Colors.red ? Colors.red : AppTheme.textDark,
                  )),
              Text(subtitle,
                  style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)),
            ]),
          ),
          Icon(Icons.chevron_right, color: Colors.grey.shade300, size: 18),
        ]),
      ),
    );
  }
}
