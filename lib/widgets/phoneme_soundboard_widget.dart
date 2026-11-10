import 'package:flutter/material.dart';
import 'package:spaceless_syndicate_rpg/ui/theme/syndicate_theme.dart';

enum ConsonantClass { high, mid, low }

class PhonemeItem {
  final String symbol;
  final String ipa;
  final String romanization;
  final String audioAssetPath;
  final ConsonantClass classGroup;

  const PhonemeItem({
    required this.symbol,
    required this.ipa,
    required this.romanization,
    required this.audioAssetPath,
    required this.classGroup,
  });
}

class PhonemeSoundboardWidget extends StatefulWidget {
  final List<PhonemeItem> items;
  final ValueChanged<PhonemeItem> onPlayPhoneme;

  const PhonemeSoundboardWidget({
    super.key,
    required this.items,
    required this.onPlayPhoneme,
  });

  @override
  State<PhonemeSoundboardWidget> createState() => _PhonemeSoundboardWidgetState();
}

class _PhonemeSoundboardWidgetState extends State<PhonemeSoundboardWidget> {
  ConsonantClass? _selectedFilter;

  @override
  Widget build(BuildContext context) {
    final filteredItems = _selectedFilter == null
        ? widget.items
        : widget.items.where((item) => item.classGroup == _selectedFilter).toList();

    return Column(
      children: [
        _buildFilterBar(),
        const SizedBox(height: 16),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: filteredItems.length,
            itemBuilder: (context, index) {
              final item = filteredItems[index];
              return _PhonemeGridItem(
                key: ValueKey(item.symbol),
                item: item,
                onTap: () => widget.onPlayPhoneme(item),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        _buildFilterChip('All', null),
        _buildFilterChip('High', ConsonantClass.high),
        _buildFilterChip('Mid', ConsonantClass.mid),
        _buildFilterChip('Low', ConsonantClass.low),
      ],
    );
  }

  Widget _buildFilterChip(String label, ConsonantClass? filter) {
    final isSelected = _selectedFilter == filter;
    final color = _getColorForClass(filter);

    return ActionChip(
      label: Text(label),
      backgroundColor: isSelected ? color.withAlpha((255 * 0.2).toInt()) : SyndicateColors.surface,
      side: BorderSide(
        color: isSelected ? color : SyndicateColors.surfaceBorder,
        width: isSelected ? 2 : 1,
      ),
      labelStyle: SyndicateTheme.thaiStyle(
        color: isSelected ? color : SyndicateColors.textSecondary,
      ),
      onPressed: () {
        setState(() {
          _selectedFilter = filter;
        });
      },
    );
  }

  Color _getColorForClass(ConsonantClass? classGroup) {
    switch (classGroup) {
      case ConsonantClass.high:
        return SyndicateColors.aksonSuung;
      case ConsonantClass.mid:
        return SyndicateColors.aksonKlaang;
      case ConsonantClass.low:
        return SyndicateColors.aksonTam;
      default:
        return SyndicateColors.neonCyan;
    }
  }
}

class _PhonemeGridItem extends StatefulWidget {
  final PhonemeItem item;
  final VoidCallback onTap;

  const _PhonemeGridItem({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  State<_PhonemeGridItem> createState() => _PhonemeGridItemState();
}

class _PhonemeGridItemState extends State<_PhonemeGridItem> with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  void _handleTap() {
    widget.onTap();
    _glowController.forward(from: 0.0).then((_) {
      if (!mounted) return;
      _glowController.reverse();
    });
  }

  Color _getColorForClass(ConsonantClass classGroup) {
    switch (classGroup) {
      case ConsonantClass.high:
        return SyndicateColors.aksonSuung;
      case ConsonantClass.mid:
        return SyndicateColors.aksonKlaang;
      case ConsonantClass.low:
        return SyndicateColors.aksonTam;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColorForClass(widget.item.classGroup);

    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _glowAnimation,
        builder: (context, child) {
          final glowOpacity = _glowAnimation.value;
          return Container(
            decoration: BoxDecoration(
              color: SyndicateColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: color.withAlpha((255 * (0.3 + 0.7 * glowOpacity)).toInt()),
                width: 1 + 2 * glowOpacity,
              ),
              boxShadow: [
                if (glowOpacity > 0)
                  BoxShadow(
                    color: color.withAlpha((255 * (0.4 * glowOpacity)).toInt()),
                    blurRadius: 10 * glowOpacity,
                    spreadRadius: 2 * glowOpacity,
                  ),
              ],
            ),
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.item.symbol,
                  style: SyndicateTheme.thaiStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: SyndicateColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                FittedBox(
                  child: Text(
                    '/${widget.item.ipa}/',
                    style: SyndicateTheme.thaiStyle(
                      fontSize: 14,
                      color: SyndicateColors.neonCyan,
                    ),
                  ),
                ),
                FittedBox(
                  child: Text(
                    widget.item.romanization,
                    style: SyndicateTheme.thaiStyle(
                      fontSize: 12,
                      color: SyndicateColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
