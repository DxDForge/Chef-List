// lib/screens/list_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shopping_provider.dart';
import '../models/shopping_list.dart';
import '../models/item.dart';
import '../theme/app_theme.dart';
import '../utils/pdf_generator.dart';
import '../widgets/quantity_editor.dart';
import 'catalog_screen.dart';

class ListScreen extends StatelessWidget {
  const ListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();
    final list = provider.currentList;

    if (list == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Shopping List')),
        body: const Center(child: Text('No active list. Go back and create one.')),
      );
    }

    final color = list.type == ListType.rb ? AppTheme.rbColor : AppTheme.sbColor;

    return Stack(
      children: [
        Scaffold(
          backgroundColor: AppTheme.warmWhite,
          appBar: AppBar(
            backgroundColor: color,
            title: Column(children: [
              Text(
                list.title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              Text(
                '${list.selectedItems.length} items  •  ${list.type.displayName}',
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              ),
            ]),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_sweep_outlined, color: Colors.white),
                tooltip: 'Clear list',
                onPressed: list.selectedItems.isEmpty
                    ? null
                    : () => _confirmClear(context, provider),
              ),
            ],
          ),
          body: list.selectedItems.isEmpty
              ? _EmptyListView(color: color)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 160),
                  children: [
                    _SummaryCard(list: list, color: color),
                    const SizedBox(height: 16),
                    ...list.usedCategories.map((cat) => _CategoryGroup(
                          category: cat,
                          items: list.itemsByCategory(cat),
                          color: color,
                          provider: provider,
                        )),
                  ],
                ),
          bottomNavigationBar: _BottomBar(
            list: list,
            color: color,
            onAddMore: () => Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const CatalogScreen())),
            onShowPdfOptions: () => _showPdfOptions(context, list, provider, color),
          ),
        ),

        // ── PDF Loading Overlay ────────────────────────────────────────────
        if (provider.isPdfGenerating)
          Container(
            color: Colors.black.withOpacity(0.6),
            child: Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.18),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Animated logo area
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 56,
                            height: 56,
                            child: CircularProgressIndicator(
                              strokeWidth: 3.5,
                              valueColor: AlwaysStoppedAnimation<Color>(color),
                            ),
                          ),
                          Text(
                            list.type == ListType.rb ? '🍴' : '📦',
                            style: const TextStyle(fontSize: 26),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Preparing PDF…',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      list.title,
                      style: const TextStyle(
                          color: AppTheme.textGrey,
                          fontSize: 13,
                          fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${list.selectedItems.length} items  •  ${list.usedCategories.length} categories',
                        style: TextStyle(
                            fontSize: 12,
                            color: color,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ── Confirm clear ──────────────────────────────────────────────────────────
  void _confirmClear(BuildContext context, ShoppingProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear List?'),
        content: const Text('All selected items will be removed from this list.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              provider.clearCurrentList();
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  // ── PDF / Share options bottom sheet ──────────────────────────────────────
  void _showPdfOptions(
    BuildContext context,
    ShoppingList list,
    ShoppingProvider provider,
    Color color,
  ) {
    if (list.selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add items to the list first!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _PdfOptionsSheet(
        list: list,
        color: color,
        provider: provider,
      ),
    );
  }
}

// ── PDF Options Bottom Sheet ───────────────────────────────────────────────────
class _PdfOptionsSheet extends StatelessWidget {
  final ShoppingList list;
  final Color color;
  final ShoppingProvider provider;

  const _PdfOptionsSheet({
    required this.list,
    required this.color,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, MediaQuery.of(context).padding.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 18),

          // Header
          Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.picture_as_pdf_outlined, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Export Shopping List',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                Text(
                  '${list.selectedItems.length} items  •  ${list.usedCategories.length} categories',
                  style: const TextStyle(color: AppTheme.textGrey, fontSize: 12),
                ),
              ]),
            ),
          ]),

          const SizedBox(height: 20),
          Divider(color: Colors.grey.shade100, thickness: 1),
          const SizedBox(height: 8),

          // Section label
          Text(
            'SHARE TO',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Colors.grey.shade400,
                letterSpacing: 1.5),
          ),
          const SizedBox(height: 12),

          // WhatsApp
          _ShareTile(
            icon: '💬',
            label: 'WhatsApp',
            subtitle: 'Send PDF directly to a WhatsApp chat',
            bgColor: const Color(0xFF25D366),
            onTap: () async {
              Navigator.pop(context);
              await _runShare(context, PdfAction.shareWhatsApp);
            },
          ),
          const SizedBox(height: 10),

          // Messenger
          _ShareTile(
            icon: '💙',
            label: 'Messenger',
            subtitle: 'Send PDF via Facebook Messenger',
            bgColor: const Color(0xFF0099FF),
            onTap: () async {
              Navigator.pop(context);
              await _runShare(context, PdfAction.shareMessenger);
            },
          ),
          const SizedBox(height: 10),

          // Other apps
          _ShareTile(
            icon: '📤',
            label: 'Other Apps',
            subtitle: 'Telegram, Email, Drive, and more…',
            bgColor: Colors.grey.shade700,
            onTap: () async {
              Navigator.pop(context);
              await _runShare(context, PdfAction.shareGeneral);
            },
          ),

          const SizedBox(height: 16),
          Divider(color: Colors.grey.shade100, thickness: 1),
          const SizedBox(height: 8),

          // Section label
          Text(
            'OTHER OPTIONS',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Colors.grey.shade400,
                letterSpacing: 1.5),
          ),
          const SizedBox(height: 12),

          // Print / Preview
          _ShareTile(
            icon: '🖨️',
            label: 'Print / Preview PDF',
            subtitle: 'Open print dialog or preview the PDF',
            bgColor: Colors.deepPurple,
            onTap: () async {
              Navigator.pop(context);
              await _runShare(context, PdfAction.printPreview);
            },
          ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<void> _runShare(BuildContext context, PdfAction action) async {
    provider.setPdfGenerating(true);
    try {
      if (action == PdfAction.printPreview) {
        await PdfGenerator.generateAndPrint(list);
      } else {
        await PdfGenerator.shareToApp(list, action, context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      provider.setPdfGenerating(false);
    }
  }
}

// ── Share Tile ─────────────────────────────────────────────────────────────────
class _ShareTile extends StatelessWidget {
  final String icon;
  final String label;
  final String subtitle;
  final Color bgColor;
  final VoidCallback onTap;

  const _ShareTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: bgColor.withOpacity(0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: bgColor.withOpacity(0.2), width: 1),
          ),
          child: Row(children: [
            // Icon circle
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(icon, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 14),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textGrey)),
                ],
              ),
            ),

            Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 20),
          ]),
        ),
      ),
    );
  }
}

