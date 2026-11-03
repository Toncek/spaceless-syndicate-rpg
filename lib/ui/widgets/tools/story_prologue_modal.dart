import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../data/models/case_models.dart';
import '../../../services/language_service.dart';
import '../../../utils/app_strings.dart';
import '../../theme/syndicate_theme.dart';

class StoryPrologueModal extends ConsumerStatefulWidget {
  final CaseFile caseFile;
  final VoidCallback onFinish;

  const StoryPrologueModal({
    super.key,
    required this.caseFile,
    required this.onFinish,
  });

  @override
  ConsumerState<StoryPrologueModal> createState() => _StoryPrologueModalState();
}

class _StoryPrologueModalState extends ConsumerState<StoryPrologueModal> {
  int _currentPageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(appLanguageProvider);
    final textList = widget.caseFile.prologuePagesFor(lang);

    if (textList.isEmpty) {
      return Center(
        child: ElevatedButton(
          onPressed: widget.onFinish,
          child: const Text('Start Act'),
        ),
      );
    }

    final hasNext = _currentPageIndex < textList.length - 1;
    final hasPrev = _currentPageIndex > 0;

    return Dialog(
      backgroundColor: SyndicateColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: SyndicateColors.neonCyan, width: 2),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.caseFile.titleFor(lang).toUpperCase(),
                style: GoogleFonts.orbitron(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: SyndicateColors.neonCyan,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: SyndicateColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: SyndicateColors.surfaceBorder),
              ),
              child: Text(
                textList[_currentPageIndex],
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: SyndicateColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (hasPrev)
                  Expanded(
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      ),
                      onPressed: () {
                        setState(() {
                          _currentPageIndex--;
                        });
                      },
                      icon: const Icon(Icons.arrow_back, color: SyndicateColors.neonCyan, size: 16),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          AppStrings.get('btn_prev_chapter', lang),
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
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      backgroundColor: SyndicateColors.neonCyan,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      if (hasNext) {
                        setState(() {
                          _currentPageIndex++;
                        });
                      } else {
                        widget.onFinish();
                      }
                    },
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        hasNext
                            ? AppStrings.get('btn_next_chapter', lang)
                            : AppStrings.get('btn_confirm', lang),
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
        ),
      ),
    );
  }
}
