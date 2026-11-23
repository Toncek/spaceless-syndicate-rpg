import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/models/story_schema_v2.dart';
import '../../../data/models/story_state_models.dart';
import '../../../services/story_engine.dart';
import '../../theme/syndicate_theme.dart';

/// Renders a sequence of data-driven [StoryBeat] items with speaker identity,
/// English/Slovak localization, Thai text (`GoogleFonts.sarabun(height: 1.8)`),
/// optional TTS trigger, and progressive staged hints (never forced hover translations).
class NarrativeBeatPanel extends StatefulWidget {
  final String sectionTitle;
  final List<StoryBeat> beats;
  final String lang;
  final ValueChanged<String>? onPlayThaiTts;
  final ValueChanged<String>? onHintRequested;

  const NarrativeBeatPanel({
    super.key,
    required this.sectionTitle,
    required this.beats,
    this.lang = 'en',
    this.onPlayThaiTts,
    this.onHintRequested,
  });

  @override
  State<NarrativeBeatPanel> createState() => _NarrativeBeatPanelState();
}

class _NarrativeBeatPanelState extends State<NarrativeBeatPanel> {
  final Map<String, int> _revealedHintsByBeat = {};

  void _revealNextHint(StoryBeat beat) {
    final total = beat.stagedHints.length;
    if (total == 0) return;
    final current = _revealedHintsByBeat[beat.id] ?? 0;
    if (current < total) {
      setState(() {
        _revealedHintsByBeat[beat.id] = current + 1;
      });
      widget.onHintRequested?.call(beat.id);
    }
  }

  Color _speakerColor(String speakerId) {
    final normalized = speakerId.toLowerCase();
    if (normalized.contains('vanya') || normalized.contains('cryptographer')) {
      return SyndicateColors.neonCyan;
    }
    if (normalized.contains('chai') || normalized.contains('fixer')) {
      return SyndicateColors.neonAmber;
    }
    if (normalized.contains('noi') || normalized.contains('phonetic')) {
      return SyndicateColors.successEmerald;
    }
    if (normalized.contains('panida') || normalized.contains('judge')) {
      return const Color(0xFFA78BFA);
    }
    return SyndicateColors.textSecondary;
  }

