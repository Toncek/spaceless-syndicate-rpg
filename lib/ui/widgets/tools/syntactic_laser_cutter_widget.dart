import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/app_strings.dart';
import '../../../services/language_service.dart';
import '../../theme/syndicate_theme.dart';
import '../../../data/models/case_models.dart';
import '../../view_models/investigation_view_model.dart';

class SyntacticLaserCutterWidget extends ConsumerStatefulWidget {
  final String rawContinuousThai;
  final List<int> validCutIndices;
  final List<int> forbiddenVowelFrameCuts;
  final List<ThaiToken> tokens;
  final ValueChanged<bool>? onSolved;
  final VoidCallback? onConsultCasebook;

  const SyntacticLaserCutterWidget({
    super.key,
    required this.rawContinuousThai,
    required this.validCutIndices,
    required this.forbiddenVowelFrameCuts,
    required this.tokens,
    this.onSolved,
    this.onConsultCasebook,
  });

  @override
  ConsumerState<SyntacticLaserCutterWidget> createState() => _SyntacticLaserCutterWidgetState();
}

class _SyntacticLaserCutterWidgetState extends ConsumerState<SyntacticLaserCutterWidget> {
  final Set<int> _placedCuts = {};
  String? _ruptureAlert;
  final Map<int, String> _assignedRoles = {}; // tokenIndex -> roleTag
  bool _cutsComplete = false;
  bool _puzzleSolved = false;

  void _onSlotTapped(int index) {
    if (_puzzleSolved) return;

    setState(() {
      _ruptureAlert = null;
      if (_placedCuts.contains(index)) {
        _placedCuts.remove(index);
      } else {
        if (widget.forbiddenVowelFrameCuts.contains(index)) {
          final lang = ref.read(appLanguageProvider);
          _ruptureAlert = lang == 'sk'
              ? 'RÁMEC SAMOHLÁSKY PORUŠENÝ!\nPredsunuté samohlásky (เ-, แ-, โ-, ใ-, ไ-) sa píšu naľavo od jadra spoluhlásky, ale vyslovujú sa po ňom. Nikdy neodrežte prednú samohlásku od jej kotvy!'
              : 'VOWEL FRAME RUPTURED!\nPrefix vowels (เ-, แ-, โ-, ใ-, ไ-) are written to the left of the consonant core, but pronounced after it. Never slice a leading vowel away from its anchor!';
          return;
        }
        _placedCuts.add(index);
      }

      _updateCutsComplete();
    });
  }

  void _undoLastCut() {
    if (_puzzleSolved || _placedCuts.isEmpty) return;

    setState(() {
      _ruptureAlert = null;
      _placedCuts.remove(_placedCuts.last);
      _updateCutsComplete();
    });
  }

  String _normalizeRole(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    if (normalized == 'TIME') return 'TIME_PARTICLE';
    return normalized;
  }

  void _updateCutsComplete() {
    final validSet = widget.validCutIndices.toSet();
    if (_placedCuts.length == validSet.length && _placedCuts.containsAll(validSet)) {
      _cutsComplete = true;
      _checkCompletion();
    } else {
      _cutsComplete = false;
    }
  }

  void _onAssignRole(int tokenIndex, String role) {
    setState(() {
      _assignedRoles[tokenIndex] = role;
      _checkCompletion();
    });
  }

  void _checkCompletion() {
    if (!_cutsComplete) return;

    bool allCorrect = true;
    for (int i = 0; i < widget.tokens.length; i++) {
      final expected = _normalizeRole(widget.tokens[i].posTag);
      if (expected.isEmpty) continue;
      final assigned = _normalizeRole(_assignedRoles[i]);
      if (assigned != expected) {
        allCorrect = false;
        break;
      }
    }

    if (allCorrect) {
      _puzzleSolved = true;
      widget.onSolved?.call(true);
    }
  }

