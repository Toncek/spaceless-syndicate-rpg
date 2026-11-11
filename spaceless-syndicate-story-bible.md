# The Spaceless Syndicate: Echoes of Bangkok
## Story Bible and Campaign Treatment

**Status:** Proposed narrative baseline derived from the current chapter JSON.  
**Important:** Several names and plot connections are inconsistent in the repository. This document marks decisions that must be confirmed before the dialogue is rewritten at scale.

---

## 1. Series premise

In a rain-soaked, fictionalized Bangkok, a police captain is found dead after investigating a trail of forged records, corrupt payments, and a decades-old political assassination. The people behind the cover-up do not hide every clue in encrypted files. They hide it in everyday language: a wrong Thai character on a sign, a manipulated bank slip, a continuous string of Thai words, an altered spoken phrase, and a message whose tone or syllable structure gives away the speaker.

The player is recruited as a linguistic investigator. Working with three specialists, the player follows the evidence from a night market through the transport network and broadcast infrastructure to a temple archive and courtroom. Every new Thai skill uncovers another layer of the conspiracy.

**The central dramatic question:** Was Captain Siwakorn killed to hide one recent crime, or because he had uncovered the truth behind a much older network?

**The thematic question:** Language can conceal truth, but careful listening and reading can give a voice back to people who were silenced.

## 2. Canon principles

1. Keep the central investigation and the existing twenty locations unless a rewrite is approved.
2. The recent death of Captain Siwakorn is the entry point. The older 2549 case is the deeper mystery.
3. Each act must resolve one local question while exposing a larger connection.
4. The Thai clue must be fair: the player should have been taught or shown the relevant rule before being tested on it.
5. Evidence is not the same as truth. A document may be forged, a witness may lie, and a correct translation may still be incomplete without context.
6. The player is not an omniscient solver. Specialists contribute expertise and may disagree.
7. The main plot reconverges, while trust, evidence quality, risk, optional scenes, and ending details vary.
8. Avoid presenting fictional criminal conduct as fact about real identifiable people. Review names, offices, allegations, historical references, and legal wording with a Thai cultural/legal reviewer. Fictionalize ambiguous names and organizations where necessary.

## 3. Player and team

### The player

Recommended identity: a newly recruited independent linguistic investigator who can read multiple scripts and has enough Thai training to recognize patterns, but is not yet fluent. The protagonist is mostly silent; dialogue choices express method and values. This supports player projection and keeps localization manageable.

### The three specialists

The source code currently uses these labels and codenames:

| Role | Current code codename | Core personality direction (proposed) | Blind spot (proposed) |
|---|---|---|---|
| Street Fixer | Chai “The Crowbar” | Practical, socially perceptive, street-connected; knows how to gain access and read people | May trust a source because of a personal favor |
| Phonetic Analyst | Noi “Echo” | Patient, observant, sensitive to voices and small pronunciation shifts | Can overinterpret sound clues without enough situational context |
| Cryptographer | Dr. Vanya | Precise, skeptical, methodical; cares about structure and proof | Can prioritize technical certainty over a witness's immediate safety |

**Canon lock required:** the fallback prologue instead names the specialists Dao, Krit, and Korn. Decide whether to retain the code names above or use the prologue names, then update `specialist_profile.dart`, prologue content, assets/labels, tests, and every chapter reference together. Do not mix both sets.

### Supporting cast already present in chapter content

| Character | Current story function | Arc opportunity |
|---|---|---|
| Captain Siwakorn | Deceased captain whose murder triggers the investigation | Reveal why he reopened the 2549 case and who he trusted |
| Uncle Somchai | Night-market vendor and potential witness | Move from fear/silence to choosing whether to testify |
| Grandpa Dii | Kraiwat family chauffeur framed as driver | Clear or complicate his confession; give him agency |
| Jaruchart | Planted witness who lies about the crash | Decide whether to expose, protect, or recruit him as a source |
| MP Banyin | Powerful political antagonist in the current draft | Define motive, relationship to the older case, and what proof is required |
| Vorakarn Kraiwat | Business-family figure connected to the crash and cover-up | Make his role distinct from Banyin's rather than a second generic villain |
| Uncle Nuam | Taxi driver tied to the 2549 cold case | Restore his role in the hidden history and avoid using him only as a clue |
| MP Kobkul | Victim of the older assassination referenced in the files | Give the older case a human cost and a reason it matters now |
| Ex-MP Chalong | Public confessor in Act III | Clarify what he admits, what he withholds, and why he risks speaking |
| Judge Panida | Judge investigating the older murder | Give her a consistent role and a reason her family is targeted |
| Judge Panida's brother | Hostage in Act IV | His rescue should depend on player action and then matter to the evidence chain |
| Corrupt prosecutor | Blocks the case and issues the drop order | Define who the prosecutor answers to and what they gain |

