# The Spaceless Syndicate: Echoes of Bangkok
## Game Master Specification

**Document status:** Proposed target specification, version 0.1  
**Repository baseline inspected:** 11 November 2026  
**Genre:** Story-driven linguistic detective RPG / 2D point-and-click investigation  
**Current implementation:** Flutter / Dart, JSON-authored case content  
**Target language:** Thai  
**Current support languages:** English and Slovak

---

## 1. Product vision

**The Spaceless Syndicate is a detective story in which the player learns to read, hear, segment, and interpret real Thai because understanding Thai is the way to solve the case.**

The player joins a small forensic investigation team in a fictionalized cyber-noir Bangkok. A suspicious death exposes a larger network that hides evidence in ordinary Thai writing: continuous text without word spaces, manipulated signs, spoken sound patterns, informal slang, names, dates, and official documents. The player investigates scenes, questions witnesses, works with specialist teammates, learns the linguistic rule required by each clue, and decides what to do with the evidence.

The game must not feel like a conventional vocabulary quiz with a detective skin. Every important language challenge should answer a story question, change what the player knows, or affect what happens next.

### Product promise

After playing, a beginner should have made meaningful progress toward reading Thai script and understanding simple spoken and written Thai. They should also remember the story because their own deductions helped reveal it.

### Design pillars

1. **Story first, language essential.** Every chapter has a dramatic question. Its Thai tasks are tools for answering it, not unrelated exercises.
2. **Learning through investigation.** Players infer, test, receive feedback, and use new knowledge in context.
3. **A team with distinct expertise.** The three specialists provide different investigative lenses. The player chooses who to rely on and when.
4. **Consequences without dead ends.** Choices influence trust, evidence quality, risk, and later scenes. A mistake should create a cost or alternate route, not make the campaign unwinnable.
5. **Thai is displayed authentically.** Thai text must preserve correct Unicode ordering, authentic spacing conventions, and accurate linguistic explanations.
6. **A coherent, replayable campaign.** The twenty existing chapter locations form one continuous mystery with character arcs, recurring clues, and a payoff.
7. **Accessible practice.** The casebook and hints are learning aids. Using help may change narrative risk in context, but must not erase a learner's accumulated progress.

## 2. Scope and audience

### Intended audience

- Adult and older-teen learners who are beginning to learn Thai.
- English-speaking learners as the primary content audience, with Slovak as a supported interface/content localization.
- Players who enjoy detective fiction, environmental investigation, narrative choices, and puzzle-solving.
- Learners who want to understand Thai signs, messages, short conversations, and basic written evidence rather than memorize isolated word lists.

### Platforms and current technical baseline

The uploaded project is a Flutter application with Android, iOS, web, Linux, macOS, and Windows project folders. Android/mobile is the primary product target for planning; other targets should remain buildable where practical. The current code uses Riverpod, JSON files under `assets/cases/`, local preferences, Google Drive backup, Thai TTS, and custom learning/investigation widgets.

Do not migrate engines or rewrite the application framework as part of this story upgrade. The first goal is to improve the existing Flutter game safely.

### Non-goals for the first story-driven release

- No open-world simulation or free-roaming 3D Bangkok.
- No procedural AI-generated plot at runtime.
- No online multiplayer or live-service economy.
- No large, permanently diverging branching tree that multiplies content and QA effort.
- No replacement of the existing Thai puzzle tools before a clear technical reason is demonstrated.
- No requirement to finish all optional side stories before completing the core mystery.

## 3. Core player experience

### 3.1 Main loop

1. **Receive a story beat.** A scene begins with a concise narrative setup, a character interaction, or a newly discovered document.
2. **Explore the location.** The player taps visible scene hotspots and checks the case board for what is known and what is still uncertain.
3. **Choose a specialist.** The appropriate teammate opens the relevant forensic tool. The player can switch roles when useful.
4. **Learn the language rule.** The game explains only the knowledge needed for the clue, using a short example and optional guided practice.
5. **Solve the Thai clue.** The player segments a continuous Thai line, identifies a look-alike character, interprets a sound/slang pattern, recognizes a tone contrast, or reads a document.
6. **Interpret the evidence.** A clue should reveal a fact, contradict a statement, identify a person/place/time, or change the player's confidence in a theory.
7. **Make a decision.** In selected scenes, the player chooses how to question a witness, protect a source, share evidence, spend time, or involve a specialist.
8. **See the consequence.** Dialogue, trust, evidence status, risk, and future scene details update. The chapter resolves and the map points to the next lead.
9. **Review naturally.** Previously encountered words return in later scenes, optional casebook review, or short in-world drills.