// ── Summary Card ───────────────────────────────────────────────────────────────
class _SummaryCard extends StatelessWidget {
  final ShoppingList list;
  final Color color;
  const _SummaryCard({required this.list, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.78)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(children: [
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  list.type.displayName,
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600),
                ),
                Text(
                  list.title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold),
                ),
              ]),
        ),
        _StatPill(label: 'Items', value: '${list.selectedItems.length}'),
        const SizedBox(width: 10),
        _StatPill(label: 'Categories', value: '${list.usedCategories.length}'),
      ]),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  const _StatPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ]),
    );
  }
}

// ── Category Group ─────────────────────────────────────────────────────────────
class _CategoryGroup extends StatelessWidget {
  final ItemCategory category;
  final List<ShoppingItem> items;
  final Color color;
  final ShoppingProvider provider;

  const _CategoryGroup({
    required this.category,
    required this.items,
    required this.color,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: Row(children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(children: [
                Text(category.emoji,
                    style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 6),
                Text(
                  category.displayName,
                  style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w700),
                ),
              ]),
            ),
            const SizedBox(width: 8),
            Text(
              '${items.length} item${items.length != 1 ? 's' : ''}',
              style: const TextStyle(color: AppTheme.textGrey, fontSize: 12),
            ),
          ]),
        ),
        ...items.map((item) => _ListItemRow(
            item: item, color: color, provider: provider)),
        const SizedBox(height: 4),
      ],
    );
  }
}

// ── List Item Row ──────────────────────────────────────────────────────────────
class _ListItemRow extends StatefulWidget {
  final ShoppingItem item;
  final Color color;
  final ShoppingProvider provider;

  const _ListItemRow(
      {required this.item, required this.color, required this.provider});

  @override
  State<_ListItemRow> createState() => _ListItemRowState();
}

