# Active Case Content Inventory & Validation Guide (G01)

**Status:** Verified Machine-Valid Baseline (`machineValid: true`, `0` structural errors)  
**Validator Implementation:** [`lib/data/validation/case_content_validator.dart`](../lib/data/validation/case_content_validator.dart)  
**Automated Test Suite:** [`test/data/case_content_validator_test.dart`](../test/data/case_content_validator_test.dart)

---

## 1. How to Run the Content Validator

Run the validator test suite via Flutter test:

```bash
flutter test test/data/case_content_validator_test.dart
```

To invoke programmatically in Dart tests or tooling:

```dart
const validator = CaseContentValidator();
final report = validator.validateActiveRepository();
assert(report.machineValid);
```

> **Important Distinction (`machineValid` vs. `needsThaiReview`):**  
> `report.machineValid` certifies only structural, graph, asset, localization, index-bound, and token-concatenation integrity. It does **not** certify native-speaker Thai accuracy. Items lacking phonetic/syllable metadata or awaiting human verification are reported in `report.needsThaiReview` (`ValidationSeverity.needsThaiReview`) and must never be filled with fabricated linguistic analyses.

---

## 2. Active Content Summary (Loaded by `CaseRepository`)

| Act | Active File | `caseId` | District | Scenes (Nodes) | Hotspots | Tokens | Structural Errors | `NEEDS_THAI_REVIEW` Items |
|---:|---|---|---|---:|---:|---:|---:|---:|
| **1** | `assets/cases/act1_night_market.json` | `case_01_vanishing_ledger` | `NIGHT_FOOD_MARKET` | 5 | 8 | 21 | 0 | 13 tokens (`w_act1_09`–`w_act1_21` in Ch. 2–4 lack `enph`, `skph`, and `syllables`) |
| **2** | `assets/cases/act2_neon_transit.json` | `case_02_phantom_cargo` | `NEON_TRANSIT_HUB` | 5 | 10 | 21 | 0 | 0 missing syllable arrays (all 21 tokens include `syllables`, `enph`, `skph`, `posTag`; content still flagged for native review in G11) |
| **3** | `assets/cases/act3_broadcast_tower.json` | `case_03_broadcast_tower` | `BROADCAST_TOWER` | 5 | 9 | 21 | 0 | 21 tokens (`t1`–`t5` across Ch. 11–15 lack `posTag` and `syllables`; generic `t1`–`t5` IDs reused across scenes) |
| **4** | `assets/cases/act4_wat_molilok.json` | `case_04_wat_molilok` | `WAT_MOLILOK_SANCTUARY` | 5 | 8 | 20 | 0 | 20 tokens (`t1`–`t4` across Ch. 16–20 lack `posTag` and `syllables`; generic `t1`–`t4` IDs reused across scenes) |
| **Total** | **4 Active Files** | — | — | **20** | **35** | **83** | **0** | **54 tokens with incomplete metadata** |

---

## 3. Inactive / Duplicate Files in `assets/cases/`

The validator flags the following 4 files with `INACTIVE_DUPLICATE_CASE_FILE` (`ValidationSeverity.warning`) so they are never silently treated as active runtime files:

