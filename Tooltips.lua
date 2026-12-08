local addonName, FeralCalc = ...

local function FormatInt(val)
    return string.format("%d", math.floor((val or 0) + 0.5))
end

local function FormatDec(val)
    return string.format("%.1f", val or 0)
end

local function SafeText(val)
    if type(issecretvalue) == "function" then
        local ok, secret = pcall(issecretvalue, val)
        if not ok or secret then return nil end
    end
    if type(val) == "string" and val ~= "" then
        return val
    end
    return nil
end

function FeralCalc:GetCurrentComboPoints()
    local cpType = (Enum and Enum.PowerType and Enum.PowerType.ComboPoints) or 4
    if type(UnitPower) == "function" then
        local ok, cp = pcall(UnitPower, "player", cpType)
        if ok and type(cp) == "number" and cp > 0 then
            return cp
        end
    end
    if type(GetComboPoints) == "function" then
        local ok, cp = pcall(GetComboPoints, "player", "target")
        if ok and type(cp) == "number" and cp > 0 then
            return cp
        end
    end
    return 0
end

function FeralCalc:AppendSpellTooltip(tooltip, tooltipData)
    if not tooltip or (tooltip.IsForbidden and tooltip:IsForbidden()) then
        return
    end

    local spellName, spellID
    if type(tooltipData) == "table" and type(tooltipData.id) == "number" then
        spellID = tooltipData.id
        spellName = self:GetSpellNameByID(spellID)
    end
    if (not spellName or not spellID) and type(tooltip.GetSpell) == "function" then
        local ok, sName, sID = pcall(tooltip.GetSpell, tooltip)
        if ok then
            spellName = spellName or SafeText(sName)
            spellID = spellID or sID
        end
    end

    local ttName = tooltip.GetName and tooltip:GetName() or "GameTooltip"
    if not spellName then
        local left1 = _G[ttName .. "TextLeft1"]
        if left1 and left1.GetText then
            spellName = SafeText(left1:GetText())
        end
    end

    if not spellName and not spellID then
        return
    end

    local cacheKey = tostring(spellID or spellName)
    if tooltip.feralCalcLastSpell == cacheKey then
        return
    end

    self:InitDB()

    local subText = self:GetSpellSubtextByID(spellID)
    if not subText then
        local right1 = _G[ttName .. "TextRight1"]
        if right1 and right1.GetText then
            subText = SafeText(right1:GetText())
        end
    end

    local data = self:GetAbilityDamage(spellID, spellName, subText)
    if not data then
        return
    end

    tooltip.feralCalcLastSpell = cacheKey
    local showArmor = self.db and self.db.showPostArmor
    local currentCP = self:GetCurrentComboPoints()
    local powerLabel = (data.powerType == "RAGE") and "Rage" or ((data.powerType == "MANA") and "Mana" or "Energy")
    local effLabel = (data.powerType == "RAGE") and "DPR" or ((data.powerType == "MANA") and "DPM" or "DPE")

    local function AddRFThreatLine(baseDmg)
        if data.classFile == "PALADIN" and data.rfHolyMult and data.rfHolyMult > 1.0 then
            local rfThreat = (baseDmg or 0) * data.rfHolyMult
            local tpm = ((data.cost or 0) > 0) and (rfThreat / data.cost) or 0
            tooltip:AddDoubleLine(
                "  |cFFFF8040Righteous Fury Threat:|r",
                string.format("|cFFFF8040%s Threat|r (|cFFFFCC00%.2f TPM|r)", FormatInt(rfThreat), tpm)
            )
        end
    end

    tooltip:AddLine(" ")
    tooltip:AddDoubleLine(
        string.format("|cFFFF7D0AForeverCalc:|r |cFFFFFFFF%s (Rank %d)|r", data.name, data.rank or 1),
        string.format("|cFFAAAAAA%d %s|r", data.cost or 0, powerLabel)
    )

    if data.classFile == "DRUID" then
        local isBearSpell = data.type:find("^bear_") ~= nil
        local isCatSpell = data.type:find("^cat_") ~= nil
        if isBearSpell and data.formKey ~= "BEAR" and data.formKey ~= "DIRE_BEAR" then
            tooltip:AddLine("|cFF888888(Using current form dmg; Bear normalizes Weapon DPS x 2.50s)|r")
        elseif isBearSpell then
            tooltip:AddLine("|cFF888888Bear Norm: Weapon DPS x 2.50s · 14 AP = 1 DPS (+2.5 dmg/hit)|r")
        elseif isCatSpell and data.formKey ~= "CAT" then
            tooltip:AddLine("|cFF888888(Using current form weapon dmg; shift to Cat for 1.0s norm)|r")
        end
    end

    -- 1. PHYSICAL & RANGED STRIKES (Druid, Warrior, Rogue, Hunter, Shaman)
    if data.type == "bear_strike" or data.type == "cat_strike" or data.type == "cat_shred"
        or data.type == "war_strike" or data.type == "war_shield_slam" or data.type == "war_revenge"
        or data.type == "melee_strike" or data.type == "ap_strike" or data.type == "ranged_arcane" then
        if data.type == "war_shield_slam" then
            tooltip:AddDoubleLine(
                "  |cFFFFD100Shield Block Value Bonus:|r",
                string.format("|cFF00FF00+%s Dmg|r", FormatInt(data.blockValue))
            )
        end
        tooltip:AddDoubleLine(
            "  |cFFFFD100Raw Damage:|r",
            string.format("|cFFFFFFFF%s - %s|r |cFFAAAAAA(Avg: %s)|r", FormatInt(data.minDmg), FormatInt(data.maxDmg), FormatInt(data.avgDmg))
        )
        if showArmor and data.type ~= "ranged_arcane" then
            tooltip:AddDoubleLine(
                string.format("  |cFFFF8040vs Lvl %d Boss (-%s%% Armor):|r", data.bossLevel or 63, FormatDec(data.bossArmorDRPct)),
                string.format("|cFFFFCC80%s - %s|r |cFFAAAAAA(Avg: %s)|r", FormatInt(data.minPostArmor), FormatInt(data.maxPostArmor), FormatInt(data.avgPostArmor))
            )
        end
        tooltip:AddDoubleLine(
            string.format("  |cFF00CCFFEfficiency (%s):|r", effLabel),
            (showArmor and data.type ~= "ranged_arcane")
                and string.format("|cFF00CCFF%s|r raw / |cFFFFCC80%s|r boss Dmg/%s", FormatDec(data.efficiency), FormatDec(data.efficiencyPostArmor), powerLabel)
                or string.format("|cFF00CCFF%s Dmg / %s|r", FormatDec(data.efficiency), powerLabel)
        )

    -- 1b. HUNTER RANGED SHOTS (Aimed Shot / Multi-Shot)
    elseif data.type == "ranged_shot" then
        tooltip:AddDoubleLine(
            "  |cFFFFD100Ranged Shot Damage:|r",
            string.format("|cFFFFFFFF%s - %s|r |cFFAAAAAA(Avg: %s)|r", FormatInt(data.minDmg), FormatInt(data.maxDmg), FormatInt(data.avgDmg))
        )
        if (data.targets or 1) > 1 then
            tooltip:AddDoubleLine(
                string.format("  |cFFFFD100%d-Target Cleave Total:|r", data.targets),
                string.format("|cFF00FF00%s|r (|cFF00FF00%.2f %s|r)", FormatInt(data.cleaveTotal), data.efficiencyCleave or 0, effLabel)
            )
        end
        if showArmor then
            tooltip:AddDoubleLine(
                string.format("  |cFFFF8040vs Lvl %d Boss (-%s%% Armor):|r", data.bossLevel or 63, FormatDec(data.bossArmorDRPct)),
                string.format("|cFFFFCC80%s - %s|r |cFFAAAAAA(Avg: %s)|r", FormatInt(data.minPostArmor), FormatInt(data.maxPostArmor), FormatInt(data.avgPostArmor))
            )
        end
        tooltip:AddDoubleLine(
            string.format("  |cFF00CCFFEfficiency (%s):|r", effLabel),
            showArmor
                and string.format("|cFF00CCFF%.2f|r raw / |cFFFFCC80%.2f|r boss Dmg/%s", data.efficiency or 0, data.efficiencyPostArmor or 0, powerLabel)
                or string.format("|cFF00CCFF%.2f Dmg / %s|r", data.efficiency or 0, powerLabel)
        )

    -- 1c. HUNTER / SPELL DOTS (Serpent Sting, Corruption, Curse of Agony, SW:P, Mind Flay, Siphon Life, Drain Life, Insect Swarm)
    elseif data.type == "ranged_dot" or data.type == "spell_dot" then
        tooltip:AddDoubleLine(
            string.format("  |cFFFF6060Total DoT (%ds / %d Ticks):|r", data.duration or 15, data.ticks or 5),
            string.format("|cFFFFFFFF%s total|r (|cFFFF9999%s / tick|r)", FormatInt(data.totalDot), FormatDec(data.perTick))
        )
        tooltip:AddDoubleLine(
            string.format("  |cFF00CCFFEfficiency (%s):|r", effLabel),
            string.format("|cFF00CCFF%.2f Dmg / %s|r", data.dpm or data.efficiency or 0, powerLabel)
        )

    -- 1d. HYBRID DIRECT + DOT SPELLS (Flame Shock, Immolate, Moonfire, Holy Fire, Fireball)
    elseif data.type == "spell_hybrid" then
        tooltip:AddDoubleLine(
            "  |cFFFFD100Initial Direct Hit:|r",
            string.format("|cFFFFFFFF%s|r", FormatInt(data.directHit))
        )
        tooltip:AddDoubleLine(
            string.format("  |cFFFF6060DoT (%ds / %d Ticks):|r", data.duration or 12, data.ticks or 4),
            string.format("|cFFFFFFFF%s total|r (|cFFFF9999%s / tick|r)", FormatInt(data.dotTotal), FormatDec(data.dotTick))
        )
        tooltip:AddDoubleLine(
            "  |cFF00FF00Combined Total Damage:|r",
            string.format("|cFF00FF00%s|r (|cFF00CCFF%.2f %s|r)", FormatInt(data.totalDmg), data.dpm or 0, effLabel)
        )

    -- 2. SWIPE / THUNDER CLAP / CLEAVE
    elseif data.type == "bear_swipe" or data.type == "war_cleave" then
        tooltip:AddDoubleLine(
            "  |cFFFFD100Per-Target Hit:|r",
            string.format("|cFFFFFFFF%s|r", FormatInt(data.singleHit))
        )
        tooltip:AddDoubleLine(
            string.format("  |cFFFFD100%d-Target Cleave Total:|r", data.targets),
            string.format("|cFF00FF00%s|r", FormatInt(data.cleaveTotal))
        )
        if showArmor then
            tooltip:AddDoubleLine(
                string.format("  |cFFFF8040vs Lvl %d Boss (-%s%%):|r", data.bossLevel or 63, FormatDec(data.bossArmorDRPct)),
                string.format("|cFFFFCC80%s|r (1T) / |cFFFFCC80%s|r (%dT)", FormatInt(data.singlePostArmor), FormatInt(data.cleavePostArmor), data.targets)
            )
        end
        tooltip:AddDoubleLine(
            "  |cFF00CCFFEfficiency (DPR):|r",
            string.format("|cFF00CCFF%s|r (1T) / |cFF00FF00%s|r (%dT) Dmg/Rage", FormatDec(data.efficiencySingle), FormatDec(data.efficiencyCleave), data.targets)
        )

    -- 2b. WARRIOR SHIELD BLOCK (Mitigation Per Rage)
    elseif data.type == "war_shield_block" then
        tooltip:AddDoubleLine(
            "  |cFFFFD100Physical Mitigated per Block:|r",
            string.format("|cFFFFFFFF%s Dmg|r", FormatInt(data.blockValue))
        )
        tooltip:AddDoubleLine(
            "  |cFF00CCFFMitigation Per Rage (MPR):|r",
            string.format("|cFF00CCFF%.2f Mitigated / Rage|r", data.mitigationPerRage or 0)
        )
        local crushState = (data.newCombatTablePct >= 102.4)
            and "|cFF00FF00UNCRUSHABLE (102.4%+)|r"
            or string.format("|cFFFFCC80%.1f%% / 102.4%%|r", data.newCombatTablePct)
        tooltip:AddDoubleLine("  |cFF00FF00Combat Table w/ Shield Block:|r", crushState)

    -- 3. LACERATE (0 to 5 Stacks Table)
    elseif data.type == "bear_lacerate" then
        tooltip:AddDoubleLine(
            "  |cFFFF6060Existing Stacks|r",
            "|cFFFF6060Bleed Pool (15s)  |  Per-Tick (3s)|r"
        )
        for s = 0, 5 do
            local row = data.stacks[s]
            tooltip:AddDoubleLine(
                string.format("  |cFFFFD100%d %s:|r", s, s == 1 and "Stack" or "Stacks"),
                string.format("|cFFFFFFFF%s total|r  (|cFFFF9999%s / tick|r, %s DPR)", FormatInt(row.totalBleed), FormatDec(row.perTick), FormatDec(row.dpr))
            )
        end
        if showArmor then
            tooltip:AddLine("  |cFF88CC88* Bleed damage ignores Boss Armor (100% effectiveness)|r")
        end

    -- 4. RAKE
    elseif data.type == "cat_rake" then
        tooltip:AddDoubleLine(
            "  |cFFFFD100Initial Direct Hit:|r",
            showArmor
                and string.format("|cFFFFFFFF%s|r |cFFFFCC80(%s vs Boss)|r", FormatInt(data.directHit), FormatInt(data.directPostArmor))
                or string.format("|cFFFFFFFF%s|r", FormatInt(data.directHit))
        )
        tooltip:AddDoubleLine(
            "  |cFFFF6060Bleed (9s / 3 Ticks):|r",
            string.format("|cFFFFFFFF%s total|r (|cFFFF9999%s / 3s tick|r)", FormatInt(data.bleedTotal), FormatDec(data.bleedTick))
        )
        tooltip:AddDoubleLine(
            "  |cFF00FF00Total Rake Damage:|r",
            showArmor
                and string.format("|cFF00FF00%s|r |cFFFFCC80(%s vs Boss)|r", FormatInt(data.totalDmg), FormatInt(data.totalPostArmor))
                or string.format("|cFF00FF00%s|r", FormatInt(data.totalDmg))
        )
        tooltip:AddDoubleLine(
            "  |cFF00CCFFEfficiency (DPE):|r",
            string.format("|cFF00CCFF%s Dmg / Energy|r", FormatDec(showArmor and data.efficiencyPostArmor or data.efficiency))
        )

    -- 4b. POUNCE / GARROTE
    elseif data.type == "cat_pounce" or data.type == "melee_bleed" then
        tooltip:AddDoubleLine(
            string.format("  |cFFFF6060Bleed (%ds / %d Ticks):|r", data.duration, data.ticks),
            string.format("|cFFFFFFFF%s total|r (|cFFFF9999%s / 3s tick|r)", FormatInt(data.bleedTotal), FormatDec(data.bleedTick))
        )
        tooltip:AddDoubleLine(
            string.format("  |cFF00CCFFEfficiency (%s):|r", effLabel),
            string.format("|cFF00CCFF%s Dmg / %s|r", FormatDec(data.efficiency), powerLabel)
        )
        if showArmor then
            tooltip:AddLine("  |cFF88CC88* Bleed damage ignores Boss Armor (100% effectiveness)|r")
        end

    -- 5. RIP / RUPTURE (1 to 5 Combo Points Table)
    elseif data.type == "cat_rip" or data.type == "rogue_rupture" then
        tooltip:AddDoubleLine(
            "  |cFFFF6060Combo Points|r",
            "|cFFFF6060Total Bleed  |  Per-Tick|r"
        )
        for cp = 1, 5 do
            local row = data.comboPoints[cp]
            local isCurrent = (currentCP == cp)
            local prefix = isCurrent and "|cFF00FF00> " or "  |cFFFFD100"
            local valColor = isCurrent and "|cFF00FF00" or "|cFFFFFFFF"
            tooltip:AddDoubleLine(
                string.format("%s%d CP:|r", prefix, cp),
                string.format("%s%s total|r  (|cFFFF9999%s / tick|r, %s DPE)", valColor, FormatInt(row.totalBleed), FormatDec(row.perTick), FormatDec(row.dpe))
            )
        end
        if showArmor then
            tooltip:AddLine("  |cFF88CC88* Bleed damage ignores Boss Armor (100% effectiveness)|r")
        end

    -- 6. FEROCIOUS BITE / EVISCERATE (1 to 5 Combo Points Table)
    elseif data.type == "cat_fb" or data.type == "rogue_evis" then
        local energyNote = (data.extraEnergy and data.extraEnergy > 0)
            and string.format("|cFF00CCFF(at %d Energy: +%d extra -> +%s dmg)|r", data.totalEnergyUsed, data.extraEnergy, FormatInt(data.extraDmg))
            or "|cFFAAAAAA(Base 35 Energy)|r"
        tooltip:AddDoubleLine("  |cFFFFD100Combo Points|r", energyNote)

        for cp = 1, 5 do
            local row = data.comboPoints[cp]
            local isCurrent = (currentCP == cp)
            local prefix = isCurrent and "|cFF00FF00> " or "  |cFFFFD100"
            local valColor = isCurrent and "|cFF00FF00" or "|cFFFFFFFF"
            local rightText
            if showArmor then
                rightText = string.format(
                    "%s%s - %s|r |cFFFFCC80(Boss: %s-%s)|r |cFFAAAAAA[%s DPE]|r",
                    valColor, FormatInt(row.minDmg), FormatInt(row.maxDmg),
                    FormatInt(row.minPostArmor), FormatInt(row.maxPostArmor), FormatDec(row.dpe)
                )
            else
                rightText = string.format(
                    "%s%s - %s|r |cFFAAAAAA(Avg: %s, %s DPE)|r",
                    valColor, FormatInt(row.minDmg), FormatInt(row.maxDmg), FormatInt(row.avgDmg), FormatDec(row.dpe)
                )
            end
            tooltip:AddDoubleLine(string.format("%s%d CP:|r", prefix, cp), rightText)
        end

    -- 7. PALADIN HOLY SHIELD (Damage Per Mana + Mitigation Per Mana)
    elseif data.type == "pal_holy_shield" then
        tooltip:AddDoubleLine(
            "  |cFFFFD100Holy Damage per Block:|r",
            string.format("|cFFFFFFFF%s|r (%d charges = |cFF00FF00%s total|r)", FormatInt(data.perBlock), data.charges, FormatInt(data.totalAllCharges))
        )
        tooltip:AddDoubleLine(
            "  |cFF00CCFFDamage Per Mana (DPM):|r",
            string.format("|cFF00CCFF%.2f Dmg / Mana|r (all %d blocks)", data.dpm or 0, data.charges)
        )
        tooltip:AddDoubleLine(
            string.format("  |cFFFFD100Mitigation (%d Blocks):|r", data.charges),
            string.format("|cFFFFFFFF%s mitigated|r (|cFF00CCFF%.2f Mitigated / Mana|r)", FormatInt(data.totalMitigated), data.mpm or 0)
        )
        local crushState = (data.newCombatTablePct >= 102.4)
            and "|cFF00FF00UNCRUSHABLE (102.4%+)|r"
            or string.format("|cFFFFCC80%.1f%% / 102.4%%|r", data.newCombatTablePct)
        tooltip:AddDoubleLine("  |cFF00FF00Combat Table w/ Holy Shield:|r", crushState)
        AddRFThreatLine((data.totalAllCharges or 0) * 1.20)

    -- 8. PALADIN CONSECRATION (Damage Per Mana: 1T / 3T / 5T)
    elseif data.type == "pal_consecration" then
        tooltip:AddDoubleLine(
            "  |cFFFFD100Single-Target (8s):|r",
            string.format("|cFFFFFFFF%s total|r (|cFFFFCC80%s / tick|r)", FormatInt(data.totalHoly), FormatDec(data.perTick))
        )
        tooltip:AddDoubleLine(
            "  |cFF00FF00AoE Total (3 / 5 Targets):|r",
            string.format("|cFF00FF00%s|r (3T) / |cFF00FF00%s|r (5T)", FormatInt(data.cleave3), FormatInt(data.cleave5))
        )
        tooltip:AddDoubleLine(
            "  |cFF00CCFFDamage Per Mana (DPM):|r",
            string.format("|cFF00CCFF%.2f|r (1T) / |cFF00FF00%.2f|r (3T) / |cFF00FF00%.2f|r (5T)", data.dpm1 or 0, data.dpm3 or 0, data.dpm5 or 0)
        )
        AddRFThreatLine(data.totalHoly)

    -- 9. PALADIN SEALS (Seal of Fury / Seal of Righteousness / Seal of Command)
    elseif data.type == "pal_seal_sof" then
        tooltip:AddDoubleLine(
            "  |cFFFFD100Per Swing Holy:|r",
            string.format("|cFFFFFFFF%s|r (%.0f swings = |cFF00FF00%s|r)", FormatDec(data.perHit), data.hits or 15, FormatInt(data.totalDmg))
        )
        tooltip:AddDoubleLine(
            "  |cFF66CCFFShield Absorb (50%):|r",
            string.format("|cFF66CCFF%s/swing|r (|cFF66CCFF%s|r over 30s)", FormatDec(data.absorbPerHit), FormatInt(data.totalAbsorb))
        )
        tooltip:AddDoubleLine(
            "  |cFFFFD100Judgement (3s Taunt):|r",
            string.format("|cFFFFFFFF%s - %s|r |cFFAAAAAA(Avg: %s)|r", FormatInt(data.judgeMin), FormatInt(data.judgeMax), FormatInt(data.judgeAvg))
        )
        tooltip:AddDoubleLine(
            "  |cFF00CCFFDamage Per Mana (DPM):|r",
            string.format("|cFF00CCFF%.2f Dmg / Mana|r (30s total)", data.dpm or 0)
        )
        AddRFThreatLine(data.totalDmg)

    elseif data.type == "pal_seal_sor" or data.type == "pal_seal_soc" then
        local procLabel = (data.type == "pal_seal_soc") and "Per Proc (70% Wpn):" or "Per Swing Holy:"
        local countLabel = (data.type == "pal_seal_soc") and string.format("%.1f procs", data.hits or 3.5) or string.format("%.0f swings", data.hits or 15)
        tooltip:AddDoubleLine(
            "  |cFFFFD100" .. procLabel .. "|r",
            string.format("|cFFFFFFFF%s|r (%s = |cFF00FF00%s|r)", FormatDec(data.perHit), countLabel, FormatInt(data.totalDmg))
        )
        tooltip:AddDoubleLine(
            "  |cFFFFD100Judgement Unleash:|r",
            string.format("|cFFFFFFFF%s - %s|r |cFFAAAAAA(Avg: %s)|r", FormatInt(data.judgeMin), FormatInt(data.judgeMax), FormatInt(data.judgeAvg))
        )
        tooltip:AddDoubleLine(
            "  |cFF00CCFFDamage Per Mana (DPM):|r",
            string.format("|cFF00CCFF%.2f Dmg / Mana|r (30s total)", data.dpm or 0)
        )
        AddRFThreatLine(data.totalDmg)

    -- 10. DIRECT SPELL NUKES & JUDGEMENT (Paladin, Shaman, Warlock, Mage, Priest, Balance Druid)
    elseif data.type == "pal_holy_nuke" or data.type == "pal_judgement" or data.type == "spell_nuke" then
        local dmgTitle = (data.type == "pal_judgement")
            and string.format("Judgement (%s):", data.sealLabel or "SoR")
            or "Spell Damage:"
        tooltip:AddDoubleLine(
            "  |cFFFFD100" .. dmgTitle .. "|r",
            string.format("|cFFFFFFFF%s - %s|r |cFFAAAAAA(Avg: %s)|r", FormatInt(data.minDmg), FormatInt(data.maxDmg), FormatInt(data.avgDmg))
        )
        if (data.targets or 1) > 1 then
            tooltip:AddDoubleLine(
                string.format("  |cFF00FF00%d-Target Cleave Total:|r", data.targets),
                string.format("|cFF00FF00%s|r (|cFF00FF00%.2f %s|r)", FormatInt(data.cleaveTotal), data.dpmCleave or 0, effLabel)
            )
        end
        tooltip:AddDoubleLine(
            "  |cFF00CCFFDamage Per Mana (DPM):|r",
            string.format("|cFF00CCFF%.2f Dmg / Mana|r", data.dpm or 0)
        )
        AddRFThreatLine(data.avgDmg)
    end

    tooltip:Show()
