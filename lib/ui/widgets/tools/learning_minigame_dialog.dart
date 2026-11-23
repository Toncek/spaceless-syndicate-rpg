import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../data/models/case_models.dart';
import '../../../services/language_service.dart';
import '../../../utils/app_strings.dart';
import '../../theme/syndicate_theme.dart';
import '../../view_models/investigation_view_model.dart';

class LearningMinigameDialog extends ConsumerStatefulWidget {
  final CaseNode node;

  const LearningMinigameDialog({super.key, required this.node});

  @override
  ConsumerState<LearningMinigameDialog> createState() => _LearningMinigameDialogState();
}

class _LearningMinigameDialogState extends ConsumerState<LearningMinigameDialog> {
  int _stage = 0; // 0: Flashcards, 1: Quiz, 2: Sentence Builder
  int _wordIndex = 0;
  String? _selectedQuizAnswer;
  List<ThaiToken> _shuffledSentenceTokens = [];
  List<ThaiToken> _builtSentence = [];

  List<ThaiToken> get _tokens {
    final tokens = <ThaiToken>[];
    for (final h in widget.node.hotspots) {
      tokens.addAll(h.tokens);
    }
    return tokens;
  }

  @override
  void initState() {
    super.initState();
    _initSentenceBuilder();
  }

  void _initSentenceBuilder() {
    _shuffledSentenceTokens = List.of(_tokens)..shuffle();
    _builtSentence = [];
  }