1. `assets/cases/act1_full_chapters.json` (used by `test/cases_act1_test.dart`; differs from `act1_night_market.json` in `caseId`, Ch. 1–4 SK titles, and Ch. 5's `line_terminal_leak` sentence).
2. `assets/cases/act2_full_chapters.json` (byte-identical to `act2_neon_transit.json`; used by `test/cases_act2_test.dart`).
3. `assets/cases/act3_full_chapters.json` (byte-identical to `act3_broadcast_tower.json`; used by `test/cases_act3_test.dart`).
4. `assets/cases/act4_full_chapters.json` (byte-identical to `act4_wat_molilok.json`; used by `test/cases_act4_test.dart`).

---

## 4. Scene-by-Scene Active Inventory

| Ch | Scene ID | Background Asset | Connected Nodes | Hotspots (`id` : `type` : `requiredSpecialist`) | Thai Clue String(s) |
|---:|---|---|---|---|---|
| **1** | `act1_market_stall_01` | `assets/scenes/market_rice_stall.webp` | `act1_garage_gate_02` | `neon_sign_forgery` (`FONT_INSPECTOR_PUZZLE`, `STREET_FIXER`)<br>`witness_somchai_dialogue` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `ป้านข้าว` / `ร้านข้าว`<br>`ฉันกินข้าวเมื่อวาน` (cuts: `[3, 6, 10]`) |
| **2** | `act1_garage_gate_02` | `assets/scenes/act1_garage_gate_02.webp` *(fixed in G01)* | `act1_vip_banquet_03` | `chauffeur_dialogue` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `ตาดีดูรถโต` (cuts: `[2, 4, 6, 8]`) |
| **3** | `act1_vip_banquet_03` | `assets/scenes/act1_vip_banquet_03.webp` *(fixed in G01)* | `act1_alley_radio_box` | `banquet_dialogue` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `ตำรวจปิดปากพยาน` (cuts: `[5, 8, 11]`) |
| **4** | `act1_alley_radio_box` | `assets/scenes/alley_radio_box.webp` | `act1_canal_dock_05` | `radio_kham_phuan_code` (`KHAM_PHUAN_PUZZLE`, `PHONETIC_ANALYST`)<br>`server_dialogue` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `นาช้ำ` -> `น้ำชา`<br>`บอสจ่ายค่าน้ำชาวันนี้` (cuts: `[3, 7, 15]`) |
| **5** | `act1_canal_dock_05` | `assets/scenes/smuggler_terminal.webp` | `[]` | `line_terminal_leak` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`)<br>`dock_font_puzzle` (`FONT_INSPECTOR_PUZZLE`, `STREET_FIXER`) | `เขาส่งของคืนนี้` (cuts: `[3, 6, 9]`)<br>`อู่ปางกอก` / `อู่บางกอก` |
| **6** | `act2_station_concourse` | `assets/scenes/bang_sue_concourse.webp` | `act2_bus_depot_07` | `confused_transit_sign_06` (`FONT_INSPECTOR_PUZZLE`, `STREET_FIXER`)<br>`dialogue_06` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `ดวามเร็ว` / `ความเร็ว`<br>`เขาขับรถเร็วมากเมื่อคืน` (cuts: `[3, 6, 8, 15]`) |
| **7** | `act2_bus_depot_07` | `assets/scenes/bus_depot.webp` | `act2_station_concourse`, `act2_bts_cafe_08` | `font_puzzle_07` (`FONT_INSPECTOR_PUZZLE`, `STREET_FIXER`)<br>`dialogue_07` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `ซื่อตั๋วเชียงใหม่` / `ซื้อตั๋วเชียงใหม่`<br>`พยานโกหกตำรวจ` (cuts: `[4, 8]`) |
| **8** | `act2_bts_cafe_08` | `assets/scenes/bts_cafe.webp` | `act2_bus_depot_07`, `act2_highway_ambush_09` | `font_puzzle_08` (`FONT_INSPECTOR_PUZZLE`, `STREET_FIXER`)<br>`dialogue_08` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `ฟากเงิน` / `ฝากเงิน`<br>`พี่ชายฝากเงินเข้าบัญชี` (cuts: `[6, 9, 13]`) |
| **9** | `act2_highway_ambush_09` | `assets/scenes/highway_ambush.webp` | `act2_bts_cafe_08`, `act2_vibhavadi_footbridge_10` | `kham_phuan_09` (`KHAM_PHUAN_PUZZLE`, `PHONETIC_ANALYST`)<br>`dialogue_09` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `ซอนมื้อถือ` -> `ซ่อนมือถือ`<br>`คนร้ายตามฆ่าฉันที่ถนน` (cuts: `[6, 12, 15]`) |
| **10** | `act2_vibhavadi_footbridge_10` | `assets/scenes/vibhavadi_footbridge.webp` | `act2_highway_ambush_09` | `font_puzzle_10` (`FONT_INSPECTOR_PUZZLE`, `STREET_FIXER`)<br>`dialogue_10` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `ดวามจริง` / `ความจริง`<br>`ลุงขับแท็กซี่ชนรถถัง` (cuts: `[3, 6, 13, 15]`) |
| **11** | `act3_relay_antenna_11` | `assets/scenes/act3_relay_antenna_11.webp` | `act3_live_studio_12` | `kp_11` (`KHAM_PHUAN_PUZZLE`, `PHONETIC_ANALYST`)<br>`sd_11` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `ปูในป่าน` -> `ปืนในปูน`<br>`ทหารบกถือปืนแบกปูนไปโบกตึก` (cuts: `[6, 12, 18]`) |
| **12** | `act3_live_studio_12` | `assets/scenes/act3_live_studio_12.webp` | `act3_forensic_lab_13` | `sd_12` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`)<br>`kp_12` (`KHAM_PHUAN_PUZZLE`, `PHONETIC_ANALYST`) | `อดีตสส.ยิงตำรวจตาย` (cuts: `[7, 10, 15]`)<br>`เสือใส่เสื้อ` -> `เสื้อใต้เสื่อ` |
| **13** | `act3_forensic_lab_13` | `assets/scenes/act3_forensic_lab_13.webp` | `act3_interpol_desk_14` | `fi_13` (`FONT_INSPECTOR_PUZZLE`, `STREET_FIXER`)<br>`sd_13` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `ยาบิด` / `ยาพิษ`<br>`หมอซ่อนผลตรวจเลือดสีขาว` (cuts: `[3, 7, 18]`) |
| **14** | `act3_interpol_desk_14` | `assets/scenes/act3_interpol_desk_14.webp` | `act3_prosecutor_office_15` | `kp_14` (`KHAM_PHUAN_PUZZLE`, `PHONETIC_ANALYST`)<br>`sd_14` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `บินไห` -> `ใบหนี`<br>`ผู้ใหญ่สั่งให้ลบหมายจับไปไกล` (cuts: `[7, 14, 23]`) |
| **15** | `act3_prosecutor_office_15` | `assets/scenes/act3_prosecutor_office_15.webp` | `[]` | `sd_15` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `หยุดคดีหรือพี่ชายตาย` (cuts: `[4, 7, 11, 17]`) |
| **16** | `act4_temple_gate_16` | `assets/scenes/wat_molilok_gate.webp` | `act4_abbot_vault_17` | `stele_dialogue` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `นักการเมืองบริจาคเงินที่วัดโมฬีโลก` (cuts: `[11, 17, 21]`) |
| **17** | `act4_abbot_vault_17` | `assets/scenes/abbot_vault.webp` | `act4_temple_gate_16`, `act4_bell_tower_cell_18` | `ledger_dialogue` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `คนบริสุทธิ์ส่งหลักฐานทางโทรศัพท์` (cuts: `[11, 14, 21]`) |
| **18** | `act4_bell_tower_cell_18` | `assets/scenes/bell_tower.webp` | `act4_abbot_vault_17`, `act4_river_pier_19` | `hostage_phuan` (`KHAM_PHUAN_PUZZLE`, `PHONETIC_ANALYST`)<br>`hostage_dialogue` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `ขานพยัง` -> `ขังพยาน`<br>`สส.บรรยินสั่งฆ่าสส.กอบกุลเมื่อปี๒๕๔๙` (cuts: `[9, 16, 25]`) |
| **19** | `act4_river_pier_19` | `assets/scenes/river_pier.webp` | `act4_bell_tower_cell_18`, `act4_criminal_court_20` | `pier_font` (`FONT_INSPECTOR_PUZZLE`, `STREET_FIXER`)<br>`pier_phuan` (`KHAM_PHUAN_PUZZLE`, `PHONETIC_ANALYST`)<br>`pier_dialogue` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `บระเทศไทย` / `ประเทศไทย`<br>`นาช้ำ` -> `น้ำชา`<br>`เจ้าหน้าที่รัฐปฏิบัติหน้าที่โดยมิชอบตามมาตรา๑๕๗` (cuts: `[14, 28, 36]`) |
| **20** | `act4_criminal_court_20` | `assets/scenes/criminal_court.webp` | `act4_river_pier_19` | `verdict_dialogue` (`SPACELESS_DIALOGUE`, `CRYPTOGRAPHER`) | `ความจริงเปิดเผยคนร้ายรับโทษประหารชีวิต` (cuts: `[8, 15, 21]`) |
