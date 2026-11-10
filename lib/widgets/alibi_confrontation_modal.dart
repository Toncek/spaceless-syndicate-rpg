import 'package:flutter/material.dart';
import '../ui/theme/syndicate_theme.dart';

class SuspectStatement {
  final String id;
  final String text;
  final String contradictoryEvidenceId;

  const SuspectStatement({
    required this.id,
    required this.text,
    required this.contradictoryEvidenceId,
  });
}

class EvidenceChoice {
  final String id;
  final String name;
  final String description;

  const EvidenceChoice({
    required this.id,
    required this.name,
    required this.description,
  });
}

class AlibiConfrontationModal extends StatefulWidget {
  final String suspectName;
  final List<SuspectStatement> statements;
  final List<EvidenceChoice> availableEvidence;
  final void Function(bool isSuccess, String statementId, String evidenceId)
      onConfrontationResult;

  const AlibiConfrontationModal({
    super.key,
    required this.suspectName,
    required this.statements,
    required this.availableEvidence,
    required this.onConfrontationResult,
  });

  @override
  State<AlibiConfrontationModal> createState() =>
      _AlibiConfrontationModalState();
}

class _AlibiConfrontationModalState extends State<AlibiConfrontationModal> {
  SuspectStatement? _selectedStatement;
  EvidenceChoice? _selectedEvidence;

  void _onPresentContradiction() {
    if (_selectedStatement != null && _selectedEvidence != null) {
      final isSuccess =
          _selectedStatement!.contradictoryEvidenceId == _selectedEvidence!.id;
      widget.onConfrontationResult(
          isSuccess, _selectedStatement!.id, _selectedEvidence!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: SyndicateColors.surface,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: SyndicateColors.neonCyan, width: 1.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Confronting ${widget.suspectName}',
              style: SyndicateTheme.thaiStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: SyndicateColors.neonCyan,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Select Statement:',
              style: SyndicateTheme.thaiStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: SyndicateColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: widget.statements.map((statement) {
                    final isSelected = _selectedStatement?.id == statement.id;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedStatement = statement;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? SyndicateColors.surfaceVariant
                              : SyndicateColors.surface,
                          border: Border.all(
                            color: isSelected
                                ? SyndicateColors.neonAmber
                                : SyndicateColors.surfaceBorder,
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          statement.text,
                          style: SyndicateTheme.thaiStyle(
                            color: isSelected
                                ? SyndicateColors.neonAmber
                                : SyndicateColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Select Evidence:',
              style: SyndicateTheme.thaiStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: SyndicateColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: widget.availableEvidence.map((evidence) {
                    final isSelected = _selectedEvidence?.id == evidence.id;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedEvidence = evidence;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? SyndicateColors.surfaceVariant
                              : SyndicateColors.surface,
                          border: Border.all(
                            color: isSelected
                                ? SyndicateColors.neonCyan
                                : SyndicateColors.surfaceBorder,
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              evidence.name,
                              style: SyndicateTheme.thaiStyle(
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? SyndicateColors.neonCyan
                                    : SyndicateColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              evidence.description,
                              style: SyndicateTheme.thaiStyle(
                                fontSize: 14,
                                color: SyndicateColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed:
                  (_selectedStatement != null && _selectedEvidence != null)
                      ? _onPresentContradiction
                      : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: SyndicateColors.alertCrimson,
                foregroundColor: SyndicateColors.textPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                disabledBackgroundColor: SyndicateColors.surfaceBorder,
                disabledForegroundColor: SyndicateColors.textMuted,
              ),
              child: Text(
                'Present Contradiction',
                style: SyndicateTheme.thaiStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
