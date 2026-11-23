import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/data/models/story_schema_v2.dart';
import 'package:spaceless_syndicate_rpg/data/models/story_state_models.dart';
import 'package:spaceless_syndicate_rpg/services/story_engine.dart';
import 'package:spaceless_syndicate_rpg/ui/theme/syndicate_theme.dart';
import 'package:spaceless_syndicate_rpg/ui/widgets/narrative/narrative_presentation_widgets.dart';

void main() {
  group('G05 — Dialogue and Choice Presentation Widgets', () {
    final sampleBeats = <StoryBeat>[
      const StoryBeat(
        id: 'beat_1',
        speakerId: 'chai_the_crowbar',
        speakerLabel: LocalizedText(
          en: 'Chai "The Crowbar"',
          sk: 'Chai „Páčidlo“',
        ),
        text: LocalizedText(
          en: 'Check the acrylic neon sign above the stall.',
          sk: 'Skontroluj akrylový neónový nápis nad stánkom.',
        ),
        thaiText: 'เขาส่งของคืนนี้',
        stagedHints: [
          LocalizedText(
            en: 'Hint 1: Compare the initial loop on บ vs. ป.',
            sk: 'Nápoveda 1: Porovnaj počiatočnú slučku na บ a ป.',
          ),
          LocalizedText(
            en: 'Hint 2: Look at the time particle at the end.',
            sk: 'Nápoveda 2: Pozri sa na časovú časticu na konci.',
          ),
        ],
      ),
    ];

    const sampleResponseBeat = StoryBeat(
      id: 'resp_beat_1',
      speakerId: 'uncle_somchai',
      speakerLabel: LocalizedText(
        en: 'Uncle Somchai',
        sk: 'Strýko Somchai',
      ),
      text: LocalizedText(
        en: 'They swapped my sign before midnight.',
        sk: 'Vymenili môj nápis pred polnocou.',
      ),
    );

    final sampleChoice = StoryChoice(
      id: 'somchai_interview_approach',
      prompt: const LocalizedText(
        en: 'How do you question Uncle Somchai?',
        sk: 'Ako budeš vypočúvať strýka Somchaia?',
      ),
      options: const [
        ChoiceOption(
          id: 'patient_reassure',
          label: LocalizedText(
            en: 'Reassure him quietly before showing the forged ledger.',
            sk: 'Najprv ho pokojne uisti a až potom ukáž sfalšovanú knihu.',
          ),
          responseText: LocalizedText(
            en: 'Somchai exhales and points toward the drainage grate.',
            sk: 'Somchai si vydýchne a ukáže k odtokovej mriežke.',
          ),
          responseBeatId: 'resp_beat_1',
        ),
        ChoiceOption(
          id: 'press_with_forgery',
          label: LocalizedText(
            en: 'Confront him directly with the forged sign.',
            sk: 'Priamo ho konfrontuj so sfalšovaným nápisom.',
          ),
        ),
      ],
    );

    testWidgets(
      'renders English and Slovak narrative beats, Thai text with height 1.8, and progressive staged hints without Tooltip',
      (tester) async {
        String? playedThai;
        String? hintedBeatId;

        await tester.pumpWidget(
          MaterialApp(
            theme: SyndicateTheme.darkTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: NarrativeBeatPanel(
                  sectionTitle: 'SCENE BRIEFING',
                  beats: sampleBeats,
                  lang: 'en',
                  onPlayThaiTts: (thai) => playedThai = thai,
                  onHintRequested: (beatId) => hintedBeatId = beatId,
                ),
              ),
            ),
          ),
        );

        expect(find.text('CHAI "THE CROWBAR"'), findsOneWidget);
        expect(find.text('STREET_FIXER'), findsOneWidget);
        expect(
          find.text('Check the acrylic neon sign above the stall.'),
          findsOneWidget,
        );
        expect(find.byType(Tooltip), findsNothing);

        final thaiTextWidget = tester.widget<Text>(
          find.byKey(const ValueKey('story_beat_thai_beat_1')),
        );
        expect(thaiTextWidget.data, 'เขาส่งของคืนนี้');
        expect(thaiTextWidget.style?.height, 1.8);

        await tester.tap(find.byKey(const ValueKey('story_beat_tts_beat_1')));
        await tester.pump();
        expect(playedThai, 'เขาส่งของคืนนี้');

        // Staged hints are hidden until requested
        expect(
          find.byKey(const ValueKey('story_beat_hint_beat_1_0')),
          findsNothing,
        );
        await tester.tap(
          find.byKey(const ValueKey('story_beat_reveal_hint_beat_1')),
        );
        await tester.pump();
        expect(hintedBeatId, 'beat_1');
        expect(
          find.text('Hint 1: Compare the initial loop on บ vs. ป.'),
          findsOneWidget,
        );

        // Re-render in Slovak
        await tester.pumpWidget(
          MaterialApp(
            theme: SyndicateTheme.darkTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: NarrativeBeatPanel(
                  sectionTitle: 'ÚVOD SCÉNY',
                  beats: sampleBeats,
                  lang: 'sk',
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(
          find.text('Skontroluj akrylový neónový nápis nad stánkom.'),
          findsOneWidget,
        );
        expect(
          find.text('Nápoveda 1: Porovnaj počiatočnú slučku na บ a ป.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'renders conditional choice options, commits once, and prevents repeat submission',
      (tester) async {
        String? selectedId;
        int tapCount = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: SyndicateTheme.darkTheme,
            home: StatefulBuilder(
              builder: (context, setState) {
                return Scaffold(
                  body: SingleChildScrollView(
                    child: ConditionalChoicePanel(
                      choice: sampleChoice,
                      visibleOptions: sampleChoice.options,
                      selectedOptionId: selectedId,
                      committedResponseBeat:
                          selectedId == 'patient_reassure'
                              ? sampleResponseBeat
                              : null,
                      lang: 'en',
                      onSelectOption: (optionId) {
                        tapCount++;
                        setState(() {
                          selectedId = optionId;
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        );

        expect(find.text('How do you question Uncle Somchai?'), findsOneWidget);

        await tester.tap(
          find.byKey(
            const ValueKey(
              'choice_option_somchai_interview_approach_patient_reassure',
            ),
          ),
        );
        await tester.pump();

        expect(selectedId, 'patient_reassure');
        expect(tapCount, 1);
        expect(
          find.text('Somchai exhales and points toward the drainage grate.'),
          findsOneWidget,
        );
        expect(
          find.text('They swapped my sign before midnight.'),
          findsOneWidget,
        );

        // Attempt to tap the second option after commitment
        await tester.tap(
          find.byKey(
            const ValueKey(
              'choice_option_somchai_interview_approach_press_with_forgery',
            ),
          ),
        );
        await tester.pump();

        expect(selectedId, 'patient_reassure');
        expect(tapCount, 1);
      },
    );

    testWidgets(
      'renders EvidenceAndAftermathPanel and fits 320x640 narrow portrait without overflow',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        const records = <EvidenceRecord>[
          EvidenceRecord(
            evidenceId: 'ev_ch01_sign_forgery',
            titleEn: 'Forged Acrylic Stall Sign',
            titleSk: 'Sfalšovaný akrylový nápis stánku',
            summaryEn: 'Headless neon font disguises ปลา as บลา.',
            summarySk: 'Bezhlavé neónové písmo maskuje ปลา ako บลา.',
            sourceSceneId: 'act1_market_stall_01',
            sourceHotspotId: 'stall_01_sign',
            reliability: EvidenceReliability.corroborated,
            category: EvidenceEpistemicCategory.known,
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            theme: SyndicateTheme.darkTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    NarrativeBeatPanel(
                      sectionTitle: 'SCENE BRIEFING',
                      beats: sampleBeats,
                      lang: 'en',
                    ),
                    ConditionalChoicePanel(
                      choice: sampleChoice,
                      visibleOptions: sampleChoice.options,
                      selectedOptionId: 'patient_reassure',
                      committedResponseBeat: sampleResponseBeat,
                      lang: 'en',
                      onSelectOption: (_) {},
                    ),
                    const EvidenceAndAftermathPanel(
                      evidenceRecords: records,
                      closingBeats: [],
                      syndicateHeat: 10,
                      lang: 'en',
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Forged Acrylic Stall Sign'), findsOneWidget);
        expect(find.text('CORROBORATED'), findsOneWidget);
        expect(find.text('KNOWN'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders CampaignEndingSummaryCard title, summary, evidence count, and key outcomes in EN and SK without overflow',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        const summary = CampaignEndingSummary(
          tier: EndingTier.strongEvidence,
          endingId: 'ending_strong_evidence',
          title: LocalizedText(
            en: 'Ending I: Unbroken Chain of Evidence',
            sk: 'Koniec I: Neprerušená reťaz dôkazov',
          ),
          summary: LocalizedText(
            en: 'The Bangkok Criminal Court convicts all conspirators on every count.',
            sk: 'Trestný súd v Bangkoku odsúdi všetkých sprisahancov vo všetkých bodoch.',
          ),
          corroboratedEvidenceCount: 6,
          totalEvidenceCount: 7,
          hostageSaved: true,
          hostageUnharmed: true,
          syndicateHeat: 25,
          keyOutcomes: [
            LocalizedText(
              en: 'Arthit was rescued unharmed and testified in person.',
              sk: 'Arthit bol zachránený bez zranení a svedčil osobne.',
            ),
            LocalizedText(
              en: 'Article 157 warrants executed at Wat Molilok pier.',
              sk: 'Zatykače podľa § 157 vykonané na móle Wat Molilok.',
            ),
          ],
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: CampaignEndingSummaryCard(
                  summary: summary,
                  lang: 'en',
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('campaign_ending_summary_card')),
          findsOneWidget,
        );
        expect(find.text('STRONG EVIDENCE'), findsOneWidget);
        expect(find.text('Ending I: Unbroken Chain of Evidence'), findsOneWidget);
        expect(
          find.text('The Bangkok Criminal Court convicts all conspirators on every count.'),
          findsOneWidget,
        );
        expect(find.textContaining('6/7'), findsOneWidget);
        expect(find.text('HEAT: 25'), findsOneWidget);
        expect(
          find.text('Arthit was rescued unharmed and testified in person.'),
          findsOneWidget,
        );
        expect(
          find.text('Article 157 warrants executed at Wat Molilok pier.'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: CampaignEndingSummaryCard(
                  summary: summary,
                  lang: 'sk',
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('SILNÉ DÔKAZY'), findsOneWidget);
        expect(find.text('Koniec I: Neprerušená reťaz dôkazov'), findsOneWidget);
        expect(
          find.text('Trestný súd v Bangkoku odsúdi všetkých sprisahancov vo všetkých bodoch.'),
          findsOneWidget,
        );
        expect(find.textContaining('6/7'), findsOneWidget);
        expect(find.text('TLAK: 25'), findsOneWidget);
        expect(
          find.text('Arthit bol zachránený bez zranení a svedčil osobne.'),
          findsOneWidget,
        );
        expect(
          find.text('Zatykače podľa § 157 vykonané na móle Wat Molilok.'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}
