# Changelog

## [v1.7.1] - 2026-12-08

### Fixed
- **Defense Skill Totals (Talents & Enchants)**: Fixed Defense skill undercounting on WoW: Forever when combining Defense Rating with flat Defense from talents (such as *Anticipation* for Warriors, Paladins, and Shamans), gear enchants (both flat `+Defense` and `+Defense Rating`), active set bonuses, and active socket bonuses.
- **Defense Enchant Tooltip Parsing**: Updated gear comparison tooltips to recognize additional Defense enchant formats (such as `Defense +3`, `+7 Defense` in multi-stat enchants, `+3 Defense Skill`, and `Defense Rating +12`) and refresh stats immediately when enchanting equipped gear.

### Added
- **Defense Skill Breakdown Tooltip**: Hovering **Defense Skill** on the Character Sheet now displays exact `From Defense Rating`, `From Enchants / Flat Gear`, and `From Talents` lines when present.

## [v1.7.0] - 2026-12-07

### Added
- **Paladin Spell Power & Improved Righteous Fury Row:** Added a Paladin-only **Spell Power** row on the Character Sheet showing Holy Spell Power (with General vs. Holy-Only breakdown), active Righteous Fury multiplier, sustained Holy DPS scaling across Seal, Judgement, Consecration, Holy Shield, Seal of Command, and Direct Holy spells, plus a full `0/3`–`3/3` **Improved Righteous Fury** TPS comparison table and per-rank TPS gain.
- **WoW: Forever Combat Rating Conversion:** Added level-scaled combat rating conversion (`ConvertCombatRatingToBonus`) for Defense, Dodge, Parry, Block, Melee/Ranged/Spell Hit, and Melee/Ranged/Spell Crit ratings across gear tooltips and Character Sheet defense fallback.
- **Spell Hit Gear Comparison Line:** Item upgrade tooltips now parse and display **Spell Hit** deltas (both flat `%` and Spell Hit Rating) alongside physical Hit, Crit, Dodge, Parry, Block, and Defense.

### Changed
- **Improved Gear Tooltip Stat Parsing:** Item tooltip scanning now strips color codes, skips Set/Use/Chance-on-hit proc lines, supports `TooltipDataProcessor` `tooltipData.lines` fallback, and combines flat `%` and combat rating secondary stats cleanly for both inspected and equipped gear (including 2H vs. 1H+Off-Hand comparisons).

### Fixed
- **Righteous Fury & Holy Shield Threat Scaling:** Updated Improved Righteous Fury math to use exact `1 + rank/6` scaling with accurate base Righteous Fury percents on WoW: Forever vs. Classic Era, and included Holy Shield's `1.20x` base threat modifier in Paladin Spell Power gear threat comparisons.

## [v1.6.1] - 2026-12-03

### Fixed
- **Shadow Focus Spell Hit (WoW: Forever)**: Fixed Priest *Shadow Focus* showing `+10.0%` (`+2%/rank`) instead of `+5.0%` (`+1%/rank`) under **From School Talents** on WoW: Forever clients, while keeping `+2%/rank` (`+10.0%` at 5/5) on Classic Era.

## [v1.6.0] - 2026-12-02