  String? _speakerRoleBadge(String speakerId) {
    final normalized = speakerId.toLowerCase();
    if (normalized.contains('vanya') || normalized.contains('cryptographer')) {
      return 'CRYPTOGRAPHER';
    }
    if (normalized.contains('chai') || normalized.contains('fixer')) {
      return 'STREET_FIXER';
    }
    if (normalized.contains('noi') || normalized.contains('phonetic')) {
      return 'PHONETIC_ANALYST';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.beats.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SyndicateColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: SyndicateColors.surfaceBorder,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.record_voice_over_outlined,
                color: SyndicateColors.neonCyan,
                size: 15,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.sectionTitle,
                  style: GoogleFonts.orbitron(
                    color: SyndicateColors.neonCyan,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...widget.beats.map((beat) => _buildBeatItem(beat)),
        ],
      ),
    );
  }

  Widget _buildBeatItem(StoryBeat beat) {
    final speakerLabel = beat.speakerLabel.forLang(widget.lang).trim();
    final bodyText = beat.text.forLang(widget.lang).trim();
    final speakerColor = _speakerColor(beat.speakerId);
    final roleBadge = _speakerRoleBadge(beat.speakerId);
    final revealedHints = _revealedHintsByBeat[beat.id] ?? 0;

    return Container(
      key: ValueKey('story_beat_${beat.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: SyndicateColors.background.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(color: speakerColor, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (speakerLabel.isNotEmpty || beat.speakerId.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    speakerLabel.isNotEmpty
                        ? speakerLabel.toUpperCase()
                        : beat.speakerId.toUpperCase(),
                    style: GoogleFonts.orbitron(
                      color: speakerColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  if (roleBadge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: speakerColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        roleBadge,
                        style: const TextStyle(
                          color: SyndicateColors.textSecondary,
                          fontSize: 9.5,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (beat.thaiText.trim().isNotEmpty) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: SyndicateColors.surfaceVariant.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: SyndicateColors.neonAmber.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      beat.thaiText,
                      key: ValueKey('story_beat_thai_${beat.id}'),
                      style: SyndicateTheme.thaiStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: SyndicateColors.neonAmber,
                      ),
                    ),
                  ),
                  if (widget.onPlayThaiTts != null)
                    IconButton(
                      key: ValueKey('story_beat_tts_${beat.id}'),
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.only(left: 8),
                      icon: const Icon(
                        Icons.volume_up_outlined,
                        color: SyndicateColors.neonCyan,
                        size: 18,
                      ),
                      onPressed: () =>
                          widget.onPlayThaiTts?.call(beat.thaiText),
                    ),
                ],
              ),
            ),
          ],
          Text(
            bodyText.isNotEmpty
                ? bodyText
                : (widget.lang == 'sk'
                    ? '(Chýba lokalizovaný text)'
                    : '(Missing localized text)'),
            style: GoogleFonts.sarabun(
              color: SyndicateColors.textPrimary,
              fontSize: 13.5,
              height: 1.6,
            ),
          ),
          if (beat.stagedHints.isNotEmpty) ...[
            const SizedBox(height: 6),
            for (int i = 0; i < revealedHints; i++)
              Container(
                key: ValueKey('story_beat_hint_${beat.id}_$i'),
                margin: const EdgeInsets.only(bottom: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: SyndicateColors.neonCyan.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: SyndicateColors.neonCyan.withValues(alpha: 0.35),
                  ),
                ),
              child: Text(
                  beat.stagedHints[i].forLang(widget.lang),
                  style: GoogleFonts.sarabun(
                    color: SyndicateColors.neonCyan,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            if (revealedHints < beat.stagedHints.length)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: ValueKey('story_beat_reveal_hint_${beat.id}'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                  ),
                  onPressed: () => _revealNextHint(beat),
                  icon: const Icon(
                    Icons.lightbulb_outline,
                    size: 14,
                    color: SyndicateColors.neonAmber,
                  ),
                  label: Text(
                    widget.lang == 'sk'
                        ? 'Nápoveda (${revealedHints + 1}/${beat.stagedHints.length})'
                        : 'Forensic Hint (${revealedHints + 1}/${beat.stagedHints.length})',
                    style: const TextStyle(
                      color: SyndicateColors.neonAmber,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Renders an interactive [StoryChoice] with conditional options, committed
/// selection state, and immediate response feedback.
class ConditionalChoicePanel extends StatelessWidget {
  final StoryChoice choice;
  final List<ChoiceOption> visibleOptions;
  final String? selectedOptionId;
  final StoryBeat? committedResponseBeat;
  final String lang;
  final ValueChanged<String> onSelectOption;

  const ConditionalChoicePanel({
    super.key,
    required this.choice,
    required this.visibleOptions,
    required this.selectedOptionId,
    required this.onSelectOption,
    this.committedResponseBeat,
    this.lang = 'en',
  });

  @override
  Widget build(BuildContext context) {
    if (visibleOptions.isEmpty) {
      return const SizedBox.shrink();
    }

    final isCommitted =
        selectedOptionId != null && selectedOptionId!.isNotEmpty;
    ChoiceOption? committedOption;
    if (isCommitted) {
      for (final opt in choice.options) {
        if (opt.id == selectedOptionId) {
          committedOption = opt;
          break;
        }
      }
    }

    return Container(
      key: ValueKey('story_choice_${choice.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SyndicateColors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isCommitted
              ? SyndicateColors.successEmerald.withValues(alpha: 0.7)
              : SyndicateColors.neonAmber.withValues(alpha: 0.8),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCommitted ? Icons.verified_outlined : Icons.call_split,
                color: isCommitted
                    ? SyndicateColors.successEmerald
                    : SyndicateColors.neonAmber,
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isCommitted
                      ? (lang == 'sk'
                          ? 'ROZHODNUTIE ZAZNAMENANÉ'
                          : 'INVESTIGATIVE DECISION LOGGED')
                      : (lang == 'sk'
                          ? 'ROZHODNUTIE VYŠETROVATEĽA'
                          : 'INVESTIGATIVE DECISION'),
                  style: GoogleFonts.orbitron(
                    color: isCommitted
                        ? SyndicateColors.successEmerald
                        : SyndicateColors.neonAmber,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            choice.prompt.forLang(lang),
            style: GoogleFonts.sarabun(
              color: SyndicateColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          ...visibleOptions.map((option) {
            final isSelected = option.id == selectedOptionId;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                key: ValueKey('choice_option_${choice.id}_${option.id}'),
                borderRadius: BorderRadius.circular(8),
                onTap: isCommitted ? null : () => onSelectOption(option.id),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? SyndicateColors.successEmerald.withValues(alpha: 0.16)
                        : SyndicateColors.background.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? SyndicateColors.successEmerald
                          : (isCommitted
                              ? SyndicateColors.surfaceBorder
                              : SyndicateColors.neonAmber.withValues(
                                  alpha: 0.6,
                                )),
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        isSelected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        size: 16,
                        color: isSelected
                            ? SyndicateColors.successEmerald
                            : (isCommitted
                                ? SyndicateColors.textMuted
                                : SyndicateColors.neonAmber),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          option.label.forLang(lang),
                          style: GoogleFonts.sarabun(
                            color: isCommitted && !isSelected
                                ? SyndicateColors.textSecondary
                                : SyndicateColors.textPrimary,
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          if (committedOption != null) ...[
            if (committedOption.responseText.forLang(lang).trim().isNotEmpty)
              Container(
                key: ValueKey('choice_response_text_${choice.id}'),
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: SyndicateColors.surfaceVariant.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  committedOption.responseText.forLang(lang),
                  style: GoogleFonts.sarabun(
                    color: SyndicateColors.textSecondary,
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                  ),
                ),
              ),
            if (committedResponseBeat != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Container(
                  key: ValueKey('choice_response_beat_${choice.id}'),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: SyndicateColors.background.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(6),
                    border: const Border(
                      left: BorderSide(
                        color: SyndicateColors.successEmerald,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        committedResponseBeat!.speakerLabel
                            .forLang(lang)
                            .toUpperCase(),
                        style: GoogleFonts.orbitron(
                          color: SyndicateColors.successEmerald,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        committedResponseBeat!.text.forLang(lang),
                        style: GoogleFonts.sarabun(
                          color: SyndicateColors.textPrimary,
                          fontSize: 12.5,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Displays acquired [EvidenceRecord] items with reliability and epistemic
/// badges (`KNOWN` / `INFERRED` / `UNCERTAIN`) plus chapter aftermath beats.
class EvidenceAndAftermathPanel extends StatelessWidget {
  final List<EvidenceRecord> evidenceRecords;
  final List<StoryBeat> closingBeats;
  final int syndicateHeat;
  final String lang;

  const EvidenceAndAftermathPanel({
    super.key,
    required this.evidenceRecords,
    required this.closingBeats,
    this.syndicateHeat = 0,
    this.lang = 'en',
  });

  Color _reliabilityColor(EvidenceReliability reliability) {
    switch (reliability) {
      case EvidenceReliability.corroborated:
        return SyndicateColors.successEmerald;
      case EvidenceReliability.unverified:
        return SyndicateColors.neonAmber;
      case EvidenceReliability.disputed:
        return const Color(0xFFF97316);
      case EvidenceReliability.invalidated:
        return SyndicateColors.alertCrimson;
    }
  }

  String _reliabilityLabel(EvidenceReliability reliability) {
    if (lang == 'sk') {
      switch (reliability) {
        case EvidenceReliability.corroborated:
          return 'POTVRDENÉ';
        case EvidenceReliability.unverified:
          return 'NEOVERENÉ';
        case EvidenceReliability.disputed:
          return 'SPORNÉ';
        case EvidenceReliability.invalidated:
          return 'VYVRÁTENÉ';
      }
    }
    return reliability.name.toUpperCase();
  }

  String _epistemicLabel(EvidenceEpistemicCategory category) {
    if (lang == 'sk') {
      switch (category) {
        case EvidenceEpistemicCategory.known:
          return 'ZNÁME';
        case EvidenceEpistemicCategory.inferred:
          return 'ODVODENÉ';
        case EvidenceEpistemicCategory.uncertain:
          return 'NEISTÉ';
      }
    }
    return category.name.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    if (evidenceRecords.isEmpty && closingBeats.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      key: const ValueKey('evidence_and_aftermath_panel'),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SyndicateColors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: SyndicateColors.neonCyan.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.folder_special_outlined,
                color: SyndicateColors.neonCyan,
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  lang == 'sk'
                      ? 'FORENZNÝ SPIS A DÔSLEDKY'
                      : 'FORENSIC EVIDENCE & AFTERMATH',
                  style: GoogleFonts.orbitron(
                    color: SyndicateColors.neonCyan,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: SyndicateColors.alertCrimson.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: SyndicateColors.alertCrimson.withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  lang == 'sk'
                      ? 'TLAK: $syndicateHeat'
                      : 'HEAT: $syndicateHeat',
                  style: GoogleFonts.orbitron(
                    color: SyndicateColors.alertCrimson,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (evidenceRecords.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...evidenceRecords.map((record) {
              final relColor = _reliabilityColor(record.reliability);
              final title = record.titleFor(lang);
              final summary = record.summaryFor(lang);

              return Container(
                key: ValueKey('evidence_card_${record.evidenceId}'),
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: SyndicateColors.background.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: relColor.withValues(alpha: 0.5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.sarabun(
                            color: SyndicateColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: relColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _reliabilityLabel(record.reliability),
                            style: TextStyle(
                              color: relColor,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: SyndicateColors.neonCyan.withValues(
                              alpha: 0.14,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _epistemicLabel(record.category),
                            style: const TextStyle(
                              color: SyndicateColors.neonCyan,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (summary.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        summary,
                        style: GoogleFonts.sarabun(
                          color: SyndicateColors.textSecondary,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
          ],
          if (closingBeats.isNotEmpty) ...[
            const SizedBox(height: 6),
            NarrativeBeatPanel(
              sectionTitle: lang == 'sk'
                  ? 'ZÁVER KAPITOLY'
                  : 'CHAPTER AFTERMATH',
              beats: closingBeats,
              lang: lang,
            ),
          ],
        ],
      ),
    );
  }
}

/// Renders the deterministic Chapter 20 campaign ending tier, evidence count,
/// hostage outcome, syndicate heat, and key aftermath outcomes.
class CampaignEndingSummaryCard extends StatelessWidget {
  final CampaignEndingSummary summary;
  final String lang;

  const CampaignEndingSummaryCard({
    super.key,
    required this.summary,
    this.lang = 'en',
  });

  Color _tierColor(EndingTier tier) {
    switch (tier) {
      case EndingTier.strongEvidence:
        return SyndicateColors.successEmerald;
      case EndingTier.compromisedJustice:
        return SyndicateColors.neonAmber;
      case EndingTier.exposedPartialAccountability:
        return SyndicateColors.alertCrimson;
    }
  }

  String _tierLabel(EndingTier tier) {
    if (lang == 'sk') {
      switch (tier) {
        case EndingTier.strongEvidence:
          return 'SILNÉ DÔKAZY';
        case EndingTier.compromisedJustice:
          return 'KOMPROMITOVANÁ SPRAVODLIVOSŤ';
        case EndingTier.exposedPartialAccountability:
          return 'ČIASTOČNÁ ZODPOVEDNOSŤ';
      }
    }
    switch (tier) {
      case EndingTier.strongEvidence:
        return 'STRONG EVIDENCE';
      case EndingTier.compromisedJustice:
        return 'COMPROMISED JUSTICE';
      case EndingTier.exposedPartialAccountability:
        return 'PARTIAL ACCOUNTABILITY';
    }
  }

  String _hostageOutcomeLabel() {
    if (lang == 'sk') {
      if (summary.hostageUnharmed) return 'Rukojemník: Zachránený bez zranení';
      if (summary.hostageSaved) return 'Rukojemník: Zachránený (zranený)';
      return 'Rukojemník: Nepotvrdené';
    }
    if (summary.hostageUnharmed) return 'Hostage: Rescued Unharmed';
    if (summary.hostageSaved) return 'Hostage: Rescued (Injured)';
    return 'Hostage: Unconfirmed';
  }

  Widget _buildMetricBadge({
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tierColor = _tierColor(summary.tier);
    final evidenceLabel = lang == 'sk'
        ? 'DÔKAZY: ${summary.corroboratedEvidenceCount}/${summary.totalEvidenceCount} POTVRDENÝCH'
        : 'EVIDENCE: ${summary.corroboratedEvidenceCount}/${summary.totalEvidenceCount} CORROBORATED';
    final heatLabel = lang == 'sk'
        ? 'TLAK: ${summary.syndicateHeat}'
        : 'HEAT: ${summary.syndicateHeat}';

    return Container(
      key: const ValueKey('campaign_ending_summary_card'),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SyndicateColors.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: tierColor.withValues(alpha: 0.7), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.gavel_outlined, color: tierColor, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    lang == 'sk' ? 'ZÁVER KAMPANE' : 'CAMPAIGN VERDICT',
                    style: GoogleFonts.orbitron(
                      color: tierColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.9,
                    ),
                  ),
                ],
              ),
              _buildMetricBadge(label: _tierLabel(summary.tier), color: tierColor),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            summary.title.forLang(lang),
            style: GoogleFonts.orbitron(
              color: SyndicateColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            summary.summary.forLang(lang),
            style: GoogleFonts.sarabun(
              color: SyndicateColors.textSecondary,
              fontSize: 13,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _buildMetricBadge(
                label: evidenceLabel,
                color: SyndicateColors.neonCyan,
              ),
              _buildMetricBadge(
                label: _hostageOutcomeLabel(),
                color: summary.hostageUnharmed
                    ? SyndicateColors.successEmerald
                    : SyndicateColors.neonAmber,
              ),
              _buildMetricBadge(
                label: heatLabel,
                color: SyndicateColors.alertCrimson,
              ),
            ],
          ),
          if (summary.keyOutcomes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              lang == 'sk' ? 'KĽÚČOVÉ VÝSLEDKY' : 'KEY OUTCOMES',
              style: GoogleFonts.orbitron(
                color: SyndicateColors.neonCyan,
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            ...summary.keyOutcomes.map(
              (outcome) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: tierColor,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        outcome.forLang(lang),
                        style: GoogleFonts.sarabun(
                          color: SyndicateColors.textPrimary,
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
