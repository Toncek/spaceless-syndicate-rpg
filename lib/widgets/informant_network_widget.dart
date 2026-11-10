import 'package:flutter/material.dart';
import '../ui/theme/syndicate_theme.dart';

class InformantContact {
  final String id;
  final String alias;
  final String district;
  final double trustPercent; // 0.0 to 1.0
  final int bribeCostCredits;
  final bool isUnlocked;
  final String intelSnippet;

  const InformantContact({
    required this.id,
    required this.alias,
    required this.district,
    required this.trustPercent,
    required this.bribeCostCredits,
    required this.isUnlocked,
    required this.intelSnippet,
  });
}

class InformantNetworkWidget extends StatelessWidget {
  final List<InformantContact> informants;
  final int playerCredits;
  final ValueChanged<InformantContact> onBribeInformant;
  final ValueChanged<InformantContact> onRequestIntel;

  const InformantNetworkWidget({
    super.key,
    required this.informants,
    required this.playerCredits,
    required this.onBribeInformant,
    required this.onRequestIntel,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: informants.map((contact) {
            final canBribe = playerCredits >= contact.bribeCostCredits && !contact.isUnlocked;

            return Card(
              margin: const EdgeInsets.only(bottom: 16.0),
              color: SyndicateColors.surface,
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: SyndicateColors.surfaceBorder, width: 1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            contact.alias,
                            style: SyndicateTheme.thaiStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: SyndicateColors.neonCyan,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: SyndicateColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: SyndicateColors.surfaceBorder),
                          ),
                          child: Text(
                            contact.district,
                            style: SyndicateTheme.thaiStyle(
                              fontSize: 12,
                              color: SyndicateColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'TRUST LEVEL',
                      style: SyndicateTheme.thaiStyle(
                        fontSize: 12,
                        color: SyndicateColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: contact.trustPercent,
                      backgroundColor: SyndicateColors.surfaceVariant,
                      color: contact.isUnlocked ? SyndicateColors.successEmerald : SyndicateColors.neonAmber,
                      minHeight: 8,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (!contact.isUnlocked)
                          ElevatedButton(
                            onPressed: canBribe ? () => onBribeInformant(contact) : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: SyndicateColors.neonAmber,
                              foregroundColor: Colors.black,
                              disabledBackgroundColor: SyndicateColors.surfaceVariant,
                              disabledForegroundColor: SyndicateColors.textMuted,
                            ),
                            child: Text('Bribe (${contact.bribeCostCredits} CR)'),
                          )
                        else
                          ElevatedButton(
                            onPressed: () => onRequestIntel(contact),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: SyndicateColors.neonCyan,
                              foregroundColor: Colors.black,
                            ),
                            child: const Text('Request Intel'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
