import 'package:flutter/material.dart';
import '../ui/theme/syndicate_theme.dart';

class DistrictSecurityReport {
  final String districtName;
  final int heatPercent;
  final int policePresenceLevel;
  final bool isBlackoutActive;

  const DistrictSecurityReport({
    required this.districtName,
    required this.heatPercent,
    required this.policePresenceLevel,
    required this.isBlackoutActive,
  });
}

class SafehouseRestTerminalWidget extends StatelessWidget {
  final int playerHeat;
  final List<DistrictSecurityReport> reports;
  final VoidCallback onRestRecover;
  final VoidCallback onAccessBlackMarket;

  const SafehouseRestTerminalWidget({
    super.key,
    required this.playerHeat,
    required this.reports,
    required this.onRestRecover,
    required this.onAccessBlackMarket,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: SyndicateColors.background,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Safehouse Terminal',
            style: SyndicateTheme.thaiStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: SyndicateColors.neonCyan,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          _buildHeatMeter(),
          const SizedBox(height: 24),
          Text(
            'District Security Reports',
            style: SyndicateTheme.thaiStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: SyndicateColors.neonAmber,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: reports.length,
              itemBuilder: (context, index) {
                return _buildReportCard(reports[index]);
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: onRestRecover,
                style: ElevatedButton.styleFrom(
                  backgroundColor: SyndicateColors.surfaceVariant,
                  foregroundColor: SyndicateColors.successEmerald,
                ),
                child: const Text('Rest & Recover'),
              ),
              ElevatedButton(
                onPressed: onAccessBlackMarket,
                style: ElevatedButton.styleFrom(
                  backgroundColor: SyndicateColors.surfaceVariant,
                  foregroundColor: SyndicateColors.neonCyan,
                ),
                child: const Text('Black Market'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeatMeter() {
    Color heatColor = SyndicateColors.successEmerald;
    if (playerHeat > 75) {
      heatColor = SyndicateColors.alertCrimson;
    } else if (playerHeat > 40) {
      heatColor = SyndicateColors.neonAmber;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Player Heat: $playerHeat%',
          style: SyndicateTheme.thaiStyle(
            fontSize: 16,
            color: heatColor,
          ),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: playerHeat / 100.0,
          backgroundColor: SyndicateColors.surfaceVariant,
          valueColor: AlwaysStoppedAnimation<Color>(heatColor),
          minHeight: 12,
        ),
      ],
    );
  }

  Widget _buildReportCard(DistrictSecurityReport report) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: SyndicateColors.surface,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: SyndicateColors.surfaceBorder, width: 1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  report.districtName,
                  style: SyndicateTheme.thaiStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (report.isBlackoutActive)
                  const Icon(Icons.flash_off, color: SyndicateColors.alertCrimson, size: 20),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Heat: ${report.heatPercent}% | Police Presence: Level ${report.policePresenceLevel}',
              style: SyndicateTheme.thaiStyle(
                fontSize: 14,
                color: SyndicateColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
