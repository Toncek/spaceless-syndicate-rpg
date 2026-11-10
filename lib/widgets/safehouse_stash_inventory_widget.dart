import 'package:flutter/material.dart';
import 'package:spaceless_syndicate_rpg/ui/theme/syndicate_theme.dart';

class StashItem {
  final String id;
  final String name;
  final String category;
  final String rarity;
  final int quantity;
  final bool isEquipped;
  final String iconPath;

  const StashItem({
    required this.id,
    required this.name,
    required this.category,
    required this.rarity,
    required this.quantity,
    required this.isEquipped,
    required this.iconPath,
  });

  StashItem copyWith({
    String? id,
    String? name,
    String? category,
    String? rarity,
    int? quantity,
    bool? isEquipped,
    String? iconPath,
  }) {
    return StashItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      rarity: rarity ?? this.rarity,
      quantity: quantity ?? this.quantity,
      isEquipped: isEquipped ?? this.isEquipped,
      iconPath: iconPath ?? this.iconPath,
    );
  }
}

class SafehouseStashInventoryWidget extends StatefulWidget {
  final List<StashItem> items;
  final int maxCapacity;
  final ValueChanged<StashItem> onToggleEquip;
  final ValueChanged<StashItem> onDropItem;

  const SafehouseStashInventoryWidget({
    super.key,
    required this.items,
    required this.maxCapacity,
    required this.onToggleEquip,
    required this.onDropItem,
  });

  @override
  State<SafehouseStashInventoryWidget> createState() =>
      _SafehouseStashInventoryWidgetState();
}

class _SafehouseStashInventoryWidgetState
    extends State<SafehouseStashInventoryWidget> {
  String _selectedCategory = 'All';
  StashItem? _selectedItem;

  final List<String> _categories = [
    'All',
    'Crypto',
    'Surveillance',
    'Weapons',
    'Disguises'
  ];

  @override
  Widget build(BuildContext context) {
    int totalQuantity =
        widget.items.fold(0, (sum, item) => sum + item.quantity);

    List<StashItem> filteredItems = _selectedCategory == 'All'
        ? widget.items
        : widget.items
            .where((item) => item.category == _selectedCategory)
            .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(totalQuantity),
        _buildFilterTabs(),
        Expanded(
          child: _buildGrid(filteredItems),
        ),
        if (_selectedItem != null) _buildActionPanel(),
      ],
    );
  }

  Widget _buildHeader(int totalQuantity) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(
        '$totalQuantity / ${widget.maxCapacity} Slots',
        style: SyndicateTheme.thaiStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: SyndicateColors.neonCyan,
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: _categories.map((category) {
          final isSelected = _selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedCategory = category;
                    _selectedItem = null;
                  });
                }
              },
              backgroundColor: SyndicateColors.surfaceVariant,
              selectedColor: SyndicateColors.neonAmber.withAlpha(50),
              labelStyle: SyndicateTheme.thaiStyle(
                color: isSelected
                    ? SyndicateColors.neonAmber
                    : SyndicateColors.textSecondary,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGrid(List<StashItem> items) {
    return GridView.builder(
      padding: const EdgeInsets.all(16.0),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 150,
        mainAxisSpacing: 16.0,
        crossAxisSpacing: 16.0,
        childAspectRatio: 0.8,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isSelected = _selectedItem?.id == item.id;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedItem = isSelected ? null : item;
            });
          },
          child: Card(
            color: isSelected
                ? SyndicateColors.surfaceVariant
                : SyndicateColors.surface,
            shape: RoundedRectangleBorder(
              side: BorderSide(
                color: isSelected
                    ? SyndicateColors.neonCyan
                    : SyndicateColors.surfaceBorder,
                width: isSelected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Stack(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Image.asset(
                          item.iconPath,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                            Icons.error_outline,
                            color: SyndicateColors.alertCrimson,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: Text(
                        item.name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SyndicateTheme.thaiStyle(
                          fontSize: 12,
                          color: SyndicateColors.textPrimary,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        'x${item.quantity}',
                        textAlign: TextAlign.center,
                        style: SyndicateTheme.thaiStyle(
                          fontSize: 10,
                          color: SyndicateColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                if (item.isEquipped)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: SyndicateColors.successEmerald,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 12,
                        color: Colors.black,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionPanel() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: const BoxDecoration(
        color: SyndicateColors.surfaceVariant,
        border: Border(
          top: BorderSide(color: SyndicateColors.surfaceBorder),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _selectedItem!.name,
            style: SyndicateTheme.thaiStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: SyndicateColors.neonCyan,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () {
                  widget.onToggleEquip(_selectedItem!);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: SyndicateColors.neonAmber,
                  foregroundColor: Colors.black,
                ),
                child: Text(
                  _selectedItem!.isEquipped ? 'Unequip' : 'Equip',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  // Inspect action (placeholder for test)
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: SyndicateColors.surface,
                  foregroundColor: SyndicateColors.textPrimary,
                ),
                child: const Text('Inspect'),
              ),
              ElevatedButton(
                onPressed: () {
                  widget.onDropItem(_selectedItem!);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: SyndicateColors.alertCrimson,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Drop'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
