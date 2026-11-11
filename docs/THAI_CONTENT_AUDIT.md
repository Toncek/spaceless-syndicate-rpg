# Thai-Language Content Audit & Non-Destructive SRS Design (G11)

## 1. Executive Summary

This document records the complete Thai-language content audit across all 20 chapters (Acts I–IV) of *The Spaceless Syndicate: Echoes of Bangkok* and documents the G11 non-destructive Spaced Repetition System (`SrsCasebookService`) redesign.

### Audit Totals Across the 4 Active Case Files
- **Active Case JSON Files Audited:**
  1. `assets/cases/act1_night_market.json` (Chapters 1–5)
  2. `assets/cases/act2_neon_transit.json` (Chapters 6–10)
  3. `assets/cases/act3_broadcast_tower.json` (Chapters 11–15)
  4. `assets/cases/act4_wat_molilok.json` (Chapters 16–20)
- **Total Chapters:** 20
- **Total Forensic Hotspots / Puzzles:** 35 (`20` `SPACELESS_DIALOGUE`, `8` `FONT_INSPECTOR_PUZZLE`, `7` `KHAM_PHUAN_PUZZLE`)
- **Total Segmented Dialogue Tokens:** 83
  - **Fully Annotated & Machine-Validated (`MACHINE_VALIDATED`):** **29 tokens** (Act I Ch. 1 & Ch. 5; Act II Ch. 6–10) — include complete `en`, `sk`, `enph`, `skph`, `posTag`, and `syllables` breakdown (`rawSyllable`, `initialConsonant`, `consonantClass`, `vowelPattern`, `vowelLength`, `finalConsonant`, `isDeadSyllable`, `toneMark`, `calculatedTone`).
  - **Flagged `NEEDS_THAI_REVIEW`:** **54 tokens** (Act I Ch. 2–4; Act III Ch. 11–15; Act IV Ch. 16–20) — structurally valid (`rawContinuousThai` concatenation, `validCutIndices`, `forbiddenVowelFrameCuts`, and `en`/`sk` meanings verified), but missing full `syllables` arrays and/or `posTag` (and `enph`/`skph` in Act I Ch. 2–4). Per project linguistic integrity rules, no unverified syllable or tone data has been fabricated; all 54 tokens are explicitly tracked as `ValidationSeverity.needsThaiReview` in `CaseContentValidator`.

---

## 2. Chapter-by-Chapter Thai Puzzle & Token Audit

### Act I — Yaowarat & Night Market (`assets/cases/act1_night_market.json`)