end

-- ============================================================================
-- ITEM TOOLTIP: FULL GEAR UPGRADE PREVIEW (DPS, THREAT, CRIT, DODGE, ARMOR, HP)
-- ============================================================================
local GEAR_EQUIP_SLOTS = {
    INVTYPE_HEAD           = 1,
    INVTYPE_NECK           = 2,
    INVTYPE_SHOULDER       = 3,
    INVTYPE_CHEST          = 5,
    INVTYPE_ROBE           = 5,
    INVTYPE_WAIST          = 6,
    INVTYPE_LEGS           = 7,
    INVTYPE_FEET           = 8,
    INVTYPE_WRIST          = 9,
    INVTYPE_HAND           = 10,
    INVTYPE_FINGER         = { 11, 12 },
    INVTYPE_TRINKET        = { 13, 14 },
    INVTYPE_CLOAK          = 15,
    INVTYPE_WEAPON         = 16,
    INVTYPE_2HWEAPON       = 16,
    INVTYPE_WEAPONMAINHAND = 16,
    INVTYPE_WEAPONOFFHAND  = 17,
    INVTYPE_SHIELD         = 17,
    INVTYPE_HOLDABLE       = 17,
    INVTYPE_RANGED         = 18,
    INVTYPE_RANGEDRIGHT    = 18,
    INVTYPE_THROWN         = 18,
    INVTYPE_RELIC          = 18,
}

