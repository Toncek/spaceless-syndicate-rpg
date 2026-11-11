import 'package:flutter/foundation.dart';
import '../data/models/story_schema_v2.dart';
import '../data/models/story_state_models.dart';

/// Deterministic campaign ending tiers evaluated at Chapter 20.
enum EndingTier {
  strongEvidence,
  compromisedJustice,
  exposedPartialAccountability,
}

@immutable
class CampaignEndingSummary {
  final EndingTier tier;
  final String endingId;
  final LocalizedText title;
  final LocalizedText summary;
  final int corroboratedEvidenceCount;
  final int totalEvidenceCount;
  final bool hostageSaved;
  final bool hostageUnharmed;
  final int syndicateHeat;
  final List<LocalizedText> keyOutcomes;

  const CampaignEndingSummary({
    required this.tier,
    required this.endingId,
    required this.title,
    required this.summary,
    required this.corroboratedEvidenceCount,
    required this.totalEvidenceCount,
    required this.hostageSaved,
    required this.hostageUnharmed,
    required this.syndicateHeat,
    this.keyOutcomes = const [],
  });
}

@immutable
class StoryTransitionResult {
  final StoryState previousState;
  final StoryState nextState;
  final bool stateChanged;
  final bool wasDuplicateIgnored;
  final List<String> appliedFlags;
  final List<EvidenceRecord> acquiredOrUpdatedEvidence;
  final Map<String, int> relationshipDeltas;
  final int heatDelta;
  final List<String> newlyUnlockedChapters;
  final List<String> newlyCompletedChapters;
  final StoryBeat? responseBeat;
  final List<String> warnings;

  const StoryTransitionResult({
    required this.previousState,
    required this.nextState,
    required this.stateChanged,
    this.wasDuplicateIgnored = false,
    this.appliedFlags = const [],
    this.acquiredOrUpdatedEvidence = const [],
    this.relationshipDeltas = const {},
    this.heatDelta = 0,
    this.newlyUnlockedChapters = const [],
    this.newlyCompletedChapters = const [],
    this.responseBeat,
    this.warnings = const [],
  });

  factory StoryTransitionResult.noOp(
    StoryState state, {
    bool wasDuplicateIgnored = false,
    List<String> warnings = const [],
  }) {
    return StoryTransitionResult(
      previousState: state,
      nextState: state,
      stateChanged: false,
      wasDuplicateIgnored: wasDuplicateIgnored,
      warnings: warnings,
    );
  }
}

/// Pure, deterministic, domain-level narrative engine.
/// Evaluates the closed set of `StoryCondition`s and applies `StoryEffect`s
/// without mutating widget state or executing arbitrary code.
class StoryEngine {
  const StoryEngine();

  /// Evaluates a single `StoryCondition` against `state`.
  bool evaluateCondition(StoryCondition condition, StoryState state) {
    switch (condition.type) {
      case StoryConditionType.flagEquals:
        if (condition.targetId.isEmpty) return false;
        return state.flagValue(condition.targetId) == condition.expectedValue;
      case StoryConditionType.flagExists:
        if (condition.targetId.isEmpty) return false;
        return state.hasFlag(condition.targetId);
      case StoryConditionType.evidenceStatus:
        if (condition.targetId.isEmpty) return false;
        final rec = state.evidence[condition.targetId];
        if (rec == null) return false;
        final expected = EvidenceReliability.fromString(
          condition.expectedValue?.toString(),
        );
        return rec.reliability == expected;
      case StoryConditionType.relationshipAtLeast:
        if (condition.targetId.isEmpty) return false;
        return state.relationshipWith(condition.targetId) >=
            condition.threshold;
      case StoryConditionType.heatAtMost:
        return state.syndicateHeat <= condition.threshold;
      case StoryConditionType.chapterCompleted:
        if (condition.targetId.isEmpty) return false;
        return state.completedChapterIds.contains(condition.targetId);
      case StoryConditionType.clueSolved:
        if (condition.targetId.isEmpty) return false;
        return state.solvedClueIds.contains(condition.targetId);
    }
  }

  /// Returns true when every condition in `conditions` evaluates to true.
  bool evaluateAll(Iterable<StoryCondition> conditions, StoryState state) {
    for (final c in conditions) {
      if (!evaluateCondition(c, state)) {
        return false;
      }
    }
    return true;
  }