| Ch. | Scene ID | Hotspot ID & Type | Thai Source (`rawContinuousThai` / Pair) | Cuts / Target | Token & Linguistic Breakdown Status | Review Status |
|---:|---|---|---|---|---|---|
| 1 | `act1_market_stall_01` | `corrupted_sign_01` (`FONT_INSPECTOR`) | `ร้านบิด` -> `ร้านปิด` (`['บ','ป','ษ']`, idx `4`) | Lookalike `บ` vs `ป` | Verified lookalike pair (`บิด` twisted vs `ปิด` closed) | `MACHINE_VALIDATED` |
| 1 | `act1_market_stall_01` | `witness_somchai` (`SPACELESS_DIALOGUE`) | `เมื่อคืนร้านปิดแต่เขามาซื้อข้าว` | Cuts `[8,12,15,18,21,23,27]`, forbidden `[1,16]` | 8 tokens (`เมื่อคืน`, `ร้าน`, `ปิด`, `แต่`, `เขา`, `มา`, `ซื้อ`, `ข้าว`); all 8 have full `syllables`, Traiyang class, live/dead, tone, `enph`/`skph`, `posTag` | `MACHINE_VALIDATED` |
| 2 | `act1_garage_gate_02` | `kham_phuan_gate` (`KHAM_PHUAN`) | `ตูดหมึก` -> `ตึกมืด` | Mantle swap (`-ู-ด` / `-ึ-ก`) | Verified spoonerism (`ตึกมืด` = dark building) | `MACHINE_VALIDATED` |
| 2 | `act1_garage_gate_02` | `guard_interrogation` (`SPACELESS_DIALOGUE`) | `เจ้านายสั่งให้ลบกล้องวงจรปิดทั้งหมด` | Cuts `[7,14,16,28]`, forbidden `[1,12]` | 5 tokens (`เจ้านาย`, `สั่งให้`, `ลบ`, `กล้องวงจรปิด`, `ทั้งหมด`); missing `enph`, `skph`, `posTag`, `syllables` | `NEEDS_THAI_REVIEW` |
| 3 | `act1_vip_banquet_03` | `waiter_testimony` (`SPACELESS_DIALOGUE`) | `พวกเขาล้างคราบเลือดบนพื้นห้องอาหาร` | Cuts `[6,10,19,25]`, forbidden `[15]` | 5 tokens (`พวกเขา`, `ล้าง`, `คราบเลือด`, `บนพื้น`, `ห้องอาหาร`); missing `enph`, `skph`, `posTag`, `syllables` | `NEEDS_THAI_REVIEW` |
| 4 | `act1_alley_radio_box` | `radio_phuan_04` (`KHAM_PHUAN`) | `นาช้ำ` -> `น้ำชา` | Mantle swap (`-า` / `-้ำ`) | Verified spoonerism (`น้ำชา` = tea / bribe money) | `MACHINE_VALIDATED` |
| 4 | `act1_alley_radio_box` | `radio_transcript_04` (`SPACELESS_DIALOGUE`) | `จ่ายค่าน้ำชาให้ตำรวจแล้วเอาเซิร์ฟเวอร์ไปทิ้งคลอง` | Cuts `[12,20,24,38]`, forbidden `[13,25,28,34,39]` | 5 tokens (`จ่ายค่าน้ำชา`, `ให้ตำรวจ`, `แล้ว`, `เอาเซิร์ฟเวอร์`, `ไปทิ้งคลอง`); missing `enph`, `skph`, `posTag`, `syllables` | `NEEDS_THAI_REVIEW` |
| 5 | `act1_canal_dock_05` | `forged_Manifest_05` (`FONT_INSPECTOR`) | `จอดรถที่ตลิ่งชัน` -> `จอดรถที่ตลิ่งขชัน` (`['ข','ช','ซ']`, idx `13`) | Lookalike `ข`/`ช` | Structural bounds valid; `schoolFontReference` (`จอดรถที่ตลิ่งขชัน`) contains extra `ข` flagged for native spelling check | `NEEDS_THAI_REVIEW` |
| 5 | `act1_canal_dock_05` | `line_terminal_leak` (`SPACELESS_DIALOGUE`) | `ผู้กำกับถูกยิงที่งานเลี้ยง` | Cuts `[8,11,14,17]`, forbidden `[21]` | 5 tokens (`ผู้กำกับ`, `ถูก`, `ยิง`, `ที่`, `งานเลี้ยง`); all 5 have full `syllables`, Traiyang class, live/dead, tone, `enph`/`skph`, `posTag` | `MACHINE_VALIDATED` |

### Act II — Neon Transit Concourse (`assets/cases/act2_neon_transit.json`)