local WEAPON_EQUIP_LOCS = {
    INVTYPE_WEAPON         = true,
    INVTYPE_2HWEAPON       = true,
    INVTYPE_WEAPONMAINHAND = true,
    INVTYPE_WEAPONOFFHAND  = true,
}

local scanTooltip
local function GetItemTooltipScanner()
    if not scanTooltip then
        scanTooltip = CreateFrame("GameTooltip", "FeralCalcItemScanTooltip", UIParent, "GameTooltipTemplate")
        scanTooltip:SetOwner(UIParent, "ANCHOR_NONE")
    end
    return scanTooltip
end

local function StripColorCodes(txt)
    if type(txt) ~= "string" then return nil end
    local cleaned = txt:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    cleaned = cleaned:match("^%s*(.-)%s*$")
    return cleaned
end

local function ClassifyStatLine(low)
    if not low or low == "" then return nil end
    if low:find("^foreverstats:") or low:find("^forevercalc:") then
        return "break"
    end
    if low:match("^%(%d+%)%s*set:") or low:match("^set:")
        or low:match("^use:") or low:match("^chance on ")
        or low:find("chance on hit:", 1, true)
        or low:find("chance on melee", 1, true)
        or low:find("chance on spell", 1, true)
        or low:find("for %d+%s*sec")
        or low:find("over %d+%s*sec") then
        return "skip"
    end
    return nil
end

local function ConvertRating(crIndex, val, playerLevel)
    if not val or val == 0 then return 0 end
    if FeralCalc and FeralCalc.ConvertCombatRatingToBonus then
        return FeralCalc:ConvertCombatRatingToBonus(crIndex, val, playerLevel)
    end
    return val
end