### Added
- **Health per 5 (HP5) & Avoidance vs HP5 Analysis**: Added a **Health per 5** row under **Mitigation & Health** tracking passive health regeneration from equipped gear, active set bonuses, and passive regen buffs (*Demon Armor*, *Demon Skin*, and *Troll's Blood* potions, excluding temporary HoTs). Hovering shows a per-item/buff breakdown, the incoming enemy DPS break-even point for `1%` Dodge/Parry vs your HP5, **Solo / Dungeon / Raid Boss** `(HP5 wins)` / `(Dodge wins)` verdicts, and `1%` Block Value & Crush Cap comparisons for shield tanks.
- **Warlock Health / Life Tap MP5 Row**: Added a Warlock-only **Health / Life Tap** row inside **Caster Offense** converting passive HP5 into guaranteed **Life Tap MP5** and **Mana/min** (including **Improved Life Tap** talent scaling).
- **HP5, Parry & Block Gear Comparison Tooltips**: Gear upgrade tooltips now parse HP5, combined `"health and mana per 5"` items (for both HP5 and MP5), Parry Chance, and Block Chance, and show an automatic **`Avoid vs HP5`** break-even DPS line whenever an item trades Dodge/Parry against HP5.

## [v1.5.1] - 2026-11-30

### Fixed
- **Combined Flat % Hit & Hit Rating**: Fixed Bonus Melee, Ranged, and Spell Hit undercounting when combining flat `%` hit sources (talents, racials, set bonuses) with gear Hit Rating by summing both together to match the Character Sheet. Also prevented double-counting universal hit talents already included in the game API (while keeping school-specific caster talents like *Shadow Focus*, *Suppression*, *Arcane Focus*, and *Elemental Precision* additive) and fixed Hunter hit-cap progress to use Ranged Hit.

### Changed
- **WoW: Forever Hit Caps & Breakdown Tooltips**: Automatically detects WoW: Forever clients to use **8.0%** melee/yellow (**27.0%** dual-wield white) and **17.0%** spell Raid Boss hit caps (**5.0%** melee / **4.0%** spell vs equal-level targets) while keeping Classic Era caps (`9.0%` / `28.0%` / `16.0%` / `3.0%`). Bonus Hit tooltips now display exact `From Talents / Flat %` and `From Hit Rating` breakdowns.

## [v1.5.0] - 2026-11-27

### Added
- **Collapsible Healing & Mana Section**: Added a new **Healing & Mana** breakdown to the Character Sheet stats pane for healing classes (**Priest**, **Paladin**, **Druid**, and **Shaman**), starting minimized (`[+]`) by default so players can expand it as needed. Displays **+Healing**, **Healing Crit**, **MP5 (Not Casting)**, **MP5 (Casting)** (combining Spirit regeneration, gear/buff MP5, and casting-regen talents like *Meditation* and *Reflection*), **Max Mana / Spirit**, and active healing talent bonuses (*Spiritual Guidance*, *Spiritual Healing*, *Holy Specialization*, *Healing Light*, *Illumination*, *Holy Power*, *Gift of Nature*, *Purification*, and *Tidal Mastery*).
- **Healing Gear Upgrade Tooltips**: Added healing-focused comparison lines to bag, auction house, vendor, and chat item tooltips for healing classes across armor, accessories, weapons, shields, and off-hands (including 2-Handed staves compared against equipped 1-Handed + Off-Hand/Shield combinations). Shows **Bonus Healing** (including Priest *Spiritual Guidance* scaling), **MP5 (OOC / Cast)**, **Heal Crit**, and **Mana Pool** deltas.

## [v1.4.1] - 2026-11-26

### Added
- **Spell Power & Holy Spell Damage Gear Threat**: Gear upgrade tooltips now parse `+Spell Power`, `Increases spell power by X`, and `+Holy Spell Damage` (`of Holy Wrath`) items and include their threat contribution for **Paladins** (scaled by Seal, Judgement, Consecration, and your active Righteous Fury Holy multiplier) and **Shamans** (Earth Shock `2x` threat).

### Changed
- **Post-Armor Physical Melee Threat in Gear Comparisons**: Tank Threat deltas on gear tooltips now apply `+3` boss armor reduction to physical melee DPS while keeping armor-ignoring Holy/Spell Power and magic weapon enchants (*Fiery Weapon*, *Lifestealing*) at 100%, with clear `(Phys, Holy)`, `(Holy SP)`, and `(Post-Armor)` breakdowns for Paladins.

## [v1.4.0] - 2026-11-25

### Added
- **Paladin Seals, Judgement & Holy Wrath**: Added **Seal of Fury** (with 50% shield absorb and 3s taunt Judgement), **Seal of Righteousness** (Ranks 1–8), **Seal of Command** (Ranks 1–5), **Judgement**, **Holy Wrath**, and the **Improved Seal of Righteousness** talent to both Top 7 DPM and Top 5 TPM priority lists and spell tooltips.
- **Weapon Enchant DPS & TPS Tracking**: Detects equipped main-hand and off-hand weapon enchants (**Fiery Weapon**, **Lifestealing**, **Crusader**, and flat **+Weapon Damage** enchants), displaying proc DPS/TPS in the Character Sheet **Weapon Damage** tooltip and factoring enchant proc DPS into weapon upgrade comparisons.
- **Dynamic Spell Rank & Righteous Fury Scaling**: Automatically reads live spell descriptions so higher ranks of **Seal of Fury**, **Seal of Righteousness**, and **Righteous Fury** scale accurately without hardcoded caps, and displays live **Righteous Fury Threat & TPM** on Paladin Holy spell tooltips.

### Fixed
- **All-Class Top 5 Threat Lists**: Fixed non-tank classes (**Hunter**, **Warlock**, **Mage**, **Priest**, **Rogue**, and **Cat/Caster Druid**) showing blank Threat windows by computing class-appropriate `TPM`/`TPE` (including `2x` threat for *Searing Pain* and `0.71x` for Rogue/Cat Form).
- **Righteous Fury Aura Detection**: Added `GetAuraDataByIndex` and `UnitBuff` fallbacks so the `[RF]` state and threat multipliers update reliably whenever Righteous Fury is active.

## [v1.3.1] - 2026-11-24

### Added
- **Expanded Pet Threat Talents & Skills**: Added Hunter and Warlock pet threat talents (*Intimidation*, *Bestial Discipline*, *Improved Voidwalker*, *Improved Firebolt*, and *Improved Lash of Pain*) and active pet action-bar abilities (*Suffering*, *Thunderstomp*, *Screech*, *Lightning Breath*, *Bite*, *Claw*, *Firebolt*, and *Lash of Pain*) with a new **Bonus Threat** breakdown row and autocast-off warning for *Growl* / *Torment*.

### Changed
- **Equal-Level & +3 Boss Pet Threat Rows**: Split Pet Threat into two clear rows — `Threat (Lvl X)` for equal-level targets and `Threat (Lvl X+3 Boss)` for `+3` bosses — and updated `Melee White DPS` to show equal-level, raw, and `+3` boss values cleanly.

## [v1.3.0] - 2026-11-24

### Added
- **Pet Mitigation & Threat Pane (Hunters & Warlocks)**: Added a separate movable **Pet Stats** window showing live pet Health, Armor, dynamic equal-level and `+3` boss Damage Reduction & Effective Health, Miss/Dodge Avoidance, Melee Damage/AP, post-armor Boss White DPS, and pet threat abilities (*Growl*, *Torment*, *Suffering*, *Anguish*) with estimated sustained TPS.
- **Quick Access & Options**: Added a **Pet** toggle button to the top-left of the main Character Sheet stats pane (for Hunters and Warlocks), a **Pet Mitigation & Threat Pane** checkbox and position reset in the Options menu, and the `/fs pet` slash command.

## [v1.2.2] - 2026-11-21

### Added
- **Talent Hit Tracking**: Added class hit talents (*Precision*, *Nature's Guidance*, *Surefooted*, *Elemental Precision*, *Arcane Focus*, *Suppression*, *Shadow Focus*, and *Balance of Power*) to melee, ranged, and spell hit & hit-cap calculations, along with a **From Talents** breakdown in the hit tooltip.

### Fixed
- **Shaman Parry**: Enabled Parry tracking and tooltip display for Shamans, and updated the non-parry tooltip message for other classes that cannot parry.

## [v1.2.1] - 2026-11-19

### Added
- Extended gear upgrade tooltip previews to all armor and accessory slots, allowing you to compare stat and priority changes directly on item tooltips across every equipment slot.