### 3.2 Chapter structure

Every chapter should include the following content units. A short chapter may combine units, but none should be omitted from the authored design without an explicit reason.

| Unit | Player-facing purpose | Required content |
|---|---|---|
| Cold open | Establish urgency and location | Scene image, short hook, active question |
| Character beat | Make the case personal | Dialogue, reaction, current goal |
| Investigation | Give the player agency | Two or more discoverable clue opportunities where practical |
| Language challenge | Teach a useful Thai skill | Learning objective, example, challenge, feedback |
| Deduction | Connect language to plot | Explicit explanation of what the clue proves and what it does not prove |
| Decision | Create consequence | One meaningful choice in selected chapters; not every hotspot needs a choice |
| Resolution | Reward progress | New evidence, updated theory, character reaction |
| Hook | Pull into the next chapter | New question, threat, lead, or reversal |

### 3.3 Narrative pacing

- A chapter should be playable in approximately 5–12 minutes once the player understands the tools. Learning and replay time can extend this.
- Avoid long blocks of exposition. Break story information into dialogue, inspected objects, short documents, and post-clue reactions.
- Do not force the player to solve every optional language exercise just to understand the basic story. Gate essential evidence behind a core clue; make enrichment and practice optional.
- Major revelations need setup. Do not introduce a suspect, law, historical event, or conspiracy mechanism for the first time in the final explanation.

## 4. Campaign structure

The current repository already contains twenty chapter scenes grouped into four acts. Preserve that structure as the initial campaign backbone. Upgrade its connective tissue, character motivation, clue logic, and consequences before adding a large amount of new content.

| Act | Chapters | District / setting | Existing narrative function | Main language progression |
|---|---:|---|---|---|
| I — The Vanishing Ledger | 1–5 | Night Food Market, garage, banquet, canal | Captain Siwakorn's death, a missing ledger, a silenced witness, and the first clue that the cover-up reaches beyond one crime | Core consonant classes, basic vowels, word boundaries, everyday nouns/verbs, simple clauses |
| II — The Phantom Transit | 6–10 | Transit hub, bus depot, BTS café, highway, footbridge | Forged speed evidence, a planted witness, a bribery trail, an attempted silencing, and the 2549 cold-case connection | High/low consonant contrasts, look-alike characters, more varied syllables, short witness statements, dates/numbers |
| III — The Broadcast Cover-Up | 11–15 | Relay tower, broadcast studio, forensic lab, Interpol desk, prosecutor's office | Illegal weapons and suppressed evidence, a public confession, manipulated forensic records, a vanished notice, and a threat against a judge's family | Tone contrasts, live/dead syllables, Kham Phuan, more complex clauses and official vocabulary |
| IV — The Sanctuary of Silent Marks | 16–20 | Wat Molilok, vault, bell tower, river pier, courtroom | The money trail, hidden records, hostage rescue, confrontation, and final legal reckoning | Longer continuous text, silent marks, loanwords, numbers, mixed skills, contextual reading |

The four act labels are a useful learning progression, not a claim of formal certification. The current README calls them OBEC stages; do not market them as validated OBEC curriculum alignment until an appropriate Thai education specialist has reviewed the mapping.

## 5. Narrative systems

### 5.1 The campaign is branching-convergent

Use **small, state-driven branches that reconverge**. Do not create independent versions of every later chapter.

A choice may change:
- Which dialogue line a character uses later.
- Whether a witness trusts the player or needs extra protection.
- Whether evidence is clean, partial, or disputed.
- Whether an optional scene or specialist interaction becomes available.
- How much attention the syndicate pays to the team.
- Which epilogue variation appears.

The central mystery should remain completable. If the player misses or mishandles evidence, provide a costly alternate route: another witness, more difficult language task, reduced credibility, or a riskier scene.

### 5.2 Story-state model

Maintain a single authoritative campaign state, separate from UI widget state and separate from the vocabulary SRS model.

Proposed minimum state:

| Field | Type | Purpose |
|---|---|---|
| `schemaVersion` | integer | Save migration support |
| `campaignId` | string | Identifies this campaign/save |
| `currentAct` | integer | Current act |
| `currentChapterId` | string | Current chapter |
| `unlockedChapterIds` | set of strings | Chapters available on the map |
| `completedChapterIds` | set of strings | Completed chapters |
| `solvedClueIds` | set of strings | Clues already solved |
| `storyFlags` | map of string to bool/string/number | Named plot facts and outcomes |
| `evidence` | map/list | Evidence status, source, reliability, and provenance |
| `relationshipScores` | map of character ID to bounded integer | Character trust and relationship changes |
| `syndicateHeat` | integer 0–100 | Consequences of exposure, delay, or risky actions |
| `choiceHistory` | map/list | Choice ID and selected option, for continuity and debugging |
| `lastUpdatedAt` | ISO timestamp | Save management |

Start with a small number of meaningful variables. Do not add a statistic unless it changes authored content or a tested game rule.

Suggested story flags include `somchai_testimony_secured`, `grandpa_dii_cleared`, `jaruchart_protected`, `bank_transfer_verified`, `red_notice_preserved`, `hostage_saved`, and `banyin_exposed`. These are proposed IDs, not existing implementation fields.

Keep SRS state in `SrsCasebookService`. Narrative state may record whether the player requested a hint or relied on a teammate, but it must not corrupt the SRS review history.

### 5.3 Evidence system

Each major clue should produce an evidence record, not only a boolean solved marker.

Minimum evidence fields:
- Stable `evidenceId`.
- Source scene and source hotspot/document.
- Short title and localized summary.
- What the evidence supports.
- Reliability status: `unverified`, `corroborated`, `disputed`, or `invalidated`.
- Related suspects/characters and related evidence IDs.
- Whether the player has interpreted it correctly.

The player-facing notebook should show: **Known**, **Inferred**, and **Still uncertain**. This distinction prevents the story from pretending that one spelling puzzle proves a full conspiracy.

### 5.4 Choice design

A meaningful choice has:
- A clear situation and understandable alternatives.
- A visible or inferable short-term consequence.
- A later callback where practical.
- No arbitrary “good/bad” morality label.
- No language knowledge check that secretly punishes the player for not knowing vocabulary that was never taught.

Choice categories for this game:
1. **Interview approach:** patient, direct, or confrontational.
2. **Evidence handling:** preserve chain of custody, leak it, or use it as leverage.
3. **Team reliance:** ask a specialist for help, act independently, or combine expertise.
4. **Risk/time:** protect a witness, pursue the suspect, or secure a document first.

Target at least one consequential choice in each act, with one or two smaller optional choices where story pacing supports them. Branches must reconverge by the next major act boundary unless the story bible explicitly approves an exception.

### 5.5 Fail-forward rules

- Wrong segmentation, tone, or character choice gives a useful explanation and another attempt.
- Repeated mistakes can cost time, increase `syndicateHeat`, or require a follow-up clue, but never permanently block the campaign.
- A failed social choice changes trust or evidence reliability; it does not delete the whole character arc.
- A clue can be solved with escalating hint levels. Record use of hints for adaptive feedback, not shame or permanent learning penalties.

## 6. Character and team specification

The game has three asymmetric specialists. Their role-specific tools already exist and should remain central to the experience.

| Role | Existing tool family | Narrative function | Learning strength |
|---|---|---|---|
| Street Fixer | Font Inspector Loupe, LINE/document inspection | Understands people, money, street sources, forged signs, and digital social evidence | Visual character discrimination, spelling, everyday text/register |
| Phonetic Analyst | Kham Phuan decoder, tone/acoustic analysis | Hears what a speaker says beneath disguise, slang, accent, and sound confusion | Sound contrasts, tones, syllables, spoken language |
| Cryptographer | Syntactic Laser Cutter, Syllable X-Ray | Reads continuous Thai, word boundaries, syllable structure, and formal written evidence | Script, vowels, consonants, segmentation, syntax |

### Canon warning: names are inconsistent

`lib/data/models/specialist_profile.dart` currently defines the codenames Chai “The Crowbar”, Noi “Echo”, and Dr. Vanya. The fallback prologue in `case_models.dart` instead calls the team Dao, Krit, and Korn. The prologue and profile must be reconciled in a dedicated canon-lock task before more character dialogue is written.

The current game does not define the player character clearly. The recommended direction is a mostly silent player-insert protagonist: a newly recruited investigator with a linguistic-analysis background. The player speaks through selected dialogue choices. This allows player agency without requiring a large voiced protagonist script.

### Team arcs

Each specialist should have:
- A personal reason for joining the case.
- A strength and a blind spot.
- A boundary or secret revealed over time.
- At least one scene where their expertise solves a problem no other specialist can solve as efficiently.
- A relationship change caused by the player's choices.