These are narrative roles extracted from the current JSON, not completed character biographies.

## 4. Antagonist structure

The current files sometimes treat Banyin, the Kraiwat family, the “Golden Bull”, a corrupt police group, and the prosecutor as if the same network were a single villain. Give them distinct interests:

- **Political protection:** a powerful public figure who can influence police, prosecutors, and public narratives.
- **Commercial machinery:** a business network that benefits from manipulated contracts, logistics, and state tenders.
- **Enforcement:** compromised officers and hired operators who intimidate witnesses and move contraband.
- **Institutional cover:** people who can alter forensic records, delete notices, or close cases.

The player should uncover how these roles cooperate. Do not reveal the full chain in Act I.

## 5. Campaign arc

### Act I — The Vanishing Ledger (Chapters 1–5)

**Dramatic goal:** establish the captain's death, identify a cover-up, and reveal that the case touches a much older conspiracy.

**Act question:** Who altered the first record, and what was Captain Siwakorn trying to expose?

| Chapter | Existing scene | Story treatment and language purpose | Desired story outcome |
|---|---|---|---|
| 1 | Uncle Somchai's Rice Stall | The player checks the market sign and Somchai's statement. A forged character changes the meaning of the sign and undermines the official claim that the stall was closed. Introduce mid-class anchors and a basic continuous Thai sentence. | Gain the first contradiction; decide whether to reassure Somchai or confront him with the forgery. |
| 2 | The Chauffeur's Confession | Grandpa Dii is being made the scapegoat. The player examines his statement and compares what he says with the sound/timing evidence. Teach basic syllable contrasts and careful listening. | Establish that Dii guarded the car but may not have driven it; record whether the team protects him. |
| 3 | The Banquet of 24 Badges | The VIP banquet links politicians and police. The broken glass, cleaned floor, and witness silence indicate a coordinated cleanup. Teach live/dead syllable recognition and short clauses. | Establish the banquet as a crime-scene meeting, not just a social event. Identify who ordered the CCTV server removed. |
| 4 | The Khlong Server Recovery | The team recovers the CCTV server and intercepts Kham Phuan code about “tea money”. The language clue connects an ordinary phrase to a bribe. | Create a traceable money/evidence lead; decide whether to expose the payment immediately or keep it as leverage. |
| 5 | The Smuggler's LINE Terminal | Captain Siwakorn's phone reveals a LINE group, a forged garage receipt, and a reference to 2549. The older case becomes the real campaign mystery. | Secure the phone and preserve the 2549 reference. End Act I with a clear next district lead. |

**Act I ending:** the player understands that the market cover-up was coordinated and Captain Siwakorn was looking into an older assassination. The identity of the mastermind remains unknown.

### Act II — The Phantom Transit (Chapters 6–10)

**Dramatic goal:** prove that the current crime was supported by manipulated public records and bought witnesses.

**Act question:** How was the crash rewritten as an accident, and who had enough power to rewrite the evidence?

| Chapter | Existing scene | Story treatment and language purpose | Desired story outcome |
|---|---|---|---|
| 6 | The 79 km/h Miracle | The radar reading (177 km/h) conflicts with the official 79 km/h report. A font/spelling anomaly points to intentional document tampering. Introduce high/low consonant contrasts and more look-alike characters. | Establish that the report was altered and identify who had access to the system. |
| 7 | The Witness Who Saw 60 km/h | Jaruchart claims to have seen the crash but his transit ticket places him elsewhere. The dialogue task should expose a contradiction in his timeline. | Decide whether to protect him as a coerced witness or expose him as a paid liar. |
| 8 | The LINE Bank Slip Forgery | The player traces a payment hidden behind an altered bank slip and LINE conversation. Focus on character distinctions and financial vocabulary. | Connect the false testimony to a payment and a fixer. |
| 9 | The Midnight Motorcycle Crash | The team learns that someone is about to silence Jaruchart. A sound/slang message reveals the target and timing. | Player prioritizes rescue, interception, or evidence recovery. Do not make an earlier decision permanently prevent progress. |
| 10 | The Footbridge Ghost of 2549 | The old death of taxi driver Uncle Nuam connects the crash network to MP Kobkul's assassination. The footbridge is a convergence point for the old and new cases. | Resolve the local mystery; reveal a concrete connection between Banyin's network and the 2549 case. |

**Act II ending:** the player can show a repeatable method of evidence manipulation: reports, witnesses, money, and physical records were coordinated. The investigation shifts from a crash cover-up to a systemic conspiracy.

### Act III — The Broadcast Cover-Up (Chapters 11–15)