  /// Returns the visible `StoryBeat`s for `state` from `beats`.
  List<StoryBeat> visibleBeats(List<StoryBeat> beats, StoryState state) {
    return beats.where((b) => evaluateAll(b.conditions, state)).toList();
  }

  /// Returns the visible `StoryChoice`s for `state` in `chapter`.
  List<StoryChoice> visibleChoices(
    ChapterDefinition chapter,
    StoryState state,
  ) {
    return chapter.choices
        .where((c) => evaluateAll(c.conditions, state))
        .toList();
  }

  /// Returns the visible `ChoiceOption`s for `choice` in `state`.
  /// Fail-forward guarantee: if all conditional options are filtered out,
  /// falls back to options with empty conditions (or the first option) so the
  /// player is never softlocked.
  List<ChoiceOption> visibleOptions(StoryChoice choice, StoryState state) {
    final matching = choice.options
        .where((o) => evaluateAll(o.conditions, state))
        .toList();
    if (matching.isNotEmpty) {
      return matching;
    }
    final unconditional =
        choice.options.where((o) => o.conditions.isEmpty).toList();
    if (unconditional.isNotEmpty) {
      return unconditional;
    }
    return choice.options.isEmpty ? const [] : [choice.options.first];
  }

  /// Applies a list of declarative `StoryEffect`s to `state`, resolving
  /// evidence definitions from `chapter` when needed.
  StoryTransitionResult applyEffects({
    required StoryState state,
    required List<StoryEffect> effects,
    ChapterDefinition? chapter,
    DateTime? now,
    StoryBeat? responseBeat,
    List<String> initialWarnings = const [],
  }) {
    final timestamp = now ?? DateTime.now();
    final flags = Map<String, Object>.from(state.storyFlags);
    final evidenceMap = Map<String, EvidenceRecord>.from(state.evidence);
    final relationships = Map<String, int>.from(state.relationshipScores);
    final unlockedChapters = Set<String>.from(state.unlockedChapterIds);
    final completedChapters = Set<String>.from(state.completedChapterIds);
    int heat = state.syndicateHeat;
    int currentAct = state.currentAct;

    final appliedFlags = <String>[];
    final updatedEvidence = <EvidenceRecord>[];
    final relDeltas = <String, int>{};
    final newlyUnlocked = <String>[];
    final newlyCompleted = <String>[];
    final warnings = <String>[...initialWarnings];

    final chapterEvidenceById = <String, EvidenceRecord>{};
    if (chapter != null) {
      for (final ev in chapter.evidenceOutputs) {
        chapterEvidenceById[ev.evidenceId] = ev;
      }
    }

    for (final effect in effects) {
      switch (effect.type) {
        case StoryEffectType.setFlag:
          if (effect.targetId.isEmpty) {
            warnings.add('setFlag missing targetId.');
            break;
          }
          final val = effect.value ?? true;
          if (val is bool || val is int || val is double || val is String) {
            flags[effect.targetId] = val;
          } else {
            flags[effect.targetId] = val.toString();
          }
          appliedFlags.add(effect.targetId);
          break;

        case StoryEffectType.addEvidence:
          final evId =
              effect.targetId.isNotEmpty
                  ? effect.targetId
                  : (effect.evidenceRecord?.evidenceId ?? '');
          if (evId.isEmpty) {
            warnings.add('addEvidence missing targetId/evidenceId.');
            break;
          }
          final template = chapterEvidenceById[evId];
          final existing = evidenceMap[evId];
          final inline = effect.evidenceRecord;
          final resolved = template ??
              existing ??
              inline ??
              EvidenceRecord(
                evidenceId: evId,
                sourceSceneId: chapter?.sceneId ?? state.currentChapterId,
              );
          evidenceMap[evId] = resolved;
          updatedEvidence.add(resolved);
          break;

        case StoryEffectType.updateEvidenceStatus:
          if (effect.targetId.isEmpty) {
            warnings.add('updateEvidenceStatus missing targetId.');
            break;
          }
          final newRel =
              EvidenceReliability.fromString(effect.value?.toString());
          final existing =
              evidenceMap[effect.targetId] ??
              chapterEvidenceById[effect.targetId];
          if (existing == null) {
            warnings.add(
              'updateEvidenceStatus created placeholder for missing evidenceId "${effect.targetId}".',
            );
            final created = EvidenceRecord(
              evidenceId: effect.targetId,
              sourceSceneId: chapter?.sceneId ?? state.currentChapterId,
              reliability: newRel,
            );
            evidenceMap[effect.targetId] = created;
            updatedEvidence.add(created);
          } else {
            final updated = existing.copyWith(reliability: newRel);
            evidenceMap[effect.targetId] = updated;
            updatedEvidence.add(updated);
          }
          break;

        case StoryEffectType.adjustRelationship:
          if (effect.targetId.isEmpty) {
            warnings.add('adjustRelationship missing targetId.');
            break;
          }
          final prevScore = relationships[effect.targetId] ?? 0;
          final nextScore = (prevScore + effect.amount).clamp(
            StoryState.minRelationship,
            StoryState.maxRelationship,
          );
          relationships[effect.targetId] = nextScore;
          relDeltas[effect.targetId] =
              (relDeltas[effect.targetId] ?? 0) + (nextScore - prevScore);
          break;

        case StoryEffectType.adjustHeat:
          final nextHeat = (heat + effect.amount).clamp(
            StoryState.minHeat,
            StoryState.maxHeat,
          );
          heat = nextHeat;
          break;

        case StoryEffectType.unlockChapter:
          if (effect.targetId.isEmpty) {
            warnings.add('unlockChapter missing targetId.');
            break;
          }
          if (unlockedChapters.add(effect.targetId)) {
            newlyUnlocked.add(effect.targetId);
          }
          // Synchronize currentAct if unlocking an act entry chapter
          for (final entry in StoryState.actEntryChapterMap.entries) {
            if (entry.value == effect.targetId && entry.key > currentAct) {
              currentAct = entry.key;
            }
          }
          break;

        case StoryEffectType.completeChapter:
          final chId = effect.targetId.isNotEmpty
              ? effect.targetId
              : (chapter?.chapterId ?? state.currentChapterId);
          if (chId.isEmpty) {
            warnings.add('completeChapter missing targetId.');
            break;
          }
          if (completedChapters.add(chId)) {
            newlyCompleted.add(chId);
          }
          break;
      }
    }

    final nextState = state.copyWith(
      currentAct: currentAct,
      unlockedChapterIds: unlockedChapters,
      completedChapterIds: completedChapters,
      storyFlags: flags,
      evidence: evidenceMap,
      relationshipScores: relationships,
      syndicateHeat: heat,
      lastUpdatedAt: timestamp,
    );

    final changed = appliedFlags.isNotEmpty ||
        updatedEvidence.isNotEmpty ||
        relDeltas.isNotEmpty ||
        heat != state.syndicateHeat ||
        newlyUnlocked.isNotEmpty ||
        newlyCompleted.isNotEmpty;

    return StoryTransitionResult(
      previousState: state,
      nextState: nextState,
      stateChanged: changed,
      appliedFlags: appliedFlags,
      acquiredOrUpdatedEvidence: updatedEvidence,
      relationshipDeltas: relDeltas,
      heatDelta: heat - state.syndicateHeat,
      newlyUnlockedChapters: newlyUnlocked,
      newlyCompletedChapters: newlyCompleted,
      responseBeat: responseBeat,
      warnings: warnings,
    );
  }