  @override
  Widget build(BuildContext context) {
    final tokens = _tokens;
    if (tokens.isEmpty) {
      return const Dialog(child: Padding(padding: EdgeInsets.all(16), child: Text('No words found.')));
    }

    Widget content;
    if (_stage == 0) {
      content = _buildStage1Flashcards(tokens);
    } else if (_stage == 1) {
      content = _buildStage2Quiz(tokens);
    } else {
      content = _buildStage3Sentence(tokens);
    }

    final lang = ref.watch(appLanguageProvider);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: SyndicateColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: SyndicateColors.neonCyan, width: 2),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '🎓 ${AppStrings.get('practice_learn_title', lang)}',
                  style: GoogleFonts.orbitron(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: SyndicateColors.neonCyan,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),
              content,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStage1Flashcards(List<ThaiToken> tokens) {
    final lang = ref.watch(appLanguageProvider);
    final token = tokens[_wordIndex];
    final vm = ref.read(investigationViewModelProvider);

    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            token.th,
            style: SyndicateTheme.thaiStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: SyndicateColors.neonCyan,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Text(token.enph, style: const TextStyle(fontSize: 24, color: SyndicateColors.textSecondary), textAlign: TextAlign.center),
        Text(token.meaningFor(lang), style: const TextStyle(fontSize: 24, color: SyndicateColors.textPrimary), textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.volume_up, color: SyndicateColors.neonCyan),
              onPressed: () => vm.ttsService.playNormal(token.th),
            ),
            IconButton(
              icon: const Icon(Icons.slow_motion_video, color: SyndicateColors.neonAmber),
              onPressed: () => vm.ttsService.playForensicSlow(token.th),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            if (_wordIndex > 0)
              Expanded(
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  ),
                  onPressed: () => setState(() => _wordIndex--),
                  icon: const Icon(Icons.arrow_back, color: SyndicateColors.neonCyan, size: 16),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      AppStrings.get('btn_prev_word', lang),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: SyndicateColors.neonCyan),
                    ),
                  ),
                ),
              )
            else
              const Spacer(),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  backgroundColor: SyndicateColors.neonCyan,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  if (_wordIndex < tokens.length - 1) {
                    setState(() => _wordIndex++);
                  } else {
                    setState(() {
                      _stage = 1;
                      _wordIndex = 0;
                    });
                  }
                },
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _wordIndex < tokens.length - 1
                        ? AppStrings.get('btn_next_word', lang)
                        : (lang == 'sk' ? 'Ďalšia fáza' : 'Next Stage'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStage2Quiz(List<ThaiToken> tokens) {
    final lang = ref.watch(appLanguageProvider);
    final vm = ref.read(investigationViewModelProvider);
    final currentToken = tokens[_wordIndex];

    // Generate fake choices by picking other random tokens (or just fallback if few)
    List<String> choices = tokens.map((t) => t.meaningFor(lang)).toList();
    if (choices.length > 4) {
      choices = choices.sublist(0, 4);
    }
    if (!choices.contains(currentToken.meaningFor(lang))) {
      choices[0] = currentToken.meaningFor(lang);
    }
    choices.shuffle();

    return Column(
      children: [
        Text(
          lang == 'sk' ? 'Priraďte Význam' : 'Match Meaning', 
          style: const TextStyle(color: SyndicateColors.neonCyan, fontSize: 18), 
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            currentToken.th,
            style: SyndicateTheme.thaiStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.volume_up, color: SyndicateColors.neonCyan),
          onPressed: () => vm.ttsService.playNormal(currentToken.th),
        ),
        const SizedBox(height: 16),
        ...choices.map((choice) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _selectedQuizAnswer == choice 
                ? (choice == currentToken.meaningFor(lang) ? SyndicateColors.successEmerald : SyndicateColors.alertCrimson)
                : SyndicateColors.surface,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _selectedQuizAnswer = choice;
              });
              if (choice == currentToken.meaningFor(lang)) {
                Future.delayed(const Duration(milliseconds: 500), () {
                  if (mounted) {
                    setState(() {
                      _selectedQuizAnswer = null;
                      if (_wordIndex < tokens.length - 1) {
                        _wordIndex++;
                      } else {
                        _stage = 2; // Move to sentence builder
                      }
                    });
                  }
                });
              }
            },
            child: Text(choice),
          ),
        )),
      ],
    );
  }

  Widget _buildStage3Sentence(List<ThaiToken> tokens) {
    final lang = ref.watch(appLanguageProvider);
    final vm = ref.read(investigationViewModelProvider);
    
    // Check if sentence is fully built correctly
    bool isComplete = _builtSentence.length == tokens.length;
    bool isCorrect = false;
    if (isComplete) {
      isCorrect = true;
      for (int i = 0; i < tokens.length; i++) {
        if (_builtSentence[i].id != tokens[i].id) {
          isCorrect = false;
          break;
        }
      }
    }

    // Get the target prompt texts
    final continuousThai = widget.node.hotspots.firstWhere((h) => h.tokens.isNotEmpty, orElse: () => widget.node.hotspots.first).rawContinuousThai;
    final skPrompt = "Poskladajte vetu: ${tokens.map((t) => t.sk).join(' ')}";
    final enPrompt = "Build sentence: ${tokens.map((t) => t.en).join(' ')}";
    final prompt = lang == 'sk' ? skPrompt : enPrompt;

    return Column(
      children: [
        const Text('Sentence Builder', style: TextStyle(color: SyndicateColors.neonCyan, fontSize: 18), textAlign: TextAlign.center),
        const SizedBox(height: 16),
        
        // Target Sentence Prompt
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: SyndicateColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: SyndicateColors.neonCyan),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  prompt,
                  style: const TextStyle(color: SyndicateColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.volume_up, color: SyndicateColors.neonCyan),
                onPressed: () {
                  vm.ttsService.playNormal(continuousThai);
                },
                tooltip: 'Play full sentence',
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _builtSentence.map((token) => Chip(label: Text(token.th), backgroundColor: SyndicateColors.neonCyan)).toList(),
        ),
        if (isComplete && !isCorrect)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              lang == 'sk' ? 'Nesprávne poradie! Skúste to znova.' : 'Incorrect order! Try again.', 
              style: const TextStyle(color: SyndicateColors.alertCrimson)
            ),
          ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _shuffledSentenceTokens.map((token) => ActionChip(
            label: Text(token.th),
            onPressed: () {
              vm.ttsService.playNormal(token.th);
              setState(() {
                _builtSentence.add(token);
                _shuffledSentenceTokens.remove(token);
              });
            },
          )).toList(),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: SyndicateColors.alertCrimson,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                ),
                onPressed: () {
                  if (_builtSentence.isNotEmpty) {
                    setState(() {
                      _shuffledSentenceTokens.add(_builtSentence.last);
                      _builtSentence.removeLast();
                    });
                  }
                },
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    AppStrings.get('btn_step_back', lang),
                    maxLines: 1,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCorrect ? SyndicateColors.successEmerald : SyndicateColors.surfaceBorder,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                ),
                onPressed: isCorrect ? () => Navigator.of(context).pop() : null,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    lang == 'sk' ? 'Dokončiť' : 'Finish',
                    maxLines: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