**Dramatic goal:** expose the machinery used to move weapons and suppress prosecution, while showing the cost of going public.

**Act question:** Who controls the official story, and can the team prove the conspiracy before the institutions bury it?

| Chapter | Existing scene | Story treatment and language purpose | Desired story outcome |
|---|---|---|---|
| 11 | Bullets in the Cement | A pirate relay coordinates illegal weapons hidden in cement trucks. Kham Phuan conceals “guns in cement”. Introduce more demanding slang and contextual decoding. | Establish a physical logistics route and a new evidence source. |
| 12 | Live On Air Confession | Former MP Chalong calls a live broadcast after a shootout. The confession contains sound/tone inconsistencies. Do not let the confession explain everything; it should create a new question. | The player decides whether to publish, delay, or corroborate the statement. The broadcast is interrupted. |
| 13 | The Expired Cocaine Sample | A forensic report was altered to misclassify or date evidence so it could be dismissed. The player must distinguish the original record from the forged one. | Obtain a reliable chain of custody or discover who altered the sample record. |
| 14 | The Vanishing Red Notice | A genuine officer's request for an international notice was deleted after pressure from above. Spoken/continuous Thai fragments point to an order. | Choose whether to preserve a physical copy, expose the officer, or use the record strategically. |
| 15 | The Prosecutor's Drop Order | The prosecutor signs an order dropping charges while Judge Panida's brother is threatened/kidnapped. The story converts institutional pressure into a personal rescue crisis. | End the act with a clear rescue objective and a moral choice about preserving evidence while time is short. |

**Act III ending:** the team has a strong theory and significant evidence but faces a credibility crisis. The case cannot be won by one perfect puzzle answer; it requires corroboration and protecting people.

### Act IV — The Sanctuary of Silent Marks (Chapters 16–20)

**Dramatic goal:** recover the evidence trail, save the hostage, confront the network, and deliver a consequence shaped by the player's actions.

**Act question:** Can the team turn fragile linguistic clues into admissible, corroborated truth?

| Chapter | Existing scene | Story treatment and language purpose | Desired story outcome |
|---|---|---|---|
| 16 | The Temple Donor Stele | The donor list ties the business/political network to money moved around the 2549 murder. Teach long continuous text, names, dates, and contextual reading. | Establish a source for the financial records; show whether the institution knowingly helped. |
| 17 | The Silent Karant Ledger | The abbot's vault contains original transfers and black accounting. Silent marks obscure an author/source. | Authenticate the ledger and identify the person who sent the evidence. |
| 18 | The Hostage Beneath the Bell | Judge Panida's brother is held below the bell tower. The guard commands use Kham Phuan. | Rescue the hostage. If the player chooses evidence first, permit a harder rescue route; do not delete the hostage from the story without a deliberate branch. |
| 19 | Article 157 Showdown | The team confronts Banyin, Vorakarn, and the prosecutor while they try to escape. The player uses all three specialist skills to expose the final false document and interpret the order. | Arrest or expose the key actors based on evidence integrity and prior choices. |
| 20 | The Final Verdict | The courtroom evaluates the evidence. The ending should show witness safety, public credibility, and the fate of the syndicate. | Deliver a core resolution with variations based on evidence, trust, and rescue outcomes; seed a sequel only after this story feels complete. |

**Act IV ending:** the core mystery resolves, but the exact degree of justice and the surviving trust network depend on the player's actions. Avoid hard-coding a specific criminal sentence until legal/cultural review confirms the fictional setting and wording.

## 6. Continuity and canon decisions required

Resolve these before producing polished final dialogue for all chapters:

1. **Who exactly died in the opening?** The prologue says Captain Siwakorn is found dead; Act I describes a supercar hitting him; later chapters say his work phone is recovered. Define cause, location, time, and what is known at each chapter.
2. **What is the “vanishing rice ledger”?** The root Act I title and story summary mention a rice ledger, while Chapter 1 focuses on a sign and the later recovered object is a CCTV server and phone. Either add the physical ledger as a real recurring object or rename the campaign title to match what the player actually seeks.
3. **What does the Golden Bull refer to?** Decide whether it is a codename, company, political faction, or nickname for a specific character. Keep usage consistent.
4. **Who ordered the 2549 assassination?** The current draft makes this a late reveal but varies the wording of who was involved. Define the exact chain of command and evidence linking each person.
5. **What is Vorakarn's relation to the Kraiwat family?** Clarify whether Vorakarn is the business owner, heir, driver, or organizer.
6. **What happened to MP Chalong?** Define whether he is a suspect, whistleblower, accomplice, or coerced confessor.
7. **What exactly was Uncle Nuam's role?** Explain why his taxi crash connects to the older assassination and why Captain Siwakorn reopened the case.
8. **Why is Judge Panida investigating the old murder?** Define her authority and the brother's connection to the evidence.
9. **What does the LINE group contain?** Every important message should have a source, author, timestamp, and reason it matters.
10. **What does Article 157 mean in this fictional setting?** Have the legal reference reviewed or replace it with an invented statute if using a fictional legal system.
11. **Are the people and organizations fictional?** Review names/titles/accusations. Fictionalize any that could be mistaken for real individuals or institutions.
12. **What are the specialist names?** Resolve Chai/Noi/Dr. Vanya versus Dao/Krit/Korn.