local function ParseStatLineText(cleanLeft, cleanRight, info, parsedSecondary, playerLevel)
    if cleanLeft and cleanLeft ~= "" then
        local low = cleanLeft:lower()
        local action = ClassifyStatLine(low)
        if action == "break" then
            return false
        end

        if action ~= "skip" then
            if info.dps == 0 then
                local dpsStr = cleanLeft:match("%(%s*([%d%.]+)%s+[Dd]amage [Pp]er [Ss]econd%)")
                if dpsStr then info.dps = tonumber(dpsStr) or 0 end
            end
            if info.minDmg == 0 then
                local lo, hi = cleanLeft:match("(%d+)%s*%-%s*(%d+)%s+[Dd]amage")
                if lo and hi then
                    info.minDmg = tonumber(lo) or 0
                    info.maxDmg = tonumber(hi) or 0
                end
            end
            if info.armor == 0 then
                local arm = cleanLeft:match("^(%d+)%s+[Aa]rmor$")
                    or cleanLeft:match("^%+(%d+)%s+[Aa]rmor$")
                if arm then info.armor = tonumber(arm) or 0 end
            end
            if info.equipAP == 0 then
                local apStr = cleanLeft:match("[Ee]quip:.-%+(%d+)%s+[Aa]ttack [Pp]ower")
                    or cleanLeft:match("[Ee]quip:.-(%d+)%s+[Aa]ttack [Pp]ower")
                if apStr then info.equipAP = tonumber(apStr) or 0 end
            end
            if info.str == 0 then
                local s = cleanLeft:match("^%+(%d+)%s+[Ss]trength")
                if s then info.str = tonumber(s) or 0 end
            end
            if info.agi == 0 then
                local a = cleanLeft:match("^%+(%d+)%s+[Aa]gility")
                if a then info.agi = tonumber(a) or 0 end
            end
            if info.sta == 0 then
                local st = cleanLeft:match("^%+(%d+)%s+[Ss]tamina")
                if st then info.sta = tonumber(st) or 0 end
            end
            if info.int == 0 then
                local iv = cleanLeft:match("^%+(%d+)%s+[Ii]ntellect")
                if iv then info.int = tonumber(iv) or 0 end
            end
            if info.spi == 0 then
                local spv = cleanLeft:match("^%+(%d+)%s+[Ss]pirit")
                if spv then info.spi = tonumber(spv) or 0 end
            end

            -- Crit (universal %, spell %, physical %, then ratings)
            local allCrit = low:match("critical strike with all .-by ([%d%.]+)%%")
                or low:match("critical strike with melee.-and spell.-by ([%d%.]+)%%")
            if allCrit then
                local v = tonumber(allCrit) or 0
                parsedSecondary.critPct = parsedSecondary.critPct + v
                parsedSecondary.spellCritPct = parsedSecondary.spellCritPct + v
            else
                local sc = low:match("critical strike with spells by ([%d%.]+)%%")
                    or low:match("spell critical strike by ([%d%.]+)%%")
                    or low:match("spell critical strike chance by ([%d%.]+)%%")
                    or low:match("spell critical strike rating by %d+%s*%(([%d%.]+)%%")
                    or low:match("^%+([%d%.]+)%%%s+spell crit")
                if sc then
                    parsedSecondary.spellCritPct = parsedSecondary.spellCritPct + (tonumber(sc) or 0)
                else
                    local c = low:match("chance to get a critical strike by ([%d%.]+)%%")
                        or low:match("melee critical strike by ([%d%.]+)%%")
                        or low:match("ranged critical strike by ([%d%.]+)%%")
                        or low:match("critical strike chance by ([%d%.]+)%%")
                        or low:match("critical strike rating by %d+%s*%(([%d%.]+)%%")
                        or low:match("^%+([%d%.]+)%%%s+critical strike")
                        or low:match("^%+([%d%.]+)%%%s+crit")
                    if c then
                        parsedSecondary.critPct = parsedSecondary.critPct + (tonumber(c) or 0)
                    else
                        local scr = low:match("spell critical strike rating by (%d+)")
                            or low:match("^%+(%d+)%s+spell critical strike rating")
                        if scr then
                            parsedSecondary.spellCritPct = parsedSecondary.spellCritPct
                                + ConvertRating(CR_CRIT_SPELL or 11, tonumber(scr) or 0, playerLevel)
                        else
                            local cr = low:match("critical strike rating by (%d+)")
                                or low:match("^%+(%d+)%s+critical strike rating")
                                or low:match("^%+(%d+)%s+crit rating")
                            if cr then
                                parsedSecondary.critPct = parsedSecondary.critPct
                                    + ConvertRating(CR_CRIT_MELEE or 9, tonumber(cr) or 0, playerLevel)
                            end
                        end
                    end
                end
            end

            -- Dodge (% then rating)
            local d = low:match("dodge an attack by ([%d%.]+)%%")
                or low:match("dodge chance by ([%d%.]+)%%")
                or low:match("dodge rating by %d+%s*%(([%d%.]+)%%")
                or low:match("^%+([%d%.]+)%%%s+dodge")
            if d then
                parsedSecondary.dodgePct = parsedSecondary.dodgePct + (tonumber(d) or 0)
            else
                local dr = low:match("dodge rating by (%d+)")
                    or low:match("^%+(%d+)%s+dodge rating")
                if dr then
                    parsedSecondary.dodgePct = parsedSecondary.dodgePct
                        + ConvertRating(CR_DODGE or 3, tonumber(dr) or 0, playerLevel)
                end
            end

            -- Parry (% then rating)
            local p = low:match("parry an attack by ([%d%.]+)%%")
                or low:match("parry chance by ([%d%.]+)%%")
                or low:match("parry rating by %d+%s*%(([%d%.]+)%%")
                or low:match("^%+([%d%.]+)%%%s+parry")
            if p then
                parsedSecondary.parryPct = parsedSecondary.parryPct + (tonumber(p) or 0)
            else
                local pr = low:match("parry rating by (%d+)")
                    or low:match("^%+(%d+)%s+parry rating")
                if pr then
                    parsedSecondary.parryPct = parsedSecondary.parryPct
                        + ConvertRating(CR_PARRY or 4, tonumber(pr) or 0, playerLevel)
                end
            end

            -- Block (% then rating)
            local b = low:match("block attacks with a shield by ([%d%.]+)%%")
                or low:match("block chance by ([%d%.]+)%%")
                or low:match("block rating by %d+%s*%(([%d%.]+)%%")
                or low:match("^%+([%d%.]+)%%%s+block")
            if b then
                parsedSecondary.blockPct = parsedSecondary.blockPct + (tonumber(b) or 0)
            else
                local br = low:match("block rating by (%d+)")
                    or low:match("^%+(%d+)%s+block rating")
                if br then
                    parsedSecondary.blockPct = parsedSecondary.blockPct
                        + ConvertRating(CR_BLOCK or 5, tonumber(br) or 0, playerLevel)
                end
            end

            -- Hit (universal %, spell %, physical/general %, then ratings)
            local allHit = low:match("chance to hit with all .-by ([%d%.]+)%%")
                or low:match("chance to hit with melee.-and spell.-by ([%d%.]+)%%")
            if allHit then
                local v = tonumber(allHit) or 0
                parsedSecondary.hitPct = parsedSecondary.hitPct + v
                parsedSecondary.spellHitPct = parsedSecondary.spellHitPct + v
            else
                local sh = low:match("chance to hit with spells by ([%d%.]+)%%")
                    or low:match("spell hit chance by ([%d%.]+)%%")
                    or low:match("spell hit rating by %d+%s*%(([%d%.]+)%%")
                    or low:match("^%+([%d%.]+)%%%s+spell hit")
                    or low:match("^spell hit%s*%+([%d%.]+)%%")
                if sh then
                    parsedSecondary.spellHitPct = parsedSecondary.spellHitPct + (tonumber(sh) or 0)
                else
                    local h = low:match("chance to hit by ([%d%.]+)%%")
                        or low:match("chance to hit with melee.-by ([%d%.]+)%%")
                        or low:match("chance to hit with ranged.-by ([%d%.]+)%%")
                        or low:match("hit chance by ([%d%.]+)%%")
                        or low:match("hit rating by %d+%s*%(([%d%.]+)%%")
                        or low:match("^%+([%d%.]+)%%%s+hit")
                        or low:match("^%+([%d%.]+)%%%s+melee hit")
                        or low:match("^%+([%d%.]+)%%%s+ranged hit")
                        or low:match("^hit%s*%+([%d%.]+)%%")
                        or low:match("scope%s*%(%+([%d%.]+)%%%s+hit%)")
                    if h then
                        parsedSecondary.hitPct = parsedSecondary.hitPct + (tonumber(h) or 0)
                    else
                        local shr = low:match("spell hit rating by (%d+)")
                            or low:match("^%+(%d+)%s+spell hit rating")
                        if shr then
                            parsedSecondary.spellHitPct = parsedSecondary.spellHitPct
                                + ConvertRating(CR_HIT_SPELL or 8, tonumber(shr) or 0, playerLevel)
                        else
                            local rhr = low:match("ranged hit rating by (%d+)")
                                or low:match("^%+(%d+)%s+ranged hit rating")
                            if rhr then
                                parsedSecondary.hitPct = parsedSecondary.hitPct
                                    + ConvertRating(CR_HIT_RANGED or 7, tonumber(rhr) or 0, playerLevel)
                            else
                                local mhr = low:match("hit rating by (%d+)")
                                    or low:match("^%+(%d+)%s+melee hit rating")
                                    or low:match("^%+(%d+)%s+hit rating")
                                if mhr then
                                    parsedSecondary.hitPct = parsedSecondary.hitPct
                                        + ConvertRating(CR_HIT_MELEE or 6, tonumber(mhr) or 0, playerLevel)
                                end
                            end
                        end
                    end
                end
            end

            -- Defense (flat skill first, then rating)
            if FeralCalc and FeralCalc.ParseDefenseFromText then
                local flatDef, ratingDef = FeralCalc:ParseDefenseFromText(cleanLeft)
                if flatDef > 0 then
                    parsedSecondary.defense = parsedSecondary.defense + flatDef
                end
                if ratingDef > 0 then
                    parsedSecondary.defense = parsedSecondary.defense
                        + ConvertRating(CR_DEFENSE_SKILL or 2, ratingDef, playerLevel)
                end
            else
                local def = low:match("increased defense %+([%d%.]+)")
                    or low:match("defense skill by ([%d%.]+)")
                    or low:match("^%+([%d%.]+)%s+defense$")
                if def then
                    parsedSecondary.defense = parsedSecondary.defense + (tonumber(def) or 0)
                else
                    local defR = low:match("defense rating by (%d+)")
                        or low:match("^%+(%d+)%s+defense rating")
                    if defR then
                        parsedSecondary.defense = parsedSecondary.defense
                            + ConvertRating(CR_DEFENSE_SKILL or 2, tonumber(defR) or 0, playerLevel)
                    end
                end
            end

            if info.health == 0 and not low:find("5%s*sec") then
                local hp = cleanLeft:match("^%+(%d+)%s+[Hh]ealth")
                    or cleanLeft:match("[Ee]quip:.-%+(%d+)%s+[Hh]ealth")
                if hp then info.health = tonumber(hp) or 0 end
            end
            if info.hp5 == 0 and FeralCalc and FeralCalc.ParseHP5FromText then
                local h5 = FeralCalc:ParseHP5FromText(cleanLeft)
                if h5 > 0 then info.hp5 = h5 end
            end
            if info.mp5 == 0 and FeralCalc and FeralCalc.ParseMP5FromText then
                local m5 = FeralCalc:ParseMP5FromText(cleanLeft)
                if m5 > 0 then info.mp5 = m5 end
            end
            if info.healingPower == 0 then
                local hl = cleanLeft:match("[Ii]ncreases healing done by.-by up to (%d+)")
                    or cleanLeft:match("healing done by spells and effects by up to (%d+)")
                    or cleanLeft:match("^%+(%d+)%s+[Hh]ealing")
                    or cleanLeft:match("[Ee]quip:.-%+(%d+)%s+[Hh]ealing")
                if hl then info.healingPower = tonumber(hl) or 0 end
            end
            if info.spellPower == 0 then
                local sp = cleanLeft:match("magical spells and effects by up to (%d+)")
                    or cleanLeft:match("[Ii]ncreases.-spell power by (%d+)")
                    or cleanLeft:match("^%+(%d+)%s+[Ss]pell [Pp]ower")
                    or cleanLeft:match("[Ee]quip:.-%+(%d+)%s+[Ss]pell [Pp]ower")
                if sp then info.spellPower = tonumber(sp) or 0 end
            end
            if info.holySpellPower == 0 then
                local hsp = cleanLeft:match("[Hh]oly spells and effects by up to (%d+)")
                    or cleanLeft:match("^%+(%d+)%s+[Hh]oly [Ss]pell [Dd]amage")
                if hsp then info.holySpellPower = tonumber(hsp) or 0 end
            end
        end
    end

    if cleanRight and info.speed == 0 then
        local spdStr = cleanRight:match("[Ss]peed%s+([%d%.]+)")
        if spdStr then info.speed = tonumber(spdStr) or 0 end
    end
    return true