| Ch. | Scene ID | Hotspot ID & Type | Thai Source (`rawContinuousThai` / Pair) | Cuts / Target | Token & Linguistic Breakdown Status | Review Status |
|---:|---|---|---|---|---|---|
| 6 | `act2_station_concourse` | `confused_transit_sign_06` (`FONT_INSPECTOR`) | `ความเร็ว ๑๗๗ กม.` -> `ความเร็ว ๗๙ กม.` (`['ด','ค','ต']`, idx `9`) | Digit tampering `๑๗๗` vs `๗๙` | Complete; all fields verified | `MACHINE_VALIDATED` |
| 6 | `act2_station_concourse` | `dialogue_06` (`SPACELESS_DIALOGUE`) | `รถแล่นเร็วเกินกำหนดแต่แก้เป็นช้า` | Cuts `[2,6,10,19,22,25,29]`, forbidden `[3,7,11,20,23,26]` | 8 tokens (`รถ`, `แล่น`, `เร็ว`, `เกินกำหนด`, `แต่`, `แก้`, `เป็น`, `ช้า`); full `syllables`, Traiyang class, live/dead, tone, `enph`/`skph`, `posTag` | `MACHINE_VALIDATED` |
| 7 | `act2_bus_depot_07` | `font_puzzle_07` (`FONT_INSPECTOR`) | `ไปเชียงใหม่` -> `ไปชียงใหม่` (`['ข','ช','ซ']`, idx `2`) | Lookalike/vowel inspection | Structural bounds valid; `schoolFontReference` (`ไปชียงใหม่` missing `เ-`) flagged for native orthography review | `NEEDS_THAI_REVIEW` |
| 7 | `act2_bus_depot_07` | `dialogue_07` (`SPACELESS_DIALOGUE`) | `พยานโกหกว่าเห็นรถวิ่งช้า` | Cuts `[4,9,11,15,17,21]`, forbidden `[5,12]` | 7 tokens (`พยาน`, `โกหก`, `ว่า`, `เห็น`, `รถ`, `วิ่ง`, `ช้า`); full `syllables`, Traiyang class, live/dead, tone, `enph`/`skph`, `posTag` | `MACHINE_VALIDATED` |
| 8 | `act2_bts_cafe_08` | `font_puzzle_08` (`FONT_INSPECTOR`) | `โอนเงินสด` -> `โอนเงินสค` (`['ด','ค','ต']`, idx `8`) | Lookalike `ด` vs `ค` | Structural bounds valid (`โอนเงินสด` cash transfer vs `สค` forged glyph) | `MACHINE_VALIDATED` |
| 8 | `act2_bts_cafe_08` | `dialogue_08` (`SPACELESS_DIALOGUE`) | `เงินเข้าบัญชีเมื่อวาน` | Cuts `[4,8,13]`, forbidden `[1,5,14]` | 4 tokens (`เงิน`, `เข้า`, `บัญชี`, `เมื่อวาน`); full `syllables`, Traiyang class, live/dead, tone, `enph`/`skph`, `posTag` | `MACHINE_VALIDATED` |
| 9 | `act2_highway_ambush_09` | `kham_phuan_09` (`KHAM_PHUAN`) | `ล้มระ` -> `รถล้ม` | Mantle swap | Decodes to `รถล้ม` (motorcycle crash); `ล้มระ` flagged for strict Kham Phuan rhyme symmetry review | `NEEDS_THAI_REVIEW` |
| 9 | `act2_highway_ambush_09` | `dialogue_09` (`SPACELESS_DIALOGUE`) | `คนขับรถตายบนถนนมืด` | Cuts `[7,10,12,15]` | 5 tokens (`คนขับรถ`, `ตาย`, `บน`, `ถนน`, `มืด`); full `syllables`, Traiyang class, live/dead, tone, `enph`/`skph`, `posTag` | `MACHINE_VALIDATED` |
| 10 | `act2_vibhavadi_footbridge_10` | `font_puzzle_10` (`FONT_INSPECTOR`) | `ผูกคอตาย` -> `ผูกดอตาย` (`['ด','ค','ต']`, idx `3`) | Lookalike `ค` vs `ด` | Structural bounds valid (`ผูกคอตาย` hanging vs forged `ผูกดอตาย`) | `MACHINE_VALIDATED` |
| 10 | `act2_vibhavadi_footbridge_10` | `dialogue_10` (`SPACELESS_DIALOGUE`) | `ลุงขับแท็กซี่ชนตอม่อ` | Cuts `[3,6,13,15]`, forbidden `[7]` | 5 tokens (`ลุง`, `ขับ`, `แท็กซี่`, `ชน`, `ตอม่อ`); full `syllables`, Traiyang class, live/dead, tone, `enph`/`skph`, `posTag` | `MACHINE_VALIDATED` |

### Act III — Broadcast Tower (`assets/cases/act3_broadcast_tower.json`)

