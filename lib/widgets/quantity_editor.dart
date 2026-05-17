// lib/widgets/quantity_editor.dart

import 'package:flutter/material.dart';
import '../models/item.dart';
import '../theme/app_theme.dart';

class QuantityEditor extends StatelessWidget {
  final ShoppingItem item;
  final Color color;
  final ValueChanged<double> onChanged;

  const QuantityEditor({
    super.key,
    required this.item,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decrement
          _ControlButton(
            icon: Icons.remove,
            color: color,
            onTap: () {
              final step = _step(item.unit);
              final newVal = (item.quantity - step).clamp(step, 9999.0);
              onChanged(double.parse(newVal.toStringAsFixed(2)));
            },
          ),

          // Quantity display — tap to edit manually
          GestureDetector(
            onTap: () => _showEditDialog(context),
            child: Container(
              constraints: const BoxConstraints(minWidth: 44),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _fmt(item.quantity),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    item.unit,
                    style: TextStyle(
                      fontSize: 9,
                      color: color.withOpacity(0.7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          // Increment
          _ControlButton(
            icon: Icons.add,
            color: color,
            onTap: () {
              final step = _step(item.unit);
              final newVal = (item.quantity + step).clamp(0.0, 9999.0);
              onChanged(double.parse(newVal.toStringAsFixed(2)));
            },
          ),
        ],
      ),
    );
  }

  double _step(String unit) {
    switch (unit.toLowerCase()) {
      case 'kg':
      case 'litre':
        return 0.5;
      case 'g':
        return 100;
      default:
        return 1;
    }
  }

  String _fmt(double qty) {
    if (qty == qty.toInt()) return qty.toInt().toString();
    return qty.toStringAsFixed(1);
  }

  void _showEditDialog(BuildContext context) {
    final ctrl = TextEditingController(text: _fmt(item.quantity));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Set Quantity – ${item.name}',
          style: const TextStyle(fontSize: 16),
        ),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: InputDecoration(
            suffix: Text(item.unit),
            labelText: 'Quantity',
          ),
          onSubmitted: (_) => _save(ctx, ctrl.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _save(ctx, ctrl.text),
            style: ElevatedButton.styleFrom(backgroundColor: color),
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }

  void _save(BuildContext context, String text) {
    final val = double.tryParse(text.trim());
    if (val != null && val > 0) {
      onChanged(val);
    }
    Navigator.pop(context);
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ControlButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}