Do not turn the specialists into interchangeable puzzle keys. Their dialogue and investigative methods should change the tone and interpretation of the same evidence.

## 7. Thai-language learning specification

### 7.1 Learning philosophy

Teach authentic Thai in a controlled sequence. The player should repeatedly encounter the same language items in new contexts and retrieve them without being shown the answer immediately.

Every language challenge must specify:
- One primary learning objective.
- Prerequisite knowledge.
- The Thai source string and its verified segmentation.
- A natural English meaning and a natural Slovak meaning.
- Transliteration only where it helps; do not make romanization a substitute for reading Thai.
- A concise explanation of the relevant rule.
- Common error patterns and feedback.
- Audio where pronunciation or tone matters.
- A later retrieval/reuse point.

### 7.2 Skill progression

1. **Script orientation:** consonant shapes, basic vowel positions, Thai Unicode composition, and reading direction.
2. **Consonant system:** mid/high/low classes introduced in manageable groups; class colors support but do not replace instruction.
3. **Vowels and syllable shape:** short/long vowels, preposed and spatial vowels, initial/final consonants.
4. **Tones:** tone marks, consonant class, vowel length, and live/dead syllables; sound comparisons with audio.
5. **Word boundaries and syntax:** continuous Thai text, phrase/word segmentation, particles, common sentence patterns, and context.
6. **Everyday register and informal language:** LINE messages, abbreviations, slang, and Kham Phuan only when context is explained.
7. **Longer reading:** signs, receipts, official notices, dates, numbers, loanwords, and silent marks.

The current act-to-skill progression is a useful outline but should be re-audited. Do not overload Act I with linguistic phenomena that the player has not been taught.

### 7.3 Vocabulary and SRS

- Keep vocabulary records stable across chapters. A word that appears in multiple scenes should use the same ID and canonical meaning unless a documented sense distinction is required.
- Use retrieval practice in new story contexts, not only a separate flashcard screen.
- Separate **I recognized it**, **I inferred it**, and **I recalled it unaided** when measuring mastery.
- Make replay and casebook access predictable and learner-friendly.
- The present mechanic where opening the Casebook during an interrogation resets an SRS interval and triggers a Street Interception is too punitive as a default learning rule. Retain the noir fiction as optional narrative pressure: asking for a hint may consume time or increase in-world suspicion in selected scenes, but must not erase repetitions, ease factor, or scheduled review progress.
- The player should always be able to review a word outside active dialogue without penalty.

### 7.4 Thai content quality gate

Gemini may draft and structure Thai-learning content, but generated Thai is not automatically authoritative.

Before a language item is marked production-ready, a qualified Thai speaker/teacher should review:
- Whether the Thai phrase is natural and grammatically sound.
- Word segmentation and valid cut positions.
- Consonant class, vowel pattern, tone, syllable type, and pronunciation notes.
- Whether transliteration is consistent and learner-friendly.
- Whether English and Slovak translations preserve the intended meaning.
- Whether slang, Kham Phuan, legal, political, or cultural context is authentic and appropriately explained.

A content validator can catch missing fields and malformed indices; it cannot certify that the Thai is correct.

## 8. Scene and interface requirements

### Main screens

1. **Campaign map:** districts, chapter availability, current objective, evidence leads, and act progress. Locked chapters explain the narrative requirement to unlock them.
2. **Scene viewport:** background art, tappable hotspots, active specialist switcher, story/dialogue panel, and clue progress.
3. **Dialogue and choice presentation:** speaker identity, emotion/portrait, Thai text, audio, optional translation/hints, and explicit player options.
4. **Evidence notebook:** sourced evidence, known/inferred/uncertain distinctions, character/suspect links, and chapter conclusions.
5. **Casebook:** vocabulary, syllable analysis, review state, audio, and optional practice.
6. **Chapter aftermath:** concise explanation of what changed, choice consequence, evidence acquired, and next lead.

### UX principles

- Keep the cyber-noir visual identity and current scene artwork.
- Thai text must never clip tone marks or upper vowels. Continue using the established Thai font styling unless a tested replacement is better.
- All hotspot targets must have accessible hit areas and work on narrow phones.
- Use clear back navigation and autosave story decisions immediately after they are committed.
- Do not show a blank image or broken route when an optional asset is missing; show a labeled fallback and log the missing asset in tests/validation.
- The player should understand whether a tool is a required clue, optional practice, or replay.

## 9. Content authoring and data architecture

### 9.1 Data-first rule

Story content, dialogue, choices, clue definitions, and learning metadata should be authored as data. Flutter widgets render the data and should not contain chapter-specific story prose or decision logic.