end

local function ParseTooltipLinesForGear(tt, info, parsedSecondary, playerLevel, tooltipData)
    if tt and tt.GetName then
        local ttName = tt:GetName()
        local numLines = tt:NumLines() or 0
        if numLines > 0 then
            for i = 2, numLines do
                local leftFS = _G[ttName .. "TextLeft" .. i]
                local rightFS = _G[ttName .. "TextRight" .. i]
                local leftText = leftFS and StripColorCodes(SafeText(leftFS:GetText()))
                local rightText = rightFS and StripColorCodes(SafeText(rightFS:GetText()))
                if not ParseStatLineText(leftText, rightText, info, parsedSecondary, playerLevel) then
                    return
                end
            end
            return
        end
    end

    if type(tooltipData) == "table" and type(tooltipData.lines) == "table" then
        for i = 2, #tooltipData.lines do
            local line = tooltipData.lines[i]
            if type(line) == "table" then
                local leftText = StripColorCodes(SafeText(line.leftText))
                local rightText = StripColorCodes(SafeText(line.rightText))
                if not ParseStatLineText(leftText, rightText, info, parsedSecondary, playerLevel) then
                    return
                end
            end
        end
    end
end

local function ExtractGearStats(itemLink, visibleTooltip, inventorySlot, playerLevel, tooltipData)
    local info = {
        dps = 0,
        speed = 0,
        minDmg = 0,
        maxDmg = 0,
        armor = 0,
        ap = 0,
        equipAP = 0,
        str = 0,
        agi = 0,
        sta = 0,
        int = 0,
        spi = 0,
        critPct = 0,
        spellCritPct = 0,
        dodgePct = 0,
        parryPct = 0,
        blockPct = 0,
        hitPct = 0,
        spellHitPct = 0,
        defense = 0,
        health = 0,
        hp5 = 0,
        mp5 = 0,
        spellPower = 0,
        holySpellPower = 0,
        healingPower = 0,
        totalHealing = 0,
        enchantProcDPS = 0,
        physEnchantDPS = 0,
        magicEnchantDPS = 0,
        enchantIgnoresArmor = false,
        enchantName = nil,
    }

    if FeralCalc and FeralCalc.GetWeaponEnchantBonus then
        local ench = FeralCalc:GetWeaponEnchantBonus(itemLink)
        if ench then
            info.enchantProcDPS = ench.procDPS or 0
            info.enchantIgnoresArmor = ench.ignoresArmor and true or false
            if info.enchantIgnoresArmor then
                info.magicEnchantDPS = info.enchantProcDPS
            else
                info.physEnchantDPS = info.enchantProcDPS
            end
            info.enchantName = ench.name
        end
    end

    local apiSecondary = {
        crit = 0,
        spellCrit = 0,
        dodge = 0,
        parry = 0,
        block = 0,
        hit = 0,
        hitCR = CR_HIT_MELEE or 6,
        spellHit = 0,
        defense = 0,
    }

    local getItemStats = (C_Item and type(C_Item.GetItemStats) == "function" and C_Item.GetItemStats)
        or (type(GetItemStats) == "function" and GetItemStats)
    if getItemStats then
        local ok, stats = pcall(getItemStats, itemLink)
        if ok and type(stats) == "table" then
            info.dps = tonumber(stats["ITEM_MOD_DAMAGE_PER_SECOND_SHORT"]) or 0
            info.armor = tonumber(stats["RESISTANCE0_NAME"] or stats["ITEM_MOD_ARMOR_SHORT"]) or 0
            info.ap = (tonumber(stats["ITEM_MOD_ATTACK_POWER_SHORT"]) or 0)
                + (tonumber(stats["ITEM_MOD_FERAL_ATTACK_POWER_SHORT"]) or 0)
            info.str = tonumber(stats["ITEM_MOD_STRENGTH_SHORT"]) or 0
            info.agi = tonumber(stats["ITEM_MOD_AGILITY_SHORT"]) or 0
            info.sta = tonumber(stats["ITEM_MOD_STAMINA_SHORT"]) or 0
            info.int = tonumber(stats["ITEM_MOD_INTELLECT_SHORT"]) or 0
            info.spi = tonumber(stats["ITEM_MOD_SPIRIT_SHORT"]) or 0
            apiSecondary.crit = tonumber(stats["ITEM_MOD_CRIT_RATING_SHORT"]
                or stats["ITEM_MOD_CRIT_MELEE_RATING_SHORT"]
                or stats["ITEM_MOD_CRIT_RANGED_RATING_SHORT"]) or 0
            apiSecondary.spellCrit = tonumber(stats["ITEM_MOD_CRIT_SPELL_RATING_SHORT"]) or 0
            apiSecondary.dodge = tonumber(stats["ITEM_MOD_DODGE_RATING_SHORT"]) or 0
            apiSecondary.parry = tonumber(stats["ITEM_MOD_PARRY_RATING_SHORT"]) or 0
            apiSecondary.block = tonumber(stats["ITEM_MOD_BLOCK_RATING_SHORT"]) or 0
            apiSecondary.hit = tonumber(stats["ITEM_MOD_HIT_RATING_SHORT"]
                or stats["ITEM_MOD_HIT_MELEE_RATING_SHORT"]
                or stats["ITEM_MOD_HIT_RANGED_RATING_SHORT"]) or 0
            apiSecondary.hitCR = (not stats["ITEM_MOD_HIT_RATING_SHORT"]
                and not stats["ITEM_MOD_HIT_MELEE_RATING_SHORT"]
                and stats["ITEM_MOD_HIT_RANGED_RATING_SHORT"])
                and (CR_HIT_RANGED or 7) or (CR_HIT_MELEE or 6)
            apiSecondary.spellHit = tonumber(stats["ITEM_MOD_HIT_SPELL_RATING_SHORT"]) or 0
            apiSecondary.defense = tonumber(stats["ITEM_MOD_DEFENSE_SKILL_RATING_SHORT"]) or 0
            info.health = tonumber(stats["ITEM_MOD_HEALTH_SHORT"]) or 0
            info.hp5 = tonumber(stats["ITEM_MOD_HEALTH_REGEN_SHORT"]) or 0
            info.mp5 = tonumber(stats["ITEM_MOD_POWER_REGEN0_SHORT"]) or 0
            info.spellPower = tonumber(stats["ITEM_MOD_SPELL_POWER_SHORT"] or stats["ITEM_MOD_SPELL_DAMAGE_DONE_SHORT"]) or 0
            info.holySpellPower = tonumber(stats["ITEM_MOD_SPELL_HOLY_DAMAGE_SHORT"]) or 0
            info.healingPower = tonumber(stats["ITEM_MOD_SPELL_HEALING_DONE_SHORT"]) or 0
        end
    end

    local parsedSecondary = {
        critPct = 0,
        spellCritPct = 0,
        dodgePct = 0,
        parryPct = 0,
        blockPct = 0,
        hitPct = 0,
        spellHitPct = 0,
        defense = 0,
    }

    if visibleTooltip then
        ParseTooltipLinesForGear(visibleTooltip, info, parsedSecondary, playerLevel, tooltipData)
    else
        local scanner = GetItemTooltipScanner()
        scanner:SetOwner(UIParent, "ANCHOR_NONE")
        scanner:ClearLines()
        local loaded = false
        if inventorySlot and scanner.SetInventoryItem then
            local okInv, hasItem = pcall(scanner.SetInventoryItem, scanner, "player", inventorySlot)
            if okInv and hasItem and (scanner:NumLines() or 0) > 0 then
                loaded = true
            end
        end
        if not loaded and scanner.SetHyperlink then
            scanner:ClearLines()
            pcall(scanner.SetHyperlink, scanner, itemLink)
        end
        ParseTooltipLinesForGear(scanner, info, parsedSecondary, playerLevel, nil)
    end

    local usesRatings = (FeralCalc and FeralCalc.UsesCombatRatings) and FeralCalc:UsesCombatRatings() or false
    local function ResolveSecondary(parsedVal, apiVal, crIndex)
        if parsedVal and parsedVal > 0 then
            return parsedVal
        end
        if apiVal and apiVal > 0 then
            return usesRatings and ConvertRating(crIndex, apiVal, playerLevel) or apiVal
        end
        return 0
    end

    info.critPct = ResolveSecondary(parsedSecondary.critPct, apiSecondary.crit, CR_CRIT_MELEE or 9)
    info.spellCritPct = ResolveSecondary(parsedSecondary.spellCritPct, apiSecondary.spellCrit, CR_CRIT_SPELL or 11)
    info.dodgePct = ResolveSecondary(parsedSecondary.dodgePct, apiSecondary.dodge, CR_DODGE or 3)
    info.parryPct = ResolveSecondary(parsedSecondary.parryPct, apiSecondary.parry, CR_PARRY or 4)
    info.blockPct = ResolveSecondary(parsedSecondary.blockPct, apiSecondary.block, CR_BLOCK or 5)
    info.hitPct = ResolveSecondary(parsedSecondary.hitPct, apiSecondary.hit, apiSecondary.hitCR)
    info.spellHitPct = ResolveSecondary(parsedSecondary.spellHitPct, apiSecondary.spellHit, CR_HIT_SPELL or 8)
    info.defense = ResolveSecondary(parsedSecondary.defense, apiSecondary.defense, CR_DEFENSE_SKILL or 2)

    if info.ap == 0 and info.equipAP > 0 then
        info.ap = info.equipAP
    end
    if info.dps == 0 and info.minDmg > 0 and info.maxDmg > 0 and info.speed > 0 then
        info.dps = ((info.minDmg + info.maxDmg) / 2) / info.speed
    end
    info.totalHealing = math.max(info.healingPower or 0, info.spellPower or 0)

    return info
