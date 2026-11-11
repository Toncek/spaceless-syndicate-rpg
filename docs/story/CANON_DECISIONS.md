# Canon Decisions & 20-Chapter Continuity Matrix

**Status:** Approved Provisional Canon Baseline (Phase 0 / G00)  
**Scope:** Narrative reconciliation across `assets/cases/*.json`, `lib/data/models/case_models.dart`, `lib/data/models/specialist_profile.dart`, `docs/GAME_MASTER_SPEC.md`, and `docs/story/STORY_BIBLE.md`.  
**Constraint:** No Dart code or case JSON was modified during G00. Uncertain Thai linguistic facts and real-person/legal references are flagged explicitly for human review (`NEEDS_THAI_REVIEW` / `NEEDS_LEGAL_CULTURAL_REVIEW`).

---

## 1. Active vs. Alternative Case JSON Comparison

`CaseRepository` (`lib/data/repositories/case_repository.dart`) loads the four non-`*_full_chapters.json` files at runtime, while `test/cases_act1_test.dart` through `test/cases_act4_test.dart` directly read `assets/cases/act*_full_chapters.json`.

| Act | Active Runtime File (`CaseRepository`) | Alternative File (`test/cases_act*_test.dart`) | Byte Comparison & Differences | Canonical File Recommendation |
|---:|---|---|---|---|
| **Act I** | `assets/cases/act1_night_market.json` (22,426 B) | `assets/cases/act1_full_chapters.json` (23,621 B) | **Differ in 4 areas:**<br>1. `caseId`: `case_01_vanishing_ledger` (active) vs. `case_01_night_market` (alt).<br>2. Ch. 1 `title`: `Chapter 1: Uncle Somchai's Rice Stall` (active) vs. `Chapter 1: The Vanishing Rice Ledger` (alt); Slovak titles for Ch. 1–4 also differ.<br>3. Ch. 5 (`act1_canal_dock_05`) hotspot `line_terminal_leak`: active uses `เขาส่งของคืนนี้` (`w_act1_05`–`w_act1_08`, "He delivers contraband tonight"); alt uses `อู่บางกอกซ่อมรถเมื่อวาน` (`w_act1_22`–`w_act1_25`, "Bangkok Garage repaired the car yesterday", with `consonantToneClass` fields on syllables) which matches Ch. 5's `dock_font_puzzle` (`อู่บางกอก`) and `outroText` ("The garage receipt was a cheap, manipulated forgery").<br>4. Both files omit `backgroundAsset` on Node 2 (`act1_garage_gate_02`) and Node 3 (`act1_vip_banquet_03`). | **`assets/cases/act1_night_market.json`** is the canonical runtime path loaded by `CaseRepository.loadAct1NightMarket()`. During Act I content upgrades (G06–G07), preserve `act1_night_market.json` as the active path, reconcile the garage-receipt vs. LINE-contraband clue in Ch. 5, and keep `act1_full_chapters.json` synchronized so `test/cases_act1_test.dart` remains green. |
| **Act II** | `assets/cases/act2_neon_transit.json` (32,595 B) | `assets/cases/act2_full_chapters.json` (32,595 B) | **Byte-for-byte identical** (`diff -q` exit 0). `caseId`: `case_02_phantom_cargo`. | **`assets/cases/act2_neon_transit.json`** (loaded by `CaseRepository.loadAct2NeonTransit()`). |
| **Act III** | `assets/cases/act3_broadcast_tower.json` (15,823 B) | `assets/cases/act3_full_chapters.json` (15,823 B) | **Byte-for-byte identical** (`diff -q` exit 0). `caseId`: `case_03_broadcast_tower`. Uses `introductionEn`/`fieldNotesEn`/`cliffhangerEn` keys and lacks `syllables` arrays on tokens. | **`assets/cases/act3_broadcast_tower.json`** (loaded by `CaseRepository.loadAct3BroadcastTower()`). |
| **Act IV** | `assets/cases/act4_wat_molilok.json` (16,528 B) | `assets/cases/act4_full_chapters.json` (16,528 B) | **Byte-for-byte identical** (`diff -q` exit 0). `caseId`: `case_04_wat_molilok`. Uses `introductionEn`/`fieldNotesEn`/`cliffhangerEn` keys and lacks `syllables` arrays on tokens. | **`assets/cases/act4_wat_molilok.json`** (loaded by `CaseRepository.loadAct4WatMolilok()`). |

---

## 2. Ten Core Canon Decisions