### 9.2 Proposed content structure

Introduce a versioned story schema alongside the existing JSON format. Migrate incrementally; do not break existing case files in one large conversion.

A chapter definition should support:
- `schemaVersion`, stable `campaignId`, `act`, `chapterId`, `sceneId`, title/localizations, background asset, and map connections.
- `learningObjectives` and `prerequisites`.
- `openingBeats`, `dialogueSequences`, and `closingBeats`.
- `choices`, with stable IDs, conditional visibility, effects, and localized option/response text.
- `clues`, retaining current hotspot puzzle payloads while adding evidence output and optionality.
- `unlockConditions` and completion conditions.
- `nextChapterIds` or graph edges with conditions.
- `contentReview` metadata indicating language/cultural QA state.

Use structured localizations (e.g. `{ "en": "...", "sk": "..." }`) for new data. A legacy adapter may read existing `introText`, `introductionEn`, `fieldNotesEn`, `cliffhangerEn`, and other historical key aliases until the old files are migrated.

### 9.3 Condition and effect vocabulary

Conditions should be declarative and restricted to a documented set, for example:
- `flagEquals`
- `flagExists`
- `evidenceStatus`
- `relationshipAtLeast`
- `heatAtMost`
- `chapterCompleted`
- `clueSolved`

Effects should be declarative and testable, for example:
- `setFlag`
- `addEvidence`
- `updateEvidenceStatus`
- `adjustRelationship`
- `adjustHeat`
- `unlockChapter`
- `completeChapter`

Do not evaluate arbitrary Dart expressions from JSON. Unknown conditions or effects must fail validation and be handled safely in the UI.

### 9.4 Proposed example (illustrative, not an existing file)

```json
{
  "schemaVersion": 2,
  "campaignId": "echoes_of_bangkok_s1",
  "chapterId": "ch01_rice_stall",
  "act": 1,
  "sceneId": "act1_market_stall_01",
  "title": { "en": "Uncle Somchai's Rice Stall", "sk": "Stánok strýka Somchaia" },
  "learningObjectives": ["identify_mid_class_consonants", "segment_basic_clause"],
  "openingBeats": [
    { "id": "open_01", "speakerId": "narrator", "text": { "en": "Rain covers the market...", "sk": "Dážď pokrýva trhovisko..." } }
  ],
  "choices": [
    {
      "id": "somchai_interview_approach",
      "prompt": { "en": "How do you question Somchai?", "sk": "Ako sa opýtaš Somchaia?" },
      "options": [
        {
          "id": "patient",
          "label": { "en": "Give him time", "sk": "Daj mu čas" },
          "effects": [{ "type": "adjustRelationship", "characterId": "somchai", "amount": 1 }],
          "responseBeatId": "somchai_patient_response"
        },
        {
          "id": "press",
          "label": { "en": "Show the forged sign", "sk": "Ukáž sfalšovaný nápis" },
          "effects": [{ "type": "setFlag", "flag": "somchai_feels_exposed", "value": true }],
          "responseBeatId": "somchai_press_response"
        }
      ]
    }
  ],
  "evidenceOutputs": ["ev_market_sign_forgery"]
}
```

The schema should be designed and tested before this structure is adopted for all twenty chapters.

## 10. Technical direction

### Keep the existing application and puzzle tools

The current repository already has useful building blocks:
- `CaseRepository` and JSON-authored Acts 1–4.
- `CaseFile`, `CaseNode`, `SceneHotspot`, and `ThaiToken` models.
- `InvestigationViewModel` and Riverpod providers.
- `BangkokMapScreen` and `SceneViewportScreen`.
- Existing font, tone, Kham Phuan, syllable, and spaceless-text puzzle widgets.
- `SrsCasebookService`, Thai TTS/speech services, and cloud backup.
- Widget and model tests for the core investigation loop.

Extend these incrementally. The story engine should be a domain layer called by the view model, not logic embedded in large screen widgets.

### Proposed separation of responsibilities

- **Content:** JSON chapter/story data and schema validation.
- **Domain:** story state, condition evaluation, effect application, evidence model, and chapter progression.
- **Persistence:** local save repository plus versioned Google Drive backup compatibility.
- **Presentation:** dialogue sequence, choice panel, evidence board, chapter aftermath, and map indicators.
- **Learning:** existing puzzle tools, vocabulary model, TTS, and SRS. Learning progress remains independently testable from plot progress.