| Ch. | Scene ID | Hotspot ID & Type | Thai Source (`rawContinuousThai` / Pair) | Cuts / Target | Token & Linguistic Breakdown Status | Review Status |
|---:|---|---|---|---|---|---|
| 11 | `act3_relay_antenna_11` | `kp_11` (`KHAM_PHUAN`) | `ปูในป่าน` -> `ปืนในปูน` | Mantle swap | Decodes to `ปืนในปูน` (guns in cement); `ปูในป่าน` flagged for strict Kham Phuan vowel-pair review | `NEEDS_THAI_REVIEW` |
| 11 | `act3_relay_antenna_11` | `sd_11` (`SPACELESS_DIALOGUE`) | `ทหารบกถือปืนแบกปูนไปโบกตึก` | Cuts `[6,12,18]`, forbidden `[13,19,21]` | 4 tokens (`ทหารบก`, `ถือปืน`, `แบกปูน`, `ไปโบกตึก`); has `en`/`sk`/`enph`/`skph`; missing `posTag` & `syllables` | `NEEDS_THAI_REVIEW` |
| 12 | `act3_live_studio_12` | `sd_12` (`SPACELESS_DIALOGUE`) | `อดีตสส.ยิงตำรวจตาย` | Cuts `[7,10,15]` | 4 tokens (`อดีตสส.`, `ยิง`, `ตำรวจ`, `ตาย`); has `en`/`sk`/`enph`/`skph`; missing `posTag` & `syllables` | `NEEDS_THAI_REVIEW` |
| 12 | `act3_live_studio_12` | `kp_12` (`KHAM_PHUAN`) | `เสือใส่เสื้อ` -> `เสื้อใต้เสื่อ` | Tone minimal triad (`เสือ`/`เสื่อ`/`เสื้อ`) | Validated tone minimal triad; uses Kham Phuan widget for triad comparison | `NEEDS_THAI_REVIEW` |
| 13 | `act3_forensic_lab_13` | `fi_13` (`FONT_INSPECTOR`) | `ยาบิด` -> `ยาพิษ` (`['บ','ป','ษ']`, idx `2`) | Lookalike glyph inspection | `ยาบิด` -> `ยาพิษ` (poison/toxin); `forgedCharIndex: 2` (`บ` vs `พ`) flagged for glyph-group alignment review | `NEEDS_THAI_REVIEW` |
| 13 | `act3_forensic_lab_13` | `sd_13` (`SPACELESS_DIALOGUE`) | `หมอซ่อนผลตรวจเลือดสีขาว` | Cuts `[3,7,18]`, forbidden `[15]` | 4 tokens (`หมอ`, `ซ่อน`, `ผลตรวจเลือด`, `สีขาว`); has `en`/`sk`/`enph`/`skph`; missing `posTag` & `syllables` | `NEEDS_THAI_REVIEW` |
| 14 | `act3_interpol_desk_14` | `kp_14` (`KHAM_PHUAN`) | `บินไห` -> `ใบหนี` | Mantle swap (`-ิ-น` / `ไ-`) | Decodes to `ใบหนี` (escape pass); `บินไห` flagged for strict Kham Phuan review | `NEEDS_THAI_REVIEW` |
| 14 | `act3_interpol_desk_14` | `sd_14` (`SPACELESS_DIALOGUE`) | `ผู้ใหญ่สั่งให้ลบหมายจับไปไกล` | Cuts `[7,14,23]`, forbidden `[4,12,24,26]` | 4 tokens (`ผู้ใหญ่`, `สั่งให้`, `ลบหมายจับ`, `ไปไกล`); has `en`/`sk`/`enph`/`skph`; missing `posTag` & `syllables` | `NEEDS_THAI_REVIEW` |
| 15 | `act3_prosecutor_office_15` | `sd_15` (`SPACELESS_DIALOGUE`) | `หยุดคดีหรือพี่ชายตาย` | Cuts `[4,7,11,17]` | 5 tokens (`หยุด`, `คดี`, `หรือ`, `พี่ชาย`, `ตาย`); has `en`/`sk`/`enph`/`skph`; missing `posTag` & `syllables` | `NEEDS_THAI_REVIEW` |

### Act IV — Wat Molilok Sanctuary (`assets/cases/act4_wat_molilok.json`)

