// lib/widgets/add_item_dialog.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:image_picker/image_picker.dart';
import '../models/item.dart';
import '../models/shopping_provider.dart';
import '../theme/app_theme.dart';

// ─── Large icon library grouped by theme ──────────────────────────────────────
const Map<String, List<String>> _iconLibrary = {
  'Vegetables': ['🥬','🥕','🧅','🍅','🫑','🥔','🥒','🌽','🥦','🍆','🧄','🫚','🌶️','🥑','🌱','🌿','🍃','🪴'],
  'Fruits': ['🍋','🍌','🍊','🍎','🍇','🍓','🫐','🍒','🍑','🥭','🍍','🥥','🍐','🍈','🫒','🍏','🍄','🥝'],
  'Meat & Fish': ['🥩','🍗','🍖','🐟','🦐','🦀','🦑','🦞','🐙','🥓','🌭','🍣','🦪','🐠','🐡','🦈','🍱','🥚'],
  'Dairy': ['🥛','🧀','🧈','🍦','🍶','🫙','🍼','🥗','🍮','🧁','🎂','🍰','🥧','🍨','🍧','🍡','🫕','🍲'],
  'Grains & Bread': ['🍞','🥖','🥐','🥨','🥯','🧆','🧇','🥞','🧈','🍚','🍜','🍝','🫔','🥙','🌮','🌯','🧀','🫓'],
  'Condiments': ['🫙','🍯','🧂','🌶️','🥫','🧃','🫗','🫘','🥤','🍶','🫖','☕','🍵','🧋','🥃','🍺','🍻','🍷'],
  'Cooking': ['🔪','🍳','🥘','🫕','🍲','🥗','🫙','⚗️','🧪','🌡️','🔥','💧','🧊','🫙','🍴','🥄','🫙','🪣'],
  'Sweets': ['🍫','🍬','🍭','🍮','🍩','🍪','🎂','🍰','🧁','🍡','🍧','🍨','🍦','🥧','🍢','🍣','🍤','🫕'],
  'Drinks': ['☕','🍵','🧋','🥤','🍺','🍻','🍷','🥂','🍸','🍹','🧃','💧','🫗','🍼','🥛','🫖','🍶','🧊'],
  'Supplies': ['📦','🛍️','🧻','🧴','🧹','🧽','🫧','🪣','🧺','🚿','🪥','🫙','🔧','📋','🗑️','🧤','🧣','🪒'],
  'Misc': ['⭐','❤️','✅','🔴','🟡','🟢','🔵','🟣','🟠','⚫','⚪','🟤','💛','💚','💙','💜','🧡','🖤'],
};

class AddItemDialog extends StatefulWidget {
  const AddItemDialog({super.key});

  @override
  State<AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<AddItemDialog>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  ItemCategory _selectedCategory = ItemCategory.grocery;
  String _selectedUnit = 'kg';
  String _selectedEmoji = '🛒';
  String? _galleryImagePath;
  bool _useGallery = false;
  late TabController _tabController;
  String _iconSearch = '';