Likely new types (names may be refined during architecture work): `StoryState`, `StoryFlag`, `EvidenceRecord`, `StoryChoice`, `StoryEffect`, `StoryCondition`, `StoryProgressRepository`, `StoryEngine`, and `ChapterDefinition`.

### Save compatibility

Existing backups use `CloudBackupModel.schemaVersion = 1` and store `unlockedActs`, `solvedHotspotIds`, `activeSpecialist`, casebook entries, language, and tutorial state. A story upgrade must preserve these fields and provide a migration path. Never replace the current save with an empty save simply because new narrative fields are absent.

## 11. Known baseline issues to resolve

The following observations come from the uploaded source snapshot. They are not hypothetical product requirements.

| Finding | Evidence in repository | Required response |
|---|---|---|
| Story progression is mostly linear | `InvestigationViewModel` tracks unlocked acts and solved hotspot IDs; chapter UI navigates by node list index | Add persistent story state and controlled choices |
| No persistent narrative choices/evidence quality | Current case models define scenes/hotspots/tokens but no choice/evidence-outcome model | Add separate story-domain types |
| Duplicate case content files | Both `act1_night_market.json` and `act1_full_chapters.json` exist, likewise for Acts 2–4; `CaseRepository` loads the non-`full_chapters` files | Identify canonical files, compare duplicates, document then remove/archive only with explicit validation |
| Active Act 1 asset references are incomplete | Chapters 2 and 3 omit `backgroundAsset`, although matching scene assets exist | Add correct references and validate all asset paths |
| Language metadata is incomplete in active content | Some Act 1 tokens lack phonetic/syllable details; Act 3 and Act 4 token sets lack syllable breakdowns | Audit every token and add reviewed metadata; do not fabricate uncertain analyses |
| JSON key naming varies | Act 1/2 use `introText`/`outroText`; Act 3/4 use `introductionEn`/`cliffhangerEn`/`fieldNotesEn` | Normalize new schema and keep a legacy adapter during migration |
| Specialist names conflict | `specialist_profile.dart` and fallback prologue use different names | Decide canon and update all references consistently |
| Opening act copy is placeholder-like | The active Act 1/2 root `storyIntro` and `storyOutro` are generic one-sentence placeholders despite detailed chapter content | Rewrite campaign/act summaries after the complete narrative arc is locked |
| Current SRS peek rule is punitive | `recordCasebookPeek` resets repetitions, interval, ease factor, and ink opacity | Replace with a non-destructive, context-sensitive hint/heat mechanic |
| Chapter/map labels include static Act 1 copy | `BangkokMapScreen` contains fixed Act 1 district/progression wording | Derive labels and progress from loaded act/chapter data |

The source snapshot did not include a `.git` directory and Flutter/Dart executables were not available in the inspection environment. No code build or test result is claimed by this specification.

## 12. Quality and acceptance criteria

The story-driven upgrade is ready for release only when all of the following are true:

### Narrative
- The twenty chapters read as one coherent campaign with clear cause and effect.
- Every chapter has a hook, playable investigation, language-linked clue, resolution, and forward hook.
- Choices have documented consequences and later callbacks.
- No required branch can permanently softlock the campaign.
- Character names, motivations, timelines, and clue references are consistent.
- The ending reflects what the player actually protected, proved, or lost.

### Learning
- Every core clue has an explicit learning objective and verified solution.
- Thai strings, segmentation indices, syllable data, pronunciation notes, and translations pass content review.
- Previously learned words are recalled in varied contexts.
- Casebook use does not destroy SRS progress.
- Incorrect answers provide useful explanations and a retry/alternative path.

### Engineering
- Story state survives app restart and cloud backup/restore.
- Schema migration from current version-1 backups is tested.
- Existing puzzle tools and core case loading continue to work.
- Data validation catches missing IDs, broken chapter edges, invalid choices/effects, missing assets, and invalid token offsets.
- `flutter analyze` and `flutter test` pass for implementation phases.
- Narrow portrait layout, English, Slovak, and Thai-script rendering are covered by tests/manual QA.

## 13. Release strategy

Deliver a **vertical slice first**: Act I, Chapter 1, with a real character interaction, one meaningful choice, one evidence record, the existing font/Thai segmentation puzzles, save/load, and a chapter aftermath. Do not rewrite all twenty chapters before proving this loop is fun, comprehensible, and stable.

After the vertical slice is approved, complete Act I, then extend the same systems to Acts II–IV. Keep the story and learning content data-driven so narrative iteration does not require rewriting Flutter widgets.