  Color _getRoleColor(String? role) {
    switch (_normalizeRole(role)) {
      case 'SUBJECT':
        return SyndicateColors.roleSubject;
      case 'VERB':
        return SyndicateColors.roleVerb;
      case 'OBJECT':
        return SyndicateColors.roleObject;
      case 'TIME_PARTICLE':
        return SyndicateColors.roleTimeParticle;
      case 'MODIFIER':
      case 'ADVERB':
        return SyndicateColors.neonAmber;
      case 'PREPOSITION':
        return SyndicateColors.neonCyan;
      case 'PLACE':
        return const Color(0xFFA78BFA);
      default:
        return SyndicateColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(appLanguageProvider);
    final rawStr = widget.rawContinuousThai;
    final List<String> chars = [];
    final List<bool> isCombiningList = [];
    for (int i = 0; i < rawStr.length; i++) {
      final code = rawStr.codeUnitAt(i);
      final isCombining = (code == 0x0E31) ||
                          (code >= 0x0E34 && code <= 0x0E3A) ||
                          (code >= 0x0E47 && code <= 0x0E4E);
      
      if (isCombining && chars.isNotEmpty) {
        chars.last += rawStr[i];
        isCombiningList.add(true);
      } else {
        chars.add(rawStr[i]);
        isCombiningList.add(false);
      }
    }

    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SyndicateColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _puzzleSolved ? SyndicateColors.successEmerald : SyndicateColors.neonCyan.withValues(alpha: 0.6),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.get('tool_syntactic_laser_cutter', lang),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: SyndicateColors.neonCyan,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (_puzzleSolved)
                    Chip(
                      avatar: const Icon(Icons.check_circle, color: SyndicateColors.successEmerald, size: 18),
                      label: Text(
                        lang == 'sk' ? 'OVERENÉ' : 'VERIFIED',
                        style: const TextStyle(color: SyndicateColors.successEmerald, fontWeight: FontWeight.bold, fontSize: 10),
                      ),
                      backgroundColor: const Color(0xFF064E3B),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.help_outline, color: SyndicateColors.neonAmber),
                    tooltip: lang == 'sk'
                        ? 'Ťuknutím medzi znaky umiestnite laserové rezy. Izolujte slová bez porušenia rámcov samohlások.'
                        : 'Tap between characters to place laser cuts. Isolate words without rupturing bound vowel frames.',
                    onPressed: () {},
                  ),
                  Wrap(
                    spacing: 4,
                    children: [
                      IconButton(
                        key: const ValueKey('tts_play_button'),
                        icon: const Icon(Icons.volume_up, color: SyndicateColors.neonCyan, size: 20),
                        tooltip: 'Play Thai Audio',
                        onPressed: () {
                          ref.read(ttsServiceProvider).playNormal(widget.rawContinuousThai);
                        },
                      ),
                      IconButton(
                        key: const ValueKey('undo_cut_button'),
                        icon: const Icon(Icons.undo, color: SyndicateColors.neonAmber, size: 20),
                        tooltip: 'Undo last laser cut',
                        onPressed: _placedCuts.isEmpty ? null : _undoLastCut,
                      ),
                      if (widget.onConsultCasebook != null)
                        IconButton(
                          key: const ValueKey('consult_casebook_cutter_button'),
                          icon: const Icon(Icons.menu_book, color: SyndicateColors.neonAmber, size: 20),
                          tooltip: 'Consult SRS Casebook (Interrogation Peek Alert!)',
                          onPressed: widget.onConsultCasebook,
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            lang == 'sk' 
                ? 'Ťuknutím medzi znaky umiestnite laserové rezy. Izolujte slová bez porušenia rámcov samohlások.'
                : 'Tap between characters to place laser cuts. Isolate words without rupturing bound vowel frames.',
            style: const TextStyle(color: SyndicateColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),

          // Laser cutting interactive strip
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
            decoration: BoxDecoration(
              color: SyndicateColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: SyndicateColors.surfaceBorder),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < rawStr.length; i++) ...[
                    if (!isCombiningList[i])
                      Text(
                        chars.removeAt(0),
                        style: SyndicateTheme.thaiStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: SyndicateColors.textPrimary,
                        ),
                      ),
                    if (i < rawStr.length - 1)
                      GestureDetector(
                        key: ValueKey('cut_slot_${i + 1}'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _onSlotTapped(i + 1),
                        child: isCombiningList[i + 1]
                            ? Container(width: 2, height: 48, color: Colors.transparent)
                            : Container(
                                width: 14,
                                height: 48,
                                alignment: Alignment.center,
                                child: _placedCuts.contains(i + 1)
                                    ? Container(
                                        width: 4,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: SyndicateColors.neonCyan,
                                          borderRadius: BorderRadius.circular(2),
                                          boxShadow: const [
                                            BoxShadow(color: SyndicateColors.neonCyan, blurRadius: 8),
                                          ],
                                        ),
                                      )
                                    : Container(
                                        width: 2,
                                        height: 20,
                                        color: SyndicateColors.surfaceBorder,
                                      ),
                              ),
                      ),
                  ],
                ],
              ),
            ),
          ),

          // Vowel Frame Rupture Alert
          if (_ruptureAlert != null) ...[
            const SizedBox(height: 14),
            Container(
              key: const ValueKey('vowel_rupture_alert'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF450A0A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: SyndicateColors.alertCrimson, width: 1.5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: SyndicateColors.alertCrimson, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _ruptureAlert!,
                      style: const TextStyle(
                        color: Color(0xFFFCA5A5),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Token Role Tagging Section (Active once valid cuts are placed)
          if (_cutsComplete) ...[
            const SizedBox(height: 20),
            Text(
              lang == 'sk' ? 'PRIRAĎTE SYNTAKTICKÉ ROLE:' : 'ASSIGN SYNTACTIC ROLES:',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(color: SyndicateColors.neonAmber),
            ),
            const SizedBox(height: 10),
            for (int i = 0; i < widget.tokens.length; i++) ...[
              _buildTokenRoleRow(i, widget.tokens[i]),
              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    ));
  }

  Widget _buildTokenRoleRow(int index, ThaiToken token) {
    final expectedRole = _normalizeRole(token.posTag);
    final roles = <String>['SUBJECT', 'VERB', 'OBJECT', 'TIME_PARTICLE'];
    for (final t in widget.tokens) {
      final normalized = _normalizeRole(t.posTag);
      if (normalized.isNotEmpty && !roles.contains(normalized)) {
        roles.add(normalized);
      }
    }
    final assigned = _assignedRoles[index];
    final lang = ref.read(appLanguageProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: SyndicateColors.surfaceVariant,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 70,
                child: Text(
                  token.th,
                  style: SyndicateTheme.thaiStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: Text(
                  '(${token.meaningFor(lang)})',
                  style: const TextStyle(color: SyndicateColors.textSecondary, fontSize: 13),
                ),
              ),
            ],
          ),
          if (expectedRole.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: roles.map((role) {
                final isSelected = _normalizeRole(assigned) == role;
                final color = _getRoleColor(role);

                return ChoiceChip(
                  label: Text(
                    AppStrings.get('pos_${role.toLowerCase()}', lang),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.black : color,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: color,
                  backgroundColor: SyndicateColors.surface,
                  onSelected: (val) {
                    if (val) _onAssignRole(index, role);
                  },
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