  /// Commits a player's choice selection idempotently.
  /// If `choiceId` has already been committed in `state.choiceHistory`,
  /// returns a no-op transition with `wasDuplicateIgnored: true`.
  StoryTransitionResult selectChoiceOption({
    required StoryState state,
    required ChapterDefinition chapter,
    required String choiceId,
    required String optionId,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();

    if (state.isChoiceCommitted(choiceId)) {
      return StoryTransitionResult.noOp(
        state,
        wasDuplicateIgnored: true,
        warnings: ['Choice "$choiceId" was already committed; ignoring repeat.'],
      );
    }

    StoryChoice? targetChoice;
    for (final c in chapter.choices) {
      if (c.id == choiceId) {
        targetChoice = c;
        break;
      }
    }
    if (targetChoice == null) {
      return StoryTransitionResult.noOp(
        state,
        warnings: ['Choice "$choiceId" not found in chapter "${chapter.chapterId}".'],
      );
    }

    ChoiceOption? targetOption;
    for (final o in targetChoice.options) {
      if (o.id == optionId) {
        targetOption = o;
        break;
      }
    }
    if (targetOption == null) {
      return StoryTransitionResult.noOp(
        state,
        warnings: [
          'Option "$optionId" not found in choice "$choiceId" of chapter "${chapter.chapterId}".',
        ],
      );
    }

    StoryBeat? matchedResponseBeat;
    if (targetOption.responseBeatId.isNotEmpty) {
      for (final b in [
        ...chapter.dialogueBeats,
        ...chapter.openingBeats,
        ...chapter.closingBeats,
      ]) {
        if (b.id == targetOption.responseBeatId) {
          matchedResponseBeat = b;
          break;
        }
      }
    }

    final updatedHistory = <ChoiceRecord>[
      ...state.choiceHistory,
      ChoiceRecord(
        choiceId: choiceId,
        optionId: optionId,
        chapterId: chapter.chapterId,
        committedAt: timestamp,
      ),
    ];

    final stateWithChoice = state.copyWith(
      choiceHistory: updatedHistory,
      lastUpdatedAt: timestamp,
    );

    final effectResult = applyEffects(
      state: stateWithChoice,
      effects: targetOption.effects,
      chapter: chapter,
      now: timestamp,
      responseBeat: matchedResponseBeat,
    );

    return StoryTransitionResult(
      previousState: state,
      nextState: effectResult.nextState,
      stateChanged: true,
      wasDuplicateIgnored: false,
      appliedFlags: effectResult.appliedFlags,
      acquiredOrUpdatedEvidence: effectResult.acquiredOrUpdatedEvidence,
      relationshipDeltas: effectResult.relationshipDeltas,
      heatDelta: effectResult.heatDelta,
      newlyUnlockedChapters: effectResult.newlyUnlockedChapters,
      newlyCompletedChapters: effectResult.newlyCompletedChapters,
      responseBeat: matchedResponseBeat,
      warnings: effectResult.warnings,
    );
  }

  /// Records a solved clue/hotspot, attaches any linked `EvidenceRecord` from
  /// `chapter.evidenceOutputs` or `hotspotCarryoverEffects`, and checks if the
  /// chapter is now complete.
  StoryTransitionResult recordClueSolved({
    required StoryState state,
    required ChapterDefinition chapter,
    required String clueId,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final alreadySolved = state.solvedClueIds.contains(clueId);
    final updatedClues = <String>{...state.solvedClueIds, clueId};

    final effectsToApply = <StoryEffect>[];

    // Add explicit hotspot effects if defined
    final explicitEffects = chapter.hotspotCarryoverEffects[clueId];
    if (explicitEffects != null && explicitEffects.isNotEmpty) {
      effectsToApply.addAll(explicitEffects);
    }

    // Automatically link any chapter evidenceOutput whose sourceHotspotId == clueId
    for (final ev in chapter.evidenceOutputs) {
      if (ev.sourceHotspotId == clueId &&
          !effectsToApply.any(
            (e) =>
                e.type == StoryEffectType.addEvidence &&
                e.targetId == ev.evidenceId,
          )) {
        effectsToApply.add(
          StoryEffect(
            type: StoryEffectType.addEvidence,
            targetId: ev.evidenceId,
            evidenceRecord: ev,
          ),
        );
      }
    }

    // Check if all chapter hotspots are now solved
    final allChapterHotspotsSolved = chapter.hotspots.every(
      (h) => updatedClues.contains(h.id),
    );
    if (allChapterHotspotsSolved) {
      if (chapter.completionEffects.isNotEmpty) {
        effectsToApply.addAll(chapter.completionEffects);
      } else {
        effectsToApply.add(
          StoryEffect(
            type: StoryEffectType.completeChapter,
            targetId: chapter.chapterId,
          ),
        );
        for (final connected in chapter.connectedNodes) {
          effectsToApply.add(
            StoryEffect(
              type: StoryEffectType.unlockChapter,
              targetId: connected,
            ),
          );
        }
      }
    }

    final baseNext = state.copyWith(
      solvedClueIds: updatedClues,
      lastUpdatedAt: timestamp,
    );

    final effectResult = applyEffects(
      state: baseNext,
      effects: effectsToApply,
      chapter: chapter,
      now: timestamp,
    );

    return StoryTransitionResult(
      previousState: state,
      nextState: effectResult.nextState,
      stateChanged: !alreadySolved || effectResult.stateChanged,
      wasDuplicateIgnored: alreadySolved && !effectResult.stateChanged,
      appliedFlags: effectResult.appliedFlags,
      acquiredOrUpdatedEvidence: effectResult.acquiredOrUpdatedEvidence,
      relationshipDeltas: effectResult.relationshipDeltas,
      heatDelta: effectResult.heatDelta,
      newlyUnlockedChapters: effectResult.newlyUnlockedChapters,
      newlyCompletedChapters: effectResult.newlyCompletedChapters,
      warnings: effectResult.warnings,
    );
  }

  /// Fail-forward handler for an incorrect puzzle attempt: optionally increments
  /// bounded `syndicateHeat` without locking out retry or campaign completion.
  StoryTransitionResult recordIncorrectAttempt({
    required StoryState state,
    int heatPenalty = 2,
    DateTime? now,
  }) {
    final safePenalty = heatPenalty < 0 ? 0 : heatPenalty;
    return applyEffects(
      state: state,
      effects: [
        StoryEffect(
          type: StoryEffectType.adjustHeat,
          amount: safePenalty,
        ),
      ],
      now: now,
    );
  }

  /// Deterministically evaluates the campaign ending tier and aftermath summary
  /// from `state`. Every completed campaign resolves to a valid ending without
  /// punishing vocabulary lookups or hint usage.
  CampaignEndingSummary evaluateCampaignEnding(StoryState state) {
    final totalEvidence = state.evidence.length;
    final corroboratedCount = state.evidence.values
        .where((e) => e.reliability == EvidenceReliability.corroborated)
        .length;
    final disputedCount = state.evidence.values
        .where((e) => e.reliability == EvidenceReliability.disputed)
        .length;

    final hostageSaved = state.flagValue('hostage_saved') == true ||
        state.flagValue('hostage_unharmed') == true ||
        state.flagValue('hostage_injured_in_delay') == true;
    final hostageUnharmed = state.flagValue('hostage_unharmed') == true;
    final lawfulPierArrest = state.flagValue('lawful_pier_arrest') == true;
    final heat = state.syndicateHeat;

    final outcomes = <LocalizedText>[];

    if (hostageUnharmed) {
      outcomes.add(
        const LocalizedText(
          en: "Judge Panida's brother Arthit was rescued unharmed and testified in person against MP Banyin.",
          sk: 'Brat sudkyne Panidy Arthit bol zachránený bez zranení a osobne svedčil proti poslancovi Banyinovi.',
        ),
      );
    } else if (hostageSaved) {
      outcomes.add(
        const LocalizedText(
          en: 'Arthit survived the Wat Molilok bell tower, submitting a hospital deposition.',
          sk: 'Arthit prežil väznenie vo zvonici chrámu Wat Molilok a podal nemocničnú výpoveď.',
        ),
      );
    }

    if (state.flagValue('jaruchart_protected') == true) {
      outcomes.add(
        const LocalizedText(
          en: 'Protected witness Jaruchart confirmed the 177 km/h radar cover-up.',
          sk: 'Chránený svedok Jaruchart potvrdil ututlanie rýchlosti 177 km/h.',
        ),
      );
    }
    if (state.flagValue('officer_protected') == true) {
      outcomes.add(
        const LocalizedText(
          en: 'Lt. Somsak authenticated the purged Interpol Red Notice audit trail.',
          sk: 'Poručík Somsak overil vymazanú auditnú stopu červeného obežníka Interpolu.',
        ),
      );
    }
    if (lawfulPierArrest) {
      outcomes.add(
        const LocalizedText(
          en: 'Article 157 malfeasance warrants were executed under judicial seal at the Wat Molilok pier.',
          sk: 'Zatykače pre zneužitie právomoci podľa § 157 boli vykonané pod súdnou pečaťou na móle Wat Molilok.',
        ),
      );
    } else {
      outcomes.add(
        const LocalizedText(
          en: 'Tactical pier interception stopped the Singapore escape charter before takeoff.',
          sk: 'Taktický zásah na móle zastavil únikový hydroplán do Singapuru pred vzletom.',
        ),
      );
    }

    final isStrong = hostageUnharmed &&
        (lawfulPierArrest || corroboratedCount >= 6) &&
        disputedCount == 0 &&
        heat <= 45;

    final isCompromised = !isStrong &&
        (hostageSaved && (corroboratedCount >= 3 || lawfulPierArrest) && heat <= 75);

    if (isStrong) {
      return CampaignEndingSummary(
        tier: EndingTier.strongEvidence,
        endingId: 'ending_strong_evidence',
        title: const LocalizedText(
          en: 'Ending I: Unbroken Chain of Evidence',
          sk: 'Koniec I: Neprerušená reťaz dôkazov',
        ),
        summary: const LocalizedText(
          en: 'With Arthit testifying unharmed and corroborated forensic linguistics linking the 2549 assassination, the 177 km/h cover-up, and the Wat Molilok Karant ledger, the Bangkok Criminal Court convicts MP Banyin, Vorakarn Kraiwat, and their state accomplices on all counts.',
          sk: 'Vďaka svedectvu nezraneného Arthita a potvrdeným forenzno-lingvistickým dôkazom spájajúcim vraždu z roku 2549, ututlanie rýchlosti 177 km/h a účtovnú knihu z Wat Molilok odsudzuje Trestný súd v Bangkoku poslanca Banyina, Vorakarna Kraiwata a ich komplicov vo všetkých bodoch obžaloby.',
        ),
        corroboratedEvidenceCount: corroboratedCount,
        totalEvidenceCount: totalEvidence,
        hostageSaved: hostageSaved,
        hostageUnharmed: hostageUnharmed,
        syndicateHeat: heat,
        keyOutcomes: outcomes,
      );
    } else if (isCompromised) {
      return CampaignEndingSummary(
        tier: EndingTier.compromisedJustice,
        endingId: 'ending_compromised_justice',
        title: const LocalizedText(
          en: 'Ending II: Compromised Justice',
          sk: 'Koniec II: Kompromitovaná spravodlivosť',
        ),
        summary: const LocalizedText(
          en: 'MP Banyin is convicted for the 2549 murder and the bell-tower kidnapping, and the Spaceless Syndicate is dismantled—yet disputed procedural links allow several financial intermediaries to negotiate reduced sentences.',
          sk: 'Poslanec Banyin je odsúdený za vraždu z roku 2549 a únos vo zvonici a Syndikát bez medzier je rozložený – avšak sporné procesné ohnivká umožnia viacerým finančným prostredníkom vyjednať si znížené tresty.',
        ),
        corroboratedEvidenceCount: corroboratedCount,
        totalEvidenceCount: totalEvidence,
        hostageSaved: hostageSaved,
        hostageUnharmed: hostageUnharmed,
        syndicateHeat: heat,
        keyOutcomes: outcomes,
      );
    } else {
      return CampaignEndingSummary(
        tier: EndingTier.exposedPartialAccountability,
        endingId: 'ending_exposed_partial_accountability',
        title: const LocalizedText(
          en: 'Ending III: Exposed in the Neon Rain (Partial Accountability)',
          sk: 'Koniec III: Odhalení v neónovom daždi (Čiastočná zodpovednosť)',
        ),
        summary: const LocalizedText(
          en: 'High syndicate heat and contested seizures limit the courtroom convictions to the core conspirators, but your public release of the decoded transcripts shatters the syndicate’s political protection across Bangkok.',
          sk: 'Vysoký tlak syndikátu a napadnuté zaistenia dôkazov obmedzia súdne odsúdenia na hlavných sprisahancov, no verejné zverejnenie dekódovaných prepisov rúca politickú ochranu syndikátu v celom Bangkoku.',
        ),
        corroboratedEvidenceCount: corroboratedCount,
        totalEvidenceCount: totalEvidence,
        hostageSaved: hostageSaved,
        hostageUnharmed: hostageUnharmed,
        syndicateHeat: heat,
        keyOutcomes: outcomes,
      );
    }
  }
}