### Decision 1: Captain Siwakorn's Death (Timeline, Cause, Place, Staged Knowledge)
- **Conflicting Evidence:**
  - Fallback prologue (`lib/data/models/case_models.dart:103`): Siwakorn was found dead in a flooded service lane behind the Night Food Market clutching a waterlogged paper ledger.
  - Ch. 1 (`act1_market_stall_01`): A golden supercar struck Captain Siwakorn at midnight at the Night Food Market and vanished down a back alley leaving an oil slick toward the Kraiwat garage.
  - Ch. 3 (`act1_vip_banquet_03`): Siwakorn attended Congressman Banyin's banquet with 24 police officers earlier that night; his shattered glass remains on the floor cleaned with bleach, and the CCTV server was ripped out.
  - Ch. 5 (`act1_canal_dock_05`): Siwakorn's unlocked work phone is found in a waterproof pouch beside the canal.
- **Recommended Canon (Provisional):**
  - **Timeline & Cause:** Earlier on the night of the murder, Captain Siwakorn confronted corrupt peers at the VIP banquet (Ch. 3) over his secret reopening of the 2549 cold case. After fleeing or being forced out of the banquet into the Night Food Market service lane with his pocket case ledger, he was intentionally struck down around midnight by the Kraiwat family's golden supercar (Ch. 1), staged to look like a hit-and-run accident. Before collapsing near the canal drain, he hid his waterproofed work phone by the khlong dock (Ch. 5).
  - **What the Player Knows at Each Stage:**
    - *Ch. 1:* Appears to be a hit-and-run by a golden supercar outside Uncle Somchai's open rice stall; police falsely claim the stall was closed.
    - *Ch. 2:* Elderly chauffeur Grandpa Dii is framed as the driver, but audio analysis shows he only guarded the parked car.
    - *Ch. 3–4:* Siwakorn was at the VIP banquet before the crash; witnesses were silenced, the CCTV server was dumped into the khlong, and "tea money" bribes were paid.
    - *Ch. 5:* Siwakorn's recovered work phone and forged garage receipt prove premeditation linked to the 2549 cold case.
- **Alternatives:** Treat the death purely as a shooting at the banquet with the car crash as a separate cover story (rejected because Act II Ch. 6–7 revolve around the 177 km/h vs. 79 km/h supercar crash radar data).
- **Downstream Impact:** `lib/data/models/case_models.dart` prologue text, `assets/cases/act1_night_market.json` (Ch. 1–5 narrative beats), and `assets/cases/act2_neon_transit.json` (Ch. 6–7).

### Decision 2: The Vanishing Rice Ledger
- **Conflicting Evidence:**
  - `act1_night_market.json` root `title` is `"The Vanishing Rice Ledger"` and `storyOutro` says `"The rice ledger was found"`, plus `case_models.dart` mentions a waterlogged ledger with erased spaces.
  - However, Ch. 1 (`act1_market_stall_01`) only inspects a forged neon sign (`ป้านข้าว` vs. `ร้านข้าว`) and Somchai's statement (`ฉันกินข้าวเมื่อวาน`), while Ch. 17 (`act4_abbot_vault_17`) features `"The Silent Karant Ledger"` inside Wat Molilok.
- **Recommended Canon (Provisional):**
  - **Physical Identity:** Two linked ledgers bookend the campaign:
    1. **Somchai's Delivery & Rice Stall Ledger (Act I):** Uncle Somchai keeps a humble paper delivery/tab book at his night-market rice stall recording late-night VIP banquet catering and license plates—and Captain Siwakorn had jotted spaceless shorthand notes in its margins before the crash. Police confiscated/hid the stall's open status by forging the shop sign photo (`ป้านข้าว`), and Somchai hid the physical notebook until he trusts the team (Ch. 1–5).
    2. **The Silent Karant Ledger (Act IV, Ch. 17):** The syndicate's master black-accounting ledger stored in the Wat Molilok abbot's vault, which Siwakorn was trying to trace starting from the night market.
  - **Campaign/Act Title:** Keep Act I titled *"The Vanishing Rice Ledger"* (`case_01_vanishing_ledger`) and make Somchai's hidden stall ledger an explicit physical evidence item (`ev_somchai_stall_ledger`) in Act I that points toward the master ledger in Act IV.
