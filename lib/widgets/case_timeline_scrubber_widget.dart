import 'package:flutter/material.dart';
import '../ui/theme/syndicate_theme.dart';

class TimelineEventEntry {
  final String id;
  final String title;
  final String timestampFormatted;
  final String description;
  final bool isEvidenceDiscovered;
  final bool isContradiction;

  const TimelineEventEntry({
    required this.id,
    required this.title,
    required this.timestampFormatted,
    required this.description,
    this.isEvidenceDiscovered = false,
    this.isContradiction = false,
  });
}

class CaseTimelineScrubberWidget extends StatelessWidget {
  final List<TimelineEventEntry> events;
  final int selectedIndex;
  final ValueChanged<int> onSelectEvent;

  const CaseTimelineScrubberWidget({
    super.key,
    required this.events,
    required this.selectedIndex,
    required this.onSelectEvent,
  });

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const SizedBox.shrink();
    }
    
    // Ensure selectedIndex is within bounds to prevent errors
    final safeIndex = selectedIndex.clamp(0, events.length - 1);
    final selectedEvent = events[safeIndex];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Horizontal Scrubber Bar
        SizedBox(
          height: 120, // Increased height to prevent RenderFlex overflow
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              final isSelected = index == safeIndex;

              Color iconColor = SyndicateColors.textSecondary;
              IconData iconData = Icons.radio_button_unchecked;

              if (event.isContradiction) {
                iconColor = SyndicateColors.alertCrimson;
                iconData = Icons.warning_amber_rounded;
              } else if (event.isEvidenceDiscovered) {
                iconColor = SyndicateColors.successEmerald;
                iconData = Icons.check_circle_outline;
              }
              
              if (isSelected) {
                iconData = Icons.radio_button_checked;
                if (!event.isContradiction && !event.isEvidenceDiscovered) {
                   iconColor = SyndicateColors.neonCyan;
                }
              }

              return GestureDetector(
                onTap: () => onSelectEvent(index),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 120,
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        event.timestampFormatted,
                        style: TextStyle(
                          color: isSelected ? SyndicateColors.neonCyan : SyndicateColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Icon(
                        iconData,
                        color: iconColor,
                        size: isSelected ? 32 : 24,
                      ),
                      const SizedBox(height: 8),
                      // Connector line could go here for a richer UI
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        // Selected Event Detail Card
        Card(
          color: SyndicateColors.surface,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: selectedEvent.isContradiction 
                  ? SyndicateColors.alertCrimson 
                  : (selectedEvent.isEvidenceDiscovered ? SyndicateColors.successEmerald : SyndicateColors.surfaceBorder),
              width: selectedEvent.isContradiction ? 2.0 : 1.0,
            ),
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        selectedEvent.title,
                        style: SyndicateTheme.thaiStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: SyndicateColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      selectedEvent.timestampFormatted,
                      style: SyndicateTheme.thaiStyle(
                        fontSize: 14,
                        color: SyndicateColors.neonAmber,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  selectedEvent.description,
                  style: SyndicateTheme.thaiStyle(
                    fontSize: 16,
                    color: SyndicateColors.textSecondary,
                  ),
                ),
                if (selectedEvent.isContradiction) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.warning, color: SyndicateColors.alertCrimson, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'CONTRADICTION DETECTED',
                          style: TextStyle(
                            color: SyndicateColors.alertCrimson,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