## 7. Story choice matrix

Use this matrix to keep choices consequential but manageable. Exact option text should be written after the act treatments are approved.

| Chapter | Choice question | Example state effect | Later callback |
|---|---|---|---|
| 1 | Comfort Somchai or confront him with the forged sign? | Adjust `relationshipScores.somchai`; set `somchai_testimony_secured` or `somchai_feels_exposed` | Somchai's statement quality in Ch. 3 or 5 |
| 2 | Challenge the confession publicly or quietly verify the audio? | Adjust `syndicateHeat`; set `grandpa_dii_cleared` when corroborated | Dii can testify or remains under suspicion |
| 4 | Decode the bribe message openly or preserve it as leverage? | Add evidence with `unverified` or `corroborated` status; adjust heat | Bank trail and source safety in Act II |
| 7 | Protect Jaruchart or expose his lie first? | Set `jaruchart_protected`; relationship status | His help and the ambush setup in Ch. 9 |
| 9 | Rescue Jaruchart or secure the SIM card first? | Set `jaruchart_safe`; set `sim_evidence_secured`; increase/decrease heat | Quality of Ch. 10/11 evidence |
| 12 | Publish Chalong's confession or corroborate first? | Adjust `publicTrust`; set `broadcast_published` or `broadcast_held` | Public reaction and witness risk in Ch. 14/20 |
| 14 | Protect the honest officer or secure the physical Red Notice? | Set `officer_protected` / `red_notice_preserved` | Reliability of the final evidence bundle |
| 18 | Rescue the hostage immediately or finish securing the ledger? | Set `hostage_saved`; set `ledger_chain_intact`; adjust heat | Judge Panida's testimony and ending variation |
| 19 | Arrest now or wait for corroboration? | Evidence integrity and antagonist escape risk | Final verdict variation |

Not every row must have two mutually exclusive outcomes. The implementation should support consequences that modify later dialogue without creating unmanageable branches.

## 8. Ending model

All players receive a complete ending to the Siwakorn / 2549 mystery. The campaign can vary in quality and personal cost:

- **Strong evidence ending:** major records corroborated, key witness(es) protected, and hostage saved. The court can hear a coherent case; the team earns public trust.
- **Compromised justice ending:** main culprits are exposed, but key evidence is disputed or a source is harmed. The story resolves with visible costs and a weaker institutional outcome.
- **Escape / unfinished accountability ending:** the conspiracy is publicly exposed but one or more major actors avoid immediate conviction. The player still learns what happened and the characters acknowledge the cost.

A hidden “perfect” ending is not required. Do not communicate that a learner has failed because they did not choose every ideal option.

## 9. Writing and localization rules

- Write the English scene first as clear, playable prose.
- Write Slovak as a natural localization, not word-for-word machine translation.
- Thai phrases must be natural, fit the speaker, and match the scene's register.
- Each dialogue sequence should have a clear speaker ID and stable line ID.
- Avoid exposing the complete answer before the player attempts a learning challenge.
- Never use a language error as a character's “accent” unless the error is intentional, explained, and reviewed.
- Kham Phuan and other informal language need cultural context. Do not present an invented spoonerism as authentic slang without verification.
- Distinguish objective fact, character belief, and player inference in text and evidence summaries.
- Maintain a glossary for names, places, organizations, slang, recurring Thai terms, and legal vocabulary.

## 10. Chapter content checklist

Before a chapter is accepted, verify:

- [ ] It advances the main mystery or a character arc.
- [ ] Its opening hook poses a clear question.
- [ ] At least one clue is essential and at least one other point of interaction is optional where feasible.
- [ ] The language objective is stated and taught before being assessed.
- [ ] Every Thai string has reviewed segmentation and language metadata.
- [ ] The clue's narrative interpretation is supported by the evidence shown.
- [ ] The player gets a meaningful consequence or a clearly justified chapter transition.
- [ ] Choice state is referenced in at least one later line/scene when relevant.
- [ ] Chapter completion cannot softlock the campaign.
- [ ] English and Slovak content are complete and consistent.
- [ ] Cultural/legal/real-person references have been reviewed.