end

local function FormatDelta(val, unit, decimals)
    local fmt = decimals and ("%." .. decimals .. "f") or "%.1f"
    local prefix = (val >= 0) and "+" or ""
    local color = (val > 0.005) and "|cFF00FF00" or ((val < -0.005) and "|cFFFF5555" or "|cFFAAAAAA")
    return string.format("%s%s" .. fmt .. "%s|r", color, prefix, val, unit or "")
end

function FeralCalc:AppendItemTooltip(tooltip, tooltipData)
    if not tooltip or (tooltip.IsForbidden and tooltip:IsForbidden()) then
        return
    end
    if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then
        return
    end

    local itemName, itemLink
    if type(tooltip.GetItem) == "function" then
        local ok, iName, iLink = pcall(tooltip.GetItem, tooltip)
        if ok then
            itemName = SafeText(iName)
            itemLink = SafeText(iLink)
        end
    end
    if not itemLink then
        return
    end

    if tooltip.feralCalcLastItem == itemLink then
        return
    end

    local getItemInfo = (C_Item and type(C_Item.GetItemInfo) == "function" and C_Item.GetItemInfo)
        or (type(GetItemInfo) == "function" and GetItemInfo)
    if not getItemInfo then
        return
    end

    local okInfo, _, _, _, _, _, _, _, _, equipLoc = pcall(getItemInfo, itemLink)
    local slotMapping = okInfo and equipLoc and GEAR_EQUIP_SLOTS[equipLoc]
    if not slotMapping then
        return
    end

    local equippedLink, equippedSlot
    if type(slotMapping) == "table" then
        local link1 = (type(GetInventoryItemLink) == "function") and SafeText(GetInventoryItemLink("player", slotMapping[1]))
        local link2 = (type(GetInventoryItemLink) == "function") and SafeText(GetInventoryItemLink("player", slotMapping[2]))
        if link1 == itemLink or link2 == itemLink then
            return
        end
        if link1 then
            equippedLink = link1
            equippedSlot = slotMapping[1]
        elseif link2 then
            equippedLink = link2
            equippedSlot = slotMapping[2]
        end
    else
        equippedLink = (type(GetInventoryItemLink) == "function") and SafeText(GetInventoryItemLink("player", slotMapping))
        equippedSlot = slotMapping
        if equippedLink == itemLink then
            return
        end
    end

    local s = self:GetMitigationStats()
    local classFile = s.classFile
    local talents = s.talents or {}

    local newGear = ExtractGearStats(itemLink, tooltip, nil, s.playerLevel, tooltipData)
    local eqGear = equippedLink and ExtractGearStats(equippedLink, nil, equippedSlot, s.playerLevel, nil) or {
        dps = 0, speed = 0, minDmg = 0, maxDmg = 0, armor = 0,
        ap = 0, equipAP = 0, str = 0, agi = 0, sta = 0, int = 0, spi = 0,
        critPct = 0, spellCritPct = 0, dodgePct = 0, parryPct = 0, blockPct = 0,
        hitPct = 0, spellHitPct = 0, defense = 0,
        health = 0, hp5 = 0, mp5 = 0, spellPower = 0, holySpellPower = 0, healingPower = 0,
        totalHealing = 0, enchantProcDPS = 0, physEnchantDPS = 0, magicEnchantDPS = 0,
        enchantIgnoresArmor = false,
    }

    -- When comparing a 2H weapon against an equipped 1H + Off-Hand/Shield, include slot 17
    if equipLoc == "INVTYPE_2HWEAPON" and type(GetInventoryItemLink) == "function" then
        local link17 = SafeText(GetInventoryItemLink("player", 17))
        if link17 and link17 ~= itemLink then
            local eqOH = ExtractGearStats(link17, nil, 17, s.playerLevel, nil)
            local sumKeys = {
                "armor", "ap", "str", "agi", "sta", "int", "spi",
                "critPct", "spellCritPct", "dodgePct", "parryPct", "blockPct",
                "hitPct", "spellHitPct", "defense",
                "health", "hp5", "mp5", "spellPower", "holySpellPower", "healingPower",
                "totalHealing", "enchantProcDPS", "physEnchantDPS", "magicEnchantDPS",
            }
            for _, k in ipairs(sumKeys) do
                eqGear[k] = (eqGear[k] or 0) + (eqOH[k] or 0)
            end
        end
    end

    local isWeapon = WEAPON_EQUIP_LOCS[equipLoc]
    if isWeapon and (newGear.dps <= 0 or eqGear.dps <= 0) then
        isWeapon = false
    end

    tooltip.feralCalcLastItem = itemLink

    local isDruid = (classFile == "DRUID")
    local isCat = (isDruid and s.formKey == "CAT")
    local isBear = (isDruid and (s.formKey == "BEAR" or s.formKey == "DIRE_BEAR"))

    local strToAP = (classFile == "ROGUE" or classFile == "HUNTER") and 1 or 2
    local agiToAP = (isCat or classFile == "ROGUE" or classFile == "HUNTER") and 1 or 0
    local newAP = newGear.ap + (newGear.str * strToAP) + (newGear.agi * agiToAP)
    local eqAP = eqGear.ap + (eqGear.str * strToAP) + (eqGear.agi * agiToAP)
    local deltaAP = newAP - eqAP

    local newTotalDPS = (isWeapon and (newGear.dps + (newGear.enchantProcDPS or 0)) or 0) + (newAP / 14)
    local eqTotalDPS = (isWeapon and (eqGear.dps + (eqGear.enchantProcDPS or 0)) or 0) + (eqAP / 14)
    local deltaDPS = newTotalDPS - eqTotalDPS

    local physArmorMult = s.bossTargetArmorMult or 0.60
    local newPhysDPS = (isWeapon and (newGear.dps + (newGear.physEnchantDPS or 0)) or 0) + (newAP / 14)
    local eqPhysDPS = (isWeapon and (eqGear.dps + (eqGear.physEnchantDPS or 0)) or 0) + (eqAP / 14)
    local newMagicEnchDPS = isWeapon and (newGear.magicEnchantDPS or 0) or 0
    local eqMagicEnchDPS = isWeapon and (eqGear.magicEnchantDPS or 0) or 0
    local deltaPostArmorDPS = ((newPhysDPS - eqPhysDPS) * physArmorMult) + (newMagicEnchDPS - eqMagicEnchDPS)

    local levelScale = 60 / math.max(10, s.playerLevel or 60)
    local baseAgiPerCrit = (classFile == "ROGUE") and 29 or ((classFile == "HUNTER") and 53 or 20)
    local baseAgiPerDodge = (classFile == "ROGUE") and 14.5 or ((classFile == "HUNTER") and 26.5 or 20)
    local agiToCrit = (1 / baseAgiPerCrit) * levelScale
    local agiToDodge = (1 / baseAgiPerDodge) * levelScale

    local deltaAgi = newGear.agi - eqGear.agi
    local deltaSta = newGear.sta - eqGear.sta
    local deltaInt = newGear.int - eqGear.int
    local deltaSpi = newGear.spi - eqGear.spi
    local deltaDef = newGear.defense - eqGear.defense
    local deltaHit = newGear.hitPct - eqGear.hitPct
    local deltaSpellHit = (newGear.spellHitPct or 0) - (eqGear.spellHitPct or 0)
    local deltaSP = newGear.spellPower - eqGear.spellPower
    local deltaOnlyHolySP = newGear.holySpellPower - eqGear.holySpellPower
    local deltaHolySP = deltaSP + deltaOnlyHolySP

    -- Healer Stat Deltas
    local sgBonus = (classFile == "PRIEST") and (deltaSpi * 0.05 * (talents.spiritualGuidance or 0)) or 0
    local deltaHealing = ((newGear.totalHealing or 0) - (eqGear.totalHealing or 0)) + sgBonus
    local deltaGearMp5 = (newGear.mp5 or 0) - (eqGear.mp5 or 0)
    local spiritPerMp5 = s.spiritPerMp5OOC or ((classFile == "PRIEST") and 0.625 or 0.50)
    local castPct = s.castingSpiritPct or 0
    local deltaMp5OOC = deltaGearMp5 + (deltaSpi * spiritPerMp5)
    local deltaMp5Cast = deltaGearMp5 + (deltaSpi * spiritPerMp5 * castPct)
    local deltaMana = deltaInt * 15
    local baseIntPerCrit = (classFile == "PALADIN") and 54 or 59.5
    local deltaHealCrit = ((newGear.spellCritPct or 0) - (eqGear.spellCritPct or 0)) + ((deltaInt / baseIntPerCrit) * levelScale)

    local deltaCrit = (newGear.critPct - eqGear.critPct) + (deltaAgi * agiToCrit)
    local deltaDodge = (newGear.dodgePct - eqGear.dodgePct) + (deltaAgi * agiToDodge) + (deltaDef * 0.04)
    local deltaParry = s.canParry and (((newGear.parryPct or 0) - (eqGear.parryPct or 0)) + (deltaDef * 0.04)) or 0
    local deltaBlock = s.canBlock and (((newGear.blockPct or 0) - (eqGear.blockPct or 0)) + (deltaDef * 0.04)) or 0
    local deltaHP5 = (newGear.hp5 or 0) - (eqGear.hp5 or 0)

    local bearArmorMult = 1.0
    if s.formKey == "DIRE_BEAR" then
        bearArmorMult = 4.60 * (1 + 0.02 * (talents.thickHide or 0))
    elseif s.formKey == "BEAR" then
        bearArmorMult = 2.80 * (1 + 0.02 * (talents.thickHide or 0))
    end
    local deltaBaseArmor = newGear.armor - eqGear.armor
    local deltaArmor = (deltaBaseArmor * bearArmorMult) + (deltaAgi * 2)

    local hotwMult = isBear and (1 + 0.04 * (talents.heartOfTheWild or 0)) or 1.0
    local deltaHP = (deltaSta * 10 * hotwMult) + (newGear.health - eqGear.health)

    local hasHealerDelta = s.isHealerClass and (
        (math.abs(deltaHealing) >= 1) or (math.abs(deltaMp5OOC) > 0.05)
        or (math.abs(deltaMana) >= 1) or (math.abs(deltaHealCrit) > 0.01)
    )
    local hasAnyDelta = (math.abs(deltaDPS) > 0.05) or (math.abs(deltaAP) >= 1)
        or (math.abs(deltaCrit) > 0.01) or (math.abs(deltaDodge) > 0.01)
        or (math.abs(deltaParry) > 0.01) or (math.abs(deltaBlock) > 0.01)
        or (math.abs(deltaArmor) >= 1) or (math.abs(deltaHP) >= 1)
        or (math.abs(deltaHP5) >= 1)
        or (math.abs(deltaHit) > 0.01) or (math.abs(deltaSpellHit) > 0.01) or (math.abs(deltaDef) >= 1)
        or (math.abs(deltaHolySP) >= 1) or hasHealerDelta
    if not hasAnyDelta then
        return
    end

    tooltip:AddLine(" ")

    if isDruid then
        local normSpeed = isCat and 1.00 or 2.50
        local modeLabel = isCat and "Cat Paw (1.00s)" or "Bear Paw (2.50s)"
        local deltaSwing = deltaDPS * normSpeed

        tooltip:AddLine(string.format("|cFFFF7D0AForeverStats:|r |cFFFFFFFF%s vs Equipped|r", modeLabel))
        if math.abs(deltaDPS) > 0.05 or math.abs(deltaAP) >= 1 then
            local dmgLabel = isWeapon and "Weapon+AP DPS:" or "Attack Power / DPS:"
            local extra = isWeapon and string.format("(%s/hit)", FormatDelta(deltaSwing, " Dmg", 1))
                or string.format("(%s AP, %s/hit)", FormatDelta(deltaAP, "", 0), FormatDelta(deltaSwing, " Dmg", 1))
            tooltip:AddDoubleLine(
                "  |cFFFFD100" .. dmgLabel .. "|r",
                string.format("%s |cFFAAAAAA%s|r", FormatDelta(deltaDPS, " DPS", 1), extra)
            )
        end

        if not isCat and math.abs(deltaPostArmorDPS) > 0.05 then
            local bearThreatMult = 1.30 * (1 + 0.03 * (talents.feralInstinct or 0))
            local deltaPostArmorSwing = deltaPostArmorDPS * normSpeed
            local deltaTPS = deltaPostArmorDPS * bearThreatMult
            local deltaWhiteThreat = deltaPostArmorSwing * bearThreatMult

            tooltip:AddDoubleLine(
                "  |cFFFF8040Bear Threat:|r",
                string.format("%s |cFFAAAAAA(%s/hit)|r", FormatDelta(deltaTPS, " TPS", 1), FormatDelta(deltaWhiteThreat, "", 1))
            )
            if isWeapon then
                local deltaMaulThreat = deltaPostArmorSwing * 1.75 * bearThreatMult
                tooltip:AddDoubleLine(
                    "  |cFFFF8040Maul Threat (1.75x):|r",
                    FormatDelta(deltaMaulThreat, " Threat/hit", 1)
                )
            end
        end
    else
        local headerLabel = isWeapon and "Weapon Comparison" or "Gear Comparison"
        tooltip:AddLine(string.format("|cFFFF7D0AForeverStats:|r |cFFFFFFFF%s|r", headerLabel))
        if math.abs(deltaDPS) > 0.05 or math.abs(deltaAP) >= 1 then
            local newSpeed = (newGear.speed > 0) and newGear.speed or 2.0
            local eqSpeed = (eqGear.speed > 0) and eqGear.speed or 2.0
            local deltaSwing = isWeapon and ((newTotalDPS * newSpeed) - (eqTotalDPS * eqSpeed)) or 0
            local rightText = isWeapon
                and string.format("%s |cFFAAAAAA(%s/swing)|r", FormatDelta(deltaDPS, " DPS", 1), FormatDelta(deltaSwing, " Dmg", 1))
                or string.format("%s |cFFAAAAAA(%s AP)|r", FormatDelta(deltaDPS, " DPS", 1), FormatDelta(deltaAP, "", 0))
            tooltip:AddDoubleLine("  |cFFFFD100Damage / AP:|r", rightText)
        end

        if classFile == "WARRIOR" and math.abs(deltaPostArmorDPS) > 0.05 then
            local threatMult = 1.30 * (1 + 0.03 * (talents.defiance or 0))
            tooltip:AddDoubleLine(
                "  |cFFFF8040Tank Threat:|r",
                string.format("%s |cFFAAAAAA(Post-Armor)|r", FormatDelta(deltaPostArmorDPS * threatMult, " TPS", 1))
            )
        elseif classFile == "PALADIN" then
            local rfAllMult, rfHolyMult = self:GetRighteousFuryMultipliers(talents)
            local mhSpeed = (s.mainSpeed and s.mainSpeed > 0) and s.mainSpeed or 2.0
            local hasConsec = (self.HighestKnownRankByName and self.HighestKnownRankByName["Consecration"]) ~= nil
            local spToHolyTPS = (s.paladinSP and s.paladinSP.spToBaseHolyTPS)
                or ((0.10 / mhSpeed) + 0.05 + (hasConsec and (0.33 / 8.0) or 0))
            local physTPS = deltaPostArmorDPS * rfAllMult
            local holySpTPS = deltaHolySP * spToHolyTPS * rfHolyMult
            local totalPalTPS = physTPS + holySpTPS
            if math.abs(totalPalTPS) > 0.05 then
                local threatText
                if math.abs(holySpTPS) > 0.05 and math.abs(physTPS) > 0.05 then
                    threatText = string.format("%s |cFFAAAAAA(%s Phys, %s Holy)|r", FormatDelta(totalPalTPS, " TPS", 1), FormatDelta(physTPS, "", 1), FormatDelta(holySpTPS, "", 1))
                elseif math.abs(holySpTPS) > 0.05 then
                    threatText = string.format("%s |cFFAAAAAA(Holy SP)|r", FormatDelta(totalPalTPS, " TPS", 1))
                else
                    threatText = string.format("%s |cFFAAAAAA(Post-Armor)|r", FormatDelta(totalPalTPS, " TPS", 1))
                end
                tooltip:AddDoubleLine("  |cFFFF8040Tank Threat:|r", threatText)
            end
        elseif classFile == "SHAMAN" then
            local spTPS = deltaSP * (0.386 / 6.0) * 2.0
            local totalShamTPS = deltaPostArmorDPS + spTPS
            if math.abs(totalShamTPS) > 0.05 then
                tooltip:AddDoubleLine(
                    "  |cFFFF8040Tank Threat:|r",
                    FormatDelta(totalShamTPS, " TPS", 1)
                )
            end
        end
    end

    if math.abs(deltaSP) >= 1 then
        tooltip:AddDoubleLine("  |cFF00CCFFSpell Power:|r", FormatDelta(deltaSP, " SP", 0))
    end
    if classFile == "PALADIN" and math.abs(deltaOnlyHolySP) >= 1 then
        tooltip:AddDoubleLine("  |cFF00CCFFHoly Spell Dmg:|r", FormatDelta(deltaOnlyHolySP, " Holy SP", 0))
    end
    if s.isHealerClass then
        if math.abs(deltaHealing) >= 1 then
            tooltip:AddDoubleLine("  |cFF66FF66Bonus Healing:|r", FormatDelta(deltaHealing, " Heal", 0))
        end
        if math.abs(deltaMp5OOC) > 0.05 or math.abs(deltaMp5Cast) > 0.05 then
            tooltip:AddDoubleLine(
                "  |cFF00CCFFMP5 (OOC / Cast):|r",
                string.format("%s / %s MP5", FormatDelta(deltaMp5OOC, "", 1), FormatDelta(deltaMp5Cast, "", 1))
            )
        end
        if math.abs(deltaHealCrit) > 0.01 then
            tooltip:AddDoubleLine("  |cFFFFCC00Heal Crit:|r", FormatDelta(deltaHealCrit, "%", 2))
        end
        if math.abs(deltaMana) >= 1 then
            tooltip:AddDoubleLine(
                "  |cFF6699FFMana Pool:|r",
                string.format("%s |cFFAAAAAA(%s Int)|r", FormatDelta(deltaMana, " Mana", 0), FormatDelta(deltaInt, "", 0))
            )
        end
    end
    if math.abs(deltaCrit) > 0.01 then
        tooltip:AddDoubleLine("  |cFFFFCC00Crit Chance:|r", FormatDelta(deltaCrit, "%", 2))
    end
    if math.abs(deltaHit) > 0.01 then
        tooltip:AddDoubleLine("  |cFFFFCC00Hit Chance:|r", FormatDelta(deltaHit, "%", 1))
    end
    if math.abs(deltaSpellHit) > 0.01 then
        tooltip:AddDoubleLine("  |cFF00CCFFSpell Hit:|r", FormatDelta(deltaSpellHit, "%", 1))
    end
    if math.abs(deltaDodge) > 0.01 then
        tooltip:AddDoubleLine("  |cFF66FF99Dodge Chance:|r", FormatDelta(deltaDodge, "%", 2))
    end
    if math.abs(deltaParry) > 0.01 then
        tooltip:AddDoubleLine("  |cFF66FF99Parry Chance:|r", FormatDelta(deltaParry, "%", 2))
    end
    if math.abs(deltaBlock) > 0.01 then
        tooltip:AddDoubleLine("  |cFF66FF99Block Chance:|r", FormatDelta(deltaBlock, "%", 2))
    end
    if math.abs(deltaDef) >= 1 then
        tooltip:AddDoubleLine("  |cFF66FF99Defense:|r", FormatDelta(deltaDef, " Def", 0))
    end
    if math.abs(deltaHP5) >= 1 then
        tooltip:AddDoubleLine(
            "  |cFF66FF66Health Regen:|r",
            string.format("%s |cFFAAAAAA(%s/s)|r", FormatDelta(deltaHP5, " HP5", 0), FormatDelta(deltaHP5 / 5.0, "", 1))
        )
    end
    local deltaAvoid = deltaDodge + deltaParry
    if math.abs(deltaAvoid) >= 0.1 and math.abs(deltaHP5) >= 1 and (deltaAvoid * deltaHP5 < 0) then
        local breakEvenDPS = (math.abs(deltaHP5) / math.abs(deltaAvoid)) * 20.0
        if deltaAvoid > 0 then
            tooltip:AddDoubleLine("  |cFFFFD100Avoid vs HP5:|r", string.format("|cFF00FF00Avoid wins > %.0f DPS|r", breakEvenDPS))
        else
            tooltip:AddDoubleLine("  |cFFFFD100HP5 vs Avoid:|r", string.format("|cFF00CCFFHP5 wins < %.0f DPS|r", breakEvenDPS))
        end
    end
    if math.abs(deltaArmor) >= 1 then
        local armorText = (bearArmorMult > 1.0 and math.abs(deltaBaseArmor) >= 1)
            and string.format("%s |cFFAAAAAA(%s base)|r", FormatDelta(deltaArmor, " Armor", 0), FormatDelta(deltaBaseArmor, "", 0))
            or FormatDelta(deltaArmor, " Armor", 0)
        tooltip:AddDoubleLine("  |cFFCCCCCCArmor:|r", armorText)
    end
    if math.abs(deltaHP) >= 1 then
        tooltip:AddDoubleLine(
            "  |cFF00CCFFHitpoints:|r",
            string.format("%s |cFFAAAAAA(%s Sta)|r", FormatDelta(deltaHP, " HP", 0), FormatDelta(deltaSta, "", 0))
        )
    end
    if isWeapon and ((newGear.enchantProcDPS or 0) > 0 or (eqGear.enchantProcDPS or 0) > 0) then
        local deltaEnch = (newGear.enchantProcDPS or 0) - (eqGear.enchantProcDPS or 0)
        tooltip:AddDoubleLine(
            "  |cFFFF8040Enchant Proc DPS:|r",
            FormatDelta(deltaEnch, " DPS", 1)
        )
    end

    tooltip:Show()
