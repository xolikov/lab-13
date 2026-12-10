import 'package:flutter/material.dart';

typedef Product = ({String name, String note});

/// T14: shopping list with AnimatedList.
class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _text = TextEditingController();
  final _items = <Product>[
    (name: 'Milk', note: '2 litres'),
    (name: 'Bread', note: 'whole wheat'),
    (name: 'Rice', note: '1 kg'),
  ];
  static const _duration = Duration(milliseconds: 300);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _add() {
    final name = _text.text.trim();
    if (name.isEmpty) return;
    setState(() => _items.insert(0, (name: name, note: 'just added')));
    _listKey.currentState!.insertItem(0, duration: _duration);
    _text.clear();
  }

  void _remove(int index) {
    final removed = _items.removeAt(index);
    _listKey.currentState!.removeItem(
      index,
      (context, animation) => _removedTile(removed, animation),
      duration: _duration,
    );
    setState(() {});
  }

  Future<void> _clearAll() async {
    while (_items.isNotEmpty && mounted) {
      _remove(0);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
  }

  Widget _tile(Product p, {VoidCallback? onRemove}) => ListTile(
        leading: const Icon(Icons.radio_button_unchecked),
        title: Text(p.name),
        subtitle: Text(p.note),
        trailing: onRemove == null ? null : IconButton(icon: const Icon(Icons.close), onPressed: onRemove),
      );

  // Removal: fades and shrinks, still showing its own name.
  Widget _removedTile(Product p, Animation<double> animation) => SizeTransition(
        sizeFactor: animation,
        child: FadeTransition(opacity: animation, child: _tile(p)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [TextButton(onPressed: _clearAll, child: const Text('Clear all'))],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: AnimatedList(
              key: _listKey,
              initialItemCount: _items.length,
              itemBuilder: (context, index, animation) {
                final p = _items[index];
                // New items slide in from the right.
                return SlideTransition(
                  position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(animation),
                  child: _tile(p, onRemove: () => _remove(_items.indexOf(p))),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(_items.isEmpty ? 'Your list is empty' : '${_items.length} items'),
          ),
        ],
      ),
    );
  }
}
