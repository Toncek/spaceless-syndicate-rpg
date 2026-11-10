import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../ui/theme/syndicate_theme.dart';

class AgentIdentityCard extends StatefulWidget {
  final String codename;
  final String rankTier;
  final String avatarAsset;
  final String factionAffiliation;
  final String signature;
  final int streakBadge;
  final Map<String, String> stats;

  const AgentIdentityCard({
    super.key,
    required this.codename,
    required this.rankTier,
    required this.avatarAsset,
    required this.factionAffiliation,
    required this.signature,
    required this.streakBadge,
    required this.stats,
  });

  @override
  State<AgentIdentityCard> createState() => _AgentIdentityCardState();
}

class _AgentIdentityCardState extends State<AgentIdentityCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isFlipped = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
      lowerBound: 0.0,
      upperBound: 1.0,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    if (!mounted) return;
    if (_isFlipped) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
    _isFlipped = !_isFlipped;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleFlip,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final angle = _animation.value * math.pi;
          final isBackVisible = angle >= math.pi / 2;

          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            alignment: Alignment.center,
            child: isBackVisible
                ? Transform(
                    transform: Matrix4.identity()..rotateY(math.pi),
                    alignment: Alignment.center,
                    child: _buildBack(),
                  )
                : _buildFront(),
          );
        },
      ),
    );
  }

  Widget _buildFront() {
    return Card(
      color: SyndicateColors.surface,
      elevation: 4,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: SyndicateColors.neonCyan, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        width: 300,
        height: 450,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.factionAffiliation.toUpperCase(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: SyndicateColors.neonCyan,
                          fontWeight: FontWeight.bold,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: SyndicateColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: SyndicateColors.neonAmber),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department,
                        color: SyndicateColors.neonAmber,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.streakBadge}',
                        style: const TextStyle(
                          color: SyndicateColors.neonAmber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: SyndicateColors.neonCyan, width: 3),
              ),
              clipBehavior: Clip.hardEdge,
              child: Image.asset(
                widget.avatarAsset,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.person,
                  size: 64,
                  color: SyndicateColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.codename,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: SyndicateColors.textPrimary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.rankTier.toUpperCase(),
              style: const TextStyle(
                color: SyndicateColors.neonAmber,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const Spacer(),
            Text(
              widget.signature,
              style: SyndicateTheme.thaiStyle(
                fontSize: 24,
                color: SyndicateColors.neonCyan,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBack() {
    return Card(
      color: SyndicateColors.surfaceVariant,
      elevation: 4,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: SyndicateColors.neonAmber, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        width: 300,
        height: 450,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AGENT STATS',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: SyndicateColors.neonAmber,
                  ),
            ),
            const Divider(color: SyndicateColors.neonAmber),
            const SizedBox(height: 16),
            ...widget.stats.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry.key,
                      style: const TextStyle(
                        color: SyndicateColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      entry.value,
                      style: const TextStyle(
                        color: SyndicateColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