end

if type(TooltipDataProcessor) == "table" and type(TooltipDataProcessor.AddTooltipPostCall) == "function"
    and type(Enum) == "table" and type(Enum.TooltipDataType) == "table" then
    if Enum.TooltipDataType.Spell then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Spell, function(tooltip, data)
            if tooltip == GameTooltip then
                tooltip.feralCalcLastSpell = nil
                FeralCalc:AppendSpellTooltip(tooltip, data)
            end
        end)
    end
    if Enum.TooltipDataType.Item then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
            if tooltip == GameTooltip or tooltip == ItemRefTooltip then
                tooltip.feralCalcLastItem = nil
                FeralCalc:AppendItemTooltip(tooltip, data)
            end
        end)
    end
end

if GameTooltip and GameTooltip.HookScript then
    pcall(function()
        GameTooltip:HookScript("OnTooltipSetSpell", function(self)
            FeralCalc:AppendSpellTooltip(self, nil)
        end)
    end)
    pcall(function()
        GameTooltip:HookScript("OnTooltipSetItem", function(self)
            FeralCalc:AppendItemTooltip(self, nil)
        end)
    end)
    pcall(function()
        GameTooltip:HookScript("OnTooltipCleared", function(self)
            self.feralCalcLastSpell = nil
            self.feralCalcLastItem = nil
        end)
    end)
    pcall(function()
        GameTooltip:HookScript("OnHide", function(self)
            self.feralCalcLastSpell = nil
            self.feralCalcLastItem = nil
        end)
    end)
end

if ItemRefTooltip and ItemRefTooltip.HookScript then
    pcall(function()
        ItemRefTooltip:HookScript("OnTooltipSetItem", function(self)
            FeralCalc:AppendItemTooltip(self, nil)
        end)
    end)
    pcall(function()
        ItemRefTooltip:HookScript("OnTooltipCleared", function(self)
            self.feralCalcLastItem = nil
        end)
    end)
    pcall(function()
        ItemRefTooltip:HookScript("OnHide", function(self)
            self.feralCalcLastItem = nil
        end)
    end)
end