class _ListItemRowState extends State<_ListItemRow> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(children: [
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(children: [
            // Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: widget.color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: widget.item.imagePath != null
                    ? Image.file(
                        File(widget.item.imagePath!),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Center(
                            child: Text(widget.item.imageEmoji,
                                style: const TextStyle(fontSize: 20))),
                      )
                    : Center(
                        child: Text(widget.item.imageEmoji,
                            style: const TextStyle(fontSize: 20))),
              ),
            ),
            const SizedBox(width: 12),

            // Name + note preview
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.item.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: AppTheme.textDark)),
                    if (widget.item.note != null)
                      Text(widget.item.note!,
                          style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textGrey,
                              fontStyle: FontStyle.italic)),
                  ]),
            ),

            // Quantity editor
            QuantityEditor(
              item: widget.item,
              color: widget.color,
              onChanged: (val) =>
                  widget.provider.updateItemQuantity(widget.item.id, val),
            ),
            const SizedBox(width: 8),

            // Note toggle
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Icon(
                _expanded ? Icons.expand_less : Icons.notes_outlined,
                color: _expanded ? widget.color : AppTheme.textGrey,
                size: 22,
              ),
            ),
            const SizedBox(width: 6),

            // Remove
            GestureDetector(
              onTap: () =>
                  widget.provider.removeItemFromList(widget.item.id),
              child: const Icon(Icons.close,
                  color: Colors.redAccent, size: 22),
            ),
          ]),
        ),

        // Note editor (expandable)
        if (_expanded)
          Container(
            decoration: BoxDecoration(
              color: AppTheme.softGrey,
              borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12)),
            ),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(children: [
              Icon(Icons.edit_note, size: 16, color: widget.color),
              const SizedBox(width: 8),
              Expanded(
                child: _NoteField(
                  initialValue: widget.item.note ?? '',
                  onSaved: (note) {
                    widget.provider.updateItemNote(
                        widget.item.id, note);
                    setState(() => _expanded = false);
                  },
                ),
              ),
            ]),
          ),
      ]),
    );
  }
}

// ── Note Field ─────────────────────────────────────────────────────────────────
class _NoteField extends StatefulWidget {
  final String initialValue;
  final ValueChanged<String> onSaved;
  const _NoteField(
      {required this.initialValue, required this.onSaved});

  @override
  State<_NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<_NoteField> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _ctrl,
      autofocus: true,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        hintText: 'e.g. "fresh only", "from market 2"…',
        hintStyle:
            const TextStyle(fontSize: 12, color: AppTheme.textGrey),
        filled: false,
        border: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        suffixIcon: TextButton(
          onPressed: () => widget.onSaved(_ctrl.text.trim()),
          child: const Text('Save',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.bold)),
        ),
      ),
      onSubmitted: widget.onSaved,
    );
  }
}

// ── Empty View ─────────────────────────────────────────────────────────────────
class _EmptyListView extends StatelessWidget {
  final Color color;
  const _EmptyListView({required this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('🛒', style: TextStyle(fontSize: 64)),
        const SizedBox(height: 16),
        const Text('Your list is empty',
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark)),
        const SizedBox(height: 8),
        const Text(
          'Tap "Add Items" to pick from the catalog',
          textAlign: TextAlign.center,
          style: TextStyle(
              color: AppTheme.textGrey, fontSize: 14, height: 1.5),
        ),
        const SizedBox(height: 28),
        ElevatedButton.icon(
          onPressed: () => Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const CatalogScreen())),
          icon: const Icon(Icons.add),
          label: const Text('Add Items'),
          style: ElevatedButton.styleFrom(
              backgroundColor: color,
              padding: const EdgeInsets.symmetric(
                  horizontal: 28, vertical: 14)),
        ),
      ]),
    );
  }
}

// ── Bottom Bar ─────────────────────────────────────────────────────────────────
class _BottomBar extends StatelessWidget {
  final ShoppingList list;
  final Color color;
  final VoidCallback onAddMore;
  final VoidCallback onShowPdfOptions;

  const _BottomBar({
    required this.list,
    required this.color,
    required this.onAddMore,
    required this.onShowPdfOptions,
  });

  @override
  Widget build(BuildContext context) {
    final generating =
        context.watch<ShoppingProvider>().isPdfGenerating;

    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, -4)),
        ],
      ),
      child: Row(children: [
        // Add More
        Expanded(
          child: OutlinedButton.icon(
            onPressed: generating ? null : onAddMore,
            icon: Icon(Icons.add, color: color, size: 18),
            label: Text('Add More',
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w600)),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: color),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Share / PDF — main CTA
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: (list.selectedItems.isEmpty || generating)
                ? null
                : onShowPdfOptions,
            icon: generating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.white))
                : const Icon(Icons.ios_share_outlined, size: 20),
            label: Text(
              generating ? 'Preparing…' : 'Share / Export PDF',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 14),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              disabledBackgroundColor: color.withOpacity(0.35),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ]),
    );
  }
}
