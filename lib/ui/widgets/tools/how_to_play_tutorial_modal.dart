import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/language_service.dart';
import '../../../utils/app_strings.dart';
import '../../theme/syndicate_theme.dart';

class HowToPlayTutorialModal extends ConsumerStatefulWidget {
  const HowToPlayTutorialModal({super.key});

  @override
  ConsumerState<HowToPlayTutorialModal> createState() => _HowToPlayTutorialModalState();
}

class _HowToPlayTutorialModalState extends ConsumerState<HowToPlayTutorialModal> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.of(context).pop();
    }
  }
  
  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(appLanguageProvider);

    return Dialog(
      backgroundColor: SyndicateColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: SyndicateColors.surfaceBorder, width: 2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: SyndicateColors.background,
                border: Border(bottom: BorderSide(color: SyndicateColors.surfaceBorder)),
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.help_outline, color: SyndicateColors.neonCyan),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppStrings.get('how_to_play_title', lang),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: SyndicateColors.neonCyan,
                            letterSpacing: 1.1,
                          ),
                    ),
                  ),
                  InkWell(
                    onTap: () => ref.read(appLanguageProvider.notifier).toggleLanguage(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: SyndicateColors.neonCyan),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        lang.toUpperCase(),
                        style: const TextStyle(
                          color: SyndicateColors.neonCyan,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.close, color: SyndicateColors.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            
            // Content
            Flexible(
              child: Container(
                constraints: const BoxConstraints(maxHeight: 400),
                child: ClipRRect(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    children: [
                      _buildStep1(lang),
                      _buildStep2(lang),
                      _buildStep3(lang),
                      _buildStep4(lang),
                    ],
                  ),
                ),
              ),
            ),

            // Footer Navigation
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: SyndicateColors.surfaceBorder)),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(4, (index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _currentPage == index
                              ? SyndicateColors.neonCyan
                              : SyndicateColors.surfaceBorder,
                        ),
                      );
                    }),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (_currentPage > 0)
                        OutlinedButton(
                          onPressed: _prevPage,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: SyndicateColors.surfaceBorder),
                            foregroundColor: SyndicateColors.textSecondary,
                          ),
                          child: Text(AppStrings.get('btn_back', lang)),
                        ),
                      ElevatedButton(
                        onPressed: _nextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SyndicateColors.neonCyan,
                          foregroundColor: Colors.black,
                        ),
                        child: Text(
                          _currentPage == 3
                              ? (lang == 'sk' ? 'Začať vyšetrovanie' : 'Start Investigation')
                              : (lang == 'sk' ? 'Ďalej' : 'Next'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1(String lang) {
    final bodyStr1 = AppStrings.get('tutorial_slide_1_body', lang);
    final bodyStr2 = (lang == 'sk' 
        ? 'Preskúmajte 4 štvrte Bangkoku (4 fázy OBEC) a rozlúsknite thajský jazyk.'
        : 'Explore the 4 Bangkok Districts (4 OBEC stages) and crack the Thai language.');
        
    return _buildSlide(
      title: AppStrings.get('tutorial_slide_1_title', lang),
      body: '$bodyStr1\n\n$bodyStr2',
      icon: Icons.map_outlined,
    );
  }

  Widget _buildStep2(String lang) {
    return _buildSlide(
      title: lang == 'sk' ? 'Vaši 3 Špecialisti' : 'Your 3 Specialists',
      body: (lang == 'sk' 
            ? 'Prepínajte medzi špecialistami na vyriešenie rôznych stôp:\n\n'
              '- Pouličný Fixer používa Lupu Inšpektora Písiem na dešifrovanie poškodených textov.\n'
              '- Fonetický Analytik používa Kham Phuan Osciloskop na prelomenie slangových hádaniek.\n'
              '- Kryptograf používa Syntaktický Laserový Rezač na analýzu vetnej štruktúry.'
            : 'Switch between specialists to solve different clues:\n\n'
              '- Street Fixer uses Font Inspector Loupe to decode corrupted texts.\n'
              '- Phonetic Analyst uses Kham Phuan Oscilloscope to break slang puzzles.\n'
              '- Cryptographer uses Syntactic Laser Cutter to parse sentence structure.'),
      icon: Icons.group_outlined,
      customWidget: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Flexible(child: ClipOval(child: Image.asset('assets/specialists/street_fixer.webp', height: 48, width: 48, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink()))),
          Flexible(child: ClipOval(child: Image.asset('assets/specialists/phonetic_analyst.webp', height: 48, width: 48, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink()))),
          Flexible(child: ClipOval(child: Image.asset('assets/specialists/cryptographer.webp', height: 48, width: 48, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink()))),
        ],
      ),
    );
  }

  Widget _buildStep3(String lang) {
    final bodyStr1 = AppStrings.get('tutorial_slide_2_body', lang);
    final bodyStr2 = (lang == 'sk' 
        ? 'Pozor! Predsunuté samohlásky (เ-, แ-, โ-, ใ-, ไ-) sa nachádzajú naľavo od spoluhlásky. Režte okolo celého rámca samohlásky a označujte Podmet + Sloveso + Predmet + Čas!'
        : 'Watch out! Pre-posed vowels (เ-, แ-, โ-, ใ-, ไ-) sit left of a consonant. Cut around the whole vowel frame and tag Subject + Verb + Object + Time!');

    return _buildSlide(
      title: AppStrings.get('tutorial_slide_2_title', lang),
      body: '$bodyStr1\n\n$bodyStr2',
      icon: Icons.content_cut,
    );
  }

  Widget _buildStep4(String lang) {
    return _buildSlide(
      title: lang == 'sk' ? 'SRS Zápisník Prípadov a Zadržania' : 'SRS Decay Casebook & Interceptions',
      body: (lang == 'sk' 
            ? 'Píšte si vlastné hypotézy o význame slov. '
              'Atrament časom bledne a musíte si slová pripomínať.\n\n'
              'Ak sa pozriete na významy počas aktívneho dialógu, spustíte časované Pouličné Zadržanie syndikátom. Rozhodujte sa rýchlo!'
            : 'Write your own word hypotheses. '
              'Ink decays over time and you must recall words.\n\n'
              'If you peek at meanings during active dialogue, you trigger a timed Street Interception patrol. Make choices fast!'),
      icon: Icons.menu_book,
    );
  }

  Widget _buildSlide({required String title, required String body, required IconData icon, Widget? customWidget}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: SyndicateColors.neonCyan.withValues(alpha: 0.8)),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: SyndicateColors.textPrimary,
            ),
          ),
          if (customWidget != null) ...[
            const SizedBox(height: 16),
            customWidget,
          ],
          const SizedBox(height: 16),
          Text(
            body,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: SyndicateColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