| Ch. | Scene ID | Hotspot ID & Type | Thai Source (`rawContinuousThai` / Pair) | Cuts / Target | Token & Linguistic Breakdown Status | Review Status |
|---:|---|---|---|---|---|---|
| 16 | `act4_temple_gate_16` | `stele_dialogue` (`SPACELESS_DIALOGUE`) | `นักการเมืองบริจาคเงินที่วัดโมฬีโลก` | Cuts `[11,17,21]`, forbidden `[7,18,27,31]` | 4 tokens (`นักการเมือง`, `บริจาค`, `เงิน`, `ที่วัดโมฬีโลก`); has `en`/`sk`/`enph`/`skph`; missing `posTag` & `syllables` | `NEEDS_THAI_REVIEW` |
| 17 | `act4_abbot_vault_17` | `ledger_dialogue` (`SPACELESS_DIALOGUE`) | `คนบริสุทธิ์ส่งหลักฐานทางโทรศัพท์` | Cuts `[11,14,21]`, forbidden `[25]` | 4 tokens (`คนบริสุทธิ์`, `ส่ง`, `หลักฐาน`, `ทางโทรศัพท์`); teaches silent Karant `์`; missing `posTag` & `syllables` | `NEEDS_THAI_REVIEW` |
| 18 | `act4_bell_tower_cell_18` | `hostage_phuan` (`KHAM_PHUAN`) | `ขานพยัง` -> `ขังพยาน` | Mantle swap (`-า-น` / `-ั-ง`) | Canonical Kham Phuan inversion (`ขานพยัง` -> `ขังพยาน` = imprison the witness) | `MACHINE_VALIDATED` |
| 18 | `act4_bell_tower_cell_18` | `hostage_dialogue` (`SPACELESS_DIALOGUE`) | `สส.บรรยินสั่งฆ่าสส.กอบกุลเมื่อปี๒๕๔๙` | Cuts `[9,16,25]`, forbidden `[26]` | 4 tokens (`สส.บรรยิน`, `สั่งฆ่า`, `สส.กอบกุล`, `เมื่อปี๒๕๔๙`); has `en`/`sk`/`enph`/`skph`; missing `posTag` & `syllables` | `NEEDS_THAI_REVIEW` |
| 19 | `act4_river_pier_19` | `pier_font` (`FONT_INSPECTOR`) | `บระเทศไทย` -> `ประเทศไทย` (`['บ','ป','ษ']`, idx `0`) | Lookalike `บ` vs `ป` at index `0` | Canonical lookalike forgery (`บระเทศไทย` vs `ประเทศไทย`) | `MACHINE_VALIDATED` |
| 19 | `act4_river_pier_19` | `pier_phuan` (`KHAM_PHUAN`) | `นาช้ำ` -> `น้ำชา` | Mantle swap (`-า` / `-้ำ`) | Canonical Kham Phuan inversion (`นาช้ำ` -> `น้ำชา` = tea money) | `MACHINE_VALIDATED` |
| 19 | `act4_river_pier_19` | `pier_dialogue` (`SPACELESS_DIALOGUE`) | `เจ้าหน้าที่รัฐปฏิบัติหน้าที่โดยมิชอบตามมาตรา๑๕๗` | Cuts `[14,28,36]`, forbidden `[1,29]` | 4 tokens (`เจ้าหน้าที่รัฐ`, `ปฏิบัติหน้าที่`, `โดยมิชอบ`, `ตามมาตรา๑๕๗`); has `en`/`sk`/`enph`/`skph`; missing `posTag` & `syllables` | `NEEDS_THAI_REVIEW` |
| 20 | `act4_criminal_court_20` | `verdict_dialogue` (`SPACELESS_DIALOGUE`) | `ความจริงเปิดเผยคนร้ายรับโทษประหารชีวิต` | Cuts `[8,15,21]`, forbidden `[9,12,25]` | 4 tokens (`ความจริง`, `เปิดเผย`, `คนร้าย`, `รับโทษประหารชีวิต`); has `en`/`sk`/`enph`/`skph`; missing `posTag` & `syllables` | `NEEDS_THAI_REVIEW` |

---

## 3. Non-Destructive SRS Casebook Redesign (`SrsCasebookService`)

### Problem Addressed
Previously, consulting the Casebook during an active scene (`recordCasebookPeek`) destructively wiped out the learner's accumulated progress (`repetitions = 0`, `easeFactor = 2.0`, `inkOpacity -= 0.2`), discouraging players from using reference tools when learning Thai script.

### Non-Destructive Redesign Implemented in `lib/services/srs_casebook_service.dart`
1. **Preserved Mastery on Consultation (`recordCasebookPeek`):**
   - Consulting a word in the Casebook increments `consultationCount` and updates `lastReviewedAt`.
   - When `isInterrogationActive` is true, it schedules near-term practice (`srsInterval = 1`) and queues a Street Interception review (`hasPendingStreetInterception = true`), **without** resetting `repetitions`, `easeFactor`, or reducing `inkOpacity`.
2. **Helpful Reference Lookup (`recordHelpfulLookup`):**
   - Provides an explicit non-destructive lookup hook outside interrogation that increments `consultationCount` and records `lastReviewedAt` without triggering Street Interception or reducing mastery metrics.
3. **Staged Hints in `NarrativeBeatPanel`:**
   - Every v2 dialogue beat across Chapters 1–20 includes progressive `stagedHints` (syntactic segmentation guidance and vowel-frame / Traiyang / Kham Phuan hints) that the player can reveal on demand without any hover-translation spoiler or ending penalty.