- **Alternatives:** Rename Act I to *"The Vanishing Market Record"* (unnecessary if Somchai's stall ledger is explicitly integrated into Ch. 1/Ch. 5).
- **Downstream Impact:** `assets/cases/act1_night_market.json` (Ch. 1 & Act I intro/outro), `assets/cases/act4_wat_molilok.json` (Ch. 17 callback).

### Decision 3: The Golden Bull
- **Conflicting Evidence:**
  - Ch. 2 (`act1_garage_gate_02` `introText`) calls the culprit behind the Kraiwat supercar `"the Golden Bull"`, while `titleSk` in `act1_full_chapters.json` calls the garage `"garáži Zlatého Býka"`.
- **Recommended Canon (Provisional):**
  - **Identity:** **"Golden Bull" (*Krating Thong* — English codename only; do not invent unverified Thai text)** is both the emblem on the Kraiwat Holding Group's luxury beverage/logistics empire and the street nickname for the golden supercar driven by heir **Vorakarn Kraiwat**.
- **Alternatives:** Use "Golden Bull" as MP Banyin's personal codename (confusing because Ch. 3 already gives Banyin the nickname `"Kamnan Nok"`).
- **Downstream Impact:** `assets/cases/act1_night_market.json` (Ch. 2), `assets/cases/act2_neon_transit.json` (Ch. 6–8), `docs/story/STORY_BIBLE.md`.

### Decision 4: The 2549 Assassination Chain (Banyin, Kraiwat Network, Siwakorn, MP Kobkul, Uncle Nuam)
- **Conflicting Evidence:**
  - Ch. 5, 10, 11, 16, 17, 18 reference multiple 2549 events: the assassination of MP Kobkul (Ch. 5, 11, 16, 18), taxi driver Uncle Nuam crashing into a tank at the Vibhavadi footbridge in 2549 (Ch. 10), and share transfer contracts of a murdered billionaire in the abbot's vault (Ch. 17).
- **Recommended Canon (Provisional):**
  - **Causal Chain:**
    1. In May 2549, reformist **MP Kobkul** was preparing to expose rigged state highway and cement tenders jointly run by **MP Banyin** (political fixer/enforcer) and the **Kraiwat** commercial conglomerate, along with fraudulent share transfers in the temple vault (Ch. 16–17).
    2. **MP Banyin** ordered MP Kobkul's assassination using unregistered rifles transported in Kraiwat cement trucks (Ch. 11, Ch. 18).
    3. Elderly taxi driver **Uncle Nuam** accidentally witnessed the 2549 staging/getaway near Vibhavadi; his death beneath the Vibhavadi footbridge (staged or dismissed amid the 2549 tank/blackout chaos, Ch. 10) buried the only eyewitness account.
    4. Years later, **Captain Siwakorn** connected Uncle Nuam's old file and the Wat Molilok donor stele (May 2549 donation, Ch. 16) to ongoing Kraiwat/Banyin logistics—prompting Vorakarn Kraiwat and Banyin's network to silence Siwakorn at the Night Market (Ch. 1–3).
- **Alternatives:** Keep the 2549 events separate (weakens campaign unity).
- **Downstream Impact:** Chapters 5, 10, 11, 16, 17, 18, 20 narrative beats and evidence links.

### Decision 5: Vorakarn's Exact Role and Relationship to the Kraiwat Family
- **Conflicting Evidence:**
  - Ch. 13 calls the suspect `"Boss Kraiwat"`, Ch. 15 and Ch. 19–20 call him `"Vorakarn"` / `"Vorakarn Kraiwat"`.
- **Recommended Canon (Provisional):**
  - **Vorakarn Kraiwat ("Boss" / *Boss Kraiwat*)** is the reckless heir and operational director of Kraiwat Logistics & Construction. He was behind the wheel of the golden supercar that struck Captain Siwakorn (Ch. 1), framed his family chauffeur Grandpa Dii (Ch. 2), had his blood/speed records doctored (Ch. 6, Ch. 13), and had his Interpol Red Notice deleted (Ch. 14). While Vorakarn represents the wealthy commercial dynasty, **MP Banyin** is the political strategist and enforcement boss who leverages Vorakarn's crime to protect their shared 2549 secrets.
- **Alternatives:** Separate "Boss Kraiwat" (father) and "Vorakarn" (son) into two on-screen characters (adds unnecessary cast bloat in Act III–IV).
- **Downstream Impact:** Chapters 1–2, 4, 6, 13, 14, 15, 19, 20.

### Decision 6: Ex-MP Chalong's Role in the Broadcast Confession (Chapter 12)
- **Conflicting Evidence:**
  - Ch. 12 (`act3_live_studio_12`): Former MP Chalong calls into a live YouTube broadcast after a parking-lot shootout, confessing to shooting the police officer (`อดีตสส.ยิงตำรวจตาย`) and claiming self-defense, before the transmission is cut.
- **Recommended Canon (Provisional):**
  - **Role:** **Ex-MP Chalong** is an aging political ally/lieutenant of Banyin who was present at the Chapter 3 VIP banquet. Pressured by Banyin to take the fall for the banquet shooting/cover-up as a "personal self-defense dispute" (clearing Vorakarn and the 2549 conspiracy), Chalong calls into a live stream (Ch. 12). However, his phonetic slips and the Kham Phuan code (`เสือใส่เสื้อ` -> `เสื้อใต้เสื่อ`) reveal he is reading a coerced script while hiding physical evidence ("the vest under the mat"). When he deviates from the script, the syndicate cuts the broadcast.
- **Alternatives:** Chalong is a genuine whistleblower (contradicts `อดีตสส.ยิงตำรวจตาย` and his self-defense claim).
- **Downstream Impact:** `assets/cases/act3_broadcast_tower.json` (Ch. 12 choices, evidence reliability status, and callbacks in Ch. 14/20).

### Decision 7: Judge Panida's Role and the Hostage's Relation to the Case (Chapters 15, 17, 18, 20)
- **Conflicting Evidence:**
  - Ch. 15 (`act3_prosecutor_office_15`) introduces Judge Panida as the judge investigating the 2549 murder whose older brother (`พี่ชาย`) is kidnapped by MP Banyin to force a drop order (`หยุดคดีหรือพี่ชายตาย`). Ch. 18 (`act4_bell_tower_cell_18`) rescues the brother under the Wat Molilok bell tower, where he reveals `สส.บรรยินสั่งฆ่าสส.กอบกุลเมื่อปี๒๕๔๙`.
- **Recommended Canon (Provisional):**
  - **Judge Panida** is the presiding senior judge on the Criminal Court special bench reviewing both the reopened 2549 assassination dossier and the prosecutor's irregular drop order for Vorakarn Kraiwat.
  - **Panida's Older Brother (Arthit):** A former temple archivist/accountant who helped Captain Siwakorn locate the May 2549 donor and vault records at Wat Molilok (linking Ch. 17's `"innocent person sent evidence by telephone"` `คนบริสุทธิ์ส่งหลักฐานทางโทรศัพท์` to Ch. 18's hostage). Banyin abducted him both to coerce Judge Panida into dropping the case (Ch. 15) and to find out what vault records he leaked to Siwakorn (Ch. 17–18).
- **Alternatives:** The brother is an unrelated civilian hostage (misses the opportunity to explain why the hostage in Ch. 18 knows the 2549 assassination details and who sent the phone evidence in Ch. 17).
- **Downstream Impact:** Chapters 15, 17, 18, 20.

### Decision 8: The LINE Messages (Authors, Timestamps, Source Provenance, Story Meaning)
- **Conflicting Evidence:**
  - `LineChatTerminalWidget` (`lib/ui/widgets/tools/line_chat_terminal_widget.dart`) renders a single incoming message (`rawContinuousThai`) from `contactName`, but `SceneHotspot` in `case_models.dart` does not currently store `contactName`, `timestamp`, or `provenance` fields, and no hotspot in `assets/cases/*.json` currently uses `type: "LINE_TERMINAL"` (Ch. 5's `line_terminal_leak` and Ch. 8's `dialogue_08` use `SPACELESS_DIALOGUE`).
  - Furthermore, Ch. 5's `line_terminal_leak` differs between `act1_night_market.json` (`เขาส่งของคืนนี้` — "He delivers contraband tonight") and `act1_full_chapters.json` (`อู่บางกอกซ่อมรถเมื่อวาน` — "Bangkok Garage repaired the car yesterday").
- **Recommended Canon (Provisional):**
  - **Provenance & Sourced Metadata:** Every LINE message clue in the campaign must specify an explicit sender/contact alias, timestamp, device source, and story meaning in the narrative beat / evidence record:
    1. **Ch. 5 (`act1_canal_dock_05` — Siwakorn's Recovered Work Phone):** Intercepted syndicate group chat (`"KHLONG_LOGISTICS_VIP"`, 23:42, night of the crash). In `act1_night_market.json`, the active Thai string `เขาส่งของคืนนี้` ("They deliver the goods/server tonight") coordinates dumping the banquet CCTV server and moving contraband; the second hotspot (`dock_font_puzzle`, `อู่ปางกอก` vs. `อู่บางกอก`) is the forged digital garage receipt image attached in the same chat claiming the supercar was in Bangkok Garage yesterday (`อู่บางกอกซ่อมรถเมื่อวาน`). This reconciles both JSON variants without losing either clue!
    2. **Ch. 8 (`act2_bts_cafe_08` — BTS Cafe Fixer Terminal):** Sender `"P'Chai Fixer"` (`พี่ชาย`), timestamp 02:15 (two hours after the crash), transferring hush money (`พี่ชายฝากเงินเข้าบัญชี`) with a doctored e-slip (`ฟากเงิน` vs. `ฝากเงิน`) to planted witness Jaruchart.
- **Alternatives:** Replace `เขาส่งของคืนนี้` with `อู่บางกอกซ่อมรถเมื่อวาน` in `act1_night_market.json` (risks breaking existing expectations on token IDs `w_act1_05`–`w_act1_08`; keeping `เขาส่งของคืนนี้` as the active hotspot while referencing the garage receipt in `dock_font_puzzle` and narrative beats is safer and non-destructive).
- **Downstream Impact:** `assets/cases/act1_night_market.json` (Ch. 5), `assets/cases/act2_neon_transit.json` (Ch. 8), schema v2 beat/evidence metadata.

### Decision 9: Specialist Naming Conflict (`Chai / Noi / Dr. Vanya` vs. `Dao / Krit / Korn`)
- **Conflicting Evidence:**
  - `lib/data/models/specialist_profile.dart:19-28` (used throughout runtime UI, HUD, and tests):
    - `STREET_FIXER` -> `Chai "The Crowbar"`
    - `PHONETIC_ANALYST` -> `Noi "Echo"`
    - `CRYPTOGRAPHER` -> `Dr. Vanya`
  - `lib/data/models/case_models.dart:98,105` (fallback hardcoded prologue strings only):
    - `Cryptographer (Korn)`, `Street Fixer (Dao)`, `Phonetic Analyst (Krit)`.
- **Recommended Canon (Provisional — Grounded in Runtime Code):**
  - **Adopt `specialist_profile.dart` as canonical:**
    - **Street Fixer:** **Chai "The Crowbar"**
    - **Phonetic Analyst:** **Noi "Echo"`**
    - **Cryptographer:** **Dr. Vanya**
  - **Rationale:** `SpecialistType.codename` in `specialist_profile.dart` is the live runtime source of truth bound to `SpecialistProfile` and UI widgets, whereas `Dao / Krit / Korn` only appear in two fallback strings in `case_models.dart`.
- **Alternatives:** Switch to `Dao / Krit / Korn` globally (would require modifying `specialist_profile.dart` and breaking any UI/test assertions on codenames).
- **Downstream Impact:** All narrative beats in G06–G10 use `chai`, `noi`, and `vanya` (plus `narrator` / `investigator`). Updating the fallback string in `lib/data/models/case_models.dart` can be done cleanly during Phase 3/6.

### Decision 10: Real-Person / Institutional Resemblance & Legal References (Article 157, 2549, Case Inspirations)
- **Conflicting Evidence:**
  - The current JSON files contain echoes of real-world Thai criminal cases and figures (`"Vorakarn Kraiwat"`, `"Golden Bull"`, `"177 km/h -> 79 km/h"`, `"Witness Jaruchart"`, `"Expired Cocaine Sample"`, `"Vanishing Red Notice"`, `"Congressman Banyin 'Kamnan Nok'"`, `"Captain Siwakorn"`, `"Uncle Nuam"`, `"Wat Molilok"`, `"Article 157"`).
- **Recommended Canon & Risk Mitigation (`NEEDS_LEGAL_CULTURAL_REVIEW`):**
  1. **Explicit Fictionalization Framing:** Frame the setting in English and Slovak narrative prose, prologue, and aftermath as an **alternate cyber-noir fiction** (*"In a fictionalized cyber-noir Bangkok..."*), never as documentary fact or allegation against real living persons or institutions.
  2. **Preserve Existing Thai Token Strings & Hotspots Unless Reviewed:** Because existing puzzle tokens (`สส.บรรยิน`, `สส.กอบกุล`, `วัดโมฬีโลก`, `มาตรา๑๕๗`, `รับโทษประหารชีวิต`) have hardcoded `validCutIndices` and tests (`test/cases_act1_test.dart`–`test/cases_act4_test.dart`), **do not blindly alter Thai puzzle strings** in a way that breaks token tests or invents unverified Thai replacements.
  3. **Narrative Contextualization in v2 Beats & Endings:**
     - Drop the real-world nickname `"Kamnan Nok"` from newly authored v2 narrative beats (refer to him as **Syndicate Director / MP Banyin** within the fictional Spaceless Syndicate).
     - Treat **Article 157** in English/Slovak explanations as the statutory offense of official malfeasance/corruption within the game's fictionalized legal framework, and ensure Chapter 20's ending variations focus on **evidence admissibility, institutional accountability, witness safety, and syndicate exposure** rather than sensationalizing capital punishment.
     - Flag all real-case parallels and Thai legal/political phrasing with `NEEDS_LEGAL_CULTURAL_REVIEW` in `docs/GEMINI_GOAL_PROGRESS.md` and the G11/G12 release audit for human owner/legal review before commercial publication.

---

## 3. Twenty-Chapter Continuity Matrix

| Ch | Act | Scene ID | Active Title | Background Asset | Specialists & Hotspots | Core Thai Clues | Story Beat, Choice & Evidence Continuity |
|---:|---:|---|---|---|---|---|---|
| **1** | I | `act1_market_stall_01` | Chapter 1: Uncle Somchai's Rice Stall | `assets/scenes/market_rice_stall.webp` | `STREET_FIXER` (`neon_sign_forgery`), `CRYPTOGRAPHER` (`witness_somchai_dialogue`) | `ป้านข้าว` vs `ร้านข้าว`; `ฉันกินข้าวเมื่อวาน` | **Hook:** Did the golden supercar strike Capt. Siwakorn outside an open stall?<br>**Choice:** Patiently reassure Somchai vs. press him with the forged sign.<br>**Evidence:** `ev_ch01_sign_forgery`, `ev_ch01_somchai_statement` (+ stall ledger lead). |
| **2** | I | `act1_garage_gate_02` | Chapter 2: The Chauffeur's Confession | *(Missing in JSON -> `assets/scenes/kraiwat_garage.webp`)* | `CRYPTOGRAPHER` (`chauffeur_dialogue`) | `ตาดีดูรถโต` | **Hook:** Did elderly chauffeur Grandpa Dii really drive the Golden Bull supercar?<br>**Choice:** Challenge the arrest publicly vs. quietly verify Dii's audio phrasing.<br>**Evidence:** `ev_ch02_dii_audio` (proves Dii only guarded the car). |
| **3** | I | `act1_vip_banquet_03` | Chapter 3: The Banquet of 24 Badges | *(Missing in JSON -> `assets/scenes/vip_banquet_hall.webp`)* | `CRYPTOGRAPHER` (`banquet_dialogue`) | `ตำรวจปิดปากพยาน` | **Hook:** Why was Siwakorn at Banyin's VIP banquet before the crash?<br>**Callback:** Somchai's trust from Ch. 1 affects catering/witness tip quality.<br>**Evidence:** `ev_ch03_banquet_cleanup` (bleach, shattered glass, missing CCTV server). |
| **4** | I | `act1_alley_radio_box` | Chapter 4: The Khlong Server Recovery | `assets/scenes/alley_radio_box.webp` | `PHONETIC_ANALYST` (`radio_kham_phuan_code`), `CRYPTOGRAPHER` (`server_dialogue`) | `นาช้ำ` -> `น้ำชา`; `บอสจ่ายค่าน้ำชาวันนี้` | **Hook:** Who ordered the CCTV server dumped into the canal?<br>**Choice:** Log the "tea money" payoff strictly for chain-of-custody vs. use it as street leverage.<br>**Evidence:** `ev_ch04_khlong_server`, `ev_ch04_tea_money_radio`. |
| **5** | I | `act1_canal_dock_05` | Chapter 5: The Smuggler's LINE Terminal | `assets/scenes/smuggler_terminal.webp` | `CRYPTOGRAPHER` (`line_terminal_leak`), `STREET_FIXER` (`dock_font_puzzle`) | `เขาส่งของคืนนี้` (alt: `อู่บางกอกซ่อมรถเมื่อวาน`); `อู่ปางกอก` vs `อู่บางกอก` | **Hook:** What was on Siwakorn's waterproofed work phone?<br>**Payoff:** Exposes the forged Bangkok Garage receipt (`อู่บางกอก`) and links the crash cover-up to the 2549 MP Kobkul cold case. Unlocks Act II. |
| **6** | II | `act2_station_concourse` | Chapter 6: The 79 km/h Miracle | `assets/scenes/bang_sue_concourse.webp` | `STREET_FIXER` (`confused_transit_sign_06`), `CRYPTOGRAPHER` (`dialogue_06`) | `ดวามเร็ว` vs `ความเร็ว`; `เขาขับรถเร็วมากเมื่อคืน` | **Hook:** How did a 177 km/h supercar crash become 79 km/h in the official report?<br>**Evidence:** `ev_ch06_radar_tampering` (proves speed data manipulation). |
| **7** | II | `act2_bus_depot_07` | Chapter 7: The Witness Who Saw 60 km/h | `assets/scenes/bus_depot.webp` | `STREET_FIXER` (`font_puzzle_07`), `CRYPTOGRAPHER` (`dialogue_07`) | `ซื่อตั๋วเชียงใหม่` vs `ซื้อตั๋วเชียงใหม่`; `พยานโกหกตำรวจ` | **Hook:** Was eyewitness Jaruchart even in Bangkok during the crash?<br>**Choice:** Offer Jaruchart witness protection vs. expose his Chiang Mai ticket lie publicly.<br>**Evidence:** `ev_ch07_chiang_mai_ticket`. |
| **8** | II | `act2_bts_cafe_08` | Chapter 8: The LINE Bank Slip Forgery | `assets/scenes/bts_cafe.webp` | `STREET_FIXER` (`font_puzzle_08`), `CRYPTOGRAPHER` (`dialogue_08`) | `ฟากเงิน` vs `ฝากเงิน`; `พี่ชายฝากเงินเข้าบัญชี` | **Hook:** Who paid Jaruchart for his false 60 km/h testimony?<br>**Evidence:** `ev_ch08_bank_slip_forgery` (links Banyin's fixer to the witness payoff). |
| **9** | II | `act2_highway_ambush_09` | Chapter 9: The Midnight Motorcycle Crash | `assets/scenes/highway_ambush.webp` | `PHONETIC_ANALYST` (`kham_phuan_09`), `CRYPTOGRAPHER` (`dialogue_09`) | `ซอนมื้อถือ` -> `ซ่อนมือถือ`; `คนร้ายตามฆ่าฉันที่ถนน` | **Hook:** Syndicate hitmen ambush Jaruchart on the highway to seize his phone.<br>**Callback & Choice:** Ch. 7 protection choice affects Jaruchart's readiness; player chooses whether to prioritize physical extraction or securing the SIM card (`ซ่อนมือถือ`). |
| **10** | II | `act2_vibhavadi_footbridge_10` | Chapter 10: The Footbridge Ghost of 2549 | `assets/scenes/vibhavadi_footbridge.webp` | `STREET_FIXER` (`font_puzzle_10`), `CRYPTOGRAPHER` (`dialogue_10`) | `ดวามจริง` vs `ความจริง`; `ลุงขับแท็กซี่ชนรถถัง` | **Hook:** Why does Jaruchart's SIM point to the Vibhavadi footbridge where taxi driver Uncle Nuam died in 2549?<br>**Payoff:** Connects Uncle Nuam's silenced 2549 witness file to MP Kobkul's assassination and Siwakorn's murder. Unlocks Act III. |
| **11** | III | `act3_relay_antenna_11` | Chapter 11: Bullets in the Cement | `assets/scenes/act3_relay_antenna_11.webp` | `PHONETIC_ANALYST` (`kp_11`), `CRYPTOGRAPHER` (`sd_11`) | `ปูในป่าน` -> `ปืนในปูน`; `ทหารบกถือปืนแบกปูนไปโบกตึก` | **Hook:** How did the syndicate move the 2549 assassination rifles across checkpoints?<br>**Evidence:** `ev_ch11_cement_weapons_relay` (pirate relay logs hiding guns in cement trucks). |
| **12** | III | `act3_live_studio_12` | Chapter 12: Live On Air Confession | `assets/scenes/act3_live_studio_12.webp` | `CRYPTOGRAPHER` (`sd_12`), `PHONETIC_ANALYST` (`kp_12`) | `อดีตสส.ยิงตำรวจตาย`; `เสือใส่เสื้อ` -> `เสื้อใต้เสื่อ` | **Hook:** Ex-MP Chalong confesses live on air to shooting the officer in "self-defense".<br>**Choice:** Publish/amplify the raw broadcast immediately vs. hold to corroborate the hidden-vest clue (`เสื้อใต้เสื่อ`). |
| **13** | III | `act3_forensic_lab_13` | Chapter 13: The Expired Cocaine Sample | `assets/scenes/act3_forensic_lab_13.webp` | `STREET_FIXER` (`fi_13`), `CRYPTOGRAPHER` (`sd_13`) | `ยาบิด` vs `ยาพิษ`; `หมอซ่อนผลตรวจเลือดสีขาว` | **Hook:** How did Vorakarn's toxicology sample expire before trial?<br>**Evidence:** `ev_ch13_toxicology_chain` (exposes altered chemical classification and backdated lab log). |
| **14** | III | `act3_interpol_desk_14` | Chapter 14: The Vanishing Red Notice | `assets/scenes/act3_interpol_desk_14.webp` | `PHONETIC_ANALYST` (`kp_14`), `CRYPTOGRAPHER` (`sd_14`) | `บินไห` -> `ใบหนี`; `ผู้ใหญ่สั่งให้ลบหมายจับไปไกล` | **Hook:** Who ordered Vorakarn's Interpol Red Notice deleted?<br>**Choice:** Protect the transferred whistleblower officer vs. aggressively seize the physical notice copy (`ev_ch14_red_notice`). |
| **15** | III | `act3_prosecutor_office_15` | Chapter 15: The Prosecutor's Drop Order | `assets/scenes/act3_prosecutor_office_15.webp` | `CRYPTOGRAPHER` (`sd_15`) | `หยุดคดีหรือพี่ชายตาย` | **Hook:** Why did the prosecutor suddenly drop all charges against Vorakarn?<br>**Payoff:** Decodes the ransom threat against Judge Panida's older brother. Unlocks Act IV rescue at Wat Molilok. |
| **16** | IV | `act4_temple_gate_16` | Chapter 16: The Temple Donor Stele | `assets/scenes/wat_molilok_gate.webp` | `CRYPTOGRAPHER` (`stele_dialogue`) | `นักการเมืองบริจาคเงินที่วัดโมฬีโลก` | **Hook:** How did Banyin and the Kraiwat family launder the May 2549 payoff?<br>**Evidence:** `ev_ch16_donor_stele` (connects May 2549 donation to the week of MP Kobkul's murder). |
| **17** | IV | `act4_abbot_vault_17` | Chapter 17: The Silent Karant Ledger | `assets/scenes/abbot_vault.webp` | `CRYPTOGRAPHER` (`ledger_dialogue`) | `คนบริสุทธิ์ส่งหลักฐานทางโทรศัพท์` | **Hook:** What is hidden inside the abbot's vault?<br>**Evidence:** `ev_ch17_karant_ledger` (authenticates the black-accounting ledger and identifies Panida's brother as Siwakorn's informant). |
| **18** | IV | `act4_bell_tower_cell_18` | Chapter 18: The Hostage Beneath the Bell | `assets/scenes/bell_tower.webp` | `PHONETIC_ANALYST` (`hostage_phuan`), `CRYPTOGRAPHER` (`hostage_dialogue`) | `ขานพยัง` -> `ขังพยาน`; `สส.บรรยินสั่งฆ่าสส.กอบกุลเมื่อปี๒๕๔๙` | **Hook:** Can the team rescue Judge Panida's brother beneath the bell tower?<br>**Choice:** Breach immediately to guarantee hostage safety vs. secure the guard radio & ledger chain-of-custody first (fail-forward rescue). |
| **19** | IV | `act4_river_pier_19` | Chapter 19: Article 157 Showdown | `assets/scenes/river_pier.webp` | `STREET_FIXER` (`pier_font`), `PHONETIC_ANALYST` (`pier_phuan`), `CRYPTOGRAPHER` (`pier_dialogue`) | `บระเทศไทย` vs `ประเทศไทย`; `นาช้ำ` -> `น้ำชา`; `เจ้าหน้าที่รัฐปฏิบัติหน้าที่โดยมิชอบตามมาตรา๑๕๗` | **Hook:** Banyin, Vorakarn, and the corrupt prosecutor attempt to flee by seaplane.<br>**Choice:** Execute immediate arrest on forged passport/bribery charges vs. detain with full corroborated Article 157 malfeasance dossier. |
| **20** | IV | `act4_criminal_court_20` | Chapter 20: The Final Verdict | `assets/scenes/criminal_court.webp` | `CRYPTOGRAPHER` (`verdict_dialogue`) | `ความจริงเปิดเผยคนร้ายรับโทษประหารชีวิต` | **Payoff:** Courtroom resolution summarizing what the player proved, witness safety (Somchai, Grandpa Dii, Jaruchart, Officer), hostage outcome, and evidence corroboration across 3 supported ending tiers (**Strong Evidence**, **Compromised Justice**, **Exposed / Partial Accountability**). |

---

## 4. Next Exact Implementation Decisions (Gate to G01–G12)

1. **G01 (Active Content Inventory & Validator):**
   - Build a deterministic Dart content validator (`lib/data/validation/case_content_validator.dart` + tests) inspecting the 4 active JSON files (`act1_night_market.json`, `act2_neon_transit.json`, `act3_broadcast_tower.json`, `act4_wat_molilok.json`).
   - Report missing `backgroundAsset` in Act I Chapters 2–3 (`assets/scenes/kraiwat_garage.webp`, `assets/scenes/vip_banquet_hall.webp`) and missing `syllables` metadata in Act I Ch. 2–4, Act III, and Act IV as `needs_thai_review` without fabricating syllable analyses.
2. **G02 (Story-State & Save Migration v2):**
   - Implement `StoryState`, `EvidenceRecord`, `ChoiceRecord`, `StoryProgressRepository`, and `CloudBackupModel` schema v2 migration preserving all v1 fields (`unlockedActs`, `solvedHotspotIds`, `activeSpecialist`, `casebookEntries`, `appLanguage`, `hasSeenOnboarding`).
3. **G03–G05 (Schema v2, Story Engine & Narrative UI):**
   - Add declarative `ChapterStoryData` / `StoryBeat` / `StoryChoice` / `StoryCondition` / `StoryEffect` models with a legacy adapter, deterministic `StoryEngine`, and reusable `DialogueSequencePanel` / `ChoicePanel` / `ChapterAftermathSheet` widgets.
4. **G06–G10 (Chapters 1–20 Story Upgrade):**
   - Author v2 narrative beats, choices, evidence outputs, and callbacks across Acts I–IV following this continuity matrix while keeping all existing hotspot puzzles functional.