  static const _units = [
    'kg', 'g', 'litre', 'ml', 'pcs', 'dozen',
    'bunch', 'bottle', 'pack', 'roll', 'pair', 'box'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 300,
      maxHeight: 300,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() {
        _galleryImagePath = picked.path;
        _useGallery = true;
      });
    }
  }

  Future<void> _pickFromCamera() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 300,
      maxHeight: 300,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() {
        _galleryImagePath = picked.path;
        _useGallery = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ShoppingProvider>();
    final color = provider.currentList?.type.name == 'rb'
        ? AppTheme.rbColor
        : AppTheme.sbColor;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 16, 14),
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add_circle_outline, color: Colors.white, size: 22),
                  const SizedBox(width: 8),
                  const Text(
                    'Add Custom Item',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: Colors.white70, size: 22),
                  ),
                ],
              ),
            ),

            // ── Scrollable body
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Icon picker tabs
                      _sectionLabel('Item Icon'),
                      const SizedBox(height: 8),

                      // Tab bar: Emoji vs Photo
                      Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.softGrey,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          indicator: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          labelColor: Colors.white,
                          unselectedLabelColor: AppTheme.textGrey,
                          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          tabs: const [
                            Tab(text: '😊  Emoji Icons'),
                            Tab(text: '📷  Photo'),
                          ],
                          onTap: (i) => setState(() => _useGallery = i == 1),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Tab content
                      SizedBox(
                        height: 260,
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            // ─── TAB 1: Emoji Icon Library
                            _EmojiLibraryPicker(
                              selected: _selectedEmoji,
                              color: color,
                              onSelect: (e) => setState(() {
                                _selectedEmoji = e;
                                _useGallery = false;
                              }),
                            ),

                            // ─── TAB 2: Gallery / Camera
                            _PhotoPicker(
                              imagePath: _galleryImagePath,
                              color: color,
                              onGallery: _pickFromGallery,
                              onCamera: _pickFromCamera,
                              onClear: () => setState(() {
                                _galleryImagePath = null;
                                _useGallery = false;
                                _tabController.animateTo(0);
                              }),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Item name
                      TextFormField(
                        controller: _nameCtrl,
                        autofocus: false,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Item Name *',
                          hintText: 'e.g. Baby Corn, Truffle Butter…',
                          prefixIcon: Icon(Icons.label_outline),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Please enter a name' : null,
                      ),
                      const SizedBox(height: 12),

                      // ── Category + Unit in one row
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: DropdownButtonFormField<ItemCategory>(
                              value: _selectedCategory,
                              decoration: const InputDecoration(
                                labelText: 'Category',
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                              isExpanded: true,
                              items: ItemCategory.values.map((cat) {
                                return DropdownMenuItem(
                                  value: cat,
                                  child: Text(
                                    '${cat.emoji} ${cat.displayName}',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedCategory = val);
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<String>(
                              value: _selectedUnit,
                              decoration: const InputDecoration(
                                labelText: 'Unit',
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                              items: _units
                                  .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedUnit = val);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // ── Submit button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _submit(context, provider),
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text(
                            'Add to Catalog',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: color,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: AppTheme.textGrey,
          letterSpacing: 0.5,
        ),
      );

  void _submit(BuildContext context, ShoppingProvider provider) {
    if (!_formKey.currentState!.validate()) return;

    final newItem = ShoppingItem(
      id: const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      category: _selectedCategory,
      imageEmoji: _selectedEmoji,
      imagePath: _useGallery ? _galleryImagePath : null,
      unit: _selectedUnit,
      isCustom: true,
    );

    provider.addCustomItem(newItem);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅  ${_nameCtrl.text.trim()} added to catalog!'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.green.shade700,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

// ─── Emoji Library Picker ──────────────────────────────────────────────────────

class _EmojiLibraryPicker extends StatefulWidget {
  final String selected;
  final Color color;
  final ValueChanged<String> onSelect;

  const _EmojiLibraryPicker({
    required this.selected,
    required this.color,
    required this.onSelect,
  });

  @override
  State<_EmojiLibraryPicker> createState() => _EmojiLibraryPickerState();
}

class _EmojiLibraryPickerState extends State<_EmojiLibraryPicker> {
  String _search = '';
  String _activeGroup = 'Vegetables';

  List<String> get _filteredEmojis {
    if (_search.isEmpty) return _iconLibrary[_activeGroup] ?? [];
    return _iconLibrary.values.expand((e) => e).where((e) => e.contains(_search)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search bar
        SizedBox(
          height: 36,
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: InputDecoration(
              hintText: 'Search emoji…',
              hintStyle: const TextStyle(fontSize: 12),
              prefixIcon: const Icon(Icons.search, size: 16),
              contentPadding: EdgeInsets.zero,
              fillColor: AppTheme.softGrey,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
            style: const TextStyle(fontSize: 13),
          ),
        ),
        const SizedBox(height: 8),

        // Group tabs (only when not searching)
        if (_search.isEmpty)
          SizedBox(
            height: 28,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: _iconLibrary.keys.map((group) {
                final isActive = group == _activeGroup;
                return GestureDetector(
                  onTap: () => setState(() => _activeGroup = group),
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isActive ? widget.color : AppTheme.softGrey,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      group,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isActive ? Colors.white : AppTheme.textGrey,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        const SizedBox(height: 8),

        // Emoji grid
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: _filteredEmojis.length,
            itemBuilder: (_, i) {
              final emoji = _filteredEmojis[i];
              final isSelected = widget.selected == emoji;
              return GestureDetector(
                onTap: () => widget.onSelect(emoji),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? widget.color.withOpacity(0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: isSelected
                        ? Border.all(color: widget.color, width: 2)
                        : null,
                  ),
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 22)),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─── Photo Picker ─────────────────────────────────────────────────────────────

class _PhotoPicker extends StatelessWidget {
  final String? imagePath;
  final Color color;
  final VoidCallback onGallery;
  final VoidCallback onCamera;
  final VoidCallback onClear;

  const _PhotoPicker({
    required this.imagePath,
    required this.color,
    required this.onGallery,
    required this.onCamera,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Preview or placeholder
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: AppTheme.softGrey,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.3), width: 2),
          ),
          child: imagePath != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.file(File(imagePath!), fit: BoxFit.cover),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.image_outlined, size: 36, color: color.withOpacity(0.4)),
                    const SizedBox(height: 4),
                    Text(
                      'No photo',
                      style: TextStyle(fontSize: 11, color: color.withOpacity(0.5)),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 20),

        // Action buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PhotoButton(
              icon: Icons.photo_library_outlined,
              label: 'Gallery',
              color: color,
              onTap: onGallery,
            ),
            const SizedBox(width: 16),
            _PhotoButton(
              icon: Icons.camera_alt_outlined,
              label: 'Camera',
              color: color,
              onTap: onCamera,
            ),
            if (imagePath != null) ...[
              const SizedBox(width: 16),
              _PhotoButton(
                icon: Icons.close,
                label: 'Remove',
                color: Colors.redAccent,
                onTap: onClear,
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Choose a photo from your gallery\nor take a new one with camera',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppTheme.textGrey),
        ),
      ],
    );
  }
}

class _PhotoButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _PhotoButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
