// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shopping_provider.dart';
import '../models/shopping_list.dart';
import '../theme/app_theme.dart';
import 'catalog_screen.dart';
import 'list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();

    return Scaffold(
      backgroundColor: AppTheme.warmWhite,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppTheme.primaryRed,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.primaryRed, AppTheme.darkRed],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text('🍽️', style: TextStyle(fontSize: 28)),
                            ),
                            const SizedBox(width: 14),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'BELLA CIAO',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 3,
                                  ),
                                ),
                                Text(
                                  'Shopping Manager',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Create New List',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Choose list type to get started',
                    style: TextStyle(color: AppTheme.textGrey, fontSize: 14),
                  ),
                  const SizedBox(height: 16),

                  // List Type Cards
                  Row(
                    children: [
                      Expanded(
                        child: _ListTypeCard(
                          type: ListType.rb,
                          color: AppTheme.rbColor,
                          icon: '🍴',
                          subtitle: 'Food & Ingredients',
                          onTap: () => _startNewList(context, ListType.rb),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ListTypeCard(
                          type: ListType.sb,
                          color: AppTheme.sbColor,
                          icon: '📦',
                          subtitle: 'Supplies & Stuff',
                          onTap: () => _startNewList(context, ListType.sb),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Current List Preview
                  if (provider.currentList != null) ...[
                    _CurrentListBanner(
                      list: provider.currentList!,
                      onContinue: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ListScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Quick stats
                  if (provider.currentList != null && provider.currentList!.selectedItems.isNotEmpty)
                    _QuickStats(list: provider.currentList!),

                  const SizedBox(height: 24),

                  // History
                  if (provider.listHistory.isNotEmpty) ...[
                    const Text(
                      'Recent Lists',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...provider.listHistory.take(5).map(
                      (list) => _HistoryCard(list: list),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _startNewList(BuildContext context, ListType type) {
    showDialog(
      context: context,
      builder: (ctx) => _NewListDialog(type: type),
    );
  }
}

class _ListTypeCard extends StatelessWidget {
  final ListType type;
  final Color color;
  final String icon;
  final String subtitle;
  final VoidCallback onTap;

  const _ListTypeCard({
    required this.type,
    required this.color,
    required this.icon,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, color.withOpacity(0.75)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(icon, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 10),
            Text(
              type.displayName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
            Text(
              type.fullName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withOpacity(0.75),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrentListBanner extends StatelessWidget {
  final ShoppingList list;
  final VoidCallback onContinue;

  const _CurrentListBanner({required this.list, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final color = list.type == ListType.rb ? AppTheme.rbColor : AppTheme.sbColor;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              list.type.displayName,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  list.title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontSize: 15,
                  ),
                ),
                Text(
                  '${list.selectedItems.length} items selected',
                  style: const TextStyle(color: AppTheme.textGrey, fontSize: 12),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: onContinue,
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              minimumSize: Size.zero,
            ),
            child: const Text('Open', style: TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class _QuickStats extends StatelessWidget {
  final ShoppingList list;

  const _QuickStats({required this.list});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatChip(
          label: 'Items',
          value: '${list.selectedItems.length}',
          color: AppTheme.primaryRed,
        ),
        const SizedBox(width: 8),
        _StatChip(
          label: 'Categories',
          value: '${list.usedCategories.length}',
          color: Colors.orange,
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(fontSize: 13, color: color.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final ShoppingList list;

  const _HistoryCard({required this.list});

  @override
  Widget build(BuildContext context) {
    final color = list.type == ListType.rb ? AppTheme.rbColor : AppTheme.sbColor;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              list.type.displayName,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              list.title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          Text(
            '${list.selectedItems.length} items',
            style: const TextStyle(color: AppTheme.textGrey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _NewListDialog extends StatefulWidget {
  final ListType type;
  const _NewListDialog({required this.type});

  @override
  State<_NewListDialog> createState() => _NewListDialogState();
}

class _NewListDialogState extends State<_NewListDialog> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _controller.text = '${widget.type.fullName} – ${now.day}/${now.month}/${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.type == ListType.rb ? AppTheme.rbColor : AppTheme.sbColor;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        'New ${widget.type.displayName} List',
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.type.description,
            style: const TextStyle(color: AppTheme.textGrey, fontSize: 13),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: 'List Title',
              hintText: 'e.g. Weekly Grocery',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_controller.text.trim().isNotEmpty) {
              context.read<ShoppingProvider>().createNewList(
                widget.type,
                _controller.text.trim(),
              );
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CatalogScreen()),
              );
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: color),
          child: const Text('Start'),
        ),
      ],
    );
  }
}
