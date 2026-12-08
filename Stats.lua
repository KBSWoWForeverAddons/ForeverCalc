local addonName, FeralCalc = ...

-- Default SavedVariables
local DEFAULT_DB = {
    showPostArmor = true,
    showCharacterPane = true,
    showPriorityPane = false,
    showThreatPane = false,
    showPetPane = false,
    showMinimapButton = true,
    minimapAngle = 225,
    prioPoint = nil,
    threatPoint = nil,
    petPoint = nil,
}

local function IsSecret(val)
    if type(issecretvalue) == "function" then
        local ok, secret = pcall(issecretvalue, val)
        if not ok or secret then return true end
    end
    return false
end

local function SafeNumber(val, default)
    if val == nil or IsSecret(val) or type(val) ~= "number" or val ~= val then
        return default or 0
    end
    return val
end

local function SafeString(val)
    if val == nil or IsSecret(val) or type(val) ~= "string" then
        return nil
    end
    return val
end

function FeralCalc:Print(msg)
    local text = "|cFFFF7D0A[ForeverCalc]|r " .. tostring(msg)
    if DEFAULT_CHAT_FRAME and type(DEFAULT_CHAT_FRAME.AddMessage) == "function" then
        DEFAULT_CHAT_FRAME:AddMessage(text)
    else
        print(text)
    end
end

function FeralCalc:InitDB()
    if type(FeralCalcDB) ~= "table" then
        FeralCalcDB = {}
    end
    for k, v in pairs(DEFAULT_DB) do
        if FeralCalcDB[k] == nil then
            FeralCalcDB[k] = v
        end
    end
    if type(FeralCalcDB.collapsedSectionsByChar) ~= "table" then
        FeralCalcDB.collapsedSectionsByChar = {}
    end
    self.db = FeralCalcDB
end

-- ============================================================================
-- SLASH COMMANDS (/ft, /tank, /fc, /feralcalc, /fcalc) - Registered upfront
-- ============================================================================
local function HandleSlashCommand(msg)
    FeralCalc:InitDB()
    local cmd = (type(msg) == "string" and msg or ""):lower():match("^%s*(%S*)") or ""

    if cmd == "toggle" then
        if FeralCalc.ToggleCharacterPane then
            local ok, err = pcall(FeralCalc.ToggleCharacterPane, FeralCalc, true)
            if not ok then
                FeralCalc:Print("|cFFFF5555Error in toggle:|r " .. tostring(err))
            end
        else
            FeralCalc:Print("CharacterPane module not ready yet.")
        end
    elseif cmd == "prio" or cmd == "priority" or cmd == "list" or cmd == "skills" then
        if FeralCalc.TogglePriorityPane then
            local ok, err = pcall(FeralCalc.TogglePriorityPane, FeralCalc)
            if not ok then
                FeralCalc:Print("|cFFFF5555Error in prio:|r " .. tostring(err))
            end
        else
            FeralCalc:Print("Priority pane not ready yet.")
        end
    elseif cmd == "threat" or cmd == "tpr" or cmd == "tpm" then
        if FeralCalc.ToggleThreatPane then
            local ok, err = pcall(FeralCalc.ToggleThreatPane, FeralCalc)
            if not ok then
                FeralCalc:Print("|cFFFF5555Error in threat:|r " .. tostring(err))
            end
        else
            FeralCalc:Print("Threat pane not ready yet.")
        end
    elseif cmd == "pet" then
        if FeralCalc.TogglePetPane then
            local ok, err = pcall(FeralCalc.TogglePetPane, FeralCalc)
            if not ok then
                FeralCalc:Print("|cFFFF5555Error in pet:|r " .. tostring(err))
            end
        else
            FeralCalc:Print("Pet pane not ready yet.")
        end
    elseif cmd == "armor" then
        FeralCalc.db.showPostArmor = not FeralCalc.db.showPostArmor
        local state = FeralCalc.db.showPostArmor and "|cFF00FF00ENABLED|r" or "|cFFFF5555DISABLED|r"
        FeralCalc:Print("Post-armor tooltip estimates (vs Lvl 63 Boss, 3731 Armor): " .. state)
        if FeralCalc.RefreshOptionsFrame then FeralCalc:RefreshOptionsFrame() end
    elseif cmd == "options" or cmd == "config" or cmd == "menu" or cmd == "opt" then
        if FeralCalc.ToggleOptionsFrame then
            FeralCalc:ToggleOptionsFrame()
        else
            FeralCalc:Print("Options module not ready yet.")
        end
    elseif cmd == "minimap" then
        FeralCalc.db.showMinimapButton = not FeralCalc.db.showMinimapButton
        if FeralCalc.UpdateMinimapButtonVisibility then
            FeralCalc:UpdateMinimapButtonVisibility()
        end
        if FeralCalc.RefreshOptionsFrame then FeralCalc:RefreshOptionsFrame() end
        local state = FeralCalc.db.showMinimapButton and "|cFF00FF00SHOWN|r" or "|cFFFF5555HIDDEN|r"
        FeralCalc:Print("Minimap button: " .. state)
    elseif cmd == "debug" or cmd == "dump" then
        local ok, err = pcall(FeralCalc.DumpDebugInfo, FeralCalc)
        if not ok then
            FeralCalc:Print("|cFFFF5555Error in debug:|r " .. tostring(err))
        end
    else
        FeralCalc:Print("Commands (Aliases: |cFFFFFF00/fs|r, |cFFFFFF00/ft|r, |cFFFFFF00/fc|r):")
        FeralCalc:Print("  |cFFFFFF00/fs options|r - Open the ForeverCalc Options menu")
        FeralCalc:Print("  |cFFFFFF00/fs prio|r    - Show/hide the movable Top-7 Skill Priority window")
        FeralCalc:Print("  |cFFFFFF00/fs threat|r  - Show/hide the movable Top-5 Threat Priority window")
        FeralCalc:Print("  |cFFFFFF00/fs pet|r     - Show/hide the Pet Mitigation & Threat window (Hunter/Warlock)")
        FeralCalc:Print("  |cFFFFFF00/fs toggle|r  - Show/hide the Character Sheet Stats pane")
        FeralCalc:Print("  |cFFFFFF00/fs armor|r   - Toggle post-armor mitigation preview in spell tooltips")
        FeralCalc:Print("  |cFFFFFF00/fs minimap|r - Show/hide the Minimap button")
        FeralCalc:Print("  |cFFFFFF00/fs debug|r   - Dump live Stance/Form, Stats, Talents & Spell IDs")
    end
end

local function HandlePrioSlashCommand()
    HandleSlashCommand("prio")
end

local function HandleThreatSlashCommand()
    HandleSlashCommand("threat")
end

function FeralCalc:RegisterSlashCommands()
    SLASH_FERALCALC1 = "/fs"
    SLASH_FERALCALC2 = "/fstats"
    SLASH_FERALCALC3 = "/ft"
    SLASH_FERALCALC4 = "/tank"
    SLASH_FERALCALC5 = "/fc"
    SLASH_FERALCALC6 = "/feralcalc"
    SLASH_FERALCALC7 = "/fcalc"
    SlashCmdList["FERALCALC"] = HandleSlashCommand

    SLASH_FERALCALCPRIO1 = "/fsprio"
    SLASH_FERALCALCPRIO2 = "/ftprio"
    SLASH_FERALCALCPRIO3 = "/fcprio"
    SlashCmdList["FERALCALCPRIO"] = HandlePrioSlashCommand

    SLASH_FERALCALCTHREAT1 = "/fsthreat"
    SLASH_FERALCALCTHREAT2 = "/ftthreat"
    SLASH_FERALCALCTHREAT3 = "/fcthreat"
    SlashCmdList["FERALCALCTHREAT"] = HandleThreatSlashCommand

    if type(hash_SlashCmdList) == "table" then
        hash_SlashCmdList["/FS"] = HandleSlashCommand
        hash_SlashCmdList["/FSTATS"] = HandleSlashCommand
        hash_SlashCmdList["/FT"] = HandleSlashCommand
        hash_SlashCmdList["/TANK"] = HandleSlashCommand
        hash_SlashCmdList["/FC"] = HandleSlashCommand
        hash_SlashCmdList["/FERALCALC"] = HandleSlashCommand
        hash_SlashCmdList["/FCALC"] = HandleSlashCommand
        hash_SlashCmdList["/FSPRIO"] = HandlePrioSlashCommand
        hash_SlashCmdList["/FTPRIO"] = HandlePrioSlashCommand
        hash_SlashCmdList["/FCPRIO"] = HandlePrioSlashCommand
        hash_SlashCmdList["/FSTHREAT"] = HandleThreatSlashCommand
        hash_SlashCmdList["/FTTHREAT"] = HandleThreatSlashCommand
        hash_SlashCmdList["/FCTHREAT"] = HandleThreatSlashCommand
    end
end

FeralCalc:RegisterSlashCommands()

-- ============================================================================
-- SPELL HELPERS & SPELLBOOK SCANNER
-- ============================================================================
function FeralCalc:GetSpellNameByID(spellID)
    if not spellID then return nil end
    if C_Spell and type(C_Spell.GetSpellName) == "function" then
        local ok, name = pcall(C_Spell.GetSpellName, spellID)
        if ok and SafeString(name) then return name end
    end
    if C_Spell and type(C_Spell.GetSpellInfo) == "function" then
        local ok, info = pcall(C_Spell.GetSpellInfo, spellID)
        if ok and type(info) == "table" and SafeString(info.name) then return info.name end
    end
    if type(GetSpellInfo) == "function" then
        local ok, name = pcall(GetSpellInfo, spellID)
        if ok and SafeString(name) then return name end
    end
    return nil
end

function FeralCalc:GetSpellSubtextByID(spellID)
    if not spellID then return nil end
    if C_Spell and type(C_Spell.GetSpellSubtext) == "function" then
        local ok, sub = pcall(C_Spell.GetSpellSubtext, spellID)
        if ok and SafeString(sub) and sub ~= "" then return sub end
    end
    if type(GetSpellSubtext) == "function" then
        local ok, sub = pcall(GetSpellSubtext, spellID)
        if ok and SafeString(sub) and sub ~= "" then return sub end
    end
    if self.SpellbookRankByID and self.SpellbookRankByID[spellID] then
        return "Rank " .. tostring(self.SpellbookRankByID[spellID])
    end
    return nil
end

function FeralCalc:ScanSpellbook()
    self.SpellbookRankByID = self.SpellbookRankByID or {}
    self.HighestKnownRankByName = {}
    local found = {}

    local function RecordSpell(spellName, subName, spellID)
        spellName = SafeString(spellName)
        subName = SafeString(subName)
        if not spellName then return end

        local cleanName, inlineRank = spellName:match("^(.-)%s*%(Rank%s*(%d+)%)$")
        if cleanName then spellName = cleanName end

        local rankNum = tonumber(inlineRank) or (subName and tonumber(subName:match("(%d+)"))) or nil
        if not rankNum and spellID and self.SpellData[spellID] then
            rankNum = self.SpellData[spellID].rank
        end
        if spellID and rankNum then
            self.SpellbookRankByID[spellID] = rankNum
        end

        local cur = self.HighestKnownRankByName[spellName]
        local entryObj = {
            name = spellName,
            rank = rankNum or 1,
            spellID = spellID,
            subText = rankNum and ("Rank " .. tostring(rankNum)) or (subName or ""),
        }
        if not cur or (rankNum and rankNum >= (cur.rank or 0)) then
            self.HighestKnownRankByName[spellName] = entryObj
        end

        if spellID and self.SpellData[spellID] and self.SpellData[spellID].name and self.SpellData[spellID].name ~= spellName then
            local canonicalName = self.SpellData[spellID].name
            local curCanon = self.HighestKnownRankByName[canonicalName]
            if not curCanon or (rankNum and rankNum >= (curCanon.rank or 0)) then
                self.HighestKnownRankByName[canonicalName] = entryObj
            end
        end

        table.insert(found, { name = spellName, subText = subName or "", spellID = spellID, rank = rankNum })
    end

    pcall(function()
        if type(GetNumSpellTabs) == "function" and type(GetSpellTabInfo) == "function" then
            for tab = 1, GetNumSpellTabs() do
                local _, _, offset, numSlots = GetSpellTabInfo(tab)
                for slot = (offset or 0) + 1, (offset or 0) + (numSlots or 0) do
                    local spellName, subName = GetSpellBookItemName(slot, BOOKTYPE_SPELL or "spell")
                    local _, spellID = GetSpellBookItemInfo(slot, BOOKTYPE_SPELL or "spell")
                    RecordSpell(spellName, subName, spellID)
                end
            end
        elseif C_SpellBook and type(C_SpellBook.GetNumSpellBookSkillLines) == "function" then
            local bank = (Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player) or 0
            local numLines = C_SpellBook.GetNumSpellBookSkillLines() or 0
            for tab = 1, numLines do
                local tabData = C_SpellBook.GetSpellBookSkillLineInfo(tab)
                if type(tabData) == "table" then
                    local offset = tabData.itemIndexOffset or 0
                    local numSlots = tabData.numSpellBookItems or 0
                    for slot = offset + 1, offset + numSlots do
                        local spellName, subName = C_SpellBook.GetSpellBookItemName(slot, bank)
                        local itemInfo = C_SpellBook.GetSpellBookItemInfo and C_SpellBook.GetSpellBookItemInfo(slot, bank)
                        local spellID = type(itemInfo) == "table" and (itemInfo.spellID or itemInfo.actionID) or nil
                        RecordSpell(spellName, subName, spellID)
                    end
                end
            end
        end
    end)

    return found
end

-- ============================================================================
-- DYNAMIC CLASS, FORM, STANCE & AURA DETECTION (Druid / Warrior / Paladin)
-- ============================================================================
function FeralCalc:GetPlayerClass()
    if type(UnitClass) == "function" then
        local ok, className, classFile = pcall(UnitClass, "player")
        if ok and SafeString(classFile) then
            return classFile, SafeString(className) or classFile
        end
    end
    return "DRUID", "Druid"
end

function FeralCalc:HasPlayerAura(spellID, auraName)
    if not spellID and not auraName then return false end
    if C_UnitAuras and type(C_UnitAuras.GetPlayerAuraBySpellID) == "function" and spellID then
        local blocked = (C_Secrets and type(C_Secrets.ShouldSpellAuraBeSecret) == "function" and C_Secrets.ShouldSpellAuraBeSecret(spellID))
        if not blocked then
            local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellID)
            if ok and aura ~= nil then return true end
        end
    end
    if C_UnitAuras and type(C_UnitAuras.GetAuraDataByIndex) == "function" then
        for i = 1, 40 do
            local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, "player", i, "HELPFUL")
            if not ok or aura == nil then break end
            local aID = SafeNumber(aura.spellId, 0)
            local aName = SafeString(aura.name)
            if (spellID and aID == spellID) or (auraName and aName == auraName) then
                return true
            end
        end
    end
    if type(UnitBuff) == "function" then
        for i = 1, 40 do
            local ok, name, _, _, _, _, _, _, _, _, sID = pcall(UnitBuff, "player", i)
            if not ok or name == nil then break end
            local uName = SafeString(name)
            local uID = SafeNumber(sID, 0)
            if (spellID and uID == spellID) or (auraName and uName == auraName) then
                return true
            end
        end
    end
    return false
end

local spellDescScanner
function FeralCalc:GetSpellDescriptionText(spellID)
    if not spellID then return nil end
    local desc = nil
    if C_Spell and type(C_Spell.GetSpellDescription) == "function" then
        local ok, d = pcall(C_Spell.GetSpellDescription, spellID)
        if ok then desc = SafeString(d) end
    elseif type(GetSpellDescription) == "function" then
        local ok, d = pcall(GetSpellDescription, spellID)
        if ok then desc = SafeString(d) end
    end
    if desc and desc ~= "" then
        return desc
    end
    if type(CreateFrame) == "function" and UIParent then
        if not spellDescScanner then
            spellDescScanner = CreateFrame("GameTooltip", "FeralCalcSpellDescScanner", UIParent, "GameTooltipTemplate")
            spellDescScanner:SetOwner(UIParent, "ANCHOR_NONE")
        end
        if spellDescScanner.SetSpellByID then
            spellDescScanner:ClearLines()
            local ok = pcall(spellDescScanner.SetSpellByID, spellDescScanner, spellID)
            if ok then
                local parts = {}
                local numLines = spellDescScanner:NumLines() or 0
                for i = 2, numLines do
                    local fs = _G["FeralCalcSpellDescScannerTextLeft" .. i]
                    local txt = fs and SafeString(fs:GetText())
                    if txt and txt ~= "" then
                        table.insert(parts, txt)
                    end
                end
                if #parts > 0 then
                    return table.concat(parts, " ")
                end
            end
        end
    end
    return nil
end

--- Return base Righteous Fury threat bonus percentages (all-threat %, additional holy-threat %).
function FeralCalc:GetRighteousFuryBasePercents()
    local isForever = self:IsForeverClient()
    local allPct = isForever and 33 or 0
    local holyPct = isForever and 90 or 60

    local known = self.HighestKnownRankByName or {}
    local rfInfo = known["Righteous Fury"]
    local rfID = (rfInfo and rfInfo.spellID) or 25780
    local desc = self:GetSpellDescriptionText(rfID)
    if desc then
        local a = desc:match("all threat generated by%s+(%d+)%%")
        local h = desc:match("[Hh]oly attacks by an additional%s+(%d+)%%")
            or desc:match("[Hh]oly attacks by%s+(%d+)%%")
        if a then
            allPct = tonumber(a) or allPct
        elseif h then
            allPct = 0
        end
        if h then
            holyPct = tonumber(h) or holyPct
        end
    end

    return allPct, holyPct
end

--- Compute Righteous Fury (all-threat, holy-threat) multipliers for a given Improved RF rank (0..3).
function FeralCalc:GetRighteousFuryMultipliersForRank(impRank, allPct, holyPct)
    if allPct == nil or holyPct == nil then
        allPct, holyPct = self:GetRighteousFuryBasePercents()
    end
    local rank = math.max(0, math.min(3, math.floor((impRank or 0) + 0.5)))
    local impMod = 1 + (rank / 6)
    local rfAllMult = 1 + (allPct / 100)
    local rfHolyMult = rfAllMult + ((holyPct / 100) * impMod)
    return rfAllMult, rfHolyMult
end

function FeralCalc:GetRighteousFuryMultipliers(talents)
    if not self:HasPlayerAura(25780, "Righteous Fury") then
        return 1.00, 1.00
    end
    return self:GetRighteousFuryMultipliersForRank(talents and talents.impRighteousFury or 0)
end

local enchantScanner
local KNOWN_WEAPON_ENCHANTS = {
    ["803"]  = { name = "Fiery Weapon",  procDPS = 4.0,  flatDmg = 0, ignoresArmor = true },
    ["1898"] = { name = "Lifestealing",  procDPS = 3.0,  flatDmg = 0, ignoresArmor = true },
    ["1900"] = { name = "Crusader",      procDPS = 3.57, flatDmg = 0, ignoresArmor = false },
    ["249"]  = { name = "Minor Striking",   procDPS = 0, flatDmg = 1, ignoresArmor = false },
    ["250"]  = { name = "Lesser Striking",  procDPS = 0, flatDmg = 2, ignoresArmor = false },
    ["241"]  = { name = "Striking",         procDPS = 0, flatDmg = 3, ignoresArmor = false },
    ["1897"] = { name = "Greater Striking", procDPS = 0, flatDmg = 4, ignoresArmor = false },
    ["853"]  = { name = "Superior Striking",procDPS = 0, flatDmg = 5, ignoresArmor = false },
    ["943"]  = { name = "Minor Impact",     procDPS = 0, flatDmg = 2, ignoresArmor = false },
    ["1896"] = { name = "Greater Impact",   procDPS = 0, flatDmg = 7, ignoresArmor = false },
}

function FeralCalc:GetWeaponEnchantBonus(itemLink)
    local link = SafeString(itemLink)
    if not link then return nil end

    local enchID = link:match("item:%d+:(%d+)")
    if enchID and KNOWN_WEAPON_ENCHANTS[enchID] then
        local e = KNOWN_WEAPON_ENCHANTS[enchID]
        return { name = e.name, procDPS = e.procDPS, flatDmg = e.flatDmg, ignoresArmor = e.ignoresArmor }
    end

    if type(CreateFrame) == "function" and UIParent then
        if not enchantScanner then
            enchantScanner = CreateFrame("GameTooltip", "FeralCalcEnchantScanner", UIParent, "GameTooltipTemplate")
            enchantScanner:SetOwner(UIParent, "ANCHOR_NONE")
        end
        enchantScanner:ClearLines()
        local ok = pcall(enchantScanner.SetHyperlink, enchantScanner, link)
        if ok then
            local numLines = enchantScanner:NumLines() or 0
            for i = 2, numLines do
                local fs = _G["FeralCalcEnchantScannerTextLeft" .. i]
                local txt = fs and SafeString(fs:GetText())
                if txt and txt ~= "" then
                    local low = txt:lower()
                    if low:find("fiery weapon", 1, true) then
                        return { name = "Fiery Weapon", procDPS = 4.0, flatDmg = 0, ignoresArmor = true }
                    elseif low:find("lifestealing", 1, true) then
                        return { name = "Lifestealing", procDPS = 3.0, flatDmg = 0, ignoresArmor = true }
                    elseif low:find("crusader", 1, true) then
                        return { name = "Crusader", procDPS = 3.57, flatDmg = 0, ignoresArmor = false }
                    end
                    local flatStr = txt:match("%+(%d+)%s+[Ww]eapon [Dd]amage")
                        or txt:match("[Ww]eapon [Dd]amage%s*%+(%d+)")
                    if flatStr then
                        local flat = tonumber(flatStr) or 0
                        if flat > 0 then
                            return { name = string.format("+%d Weapon Dmg", flat), procDPS = 0, flatDmg = flat, ignoresArmor = false }
                        end
                    end
                end
            end
        end
    end

    return nil
end

local function MatchRegenPatterns(txt, patterns)
    txt = SafeString(txt)
    if not txt or txt == "" then return 0 end
    local low = txt:lower()
    if low:find("^use:") or low:find("chance on hit:") or low:find("for %d+ sec") or low:find("over %d+ sec") then
        return 0
    end
    for _, pat in ipairs(patterns) do
        local val = low:match(pat)
        if val then
            return tonumber(val) or 0
        end
    end
    return 0
end

local HP5_TEXT_PATTERNS = {
    "restores%s+%+?(%d+)%s+health%s+and%s+mana.-5%s*sec",
    "restores%s+%+?(%d+)%s+mana%s+and%s+health.-5%s*sec",
    "restores%s+%+?(%d+)%s+health.-5%s*sec",
    "regenerates?%s+%+?(%d+)%s+health.-5%s*sec",
    "health%s+regeneration%s+by%s+%+?(%d+).-%s*5%s*sec",
    "^%+?(%d+)%s+health%s+and%s+mana.-5%s*sec",
    "^%+?(%d+)%s+mana%s+and%s+health.-5%s*sec",
    "^%+?(%d+)%s+health%s+per%s+5",
    "^%+?(%d+)%s+health%s+every%s+5",
    "^%+(%d+)%s+hp5",
    "equip:.-%+(%d+)%s+hp5",
}

local MP5_TEXT_PATTERNS = {
    "restores%s+%+?(%d+)%s+health%s+and%s+mana.-5%s*sec",
    "restores%s+%+?(%d+)%s+mana%s+and%s+health.-5%s*sec",
    "restores%s+%+?(%d+)%s+mana.-5%s*sec",
    "^%+?(%d+)%s+mana%s+and%s+health.-5%s*sec",
    "^%+?(%d+)%s+health%s+and%s+mana.-5%s*sec",
    "^%+?(%d+)%s+mana%s+per%s+5",
    "^%+?(%d+)%s+mana%s+every%s+5",
    "^%+(%d+)%s+mp5",
    "equip:.-%+(%d+)%s+mp5",
}

function FeralCalc:ParseHP5FromText(txt)
    return MatchRegenPatterns(txt, HP5_TEXT_PATTERNS)
end

function FeralCalc:ParseMP5FromText(txt)
    return MatchRegenPatterns(txt, MP5_TEXT_PATTERNS)
end

local hp5Scanner
function FeralCalc:GetGearHP5()
    if type(GetInventoryItemLink) ~= "function" then
        return 0, {}
    end

    local slotLinks = {}
    for slot = 1, 18 do
        local okLink, link = pcall(GetInventoryItemLink, "player", slot)
        slotLinks[slot] = (okLink and SafeString(link)) or ""
    end

    local cacheKey = table.concat(slotLinks, "|")
    if self.hp5CacheKey == cacheKey then
        return self.cachedGearHP5 or 0, self.cachedGearHP5Sources or {}
    end

    if not hp5Scanner and type(CreateFrame) == "function" and UIParent then
        hp5Scanner = CreateFrame("GameTooltip", "FeralCalcHP5Scanner", UIParent, "GameTooltipTemplate")
        hp5Scanner:SetOwner(UIParent, "ANCHOR_NONE")
    end

    local getItemStats = (C_Item and type(C_Item.GetItemStats) == "function" and C_Item.GetItemStats)
        or (type(GetItemStats) == "function" and GetItemStats)

    local totalHP5 = 0
    local sources = {}
    local seenSetLines = {}

    for slot = 1, 18 do
        local link = slotLinks[slot]
        if link ~= "" then
            local apiHP5 = 0
            if getItemStats then
                local okStats, itemStats = pcall(getItemStats, link)
                if okStats and type(itemStats) == "table" then
                    apiHP5 = SafeNumber(tonumber(itemStats["ITEM_MOD_HEALTH_REGEN_SHORT"]), 0)
                end
            end

            local parsedHP5 = 0
            if hp5Scanner then
                hp5Scanner:ClearLines()
                local loaded = false
                if hp5Scanner.SetInventoryItem then
                    local okInv, hasItem = pcall(hp5Scanner.SetInventoryItem, hp5Scanner, "player", slot)
                    if okInv and hasItem and (hp5Scanner:NumLines() or 0) > 0 then
                        loaded = true
                    end
                end
                if not loaded and hp5Scanner.SetHyperlink then
                    hp5Scanner:ClearLines()
                    pcall(hp5Scanner.SetHyperlink, hp5Scanner, link)
                end

                local numLines = hp5Scanner:NumLines() or 0
                for i = 2, numLines do
                    local fs = _G["FeralCalcHP5ScannerTextLeft" .. i]
                    local txt = fs and SafeString(fs:GetText())
                    if txt and txt ~= "" then
                        if txt:match("^%(%d+%)%s*[Ss]et:") or txt:match("^[Ss]et:") then
                            local r, g = 1, 1
                            if fs.GetTextColor then
                                local okC, cr, cg = pcall(fs.GetTextColor, fs)
                                if okC and cr and cg then
                                    r, g = cr, cg
                                end
                            end
                            if g > 0.7 and r < 0.4 and not seenSetLines[txt] then
                                seenSetLines[txt] = true
                                local setHP5 = self:ParseHP5FromText(txt)
                                if setHP5 > 0 then
                                    totalHP5 = totalHP5 + setHP5
                                    table.insert(sources, { name = "Set Bonus", hp5 = setHP5 })
                                end
                            end
                        else
                            local val = self:ParseHP5FromText(txt)
                            if val > 0 then
                                parsedHP5 = parsedHP5 + val
                            end
                        end
                    end
                end
            end

            local slotHP5 = math.max(apiHP5, parsedHP5)
            if slotHP5 > 0 then
                totalHP5 = totalHP5 + slotHP5
                local itemName = link:match("%[(.-)%]") or ("Slot " .. slot)
                table.insert(sources, { name = itemName, hp5 = slotHP5 })
            end
        end
    end

    self.hp5CacheKey = cacheKey
    self.cachedGearHP5 = totalHP5
    self.cachedGearHP5Sources = sources
    return totalHP5, sources
end

local buffHp5Scanner
function FeralCalc:GetBuffHP5()
    local activeBuffs = {}
    local buffKeys = {}

    if C_UnitAuras and type(C_UnitAuras.GetAuraDataByIndex) == "function" then
        for i = 1, 40 do
            local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, "player", i, "HELPFUL")
            if not ok or aura == nil then break end
            local aID = SafeNumber(aura.spellId, 0)
            local aName = SafeString(aura.name)
            table.insert(activeBuffs, { index = i, name = aName, spellId = aID })
            table.insert(buffKeys, tostring(aID) .. ":" .. tostring(aName or ""))
        end
    elseif type(UnitBuff) == "function" then
        for i = 1, 40 do
            local ok, name, _, _, _, _, _, _, _, _, sID = pcall(UnitBuff, "player", i)
            if not ok or name == nil then break end
            local uName = SafeString(name)
            local uID = SafeNumber(sID, 0)
            table.insert(activeBuffs, { index = i, name = uName, spellId = uID })
            table.insert(buffKeys, tostring(uID) .. ":" .. tostring(uName or ""))
        end
    end

    local cacheKey = table.concat(buffKeys, "|")
    if self.buffHp5CacheKey == cacheKey then
        return self.cachedBuffHP5 or 0, self.cachedBuffHP5Sources or {}
    end

    if not buffHp5Scanner and type(CreateFrame) == "function" and UIParent then
        buffHp5Scanner = CreateFrame("GameTooltip", "FeralCalcBuffHP5Scanner", UIParent, "GameTooltipTemplate")
        buffHp5Scanner:SetOwner(UIParent, "ANCHOR_NONE")
    end

    local buffHP5 = 0
    local sources = {}

    for _, b in ipairs(activeBuffs) do
        local val = 0
        if buffHp5Scanner then
            buffHp5Scanner:ClearLines()
            local loaded = false
            if buffHp5Scanner.SetUnitBuff then
                local okB = pcall(buffHp5Scanner.SetUnitBuff, buffHp5Scanner, "player", b.index)
                if okB and (buffHp5Scanner:NumLines() or 0) > 0 then
                    loaded = true
                end
            end
            if not loaded and buffHp5Scanner.SetUnitAura then
                buffHp5Scanner:ClearLines()
                local okA = pcall(buffHp5Scanner.SetUnitAura, buffHp5Scanner, "player", b.index, "HELPFUL")
                if okA and (buffHp5Scanner:NumLines() or 0) > 0 then
                    loaded = true
                end
            end
            if loaded then
                local numLines = buffHp5Scanner:NumLines() or 0
                for lineIdx = 2, numLines do
                    local fs = _G["FeralCalcBuffHP5ScannerTextLeft" .. lineIdx]
                    local txt = fs and SafeString(fs:GetText())
                    if txt and txt ~= "" then
                        local parsed = self:ParseHP5FromText(txt)
                        if parsed > 0 then
                            val = val + parsed
                        end
                    end
                end
            end
        end

        if val == 0 and (b.spellId or 0) > 0 then
            local desc = self:GetSpellDescriptionText(b.spellId)
            if desc and desc ~= "" then
                val = self:ParseHP5FromText(desc)
            end
        end

        if val > 0 then
            buffHP5 = buffHP5 + val
            table.insert(sources, { name = (b.name or "Buff") .. " (Buff)", hp5 = val })
        end
    end

    self.buffHp5CacheKey = cacheKey
    self.cachedBuffHP5 = buffHP5
    self.cachedBuffHP5Sources = sources
    return buffHP5, sources
end

function FeralCalc:GetCurrentForm()
    local classFile = self:GetPlayerClass()
    local formIndex = 0
    if type(GetShapeshiftForm) == "function" then
        local ok, idx = pcall(GetShapeshiftForm)
        if ok then formIndex = SafeNumber(idx, 0) end
    end

    local icon, active, castable, spellID
    if formIndex > 0 and type(GetShapeshiftFormInfo) == "function" then
        local ok, ic, act, cast, sID = pcall(GetShapeshiftFormInfo, formIndex)
        if ok then icon, active, castable, spellID = ic, act, cast, sID end
    end
    local spellName = self:GetSpellNameByID(spellID)
    local iconStr = tostring(SafeString(icon) or ""):lower()
    local nameStr = tostring(SafeString(spellName) or ""):lower()

    -- 1. WARRIOR STANCES
    if classFile == "WARRIOR" then
        if spellID == 71 or nameStr:find("defensive", 1, true) or formIndex == 2 then
            return "DEFENSIVE_STANCE", "Defensive Stance (-10%)", 0, formIndex, spellID, 0.90
        elseif spellID == 2457 or nameStr:find("battle", 1, true) or formIndex == 1 then
            return "BATTLE_STANCE", "Battle Stance", 0, formIndex, spellID, 1.00
        elseif spellID == 2458 or nameStr:find("berserker", 1, true) or formIndex == 3 then
            return "BERSERKER_STANCE", "Berserker Stance (+10%)", 0, formIndex, spellID, 1.10
        end
        return "NO_STANCE", "No Stance", 0, 0, nil, 1.00
    end

    -- 2. PALADIN AURAS & RIGHTEOUS FURY
    if classFile == "PALADIN" then
        local hasRF = self:HasPlayerAura(25780, "Righteous Fury")
        local rfSuffix = hasRF and " |cFF00FF00[RF]|r" or ""
        local auraDisplay = spellName or (formIndex > 0 and ("Aura " .. tostring(formIndex)) or "No Aura")
        return hasRF and "PALADIN_RF" or "PALADIN", auraDisplay .. rfSuffix, 0, formIndex, spellID, 1.00
    end

    -- 3. DRUID SHAPESHIFT FORMS
    if formIndex == 0 then
        return "CASTER", (classFile == "DRUID" and "Caster Form" or "Normal"), 0, 0, nil, 1.00
    end

    if spellID == 9634 or nameStr:find("dire bear", 1, true) then
        return "DIRE_BEAR", "Dire Bear Form", self.Constants.BEAR_SPEED, formIndex, spellID, 1.00
    elseif spellID == 5487 or nameStr:find("bear", 1, true) or iconStr:find("bearform", 1, true) then
        return "BEAR", "Bear Form", self.Constants.BEAR_SPEED, formIndex, spellID, 1.00
    elseif spellID == 768 or nameStr:find("cat", 1, true) or iconStr:find("catform", 1, true) then
        return "CAT", "Cat Form", self.Constants.CAT_SPEED, formIndex, spellID, 1.00
    elseif spellID == 1066 or nameStr:find("aquatic", 1, true) or iconStr:find("aquaticform", 1, true) then
        return "AQUATIC", "Aquatic Form", 2.0, formIndex, spellID, 1.00
    elseif spellID == 783 or nameStr:find("travel", 1, true) or iconStr:find("travelform", 1, true) then
        return "TRAVEL", "Travel Form", 2.0, formIndex, spellID, 1.00
    elseif spellID == 24858 or nameStr:find("moonkin", 1, true) or iconStr:find("treant", 1, true) then
        return "MOONKIN", "Moonkin Form", 2.0, formIndex, spellID, 1.00
    end

    if classFile == "DRUID" then
        if formIndex == 1 then
            return "BEAR", "Bear Form", self.Constants.BEAR_SPEED, formIndex, spellID, 1.00
        elseif formIndex == 3 then
            return "CAT", "Cat Form", self.Constants.CAT_SPEED, formIndex, spellID, 1.00
        end
    end

    return "OTHER", spellName or ("Form " .. tostring(formIndex)), 2.0, formIndex, spellID, 1.00
end

-- ============================================================================
-- DYNAMIC TALENT SCANNER (Supports Classic GetTalentInfo & Forever C_Traits)
-- ============================================================================
function FeralCalc:GetTalentStats()
    local talents = {
        savageFury = 0,
        naturalist = 0,
        naturalWeapons = 0,
        feralAggression = 0,
        ferocity = 0,
        improvedShred = 0,
        sharpenedClaws = 0,
        predatoryStrikes = 0,
        thickHide = 0,
        heartOfTheWild = 0,
        survivalOfFittest = 0,
        oneHandSpec = 0,
        impHeroicStrike = 0,
        impThunderClap = 0,
        impSoR = 0,
        precision = 0,
        naturesGuidance = 0,
        surefooted = 0,
        elementalPrecision = 0,
        arcaneFocus = 0,
        suppression = 0,
        shadowFocus = 0,
        balanceOfPower = 0,
        intimidation = 0,
        bestialDiscipline = 0,
        impVoidwalker = 0,
        impFirebolt = 0,
        impLashOfPain = 0,
        impLifeTap = 0,
        meditation = 0,
        reflection = 0,
        spiritualGuidance = 0,
        spiritualHealing = 0,
        holySpec = 0,
        healingLight = 0,
        illumination = 0,
        holyPower = 0,
        giftOfNature = 0,
        purification = 0,
        tidalMastery = 0,
        discovered = {},
        tabPoints = {},
        tabNames = {},
    }

    local function RecordTalent(tab, index, name, rank, maxRank, spellID, entryID)
        name = SafeString(name)
        if not name then return end
        rank = SafeNumber(rank, 0)
        maxRank = SafeNumber(maxRank, 0)
        if tab and rank > 0 then
            talents.tabPoints[tab] = (talents.tabPoints[tab] or 0) + rank
        end

        local key = self.TrackedTalentNames[name]
        if not key then
            local lowerName = name:lower()
            for trackedName, trackedKey in pairs(self.TrackedTalentNames) do
                if trackedName:lower() == lowerName then
                    key = trackedKey
                    break
                end
            end
        end

        if key then
            talents[key] = math.max(talents[key] or 0, rank)
            table.insert(talents.discovered, {
                tab = tab,
                index = index,
                name = name,
                rank = rank,
                maxRank = maxRank,
                spellID = spellID,
                entryID = entryID,
            })
        elseif rank > 0 then
            table.insert(talents.discovered, {
                tab = tab,
                index = index,
                name = name,
                rank = rank,
                maxRank = maxRank,
                spellID = spellID,
                entryID = entryID,
            })
        end
    end

    pcall(function()
        if type(GetNumTalentTabs) == "function" and type(GetTalentInfo) == "function" then
            local numTabs = SafeNumber(GetNumTalentTabs(), 0)
            for tab = 1, numTabs do
                local tabApiPts = 0
                if type(GetTalentTabInfo) == "function" then
                    local okTab, a, b, c, d, e = pcall(GetTalentTabInfo, tab)
                    if okTab then
                        local tabName = SafeString(a) or SafeString(b)
                        if tabName then
                            talents.tabNames[tab] = tabName
                        end
                        tabApiPts = (type(a) == "string" and SafeNumber(c, 0)) or (type(b) == "string" and SafeNumber(e, 0)) or 0
                    end
                end
                local numTalents = type(GetNumTalents) == "function" and SafeNumber(GetNumTalents(tab), 0) or 0
                for index = 1, numTalents do
                    local name, _, _, _, rank, maxRank = GetTalentInfo(tab, index)
                    RecordTalent(tab, index, name, rank, maxRank)
                end
                if tabApiPts > (talents.tabPoints[tab] or 0) then
                    talents.tabPoints[tab] = tabApiPts
                end
            end
        end

        if #talents.discovered == 0 and C_Traits and type(C_Traits.GetNodeInfo) == "function" then
            local configID = nil
            if C_ClassTalents and type(C_ClassTalents.GetActiveConfigID) == "function" then
                local ok, cid = pcall(C_ClassTalents.GetActiveConfigID)
                if ok and SafeNumber(cid, 0) > 0 then configID = cid end
            end
            if not configID and PlayerSpellsFrame and PlayerSpellsFrame.TalentsFrame and type(PlayerSpellsFrame.TalentsFrame.GetConfigID) == "function" then
                local ok, cid = pcall(PlayerSpellsFrame.TalentsFrame.GetConfigID, PlayerSpellsFrame.TalentsFrame)
                if ok and SafeNumber(cid, 0) > 0 then configID = cid end
            end
            if not configID and type(C_Traits.GetConfigIDBySystemID) == "function" then
                local ok, cid = pcall(C_Traits.GetConfigIDBySystemID, 1)
                if ok and SafeNumber(cid, 0) > 0 then configID = cid end
            end

            if configID and type(C_Traits.GetConfigInfo) == "function" and type(C_Traits.GetTreeNodes) == "function" then
                local okCfg, cfgInfo = pcall(C_Traits.GetConfigInfo, configID)
                local treeIDs = (okCfg and type(cfgInfo) == "table" and type(cfgInfo.treeIDs) == "table") and cfgInfo.treeIDs or {}
                for treeIdx, treeID in ipairs(treeIDs) do
                    if type(C_Traits.GetTreeInfo) == "function" then
                        local okTree, treeInfo = pcall(C_Traits.GetTreeInfo, configID, treeID)
                        if okTree and type(treeInfo) == "table" and SafeString(treeInfo.name) then
                            talents.tabNames[treeIdx] = SafeString(treeInfo.name)
                        end
                    end
                    local okNodes, nodeIDs = pcall(C_Traits.GetTreeNodes, treeID)
                    if okNodes and type(nodeIDs) == "table" then
                        for _, nodeID in ipairs(nodeIDs) do
                            local okNode, nodeInfo = pcall(C_Traits.GetNodeInfo, configID, nodeID)
                            if okNode and type(nodeInfo) == "table" then
                                local rank = SafeNumber(nodeInfo.activeRank or nodeInfo.ranksPurchased, 0)
                                local maxRank = SafeNumber(nodeInfo.maxRanks, 0)
                                local tabKey = treeIdx
                                if SafeNumber(nodeInfo.subTreeID, 0) > 0 then
                                    tabKey = "sub_" .. tostring(nodeInfo.subTreeID)
                                    if not talents.tabNames[tabKey] and type(C_Traits.GetSubTreeInfo) == "function" then
                                        local okSub, subInfo = pcall(C_Traits.GetSubTreeInfo, configID, nodeInfo.subTreeID)
                                        if okSub and type(subInfo) == "table" and SafeString(subInfo.name) then
                                            talents.tabNames[tabKey] = SafeString(subInfo.name)
                                        end
                                    end
                                end
                                local entryID = (type(nodeInfo.activeEntry) == "table" and nodeInfo.activeEntry.entryID)
                                    or (type(nodeInfo.entryIDs) == "table" and nodeInfo.entryIDs[1])
                                if entryID and maxRank > 0 and type(C_Traits.GetEntryInfo) == "function" and type(C_Traits.GetDefinitionInfo) == "function" then
                                    local okEntry, entryInfo = pcall(C_Traits.GetEntryInfo, configID, entryID)
                                    if okEntry and type(entryInfo) == "table" and entryInfo.definitionID then
                                        local okDef, defInfo = pcall(C_Traits.GetDefinitionInfo, entryInfo.definitionID)
                                        if okDef and type(defInfo) == "table" then
                                            local name = SafeString(defInfo.overrideName) or self:GetSpellNameByID(defInfo.spellID)
                                            RecordTalent(tabKey, nodeID, name, rank, maxRank, defInfo.spellID, entryID)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end)

    local natRank = math.max(talents.naturalist or 0, talents.naturalWeapons or 0, talents.oneHandSpec or 0)
    talents.effectiveNaturalistRank = natRank
    talents.savageFuryMod = 1 + (0.10 * (talents.savageFury or 0))
    talents.naturalistMod = 1 + (0.02 * natRank)
    talents.feralAggressionMod = 1 + (0.03 * (talents.feralAggression or 0))

    return talents
end

-- ============================================================================
-- TANK SPEC DETECTOR (Enhancement Shaman, Prot Pally, Prot Warrior, Feral Druid)
-- ============================================================================
local TANK_TREE_CONFIG = {
    SHAMAN  = { keyword = "enhancement", fallbackTab = 2 },
    PALADIN = { keyword = "protection",  fallbackTab = 2 },
    WARRIOR = { keyword = "protection",  fallbackTab = 3 },
    DRUID   = { keyword = "feral",       fallbackTab = 2 },
}

local TANK_TALENT_SIGNATURES = {
    DRUID = {
        ["Ferocity"] = true, ["Feral Aggression"] = true, ["Feral Instinct"] = true,
        ["Brutal Impact"] = true, ["Thick Hide"] = true, ["Feral Swiftness"] = true,
        ["Feral Charge"] = true, ["Sharpened Claws"] = true, ["Shredding Attacks"] = true,
        ["Improved Shred"] = true, ["Predatory Strikes"] = true, ["Primal Fury"] = true,
        ["Savage Fury"] = true, ["Faerie Fire (Feral)"] = true, ["Heart of the Wild"] = true,
        ["Leader of the Pack"] = true, ["Survival of the Fittest"] = true, ["Mangle"] = true,
    },
    WARRIOR = {
        ["Shield Specialization"] = true, ["Anticipation"] = true, ["Improved Bloodrage"] = true,
        ["Toughness"] = true, ["Iron Will"] = true, ["Last Stand"] = true,
        ["Improved Shield Block"] = true, ["Improved Revenge"] = true, ["Defiance"] = true,
        ["Improved Sunder Armor"] = true, ["Improved Disarm"] = true, ["Improved Taunt"] = true,
        ["Improved Shield Wall"] = true, ["Concussion Blow"] = true, ["Improved Shield Bash"] = true,
        ["One-Handed Weapon Specialization"] = true, ["Shield Slam"] = true, ["Devastate"] = true,
    },
    PALADIN = {
        ["Improved Devotion Aura"] = true, ["Redoubt"] = true, ["Precision"] = true,
        ["Guardian's Favor"] = true, ["Toughness"] = true, ["Blessing of Kings"] = true,
        ["Improved Righteous Fury"] = true, ["Shield Specialization"] = true, ["Anticipation"] = true,
        ["Improved Hammer of Justice"] = true, ["Improved Concentration Aura"] = true,
        ["Blessing of Sanctuary"] = true, ["Reckoning"] = true, ["One-Handed Weapon Specialization"] = true,
        ["Holy Shield"] = true, ["Ardent Defender"] = true, ["Avenger's Shield"] = true,
    },
    SHAMAN = {
        ["Ancestral Knowledge"] = true, ["Shield Specialization"] = true, ["Guardian Totems"] = true,
        ["Thundering Strikes"] = true, ["Improved Ghost Wolf"] = true, ["Improved Lightning Shield"] = true,
        ["Enhancing Totems"] = true, ["Two-Handed Axes and Maces"] = true, ["Anticipation"] = true,
        ["Flurry"] = true, ["Toughness"] = true, ["Improved Weapon Totems"] = true,
        ["Elemental Weapons"] = true, ["Parry"] = true, ["Weapon Mastery"] = true,
        ["Stormstrike"] = true, ["Shamanistic Rage"] = true,
    },
}

function FeralCalc:IsTankSpecByTalents(classFile, talents)
    local cfg = classFile and TANK_TREE_CONFIG[classFile]
    if not cfg then
        return false
    end

    -- 1. Check GetPrimaryTalentTree (Cataclysm / MoP / some Forever builds)
    if type(GetPrimaryTalentTree) == "function" then
        local okPrim, primTab = pcall(GetPrimaryTalentTree)
        if okPrim and SafeNumber(primTab, 0) > 0 then
            return primTab == cfg.fallbackTab
        end
    end

    -- 2. Check Specialization API (C_SpecializationInfo or global GetSpecialization)
    local getSpec = (C_SpecializationInfo and type(C_SpecializationInfo.GetSpecialization) == "function" and C_SpecializationInfo.GetSpecialization)
        or (type(GetSpecialization) == "function" and GetSpecialization)
    local getSpecInfo = (C_SpecializationInfo and type(C_SpecializationInfo.GetSpecializationInfo) == "function" and C_SpecializationInfo.GetSpecializationInfo)
        or (type(GetSpecializationInfo) == "function" and GetSpecializationInfo)
    if getSpec and getSpecInfo then
        local okIdx, specIdx = pcall(getSpec)
        if okIdx and SafeNumber(specIdx, 0) > 0 then
            local okInfo, _, specName = pcall(getSpecInfo, specIdx)
            specName = okInfo and SafeString(specName)
            if specName and specName:lower():find(cfg.keyword, 1, true) then
                return true
            end
        end
    end

    talents = talents or self:GetTalentStats()
    local tabPoints = talents and talents.tabPoints or {}
    local tabNames = talents and talents.tabNames or {}

    local maxPoints = 0
    local tabsWithPoints = 0
    for _, pts in pairs(tabPoints) do
        if pts > 0 then
            tabsWithPoints = tabsWithPoints + 1
        end
        if pts > maxPoints then
            maxPoints = pts
        end
    end

    if maxPoints > 0 then
        local targetTab = nil
        for tab, name in pairs(tabNames) do
            if type(name) == "string" and name:lower():find(cfg.keyword, 1, true) then
                targetTab = tab
                break
            end
        end

        -- If multiple tabs exist or tabNames matched the target tree, compare tabPoints directly
        if targetTab ~= nil or tabsWithPoints > 1 or (tabPoints[cfg.fallbackTab] or 0) > 0 then
            targetTab = targetTab or cfg.fallbackTab
            local targetPoints = tabPoints[targetTab] or 0
            return targetPoints > 0 and targetPoints == maxPoints
        end

        -- Fallback: C_Traits merged all trees into a single treeID (only 1 tab has points)
        -- Estimate points in the target tree using discovered talent names.
        local sigs = TANK_TALENT_SIGNATURES[classFile]
        if sigs and type(talents.discovered) == "table" then
            local tankPts = 0
            local totalPts = 0
            for _, t in ipairs(talents.discovered) do
                local r = SafeNumber(t.rank, 0)
                if r > 0 then
                    totalPts = totalPts + r
                    if sigs[t.name] then
                        tankPts = tankPts + r
                    end
                end
            end
            if totalPts > 0 and tankPts > (totalPts / 2) then
                return true
            end
        end
    end

    return false
end

-- ============================================================================
-- SAFE DEFENSE SKILL READER (Supports Classic UnitDefense & Forever 16001)
-- ============================================================================
local defenseGearScanner
local defenseTalentScanner

function FeralCalc:ParseDefenseFromText(txt)
    txt = SafeString(txt)
    if not txt or txt == "" then return 0, 0 end
    local clean = txt:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):match("^%s*(.-)%s*$") or ""
    if clean == "" then return 0, 0 end
    local low = clean:lower()

    if low:find("^use:") or low:find("chance on hit") or low:find("chance on being hit")
        or low:find("when struck") or low:find("for %d+ sec") or low:find("over %d+ sec") then
        return 0, 0
    end

    local ratingStr = low:match("defense rating by (%d+)")
        or low:match("%+(%d+)%s+defense rating")
        or low:match("defense rating%s*%+(%d+)")
    if ratingStr then
        return 0, tonumber(ratingStr) or 0
    end

    if not low:find("rating", 1, true) then
        local flatStr = low:match("increased defense %+([%d%.]+)")
            or low:match("defense skill by ([%d%.]+)")
            or low:match("increases?%s+your%s+defense%s+by%s+([%d%.]+)")
            or low:match("increases?%s+defense%s+by%s+([%d%.]+)")
            or low:match("%+([%d%.]+)%s+defense%s+skill")
            or low:match("%+([%d%.]+)%s+defense%f[%A]")
            or low:match("defense%s+skill%s*%+([%d%.]+)")
            or low:match("defense%s*%+([%d%.]+)")
        if flatStr then
            return tonumber(flatStr) or 0, 0
        end
    end

    return 0, 0
end

function FeralCalc:GetGearDefense()
    if type(GetInventoryItemLink) ~= "function" then
        return 0, 0
    end

    local slotLinks = {}
    for slot = 1, 18 do
        local okLink, link = pcall(GetInventoryItemLink, "player", slot)
        slotLinks[slot] = (okLink and SafeString(link)) or ""
    end

    local cacheKey = table.concat(slotLinks, "|")
    if self.defGearCacheKey == cacheKey then
        return self.cachedGearFlatDef or 0, self.cachedGearRatingDef or 0
    end

    if not defenseGearScanner and type(CreateFrame) == "function" and UIParent then
        defenseGearScanner = CreateFrame("GameTooltip", "FeralCalcDefenseScanner", UIParent, "GameTooltipTemplate")
        defenseGearScanner:SetOwner(UIParent, "ANCHOR_NONE")
    end

    local getItemStats = (C_Item and type(C_Item.GetItemStats) == "function" and C_Item.GetItemStats)
        or (type(GetItemStats) == "function" and GetItemStats)

    local totalFlat = 0
    local totalRating = 0
    local seenSetLines = {}

    for slot = 1, 18 do
        local link = slotLinks[slot]
        if link ~= "" then
            local slotFlat = 0
            local slotRating = 0

            if defenseGearScanner then
                defenseGearScanner:ClearLines()
                local loaded = false
                if defenseGearScanner.SetInventoryItem then
                    local okInv, hasItem = pcall(defenseGearScanner.SetInventoryItem, defenseGearScanner, "player", slot)
                    if okInv and hasItem and (defenseGearScanner:NumLines() or 0) > 0 then
                        loaded = true
                    end
                end
                if not loaded and defenseGearScanner.SetHyperlink then
                    defenseGearScanner:ClearLines()
                    pcall(defenseGearScanner.SetHyperlink, defenseGearScanner, link)
                end

                local numLines = defenseGearScanner:NumLines() or 0
                for i = 2, numLines do
                    local fs = _G["FeralCalcDefenseScannerTextLeft" .. i]
                    local txt = fs and SafeString(fs:GetText())
                    if txt and txt ~= "" then
                        local isSetLine = txt:match("^%(%d+%)%s*[Ss]et:") or txt:match("^[Ss]et:")
                        local isSocketBonus = txt:match("^[Ss]ocket [Bb]onus:")
                        if isSetLine or isSocketBonus then
                            local r, g = 1, 1
                            if fs.GetTextColor then
                                local okC, cr, cg = pcall(fs.GetTextColor, fs)
                                if okC and cr and cg then
                                    r, g = cr, cg
                                end
                            end
                            if g > 0.7 and r < 0.4 then
                                local fVal, rVal = self:ParseDefenseFromText(txt)
                                if isSetLine then
                                    if not seenSetLines[txt] then
                                        seenSetLines[txt] = true
                                        totalFlat = totalFlat + fVal
                                        totalRating = totalRating + rVal
                                    end
                                else
                                    slotFlat = slotFlat + fVal
                                    slotRating = slotRating + rVal
                                end
                            end
                        else
                            local fVal, rVal = self:ParseDefenseFromText(txt)
                            slotFlat = slotFlat + fVal
                            slotRating = slotRating + rVal
                        end
                    end
                end
            end

            if slotFlat == 0 and slotRating == 0 and getItemStats then
                local okStats, itemStats = pcall(getItemStats, link)
                if okStats and type(itemStats) == "table" then
                    local rawStat = SafeNumber(tonumber(itemStats["ITEM_MOD_DEFENSE_SKILL_RATING_SHORT"]), 0)
                    if rawStat > 0 then
                        if self:UsesCombatRatings() then
                            slotRating = slotRating + rawStat
                        else
                            slotFlat = slotFlat + rawStat
                        end
                    end
                end
            end

            totalFlat = totalFlat + slotFlat
            totalRating = totalRating + slotRating
        end
    end

    self.defGearCacheKey = cacheKey
    self.cachedGearFlatDef = totalFlat
    self.cachedGearRatingDef = totalRating
    return totalFlat, totalRating
end

function FeralCalc:GetTalentDefenseBonus(talents, classFile)
    talents = talents or self:GetTalentStats()
    classFile = classFile or select(1, self:GetPlayerClass())

    local keyParts = { tostring(classFile or "") }
    local discovered = (talents and talents.discovered) or {}
    for _, t in ipairs(discovered) do
        local r = SafeNumber(t.rank, 0)
        if r > 0 and SafeString(t.name) then
            table.insert(keyParts, t.name .. ":" .. tostring(r))
        end
    end
    local cacheKey = table.concat(keyParts, "|") .. "|ant:" .. tostring((talents and talents.anticipation) or 0)
    if self.defTalentCacheKey == cacheKey then
        return self.cachedTalentDef or 0
    end

    if not defenseTalentScanner and type(CreateFrame) == "function" and UIParent then
        defenseTalentScanner = CreateFrame("GameTooltip", "FeralCalcTalentDefScanner", UIParent, "GameTooltipTemplate")
        defenseTalentScanner:SetOwner(UIParent, "ANCHOR_NONE")
    end

    local totalTalentDef = 0
    local handledAnticipation = false

    for _, t in ipairs(discovered) do
        local rank = SafeNumber(t.rank, 0)
        local tName = SafeString(t.name)
        if rank > 0 and tName then
            local desc = nil
            if defenseTalentScanner then
                local loaded = false
                if t.entryID and defenseTalentScanner.SetTraitEntry then
                    defenseTalentScanner:ClearLines()
                    local okT = pcall(defenseTalentScanner.SetTraitEntry, defenseTalentScanner, t.entryID, rank)
                    if okT and (defenseTalentScanner:NumLines() or 0) > 0 then
                        loaded = true
                    end
                elseif type(t.tab) == "number" and type(t.index) == "number" and defenseTalentScanner.SetTalent then
                    defenseTalentScanner:ClearLines()
                    local okT = pcall(defenseTalentScanner.SetTalent, defenseTalentScanner, t.tab, t.index)
                    if okT and (defenseTalentScanner:NumLines() or 0) > 0 then
                        loaded = true
                    end
                end
                if loaded then
                    local parts = {}
                    local numLines = defenseTalentScanner:NumLines() or 0
                    for i = 2, numLines do
                        local fs = _G["FeralCalcTalentDefScannerTextLeft" .. i]
                        local txt = fs and SafeString(fs:GetText())
                        if txt and txt ~= "" then
                            table.insert(parts, txt)
                        end
                    end
                    if #parts > 0 then
                        desc = table.concat(parts, " ")
                    end
                end
            end

            if (not desc or desc == "") and t.spellID then
                desc = self:GetSpellDescriptionText(t.spellID)
            end

            local parsed = 0
            local lowDesc = ""
            if desc and desc ~= "" then
                local cleanDesc = desc:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
                local nextIdx = cleanDesc:lower():find("next rank", 1, true)
                if nextIdx then
                    cleanDesc = cleanDesc:sub(1, nextIdx - 1)
                end
                lowDesc = cleanDesc:lower()
                if not lowDesc:find("defense rating", 1, true) then
                    local valStr, pctSign = lowDesc:match("increases?%s+your%s+defense%s+skill%s+by%s+(%d+)(%%?)")
                    if not valStr then valStr, pctSign = lowDesc:match("increases?%s+defense%s+skill%s+by%s+(%d+)(%%?)") end
                    if not valStr then valStr, pctSign = lowDesc:match("defense%s+skill%s+by%s+(%d+)(%%?)") end
                    if not valStr then valStr, pctSign = lowDesc:match("increases?%s+your%s+defense%s+by%s+(%d+)(%%?)") end
                    if not valStr then valStr, pctSign = lowDesc:match("increases?%s+defense%s+by%s+(%d+)(%%?)") end
                    if valStr and pctSign ~= "%" then
                        parsed = tonumber(valStr) or 0
                    end
                end
            end

            if parsed > 0 then
                totalTalentDef = totalTalentDef + parsed
                if tName:lower() == "anticipation" then
                    handledAnticipation = true
                end
            elseif tName:lower() == "anticipation" then
                handledAnticipation = true
                if not lowDesc:find("dodge", 1, true) then
                    if classFile == "WARRIOR" or classFile == "PALADIN" then
                        totalTalentDef = totalTalentDef + (rank * (self:IsForeverClient() and 4 or 2))
                    elseif classFile == "SHAMAN" then
                        totalTalentDef = totalTalentDef + (rank * 2)
                    end
                end
            end
        end
    end

    if not handledAnticipation and (talents and (talents.anticipation or 0) > 0) then
        if classFile == "WARRIOR" or classFile == "PALADIN" then
            totalTalentDef = totalTalentDef + (talents.anticipation * (self:IsForeverClient() and 4 or 2))
        end
    end

    self.defTalentCacheKey = cacheKey
    self.cachedTalentDef = totalTalentDef
    return totalTalentDef
end

function FeralCalc:GetPlayerDefense(talents, classFile)
    local playerLevel = (type(UnitLevel) == "function" and SafeNumber(UnitLevel("player"), 60)) or 60
    if playerLevel <= 0 then playerLevel = 60 end
    local defaultBase = playerLevel * 5
    local usesRatings = self:UsesCombatRatings()

    local apiBase, apiMod = nil, nil
    if type(UnitDefense) == "function" then
        local ok, bDef, aDef = pcall(UnitDefense, "player")
        if ok and SafeNumber(bDef, 0) > 0 then
            apiBase = SafeNumber(bDef, defaultBase)
            apiMod = SafeNumber(aDef, 0)
        end
    end

    local skillBase, skillMod = nil, nil
    if not apiBase and type(GetNumSkillLines) == "function" and type(GetSkillLineInfo) == "function" then
        local ok, numSkills = pcall(GetNumSkillLines)
        if ok and SafeNumber(numSkills, 0) > 0 then
            local defLocale = SafeString(DEFENSE) or "Defense"
            for i = 1, numSkills do
                local okLine, sName, isHeader, _, sRank, _, sMod = pcall(GetSkillLineInfo, i)
                if okLine and not isHeader and SafeString(sName) and (sName == defLocale or sName == "Defense") then
                    skillBase = SafeNumber(sRank, defaultBase)
                    skillMod = SafeNumber(sMod, 0)
                    break
                end
            end
        end
    end

    if not usesRatings and (apiBase or skillBase) then
        local src = apiBase and "UnitDefense" or "SkillLine"
        return (apiBase or skillBase), (apiMod or skillMod or 0), {
            source = src,
            ratingDef = 0,
            gearFlatDef = 0,
            talentDef = 0,
        }
    end

    local baseDef = apiBase or skillBase or defaultBase
    local apiBonus = apiMod or skillMod or 0

    local ratingFromAPI = 0
    if type(GetCombatRatingBonus) == "function" then
        local ok, bonus = pcall(GetCombatRatingBonus, CR_DEFENSE_SKILL or 2)
        if ok and SafeNumber(bonus, 0) > 0 then
            ratingFromAPI = SafeNumber(bonus, 0)
        end
    end

    local gearFlatDef, gearRawRating = self:GetGearDefense()
    local ratingFromGear = 0
    if gearRawRating > 0 then
        ratingFromGear = usesRatings
            and self:ConvertCombatRatingToBonus(CR_DEFENSE_SKILL or 2, gearRawRating, playerLevel)
            or gearRawRating
    end

    local effectiveRatingDef = math.max(ratingFromAPI, ratingFromGear)
    local talentDef = self:GetTalentDefenseBonus(talents, classFile)
    local compositeBonus = effectiveRatingDef + gearFlatDef + talentDef

    local apiFromPct = 0
    if type(GetDodgeBlockParryChanceFromDefense) == "function" then
        local ok, pct = pcall(GetDodgeBlockParryChanceFromDefense)
        if ok and SafeNumber(pct, 0) > 0 then
            apiFromPct = SafeNumber(pct, 0) / 0.04
        end
    end

    local finalBonus = math.max(apiBonus, compositeBonus, apiFromPct)
    local source = "Composite"
    if apiBonus >= compositeBonus and apiBonus >= apiFromPct and apiBonus > 0 then
        source = apiBase and "UnitDefense" or "SkillLine"
    elseif apiFromPct > compositeBonus and apiFromPct > apiBonus then
        source = "DefensePctAPI"
    end

    return baseDef, finalBonus, {
        source = source,
        ratingDef = effectiveRatingDef,
        gearFlatDef = gearFlatDef,
        talentDef = talentDef,
    }
end

function FeralCalc:IsForeverClient()
    if type(GetBuildInfo) == "function" then
        local ok, _, _, _, tocVersion = pcall(GetBuildInfo)
        if ok then
            local v = SafeNumber(tocVersion, 0)
            if v >= 16000 and v < 20000 then
                return true
            end
        end
    end
    return false
end

function FeralCalc:UsesCombatRatings()
    if type(GetBuildInfo) == "function" then
        local ok, _, _, _, tocVersion = pcall(GetBuildInfo)
        if ok then
            local v = SafeNumber(tocVersion, 0)
            if v >= 16000 then
                return true
            end
        end
    end
    return false
end

local RATING_PER_UNIT_60 = {
    [CR_DEFENSE_SKILL or 2] = 1.5,
    [CR_DODGE or 3] = 12.0,
    [CR_PARRY or 4] = 20.0,
    [CR_BLOCK or 5] = 5.0,
    [CR_HIT_MELEE or 6] = 10.0,
    [CR_HIT_RANGED or 7] = 10.0,
    [CR_HIT_SPELL or 8] = 8.0,
    [CR_CRIT_MELEE or 9] = 14.0,
    [CR_CRIT_RANGED or 10] = 14.0,
    [CR_CRIT_SPELL or 11] = 14.0,
}

--- Convert a raw combat rating value into a percentage bonus (or Defense skill).
function FeralCalc:ConvertCombatRatingToBonus(crIndex, ratingVal, playerLevel)
    if type(ratingVal) ~= "number" or ratingVal == 0 then
        return 0
    end

    local sign = (ratingVal < 0) and -1 or 1
    local absVal = math.abs(ratingVal)

    if type(GetCombatRatingBonusForCombatRatingValue) == "function" and crIndex then
        local ok, bonus = pcall(GetCombatRatingBonusForCombatRatingValue, crIndex, absVal)
        if ok and type(bonus) == "number" and bonus > 0 then
            return sign * bonus
        end
    end

    if type(GetCombatRating) == "function" and type(GetCombatRatingBonus) == "function" and crIndex then
        local okR, curRating = pcall(GetCombatRating, crIndex)
        local okB, curBonus = pcall(GetCombatRatingBonus, crIndex)
        if okR and okB and type(curRating) == "number" and type(curBonus) == "number"
            and curRating > 0 and curBonus > 0 then
            return ratingVal * (curBonus / curRating)
        end
    end

    local base60 = crIndex and RATING_PER_UNIT_60[crIndex]
    if not base60 then
        return ratingVal
    end

    local lvl = tonumber(playerLevel)
    if not lvl or lvl <= 0 then
        lvl = (type(UnitLevel) == "function" and SafeNumber(UnitLevel("player"), 60)) or 60
        if lvl <= 0 then lvl = 60 end
    end

    local scale
    if lvl <= 10 then
        scale = 2 / 52
    elseif lvl <= 60 then
        scale = (lvl - 8) / 52
    elseif lvl <= 70 then
        scale = 82 / (262 - 3 * lvl)
    else
        scale = 82 / 52
    end

    return ratingVal / (base60 * scale)
end

-- ============================================================================
-- PALADIN SPELL POWER & IMPROVED RIGHTEOUS FURY THREAT SCALING
-- ============================================================================
function FeralCalc:GetPaladinSpellPowerMetrics(holySpellPower, spellPowerBySchool, mainSpeed, talents)
    holySpellPower = holySpellPower or 0
    spellPowerBySchool = spellPowerBySchool or {}
    talents = talents or {}

    if not self.HighestKnownRankByName or not next(self.HighestKnownRankByName) then
        self:ScanSpellbook()
    end
    local known = self.HighestKnownRankByName or {}
    local generalSP = nil
    for school = 3, 7 do
        local v = spellPowerBySchool[school] or 0
        if generalSP == nil or v < generalSP then
            generalSP = v
        end
    end
    generalSP = generalSP or 0
    local holyOnlySP = math.max(0, holySpellPower - generalSP)

    local hasRF = self:HasPlayerAura(25780, "Righteous Fury")
    local impRFRank = math.max(0, math.min(3, math.floor((talents.impRighteousFury or 0) + 0.5)))
    local rfAllPct, rfHolyPct = self:GetRighteousFuryBasePercents()
    local activeRfAllMult, activeRfHolyMult = self:GetRighteousFuryMultipliers(talents)

    local hasConsec = (known["Consecration"] ~= nil)
    local hasHolyShield = (known["Holy Shield"] ~= nil)
    local hasSoC = (known["Seal of Command"] ~= nil)
    local hasHolyNuke = (known["Exorcism"] ~= nil or known["Holy Shock"] ~= nil or known["Hammer of Wrath"] ~= nil)

    local mhSpeed = (mainSpeed and mainSpeed > 0) and mainSpeed or 2.0
    local sorMod = 1 + 0.03 * (talents.impSoR or 0)
    local sealSpPerHit = 0.10 * sorMod
    local sealSpDPS = sealSpPerHit / mhSpeed
    local judgeSpPerCast = 0.50 * sorMod
    local judgeSpDPS = judgeSpPerCast / 10.0
    local consecSpTotal = 0.33
    local consecSpDPS = hasConsec and (0.33 / 8.0) or 0
    local holyShieldSpPerBlock = 0.05
    local holyShieldSpTotal = 0.20
    local holyShieldSpDPS = hasHolyShield and (0.20 / 10.0) or 0
    -- Holy Shield generates 1.20x base threat per point of damage
    local holyShieldSpBaseTPS = hasHolyShield and ((0.20 * 1.20) / 10.0) or 0

    local spToHolyDPS = sealSpDPS + judgeSpDPS + consecSpDPS + holyShieldSpDPS
    local spToBaseHolyTPS = sealSpDPS + judgeSpDPS + consecSpDPS + holyShieldSpBaseTPS
    local holyDPS = holySpellPower * spToHolyDPS
    local baseHolyTPS = holySpellPower * spToBaseHolyTPS
    local activeHolyTPS = baseHolyTPS * activeRfHolyMult
    local activeRfBonusTPS = math.max(0, activeHolyTPS - baseHolyTPS)

    local rfRanks = {}
    for r = 0, 3 do
        local rAll, rHoly = self:GetRighteousFuryMultipliersForRank(r, rfAllPct, rfHolyPct)
        local tps = baseHolyTPS * rHoly
        local bonusTps = tps - baseHolyTPS
        local tpsPer100 = (100 * spToBaseHolyTPS) * rHoly
        local bonusTpsPer100 = tpsPer100 - (100 * spToBaseHolyTPS)
        rfRanks[r] = {
            rank = r,
            rfAllMult = rAll,
            rfHolyMult = rHoly,
            tps = tps,
            bonusTps = bonusTps,
            tpsPer100 = tpsPer100,
            bonusTpsPer100 = bonusTpsPer100,
        }
    end

    local multPerRank = (rfHolyPct / 100) / 6
    local tpsPerImpRFRank = baseHolyTPS * multPerRank
    local tpsPerImpRFRankPer100 = (100 * spToBaseHolyTPS) * multPerRank

    return {
        holySP = holySpellPower,
        generalSP = generalSP,
        holyOnlySP = holyOnlySP,
        hasRF = hasRF,
        impRFRank = impRFRank,
        rfAllPct = rfAllPct,
        rfHolyPct = rfHolyPct,
        activeRfAllMult = activeRfAllMult,
        activeRfHolyMult = activeRfHolyMult,
        hasConsecration = hasConsec,
        hasHolyShield = hasHolyShield,
        hasSealOfCommand = hasSoC,
        hasHolyNuke = hasHolyNuke,
        mhSpeed = mhSpeed,
        sorMod = sorMod,
        sealSpPerHit = sealSpPerHit,
        sealSpDPS = sealSpDPS,
        judgeSpPerCast = judgeSpPerCast,
        judgeSpDPS = judgeSpDPS,
        consecSpTotal = consecSpTotal,
        consecSpDPS = consecSpDPS,
        holyShieldSpPerBlock = holyShieldSpPerBlock,
        holyShieldSpTotal = holyShieldSpTotal,
        holyShieldSpDPS = holyShieldSpDPS,
        holyShieldSpBaseTPS = holyShieldSpBaseTPS,
        spToHolyDPS = spToHolyDPS,
        spToBaseHolyTPS = spToBaseHolyTPS,
        holyDPS = holyDPS,
        baseHolyTPS = baseHolyTPS,
        activeHolyTPS = activeHolyTPS,
        activeRfBonusTPS = activeRfBonusTPS,
        rfRanks = rfRanks,
        multPerRank = multPerRank,
        tpsPerImpRFRank = tpsPerImpRFRank,
        tpsPerImpRFRankPer100 = tpsPerImpRFRankPer100,
    }
end

-- ============================================================================
-- TANK MITIGATION, AVOIDANCE & OFFENSE STATS ENGINE (Druid / Warrior / Paladin)
-- ============================================================================
function FeralCalc:GetMitigationStats()
    local C = self.Constants
    local isForever = self:IsForeverClient()
    local classFile, className = self:GetPlayerClass()
    local formKey, formName, formSpeed, formIndex, formSpellID, stanceDmgMult = self:GetCurrentForm()
    stanceDmgMult = stanceDmgMult or 1.0
    local talents = self:GetTalentStats()

    local canParry = (classFile ~= "DRUID" and classFile ~= "PRIEST" and classFile ~= "MAGE" and classFile ~= "WARLOCK")
    local canBlock = (classFile == "WARRIOR" or classFile == "PALADIN" or classFile == "SHAMAN")

    -- Weapon Damage
    local lowDmg, hiDmg, offLowDmg, offHiDmg, posBuff, negBuff, percentMod = 0, 0, 0, 0, 0, 0, 1
    if type(UnitDamage) == "function" then
        local ok, l, h, ol, oh, pb, nb, pm = pcall(UnitDamage, "player")
        if ok then lowDmg, hiDmg, offLowDmg, offHiDmg, posBuff, negBuff, percentMod = l, h, ol, oh, pb, nb, pm end
    end
    lowDmg = SafeNumber(lowDmg, 0)
    hiDmg = SafeNumber(hiDmg, 0)
    percentMod = SafeNumber(percentMod, 1)
    if percentMod <= 0 then percentMod = 1 end
    local avgDmg = (lowDmg + hiDmg) / 2

    local mainSpeed, offSpeed = 0, 0
    if type(UnitAttackSpeed) == "function" then
        local ok, spd, offSpd = pcall(UnitAttackSpeed, "player")
        if ok then
            mainSpeed = SafeNumber(spd, 0)
            offSpeed = SafeNumber(offSpd, 0)
        end
    end
    if mainSpeed <= 0 then
        mainSpeed = (formSpeed and formSpeed > 0) and formSpeed or 2.0
    end

    local isDualWield = false
    if classFile ~= "DRUID" and classFile ~= "HUNTER" then
        if type(IsDualWielding) == "function" then
            local ok, dw = pcall(IsDualWielding)
            if ok and dw then isDualWield = true end
        end
        if not isDualWield and offSpeed > 0 then
            isDualWield = true
        end
    end

    -- Attack Power
    local baseAP, posAP, negAP = 0, 0, 0
    if type(UnitAttackPower) == "function" then
        local ok, b, p, n = pcall(UnitAttackPower, "player")
        if ok then baseAP, posAP, negAP = b, p, n end
    end
    local totalAP = SafeNumber(baseAP, 0) + SafeNumber(posAP, 0) + SafeNumber(negAP, 0)

    -- Armor & Physical Damage Reduction
    local baseArmor, effectiveArmor = 0, 0
    if type(UnitArmor) == "function" then
        local ok, bArmor, effArmor = pcall(UnitArmor, "player")
        if ok then
            baseArmor = SafeNumber(bArmor, 0)
            effectiveArmor = SafeNumber(effArmor, 0)
        end
    end

    local playerLevel = (type(UnitLevel) == "function" and SafeNumber(UnitLevel("player"), 60)) or 60
    if playerLevel <= 0 then playerLevel = 60 end
    local bossLevel = playerLevel + 3
    local equalDefense = playerLevel * 5
    local bossDefense = bossLevel * 5

    local armorConstEqual = 400 + 85 * playerLevel
    local armorConstBoss = 400 + 85 * bossLevel
    local armorCapEqual = 3 * armorConstEqual
    local armorCapBoss = 3 * armorConstBoss

    local rawDR60 = effectiveArmor / (effectiveArmor + armorConstEqual)
    local dr60 = math.min(C.ARMOR_CAP_PCT, rawDR60)

    local rawDR63 = effectiveArmor / (effectiveArmor + armorConstBoss)
    local dr63 = math.min(C.ARMOR_CAP_PCT, rawDR63)

    -- Total physical mitigation including Defensive Stance (-10% dmg taken)
    local effectiveDR63 = 1 - ((1 - dr63) * stanceDmgMult)
    local effectiveDR60 = 1 - ((1 - dr60) * stanceDmgMult)

    local capProgress60 = math.min(100, (effectiveArmor / armorCapEqual) * 100)
    local capProgress63 = math.min(100, (effectiveArmor / armorCapBoss) * 100)
    local armorNeeded60 = math.max(0, armorCapEqual - effectiveArmor)
    local armorNeeded63 = math.max(0, armorCapBoss - effectiveArmor)

    -- Defense Skill & Critical Hit Immunity
    local baseDefense, armorDefense, defBreakdown = self:GetPlayerDefense(talents, classFile)
    local exactDefense = baseDefense + armorDefense
    local totalDefense = math.floor(exactDefense + 0.5)

    local bossCritFromDef = 5.0 + (bossDefense - totalDefense) * 0.04
    local talentCritRed = (talents.survivalOfFittest or 0) * 1.0
    local bossCritPct = math.max(0, bossCritFromDef - talentCritRed)
    local critImmuneDef = math.ceil(bossDefense + math.max(0, (5.0 - talentCritRed) / 0.04))
    local defNeededForCrit = math.max(0, critImmuneDef - totalDefense)
    local isCritImmune = (bossCritPct <= 0) or (totalDefense >= critImmuneDef)

    -- Avoidance (Dodge, Parry, Miss) & Block
    local dodgePct = 0
    if type(GetDodgeChance) == "function" then
        local ok, d = pcall(GetDodgeChance)
        if ok then dodgePct = SafeNumber(d, 0) end
    end

    local parryPct = 0
    if canParry and type(GetParryChance) == "function" then
        local ok, p = pcall(GetParryChance)
        if ok then parryPct = SafeNumber(p, 0) end
    end

    local blockPct = 0
    if canBlock and type(GetBlockChance) == "function" then
        local ok, b = pcall(GetBlockChance)
        if ok then blockPct = SafeNumber(b, 0) end
    end

    local blockValue = 0
    if canBlock and type(GetShieldBlock) == "function" then
        local ok, bv = pcall(GetShieldBlock)
        if ok then blockValue = SafeNumber(bv, 0) end
    end

    local bossMissPct = math.max(0, C.BASE_BOSS_MISS + (totalDefense - bossDefense) * 0.04)
    local equalMissPct = math.max(0, C.BASE_BOSS_MISS + (totalDefense - equalDefense) * 0.04)

    -- Pure Avoidance = Miss + Dodge + Parry
    local totalAvoidancePct = bossMissPct + dodgePct + parryPct
    -- Combat Table Coverage = Miss + Dodge + Parry + Block (pushes Crushing Blows off the 102.4% table)
    local combatTablePct = totalAvoidancePct + blockPct

    local bossCrushPct = C.BASE_BOSS_CRUSH
    if combatTablePct >= C.AVOIDANCE_CRUSH_CAP then
        bossCrushPct = 0
    elseif (combatTablePct + bossCritPct) > (C.AVOIDANCE_CRUSH_CAP - C.BASE_BOSS_CRUSH) then
        bossCrushPct = math.max(0, C.AVOIDANCE_CRUSH_CAP - combatTablePct - bossCritPct)
    end
    local avoidanceToCrushCap = math.max(0, C.AVOIDANCE_CRUSH_CAP - combatTablePct)
    local isCrushImmune = (bossCrushPct <= 0)

    -- Health & Effective Health (EHP)
    local maxHP = 1
    if type(UnitHealthMax) == "function" then
        local ok, hp = pcall(UnitHealthMax, "player")
        if ok then maxHP = SafeNumber(hp, 1) end
    end
    if maxHP <= 0 then maxHP = 1 end
    local physicalEHP = maxHP / math.max(0.01, (1 - effectiveDR63))
    local physicalEHP60 = maxHP / math.max(0.01, (1 - effectiveDR60))
    local avoidanceFraction = math.min(0.99, math.max(0, totalAvoidancePct / 100))
    local avoidanceEHP = physicalEHP / (1 - avoidanceFraction)

    local gearOnlyHP5, gearOnlySources = self:GetGearHP5()
    local buffHP5, buffSources = self:GetBuffHP5()
    local totalHP5 = gearOnlyHP5 + buffHP5
    local gearHP5Sources = {}
    for _, src in ipairs(gearOnlySources or {}) do table.insert(gearHP5Sources, src) end
    for _, src in ipairs(buffSources or {}) do table.insert(gearHP5Sources, src) end
    local gearHP5 = totalHP5
    local gearHPS = totalHP5 / 5.0
    local lifeTapMult = 1.0 + 0.10 * (talents.impLifeTap or 0)
    local lifeTapMP5 = totalHP5 * lifeTapMult
    local hp5BreakEvenPostArmorDPS = totalHP5 * 20.0
    local hp5BreakEvenNetDTPS = hp5BreakEvenPostArmorDPS * math.max(0.05, 1 - avoidanceFraction)
    local hp5BreakEvenRawDPS = hp5BreakEvenPostArmorDPS / math.max(0.05, 1 - effectiveDR63)
    local block1PctHP5 = (canBlock and blockValue > 0) and (blockValue * 0.025) or 0
    local lvlScale = math.max(0.10, math.min(1.0, (playerLevel / 60) ^ 2))
    local refSoloDPS = math.floor(100 * lvlScale + 0.5)
    local refDungeonDPS = math.floor(250 * lvlScale + 0.5)
    local refRaidDPS = math.floor(600 * lvlScale + 0.5)

    -- Offense Crit, Hit & Spell Power
    local meleeCritPct = 0
    if type(GetCritChance) == "function" then
        local ok, c = pcall(GetCritChance)
        if ok then meleeCritPct = SafeNumber(c, 0) end
    end
    local hitMod = 0
    if type(GetHitModifier) == "function" then
        local ok, h = pcall(GetHitModifier)
        if ok then hitMod = SafeNumber(h, 0) end
    end
    local meleeHitRating = 0
    if type(GetCombatRatingBonus) == "function" then
        local ok, hitBonus = pcall(GetCombatRatingBonus, CR_HIT_MELEE or 6)
        if ok then meleeHitRating = SafeNumber(hitBonus, 0) end
    end
    local talentMeleeHit = 0
    local meleeHitPct = hitMod + meleeHitRating

    local rangedHitMod = hitMod
    if type(GetRangedHitModifier) == "function" then
        local ok, rh = pcall(GetRangedHitModifier)
        if ok then rangedHitMod = SafeNumber(rh, 0) end
    end
    local rangedHitRating = 0
    if type(GetCombatRatingBonus) == "function" then
        local ok, rhBonus = pcall(GetCombatRatingBonus, CR_HIT_RANGED or 7)
        if ok then rangedHitRating = SafeNumber(rhBonus, 0) end
    end
    local talentRangedHit = 0
    local rangedHitPct = rangedHitMod + rangedHitRating

    local physHitPct = (classFile == "HUNTER") and rangedHitPct or meleeHitPct
    local yellowHitCapBoss = isForever and 8.0 or 9.0
    local yellowHitCapEqual = 5.0
    local whiteHitCapBoss = isDualWield and (yellowHitCapBoss + 19.0) or yellowHitCapBoss
    local whiteHitCapEqual = isDualWield and (yellowHitCapEqual + 19.0) or yellowHitCapEqual
    local hitNeededBoss = math.max(0, whiteHitCapBoss - physHitPct)
    local hitNeededEqual = math.max(0, whiteHitCapEqual - physHitPct)
    local isHitCappedBoss = (physHitPct >= whiteHitCapBoss)
    local isHitCappedEqual = (physHitPct >= whiteHitCapEqual)
    local yellowHitNeededBoss = math.max(0, yellowHitCapBoss - physHitPct)
    local yellowHitNeededEqual = math.max(0, yellowHitCapEqual - physHitPct)
    local isYellowHitCappedBoss = (physHitPct >= yellowHitCapBoss)
    local isYellowHitCappedEqual = (physHitPct >= yellowHitCapEqual)

    local spellPowerBySchool = {}
    local maxSpellPower = 0
    if type(GetSpellBonusDamage) == "function" then
        for school = 2, 7 do
            local ok, sp = pcall(GetSpellBonusDamage, school)
            local val = ok and SafeNumber(sp, 0) or 0
            spellPowerBySchool[school] = val
            if val > maxSpellPower then maxSpellPower = val end
        end
    end
    local holySpellPower = spellPowerBySchool[2] or 0

    -- Spell Crit & Spell Hit (for Casters)
    local isCaster = (classFile == "WARLOCK" or classFile == "MAGE" or classFile == "PRIEST"
        or (classFile == "DRUID" and formKey ~= "BEAR" and formKey ~= "DIRE_BEAR" and formKey ~= "CAT"))

    local spellCritPct = 0
    if type(GetSpellCritChance) == "function" then
        for school = 2, 7 do
            local ok, sc = pcall(GetSpellCritChance, school)
            local val = ok and SafeNumber(sc, 0) or 0
            if val > spellCritPct then spellCritPct = val end
        end
    end
    if spellCritPct <= 0 then spellCritPct = meleeCritPct end

    local spellHitMod = 0
    if type(GetSpellHitModifier) == "function" then
        local ok, sh = pcall(GetSpellHitModifier)
        if ok then spellHitMod = SafeNumber(sh, 0) end
    end
    local spellHitRating = 0
    if type(GetCombatRatingBonus) == "function" then
        local ok, shBonus = pcall(GetCombatRatingBonus, CR_HIT_SPELL or 8)
        if ok then spellHitRating = SafeNumber(shBonus, 0) end
    end
    -- School-specific spell hit talents are not included in GetSpellHitModifier();
    -- universal talents (Nature's Reach, Nature's Guidance, Balance of Power, Precision) already are.
    -- WoW: Forever Shadow Focus grants +1%/rank (+5% at 5/5), vs Classic Era's +2%/rank (+10% at 5/5).
    local shadowFocusPerRank = isForever and 1.0 or 2.0
    local schoolSpellHit = math.max(
        (talents.elementalPrecision or 0) * 2.0,
        (talents.arcaneFocus or 0) * 2.0,
        (talents.suppression or 0) * 2.0,
        (talents.shadowFocus or 0) * shadowFocusPerRank
    )
    local talentSpellHit = schoolSpellHit
    local spellHitPct = spellHitMod + spellHitRating + schoolSpellHit
    local spellHitCapBoss = isForever and 17.0 or 16.0
    local spellHitCapEqual = isForever and 4.0 or 3.0
    local spellHitNeededBoss = math.max(0, spellHitCapBoss - spellHitPct)
    local spellHitNeededEqual = math.max(0, spellHitCapEqual - spellHitPct)
    local isSpellHitCappedBoss = (spellHitPct >= spellHitCapBoss)
    local isSpellHitCappedEqual = (spellHitPct >= spellHitCapEqual)

    -- Healer Stats & Mana Regen (Priest, Paladin, Druid, Shaman)
    local isHealerClass = (classFile == "PRIEST" or classFile == "PALADIN" or classFile == "DRUID" or classFile == "SHAMAN")
    local intellect, spirit = 0, 0
    if type(UnitStat) == "function" then
        local okI, _, effInt = pcall(UnitStat, "player", 4)
        if okI then intellect = SafeNumber(effInt, 0) end
        local okS, _, effSpi = pcall(UnitStat, "player", 5)
        if okS then spirit = SafeNumber(effSpi, 0) end
    end

    local maxMana = 0
    local manaType = (Enum and Enum.PowerType and Enum.PowerType.Mana) or 0
    if type(UnitPowerMax) == "function" then
        local okM, mm = pcall(UnitPowerMax, "player", manaType)
        if okM then maxMana = SafeNumber(mm, 0) end
    end

    local bonusHealing = maxSpellPower
    if type(GetSpellBonusHealing) == "function" then
        local okH, bh = pcall(GetSpellBonusHealing)
        if okH and SafeNumber(bh, 0) > 0 then
            bonusHealing = SafeNumber(bh, 0)
        end
    end

    local healCritPct = spellCritPct
    if type(GetSpellCritChance) == "function" then
        local healSchool = (classFile == "DRUID" or classFile == "SHAMAN") and 4 or 2
        local okHC, hc = pcall(GetSpellCritChance, healSchool)
        if okHC and SafeNumber(hc, 0) > 0 then
            healCritPct = SafeNumber(hc, 0)
        end
    end

    local castingSpiritPct = math.min(0.85, ((talents.meditation or 0) + (talents.reflection or 0)) * 0.05)
    local spiritPerMp5OOC = (classFile == "PRIEST") and 0.625 or 0.50
    local estSpiritMp5OOC = ((classFile == "PRIEST") and 32.5 or 37.5) + (spirit * spiritPerMp5OOC)

    local apiOOC, apiCasting = 0, 0
    if type(GetManaRegen) == "function" then
        local okR, basePerSec, castPerSec = pcall(GetManaRegen)
        if okR then
            apiOOC = SafeNumber(basePerSec, 0) * 5
            apiCasting = SafeNumber(castPerSec, 0) * 5
        end
    end

    local mp5OOC = (apiOOC > 0) and apiOOC or estSpiritMp5OOC
    local mp5Casting = (apiCasting > 0) and apiCasting or (estSpiritMp5OOC * castingSpiritPct)
    local spiritMp5OOC = estSpiritMp5OOC
    if apiOOC > 0 and mp5OOC >= mp5Casting and castingSpiritPct < 1 then
        spiritMp5OOC = math.min(mp5OOC, math.max(0, (mp5OOC - mp5Casting) / (1 - castingSpiritPct)))
    end
    local gearMp5 = math.max(0, mp5OOC - spiritMp5OOC)
    local spiritMp5Casting = spiritMp5OOC * castingSpiritPct
    mp5Casting = math.max(mp5Casting, gearMp5 + spiritMp5Casting)

    -- Ranged Weapon Damage, Ranged AP, Ranged Crit & Ranged Hit (for Hunters)
    local rangedCritPct = meleeCritPct
    if type(GetRangedCritChance) == "function" then
        local ok, rc = pcall(GetRangedCritChance)
        if ok and SafeNumber(rc, 0) > 0 then rangedCritPct = SafeNumber(rc, 0) end
    end
    local rangedSpeed, rangedLow, rangedHi = 0, 0, 0
    if type(UnitRangedDamage) == "function" then
        local ok, rSpd, rLow, rHi = pcall(UnitRangedDamage, "player")
        if ok then
            rangedSpeed = SafeNumber(rSpd, 0)
            rangedLow = SafeNumber(rLow, 0)
            rangedHi = SafeNumber(rHi, 0)
        end
    end
    if rangedLow <= 0 and rangedHi <= 0 then
        rangedLow, rangedHi = lowDmg, hiDmg
    end

    local rangedAP = totalAP
    if type(UnitRangedAttackPower) == "function" then
        local ok, rb, rp, rn = pcall(UnitRangedAttackPower, "player")
        if ok then
            local rap = SafeNumber(rb, 0) + SafeNumber(rp, 0) + SafeNumber(rn, 0)
            if rap > 0 then rangedAP = rap end
        end
    end

    local bossArmor = (bossLevel >= 63) and C.BOSS_ARMOR or math.floor(C.BOSS_ARMOR * (bossLevel / 63) + 0.5)
    local bossTargetArmorDR = bossArmor / (bossArmor + 400 + 85 * playerLevel)

    -- Equipped Weapon Enchants (Fiery Weapon, Lifestealing, Crusader, +Weapon Damage)
    local mhLink = (type(GetInventoryItemLink) == "function") and SafeString(GetInventoryItemLink("player", 16))
    local ohLink = (type(GetInventoryItemLink) == "function") and SafeString(GetInventoryItemLink("player", 17))
    local mhEnchant = mhLink and self:GetWeaponEnchantBonus(mhLink) or nil
    local ohEnchant = ohLink and self:GetWeaponEnchantBonus(ohLink) or nil

    local enchantProcDPS = 0
    local function AddEnchantDPS(ench)
        if not ench or (ench.procDPS or 0) <= 0 then return end
        local mult = ench.ignoresArmor and 1.0 or (1 - bossTargetArmorDR)
        enchantProcDPS = enchantProcDPS + (ench.procDPS * mult)
    end
    AddEnchantDPS(mhEnchant)
    AddEnchantDPS(ohEnchant)

    local enchantThreatMult = 1.00
    if classFile == "WARRIOR" and formKey == "DEFENSIVE_STANCE" then
        enchantThreatMult = 1.30 * (1 + 0.03 * (talents.defiance or 0))
    elseif classFile == "DRUID" and (formKey == "BEAR" or formKey == "DIRE_BEAR") then
        enchantThreatMult = 1.30 * (1 + 0.03 * (talents.feralInstinct or 0))
    elseif classFile == "PALADIN" then
        enchantThreatMult = select(1, self:GetRighteousFuryMultipliers(talents))
    end
    local enchantProcTPS = enchantProcDPS * enchantThreatMult

    return {
        playerLevel = playerLevel,
        bossLevel = bossLevel,
        equalDefense = equalDefense,
        bossDefense = bossDefense,
        armorConstEqual = armorConstEqual,
        armorConstBoss = armorConstBoss,
        armorCapEqual = armorCapEqual,
        armorCapBoss = armorCapBoss,
        critImmuneDef = critImmuneDef,
        bossArmor = bossArmor,
        classFile = classFile,
        className = className,
        canParry = canParry,
        canBlock = canBlock,
        formKey = formKey,
        formName = formName,
        formSpeed = formSpeed,
        formIndex = formIndex,
        stanceDmgMult = stanceDmgMult,
        maxHP = maxHP,

        -- Mitigation
        baseArmor = baseArmor,
        effectiveArmor = effectiveArmor,
        dr60 = dr60,
        dr60Pct = dr60 * 100,
        dr63 = dr63,
        dr63Pct = dr63 * 100,
        effectiveDR63Pct = effectiveDR63 * 100,
        capProgress60 = capProgress60,
        capProgress63 = capProgress63,
        armorNeeded60 = armorNeeded60,
        armorNeeded63 = armorNeeded63,
        physicalEHP = physicalEHP,
        physicalEHP60 = physicalEHP60,
        avoidanceEHP = avoidanceEHP,
        gearHP5 = gearHP5,
        gearOnlyHP5 = gearOnlyHP5,
        buffHP5 = buffHP5,
        totalHP5 = totalHP5,
        gearHPS = gearHPS,
        gearHP5Sources = gearHP5Sources,
        lifeTapMult = lifeTapMult,
        lifeTapMP5 = lifeTapMP5,
        hp5BreakEvenPostArmorDPS = hp5BreakEvenPostArmorDPS,
        hp5BreakEvenNetDTPS = hp5BreakEvenNetDTPS,
        hp5BreakEvenRawDPS = hp5BreakEvenRawDPS,
        block1PctHP5 = block1PctHP5,
        refSoloDPS = refSoloDPS,
        refDungeonDPS = refDungeonDPS,
        refRaidDPS = refRaidDPS,

        -- Avoidance & Boss Table
        baseDefense = baseDefense,
        armorDefense = armorDefense,
        totalDefense = totalDefense,
        defenseFromRating = defBreakdown and defBreakdown.ratingDef or 0,
        defenseFromGearFlat = defBreakdown and defBreakdown.gearFlatDef or 0,
        defenseFromTalents = defBreakdown and defBreakdown.talentDef or 0,
        defenseSource = defBreakdown and defBreakdown.source or "Unknown",
        dodgePct = dodgePct,
        parryPct = parryPct,
        blockPct = blockPct,
        blockValue = blockValue,
        bossMissPct = bossMissPct,
        equalMissPct = equalMissPct,
        totalAvoidancePct = totalAvoidancePct,
        combatTablePct = combatTablePct,
        bossCritPct = bossCritPct,
        defNeededForCrit = defNeededForCrit,
        isCritImmune = isCritImmune,
        bossCrushPct = bossCrushPct,
        avoidanceToCrushCap = avoidanceToCrushCap,
        isCrushImmune = isCrushImmune,

        -- Offense
        lowDmg = lowDmg,
        hiDmg = hiDmg,
        avgDmg = avgDmg,
        percentMod = percentMod,
        mainSpeed = mainSpeed,
        totalAP = totalAP,
        rangedAP = rangedAP,
        rangedLow = rangedLow,
        rangedHi = rangedHi,
        rangedSpeed = rangedSpeed,
        holySpellPower = holySpellPower,
        maxSpellPower = maxSpellPower,
        spellPowerBySchool = spellPowerBySchool,
        isForever = isForever,
        isCaster = isCaster,
        spellCritPct = spellCritPct,
        spellHitPct = spellHitPct,
        spellHitMod = spellHitMod,
        spellHitRating = spellHitRating,
        talentSpellHit = talentSpellHit,
        spellHitCapBoss = spellHitCapBoss,
        spellHitCapEqual = spellHitCapEqual,
        spellHitNeededBoss = spellHitNeededBoss,
        spellHitNeededEqual = spellHitNeededEqual,
        isSpellHitCappedBoss = isSpellHitCappedBoss,
        isSpellHitCappedEqual = isSpellHitCappedEqual,
        rangedCritPct = rangedCritPct,
        rangedHitPct = rangedHitPct,
        rangedHitMod = rangedHitMod,
        rangedHitRating = rangedHitRating,
        talentRangedHit = talentRangedHit,
        meleeCritPct = meleeCritPct,
        meleeHitPct = meleeHitPct,
        hitMod = hitMod,
        meleeHitRating = meleeHitRating,
        talentMeleeHit = talentMeleeHit,
        isDualWield = isDualWield,
        yellowHitCapBoss = yellowHitCapBoss,
        yellowHitCapEqual = yellowHitCapEqual,
        whiteHitCapBoss = whiteHitCapBoss,
        whiteHitCapEqual = whiteHitCapEqual,
        hitNeededBoss = hitNeededBoss,
        hitNeededEqual = hitNeededEqual,
        isHitCappedBoss = isHitCappedBoss,
        isHitCappedEqual = isHitCappedEqual,
        yellowHitNeededBoss = yellowHitNeededBoss,
        yellowHitNeededEqual = yellowHitNeededEqual,
        isYellowHitCappedBoss = isYellowHitCappedBoss,
        isYellowHitCappedEqual = isYellowHitCappedEqual,
        bossTargetArmorDR = bossTargetArmorDR,
        bossTargetArmorMult = 1 - bossTargetArmorDR,
        mhEnchant = mhEnchant,
        ohEnchant = ohEnchant,
        enchantProcDPS = enchantProcDPS,
        enchantProcTPS = enchantProcTPS,
        enchantThreatMult = enchantThreatMult,

        -- Healer Stats & Mana Regen
        isHealerClass = isHealerClass,
        intellect = intellect,
        spirit = spirit,
        maxMana = maxMana,
        bonusHealing = bonusHealing,
        healCritPct = healCritPct,
        mp5OOC = mp5OOC,
        mp5Casting = mp5Casting,
        spiritMp5OOC = spiritMp5OOC,
        spiritMp5Casting = spiritMp5Casting,
        gearMp5 = gearMp5,
        castingSpiritPct = castingSpiritPct,
        spiritPerMp5OOC = spiritPerMp5OOC,

        -- Talents
        talents = talents,

        -- Paladin Spell Power & RF Threat
        paladinSP = (classFile == "PALADIN")
            and self:GetPaladinSpellPowerMetrics(holySpellPower, spellPowerBySchool, mainSpeed, talents)
            or nil,
    }
end

-- ============================================================================
-- PET MITIGATION & THREAT ENGINE (Hunters & Warlocks)
-- ============================================================================
function FeralCalc:GetPetStats()
    local C = self.Constants
    local classFile, className = self:GetPlayerClass()
    local hasPet = (type(UnitExists) == "function" and UnitExists("pet")) and true or false
    if not hasPet then
        return {
            hasPet = false,
            classFile = classFile,
            className = className,
        }
    end

    local petName = (type(UnitName) == "function" and SafeString(UnitName("pet"))) or "Pet"
    local petFamily = (type(UnitCreatureFamily) == "function" and SafeString(UnitCreatureFamily("pet"))) or ""

    local fallbackLevel = (type(UnitLevel) == "function" and SafeNumber(UnitLevel("player"), 60)) or 60
    if fallbackLevel <= 0 then fallbackLevel = 60 end
    local petLevel = (type(UnitLevel) == "function" and SafeNumber(UnitLevel("pet"), fallbackLevel)) or fallbackLevel
    if petLevel <= 0 then petLevel = fallbackLevel end
    local bossLevel = petLevel + 3

    local maxHP = 1
    if type(UnitHealthMax) == "function" then
        local ok, hp = pcall(UnitHealthMax, "pet")
        if ok then maxHP = SafeNumber(hp, 1) end
    end
    if maxHP <= 0 then maxHP = 1 end

    local baseArmor, effectiveArmor = 0, 0
    if type(UnitArmor) == "function" then
        local ok, bArmor, effArmor = pcall(UnitArmor, "pet")
        if ok then
            baseArmor = SafeNumber(bArmor, 0)
            effectiveArmor = SafeNumber(effArmor, 0)
        end
    end

    local armorConstEqual = 400 + 85 * petLevel
    local armorConstBoss = 400 + 85 * bossLevel
    local armorCapEqual = 3 * armorConstEqual
    local armorCapBoss = 3 * armorConstBoss

    local drEqual = math.min(C.ARMOR_CAP_PCT or 0.75, effectiveArmor / (effectiveArmor + armorConstEqual))
    local drBoss = math.min(C.ARMOR_CAP_PCT or 0.75, effectiveArmor / (effectiveArmor + armorConstBoss))
    local physicalEHP = maxHP / math.max(0.01, 1 - drBoss)
    local physicalEHPEqual = maxHP / math.max(0.01, 1 - drEqual)

    -- Defense & Avoidance
    local equalDefense = petLevel * 5
    local bossDefense = bossLevel * 5
    local baseDef, armorDef = equalDefense, 0
    if type(UnitDefense) == "function" then
        local ok, bd, ad = pcall(UnitDefense, "pet")
        if ok and SafeNumber(bd, 0) > 0 then
            baseDef = SafeNumber(bd, equalDefense)
            armorDef = SafeNumber(ad, 0)
        end
    end
    local totalDefense = math.floor(baseDef + armorDef + 0.5)
    local bossMissPct = math.max(0, (C.BASE_BOSS_MISS or 5.0) + (totalDefense - bossDefense) * 0.04)
    local bossCritPct = math.max(0, (C.BASE_BOSS_CRIT or 5.0) + (bossDefense - totalDefense) * 0.04)

    local petAgi = 0
    if type(UnitStat) == "function" then
        local ok, _, effAgi = pcall(UnitStat, "pet", 2)
        if ok then petAgi = SafeNumber(effAgi, 0) end
    end
    local estDodgePct = 5.0 + (petAgi / 20.0) * (60 / math.max(10, petLevel))
    local avoidancePct = bossMissPct + estDodgePct
    local avoidanceFraction = math.min(0.99, math.max(0, avoidancePct / 100))
    local avoidanceEHP = physicalEHP / (1 - avoidanceFraction)

    -- Melee Damage & Attack Power
    local lowDmg, hiDmg = 0, 0
    if type(UnitDamage) == "function" then
        local ok, l, h = pcall(UnitDamage, "pet")
        if ok then
            lowDmg = SafeNumber(l, 0)
            hiDmg = SafeNumber(h, 0)
        end
    end
    local avgDmg = (lowDmg + hiDmg) / 2

    local mainSpeed = 2.0
    if type(UnitAttackSpeed) == "function" then
        local ok, spd = pcall(UnitAttackSpeed, "pet")
        if ok and SafeNumber(spd, 0) > 0 then
            mainSpeed = SafeNumber(spd, 2.0)
        end
    end

    local totalAP = 0
    if type(UnitAttackPower) == "function" then
        local ok, bAP, pAP, nAP = pcall(UnitAttackPower, "pet")
        if ok then
            totalAP = SafeNumber(bAP, 0) + SafeNumber(pAP, 0) + SafeNumber(nAP, 0)
        end
    end

    local whiteDPS = (mainSpeed > 0) and (avgDmg / mainSpeed) or 0
    local equalArmor = math.floor(2400 * (petLevel / 60) + 0.5)
    local equalArmorDR = equalArmor / (equalArmor + 400 + 85 * petLevel)
    local equalWhiteDPS = whiteDPS * (1 - equalArmorDR)
    local bossArmor = (bossLevel >= 63) and C.BOSS_ARMOR or math.floor(C.BOSS_ARMOR * (bossLevel / 63) + 0.5)
    local bossArmorDR = bossArmor / (bossArmor + 400 + 85 * petLevel)
    local bossWhiteDPS = whiteDPS * (1 - bossArmorDR)

    -- Hunter Pet Happiness
    local happiness = nil
    local happinessLabel = nil
    if classFile == "HUNTER" and type(GetPetHappiness) == "function" then
        local ok, hap = pcall(GetPetHappiness)
        if ok and SafeNumber(hap, 0) > 0 then
            happiness = SafeNumber(hap, 0)
            if happiness == 1 then
                happinessLabel = "Unhappy (75%)"
            elseif happiness == 2 then
                happinessLabel = "Content (100%)"
            elseif happiness == 3 then
                happinessLabel = "Happy (125%)"
            end
        end
    end

    -- Scan pet action bar for threat & damage/debuff skills + autocast state
    local talents = self:GetTalentStats()
    local hasGrowl, hasTorment, hasSuffering, hasAnguish = false, false, false, false
    local hasBite, hasClaw, hasScreech, hasThunderstomp, hasLightningBreath = false, false, false, false, false
    local hasFirebolt, hasLashOfPain = false, false
    local growlAutoOff, tormentAutoOff = false, false

    if type(GetPetActionInfo) == "function" then
        for slot = 1, 10 do
            local ok, actName, _, _, _, autoCastAllowed, autoCastEnabled = pcall(GetPetActionInfo, slot)
            local sName = ok and SafeString(actName)
            if sName then
                local low = sName:lower()
                if low:find("growl", 1, true) then
                    hasGrowl = true
                    if autoCastAllowed and not autoCastEnabled then growlAutoOff = true end
                end
                if low:find("torment", 1, true) then
                    hasTorment = true
                    if autoCastAllowed and not autoCastEnabled then tormentAutoOff = true end
                end
                if low:find("suffering", 1, true) then hasSuffering = true end
                if low:find("anguish", 1, true) then hasAnguish = true end
                if low:find("bite", 1, true) then hasBite = true end
                if low:find("claw", 1, true) then hasClaw = true end
                if low:find("screech", 1, true) then hasScreech = true end
                if low:find("thunderstomp", 1, true) then hasThunderstomp = true end
                if low:find("lightning breath", 1, true) then hasLightningBreath = true end
                if low:find("firebolt", 1, true) then hasFirebolt = true end
                if low:find("lash of pain", 1, true) then hasLashOfPain = true end
            end
        end
    end

    local function PickRankValue(level, reqLevels, values)
        for r = #reqLevels, 1, -1 do
            if level >= reqLevels[r] then
                return r, values[r]
            end
        end
        return 0, 0
    end

    local abilityName = "None"
    local abilityRank = 0
    local abilityThreat = 0
    local abilityCD = 0
    local abilityTPS = 0
    local primaryAutoCastOff = false
    local extraSources = {}
    local voidMult = 1 + 0.10 * (talents.impVoidwalker or 0)
    local hasIntimidation = false

    if classFile == "HUNTER" then
        -- Growl (5s CD): Ranks 1..7 at levels 1, 10, 20, 30, 40, 50, 60
        abilityRank, abilityThreat = PickRankValue(petLevel, { 1, 10, 20, 30, 40, 50, 60 }, { 50, 65, 110, 170, 240, 320, 415 })
        abilityName = string.format("Growl (R%d)", abilityRank)
        abilityCD = 5
        abilityTPS = abilityThreat / abilityCD
        primaryAutoCastOff = growlAutoOff

        -- Intimidation (60s CD): Beast Mastery talent
        hasIntimidation = ((talents.intimidation or 0) > 0)
            or (type(IsSpellKnown) == "function" and IsSpellKnown(19577) and true or false)
            or (type(IsPlayerSpell) == "function" and IsPlayerSpell(19577) and true or false)
        if hasIntimidation then
            local intimThreat = math.floor(580 * math.min(1, petLevel / 60) + 0.5)
            table.insert(extraSources, {
                name = "Intimidation",
                threat = intimThreat,
                cd = 60,
                tps = intimThreat / 60.0,
            })
        end

        -- Focus-budgeted active pet skills (reserve 3 Focus/s for Growl every 5s)
        local focusRegen = 5.0 * (1 + 0.10 * (talents.bestialDiscipline or 0))
        local availFocusPerSec = math.max(0, focusRegen - 3.0)
        local physMult = 1 - bossArmorDR

        if hasThunderstomp then
            local tsRank, tsAvg = PickRankValue(petLevel, { 30, 40, 50 }, { 115, 165, 215 })
            if tsRank > 0 then
                table.insert(extraSources, {
                    name = string.format("Thunderstomp (R%d)", tsRank),
                    threat = tsAvg,
                    cd = 60,
                    tps = tsAvg / 60.0,
                })
            end
        end

        local bestDump = nil
        local function ConsiderDump(entry)
            if not bestDump or entry.tps > bestDump.tps then
                bestDump = entry
            end
        end

        if hasScreech then
            local scRank, scAvg = PickRankValue(petLevel, { 8, 24, 48, 56 }, { 10, 16, 23, 30 })
            if scRank > 0 then
                local threatPerCast = (scAvg * physMult) + 50
                ConsiderDump({
                    name = string.format("Screech (R%d)", scRank),
                    threat = threatPerCast,
                    cd = 0,
                    tps = threatPerCast * (availFocusPerSec / 20),
                })
            end
        end
        if hasLightningBreath then
            local lbRank, lbAvg = PickRankValue(petLevel, { 1, 12, 24, 36, 48, 60 }, { 13, 25, 42, 60, 86, 108 })
            if lbRank > 0 then
                ConsiderDump({
                    name = string.format("Lightning Breath (R%d)", lbRank),
                    threat = lbAvg,
                    cd = 0,
                    tps = lbAvg * (availFocusPerSec / 50),
                })
            end
        end
        if hasBite then
            local bRank, bAvg = PickRankValue(petLevel, { 1, 8, 16, 24, 32, 40, 48, 56 }, { 8, 17, 26, 34, 44, 54, 75, 89 })
            if bRank > 0 then
                local dmg = bAvg * physMult
                ConsiderDump({
                    name = string.format("Bite (R%d)", bRank),
                    threat = dmg,
                    cd = 10,
                    tps = dmg * math.min(0.10, availFocusPerSec / 35),
                })
            end
        end
        if hasClaw then
            local cRank, cAvg = PickRankValue(petLevel, { 1, 8, 16, 24, 32, 40, 48, 56 }, { 5, 10, 15, 20, 25, 31, 41, 49 })
            if cRank > 0 then
                local dmg = cAvg * physMult
                ConsiderDump({
                    name = string.format("Claw (R%d)", cRank),
                    threat = dmg,
                    cd = 0,
                    tps = dmg * (availFocusPerSec / 25),
                })
            end
        end
        if bestDump then
            table.insert(extraSources, bestDump)
        end
    elseif hasTorment or petFamily == "Voidwalker" then
        -- Torment (5s CD): Ranks 1..6 at levels 10, 20, 30, 40, 50, 60
        local baseTorment
        abilityRank, baseTorment = PickRankValue(petLevel, { 10, 20, 30, 40, 50, 60 }, { 45, 75, 125, 215, 300, 395 })
        if abilityRank > 0 then
            abilityThreat = math.floor((baseTorment * voidMult) + 0.5)
            abilityName = string.format("Torment (R%d)", abilityRank)
            abilityCD = 5
            abilityTPS = abilityThreat / abilityCD
            primaryAutoCastOff = tormentAutoOff
        end

        if hasSuffering or petLevel >= 24 then
            local sufRank, baseSuf = PickRankValue(petLevel, { 24, 36, 48, 60 }, { 150, 300, 450, 600 })
            if sufRank > 0 then
                local sufThreat = math.floor((baseSuf * voidMult) + 0.5)
                table.insert(extraSources, {
                    name = string.format("Suffering (R%d)", sufRank),
                    threat = sufThreat,
                    cd = 120,
                    tps = sufThreat / 120.0,
                })
            end
        end
    elseif hasAnguish or petFamily == "Felguard" then
        abilityName = "Anguish (5s)"
        abilityThreat = (petLevel >= 60) and 630 or 395
        abilityCD = 5
        abilityTPS = abilityThreat / abilityCD
    elseif hasGrowl then
        abilityName = "Growl"
        abilityThreat = 415
        abilityCD = 5
        abilityTPS = abilityThreat / abilityCD
        primaryAutoCastOff = growlAutoOff
    end

    if classFile == "WARLOCK" then
        if hasFirebolt or petFamily == "Imp" then
            local fbRank, fbAvg = PickRankValue(petLevel, { 1, 8, 18, 28, 38, 48, 58 }, { 10, 18, 30, 44, 62, 82, 95 })
            if fbRank > 0 then
                local castTime = math.max(1.0, 2.0 - 0.25 * (talents.impFirebolt or 0))
                table.insert(extraSources, {
                    name = string.format("Firebolt (R%d)", fbRank),
                    threat = fbAvg,
                    cd = castTime,
                    tps = fbAvg / castTime,
                })
            end
        end
        if hasLashOfPain or petFamily == "Succubus" then
            local lopRank, lopAvg = PickRankValue(petLevel, { 20, 28, 36, 44, 52, 60 }, { 33, 44, 60, 73, 87, 99 })
            if lopRank > 0 then
                local cd = math.max(6, 12 - 3 * (talents.impLashOfPain or 0))
                table.insert(extraSources, {
                    name = string.format("Lash of Pain (R%d)", lopRank),
                    threat = lopAvg,
                    cd = cd,
                    tps = lopAvg / cd,
                })
            end
        end
    end

    local extraThreatTPS = 0
    for _, src in ipairs(extraSources) do
        extraThreatTPS = extraThreatTPS + (src.tps or 0)
    end

    local estWhiteTPSEqual = equalWhiteDPS
    local estWhiteTPS = bossWhiteDPS
    local totalEstTPSEqual = estWhiteTPSEqual + abilityTPS + extraThreatTPS
    local totalEstTPS = estWhiteTPS + abilityTPS + extraThreatTPS

    return {
        hasPet = true,
        classFile = classFile,
        className = className,
        petName = petName,
        petFamily = petFamily,
        petLevel = petLevel,
        bossLevel = bossLevel,
        maxHP = maxHP,
        baseArmor = baseArmor,
        effectiveArmor = effectiveArmor,
        armorConstEqual = armorConstEqual,
        armorConstBoss = armorConstBoss,
        armorCapEqual = armorCapEqual,
        armorCapBoss = armorCapBoss,
        drEqualPct = drEqual * 100,
        drBossPct = drBoss * 100,
        physicalEHP = physicalEHP,
        physicalEHPEqual = physicalEHPEqual,
        avoidanceEHP = avoidanceEHP,
        totalDefense = totalDefense,
        equalDefense = equalDefense,
        bossDefense = bossDefense,
        bossMissPct = bossMissPct,
        bossCritPct = bossCritPct,
        petAgi = petAgi,
        estDodgePct = estDodgePct,
        avoidancePct = avoidancePct,
        lowDmg = lowDmg,
        hiDmg = hiDmg,
        avgDmg = avgDmg,
        mainSpeed = mainSpeed,
        totalAP = totalAP,
        whiteDPS = whiteDPS,
        equalArmorDRPct = equalArmorDR * 100,
        equalWhiteDPS = equalWhiteDPS,
        bossArmorDRPct = bossArmorDR * 100,
        bossWhiteDPS = bossWhiteDPS,
        happiness = happiness,
        happinessLabel = happinessLabel,
        hasSuffering = hasSuffering,
        abilityName = abilityName,
        abilityRank = abilityRank,
        abilityThreat = abilityThreat,
        abilityCD = abilityCD,
        abilityTPS = abilityTPS,
        primaryAutoCastOff = primaryAutoCastOff,
        impVoidwalkerRank = talents.impVoidwalker or 0,
        hasIntimidation = hasIntimidation,
        extraSources = extraSources,
        extraThreatTPS = extraThreatTPS,
        estWhiteTPSEqual = estWhiteTPSEqual,
        estWhiteTPS = estWhiteTPS,
        totalEstTPSEqual = totalEstTPSEqual,
        totalEstTPS = totalEstTPS,
    }
end

-- ============================================================================
-- ABILITY DAMAGE & EFFICIENCY CALCULATOR
-- ============================================================================
function FeralCalc:GetEffectivePowerCost(entry, talents, spellID)
    local cost = entry.baseCost or 0
    if entry.powerType == "MANA" and spellID then
        local liveCost = nil
        if C_Spell and type(C_Spell.GetSpellPowerCost) == "function" then
            local ok, costTable = pcall(C_Spell.GetSpellPowerCost, spellID)
            if ok and type(costTable) == "table" and type(costTable[1]) == "table" then
                liveCost = SafeNumber(costTable[1].cost, 0)
            end
        elseif type(GetSpellPowerCost) == "function" then
            local ok, costTable = pcall(GetSpellPowerCost, spellID)
            if ok and type(costTable) == "table" and type(costTable[1]) == "table" then
                liveCost = SafeNumber(costTable[1].cost, 0)
            end
        end
        if liveCost and liveCost > 0 then
            cost = liveCost
        end
    end
    if entry.costTalent == "ferocity" then
        cost = cost - (talents.ferocity or 0)
    elseif entry.costTalent == "improvedShred" then
        cost = cost - ((talents.improvedShred or 0) * 6)
    elseif entry.costTalent == "impHeroicStrike" then
        cost = cost - (talents.impHeroicStrike or 0)
    elseif entry.costTalent == "impThunderClap" then
        local r = talents.impThunderClap or 0
        cost = cost - (r == 3 and 4 or r)
    elseif entry.costTalent == "impSunderArmor" then
        cost = cost - (talents.impSunderArmor or 0)
    end
    return math.max(0, cost)
end

function FeralCalc:GetAbilityDamage(spellID, spellName, spellSubText)
    local entry = self:GetSpellEntry(spellID, spellName, spellSubText)
    if not entry then
        return nil
    end

    local stats = self:GetMitigationStats()
    local talents = stats.talents
    local lowDmg = stats.lowDmg
    local hiDmg = stats.hiDmg
    local avgDmg = stats.avgDmg
    local totalAP = stats.totalAP
    local armorMult = stats.bossTargetArmorMult
    local cost = self:GetEffectivePowerCost(entry, talents, spellID)

    local sfMod = talents.savageFuryMod
    local natMod = talents.naturalistMod
    local faMod = talents.feralAggressionMod

    local displaySpellName = entry.name
    local inlineRank = nil
    if type(spellName) == "string" and spellName ~= "" then
        local clean, rStr = spellName:match("^(.-)%s*%(Rank%s*(%d+)%)$")
        if clean and clean ~= "" then displaySpellName = clean end
        if rStr then inlineRank = tonumber(rStr) end
    end
    local subRank = (type(spellSubText) == "string") and tonumber(spellSubText:match("(%d+)")) or nil
    local actualRank = entry.rank
    if not (spellID and self.SpellData[spellID]) then
        actualRank = inlineRank or subRank or entry.rank
    end

    local _, rfHolyMult = self:GetRighteousFuryMultipliers(talents)

    local result = {
        entry = entry,
        name = displaySpellName,
        rank = actualRank,
        type = entry.type,
        powerType = entry.powerType,
        cost = cost,
        formKey = stats.formKey,
        classFile = stats.classFile,
        rfHolyMult = rfHolyMult,
        bossLevel = stats.bossLevel or 63,
        bossArmorDRPct = stats.bossTargetArmorDR * 100,
        talents = talents,
    }

    if entry.type == "bear_strike" or entry.type == "cat_strike" or entry.type == "war_strike" then
        local mod = (entry.type == "war_strike") and natMod or (sfMod * natMod)
        local minDmg = (lowDmg + entry.flatBonus) * mod
        local maxDmg = (hiDmg + entry.flatBonus) * mod
        local avgHit = (minDmg + maxDmg) / 2

        result.mod = mod
        result.minDmg = minDmg
        result.maxDmg = maxDmg
        result.avgDmg = avgHit
        result.minPostArmor = minDmg * armorMult
        result.maxPostArmor = maxDmg * armorMult
        result.avgPostArmor = avgHit * armorMult
        result.efficiency = (cost > 0) and (avgHit / cost) or 0
        result.efficiencyPostArmor = (cost > 0) and (result.avgPostArmor / cost) or 0

    elseif entry.type == "war_shield_slam" then
        local bv = stats.blockValue or 0
        local minDmg = (entry.minBase + bv) * natMod
        local maxDmg = (entry.maxBase + bv) * natMod
        local avgHit = (minDmg + maxDmg) / 2

        result.blockValue = bv
        result.minDmg = minDmg
        result.maxDmg = maxDmg
        result.avgDmg = avgHit
        result.minPostArmor = minDmg * armorMult
        result.maxPostArmor = maxDmg * armorMult
        result.avgPostArmor = avgHit * armorMult
        result.efficiency = (cost > 0) and (avgHit / cost) or 0
        result.efficiencyPostArmor = (cost > 0) and (result.avgPostArmor / cost) or 0

    elseif entry.type == "war_revenge" then
        local minDmg = entry.minBase * natMod
        local maxDmg = entry.maxBase * natMod
        local avgHit = (minDmg + maxDmg) / 2

        result.minDmg = minDmg
        result.maxDmg = maxDmg
        result.avgDmg = avgHit
        result.minPostArmor = minDmg * armorMult
        result.maxPostArmor = maxDmg * armorMult
        result.avgPostArmor = avgHit * armorMult
        result.efficiency = (cost > 0) and (avgHit / cost) or 0
        result.efficiencyPostArmor = (cost > 0) and (result.avgPostArmor / cost) or 0

    elseif entry.type == "war_cleave" then
        local minSingle = (lowDmg + entry.flatBonus) * natMod
        local maxSingle = (hiDmg + entry.flatBonus) * natMod
        local avgSingle = (minSingle + maxSingle) / 2
        local targets = entry.targets or 2
        local avgCleave = avgSingle * targets

        result.targets = targets
        result.singleHit = avgSingle
        result.cleaveTotal = avgCleave
        result.singlePostArmor = avgSingle * armorMult
        result.cleavePostArmor = avgCleave * armorMult
        result.efficiencySingle = (cost > 0) and (avgSingle / cost) or 0
        result.efficiencyCleave = (cost > 0) and (avgCleave / cost) or 0

    elseif entry.type == "war_shield_block" then
        local bv = stats.blockValue or 0
        local charges = entry.charges or 1
        local totalMitigated = bv * charges
        result.blockValue = bv
        result.charges = charges
        result.totalMitigated = totalMitigated
        result.mitigationPerRage = (cost > 0) and (totalMitigated / cost) or 0
        result.newCombatTablePct = stats.combatTablePct + (entry.bonusBlock or 75)

    elseif entry.type == "pal_holy_shield" then
        local charges = entry.charges or 4
        local perBlock = entry.baseDmg + (0.05 * (stats.holySpellPower or 0))
        local totalAllCharges = perBlock * charges
        local bv = stats.blockValue or 0
        local totalMitigated = bv * charges

        result.perBlock = perBlock
        result.charges = charges
        result.totalAllCharges = totalAllCharges
        result.blockValue = bv
        result.totalMitigated = totalMitigated
        result.dpm = (cost > 0) and (totalAllCharges / cost) or 0
        result.mpm = (cost > 0) and (totalMitigated / cost) or 0
        result.newCombatTablePct = stats.combatTablePct + (entry.bonusBlock or 30)

    elseif entry.type == "pal_consecration" then
        local totalHoly = entry.baseTotal + (entry.spRatio * (stats.holySpellPower or 0))
        local perTick = totalHoly / (entry.ticks or 8)
        local cleave3 = totalHoly * 3
        local cleave5 = totalHoly * 5

        result.totalHoly = totalHoly
        result.perTick = perTick
        result.cleave3 = cleave3
        result.cleave5 = cleave5
        result.dpm1 = (cost > 0) and (totalHoly / cost) or 0
        result.dpm3 = (cost > 0) and (cleave3 / cost) or 0
        result.dpm5 = (cost > 0) and (cleave5 / cost) or 0

    elseif entry.type == "pal_holy_nuke" then
        local spBonus = (entry.spRatio or 0.43) * (stats.holySpellPower or 0)
        local minDmg = entry.minBase + spBonus
        local maxDmg = entry.maxBase + spBonus
        local avgHit = (minDmg + maxDmg) / 2
        local targets = entry.targets or 1

        result.targets = targets
        result.minDmg = minDmg
        result.maxDmg = maxDmg
        result.avgDmg = avgHit
        result.cleaveTotal = avgHit * targets
        result.dpm = (cost > 0) and (avgHit / cost) or 0
        result.dpmCleave = (cost > 0) and (result.cleaveTotal / cost) or 0

    elseif entry.type == "pal_seal_sof" then
        local flatPerHit = entry.flatPerHit or 6
        local jMin = entry.jMin or 29
        local jMax = entry.jMax or 32
        local desc = self:GetSpellDescriptionText(spellID)
        if desc then
            local hitStr = desc:match("additional%s+(%d+)%s+[Hh]oly%s+damage")
            if hitStr then flatPerHit = tonumber(hitStr) or flatPerHit end
            local loStr, hiStr = desc:match("inflicts%s+(%d+)%s+to%s+(%d+)%s+[Hh]oly%s+damage")
            if loStr and hiStr then
                jMin = tonumber(loStr) or jMin
                jMax = tonumber(hiStr) or jMax
            end
        end

        local spd = (stats.mainSpeed and stats.mainSpeed > 0) and stats.mainSpeed or 2.0
        local sp = stats.holySpellPower or 0
        local perHit = flatPerHit + (0.10 * sp)
        local duration = entry.duration or 30
        local hits = math.max(1, duration / spd)
        local totalDmg = perHit * hits
        local absorbPct = entry.absorbPct or 0.50
        local absorbPerHit = perHit * absorbPct
        local totalAbsorb = totalDmg * absorbPct
        local judgeMin = jMin + (0.50 * sp)
        local judgeMax = jMax + (0.50 * sp)
        local judgeAvg = (judgeMin + judgeMax) / 2

        result.perHit = perHit
        result.hits = hits
        result.duration = duration
        result.totalDmg = totalDmg
        result.avgDmg = totalDmg
        result.absorbPct = absorbPct
        result.absorbPerHit = absorbPerHit
        result.totalAbsorb = totalAbsorb
        result.judgeMin = judgeMin
        result.judgeMax = judgeMax
        result.judgeAvg = judgeAvg
        result.dpm = (cost > 0) and (totalDmg / cost) or 0

    elseif entry.type == "pal_seal_sor" then
        local sorMod = 1 + 0.03 * (talents.impSoR or 0)
        local spd = (stats.mainSpeed and stats.mainSpeed > 0) and stats.mainSpeed or 2.0
        local sp = stats.holySpellPower or 0
        local rawPerHit = (entry.dpsBase * spd)
        local jMinBase = entry.jMin or 0
        local jMaxBase = entry.jMax or 0
        local desc = self:GetSpellDescriptionText(spellID)
        if desc then
            local loStr, hiStr = desc:match("[Uu]nleashing.-(%d+)%s+to%s+(%d+)%s+[Hh]oly%s+damage")
            if loStr and hiStr then
                jMinBase = tonumber(loStr) or jMinBase
                jMaxBase = tonumber(hiStr) or jMaxBase
            end
        end
        local perHit = (rawPerHit + (0.10 * sp)) * sorMod
        local duration = entry.duration or 30
        local hits = math.max(1, duration / spd)
        local totalDmg = perHit * hits
        local jSp = 0.50 * sp
        local judgeMin = (jMinBase + jSp) * sorMod
        local judgeMax = (jMaxBase + jSp) * sorMod
        local judgeAvg = (judgeMin + judgeMax) / 2

        result.perHit = perHit
        result.hits = hits
        result.duration = duration
        result.totalDmg = totalDmg
        result.avgDmg = totalDmg
        result.judgeMin = judgeMin
        result.judgeMax = judgeMax
        result.judgeAvg = judgeAvg
        result.dpm = (cost > 0) and (totalDmg / cost) or 0

    elseif entry.type == "pal_seal_soc" then
        local sp = stats.holySpellPower or 0
        local perProc = (avgDmg * 0.70) + (0.20 * sp)
        local duration = entry.duration or 30
        local procs = (entry.procsPerMin or 7) * (duration / 60)
        local totalDmg = perProc * procs
        local jSp = 0.43 * sp
        local judgeMin = (entry.jMin or 0) + jSp
        local judgeMax = (entry.jMax or 0) + jSp
        local judgeAvg = (judgeMin + judgeMax) / 2

        result.perHit = perProc
        result.hits = procs
        result.duration = duration
        result.totalDmg = totalDmg
        result.avgDmg = totalDmg
        result.judgeMin = judgeMin
        result.judgeMax = judgeMax
        result.judgeAvg = judgeAvg
        result.dpm = (cost > 0) and (totalDmg / cost) or 0

    elseif entry.type == "pal_judgement" then
        local known = self.HighestKnownRankByName or {}
        local sofSp = known["Seal of Fury"]
        local sorSp = known["Seal of Righteousness"]
        local socSp = known["Seal of Command"]
        local sealCalc = nil
        local sealLabel = "SoR"
        local activeAuraName = nil
        if self:HasPlayerAura(1311649, "Seal of Fury") then
            activeAuraName = "Seal of Fury"
        elseif self:HasPlayerAura(nil, "Seal of Righteousness") then
            activeAuraName = "Seal of Righteousness"
        elseif self:HasPlayerAura(nil, "Seal of Command") then
            activeAuraName = "Seal of Command"
        end

        if (activeAuraName == "Seal of Fury" or (not activeAuraName and sofSp and not sorSp)) and sofSp then
            sealCalc = self:GetAbilityDamage(sofSp.spellID, sofSp.name, sofSp.subText)
            if sealCalc then sealLabel = string.format("SoF R%d", sealCalc.rank or 1) end
        elseif activeAuraName == "Seal of Command" and socSp then
            sealCalc = self:GetAbilityDamage(socSp.spellID, socSp.name, socSp.subText)
            if sealCalc then sealLabel = string.format("SoC R%d", sealCalc.rank or 1) end
        elseif activeAuraName == "Seal of Righteousness" and sorSp then
            sealCalc = self:GetAbilityDamage(sorSp.spellID, sorSp.name, sorSp.subText)
            if sealCalc then sealLabel = string.format("SoR R%d", sealCalc.rank or 1) end
        elseif sofSp then
            sealCalc = self:GetAbilityDamage(sofSp.spellID, sofSp.name, sofSp.subText)
            if sealCalc then sealLabel = string.format("SoF R%d", sealCalc.rank or 1) end
        elseif sorSp then
            sealCalc = self:GetAbilityDamage(sorSp.spellID, sorSp.name, sorSp.subText)
            if sealCalc then sealLabel = string.format("SoR R%d", sealCalc.rank or 1) end
        elseif socSp then
            sealCalc = self:GetAbilityDamage(socSp.spellID, socSp.name, socSp.subText)
            if sealCalc then sealLabel = string.format("SoC R%d", sealCalc.rank or 1) end
        else
            sealCalc = self:GetAbilityDamage(20154, "Seal of Righteousness", "Rank 1")
            sealLabel = "SoR R1"
        end
        local minDmg = (sealCalc and sealCalc.judgeMin) or 15
        local maxDmg = (sealCalc and sealCalc.judgeMax) or 17
        local avgHit = (minDmg + maxDmg) / 2

        result.sealLabel = sealLabel
        result.minDmg = minDmg
        result.maxDmg = maxDmg
        result.avgDmg = avgHit
        result.dpm = (cost > 0) and (avgHit / cost) or 0

    elseif entry.type == "cat_shred" then
        local mod = natMod
        local mult = entry.mult or 2.25
        local minDmg = ((lowDmg * mult) + entry.flatBonus) * mod
        local maxDmg = ((hiDmg * mult) + entry.flatBonus) * mod
        local avgHit = (minDmg + maxDmg) / 2

        result.mod = mod
        result.minDmg = minDmg
        result.maxDmg = maxDmg
        result.avgDmg = avgHit
        result.minPostArmor = minDmg * armorMult
        result.maxPostArmor = maxDmg * armorMult
        result.avgPostArmor = avgHit * armorMult
        result.efficiency = (cost > 0) and (avgHit / cost) or 0
        result.efficiencyPostArmor = (cost > 0) and (result.avgPostArmor / cost) or 0

    elseif entry.type == "bear_swipe" then
        local mod = sfMod * natMod
        local singleHit = (entry.baseDmg + (entry.apRatio * totalAP)) * mod
        local targets = entry.targets or 3
        local cleaveTotal = singleHit * targets

        result.mod = mod
        result.singleHit = singleHit
        result.targets = targets
        result.cleaveTotal = cleaveTotal
        result.singlePostArmor = singleHit * armorMult
        result.cleavePostArmor = cleaveTotal * armorMult
        result.efficiencySingle = (cost > 0) and (singleHit / cost) or 0
        result.efficiencyCleave = (cost > 0) and (cleaveTotal / cost) or 0

    elseif entry.type == "bear_lacerate" then
        result.stacks = {}
        for s = 0, 5 do
            local totalBleed = entry.baseBleed + (entry.stackWeaponPct * avgDmg * s)
            local perTick = totalBleed / entry.ticks
            result.stacks[s] = {
                stacks = s,
                totalBleed = totalBleed,
                perTick = perTick,
                dpr = (cost > 0) and (totalBleed / cost) or 0,
            }
        end

    elseif entry.type == "cat_rake" then
        local mod = sfMod * natMod
        local directHit = (entry.baseDirect + (entry.directAP * totalAP)) * mod
        local bleedTotal = (entry.baseBleed + (entry.bleedAP * totalAP)) * mod
        local bleedTick = bleedTotal / entry.ticks
        local totalDmg = directHit + bleedTotal

        local directPostArmor = directHit * armorMult
        local totalPostArmor = directPostArmor + bleedTotal

        result.mod = mod
        result.directHit = directHit
        result.bleedTotal = bleedTotal
        result.bleedTick = bleedTick
        result.totalDmg = totalDmg
        result.directPostArmor = directPostArmor
        result.totalPostArmor = totalPostArmor
        result.efficiency = (cost > 0) and (totalDmg / cost) or 0
        result.efficiencyPostArmor = (cost > 0) and (totalPostArmor / cost) or 0

    elseif entry.type == "cat_pounce" then
        local bleedTotal = entry.baseBleed + (entry.bleedAP * totalAP)
        local bleedTick = bleedTotal / entry.ticks
        result.bleedTotal = bleedTotal
        result.bleedTick = bleedTick
        result.ticks = entry.ticks
        result.duration = entry.duration
        result.efficiency = (cost > 0) and (bleedTotal / cost) or 0

    elseif entry.type == "cat_rip" then
        result.comboPoints = {}
        for cp = 1, 5 do
            local ratio = entry.apRatio[cp] or (0.04 * cp)
            local perTick = entry.baseTick + (entry.cpTickBonus * cp) + (ratio * totalAP)
            local totalBleed = perTick * entry.ticks
            result.comboPoints[cp] = {
                cp = cp,
                perTick = perTick,
                totalBleed = totalBleed,
                dpe = (cost > 0) and (totalBleed / cost) or 0,
            }
        end

    elseif entry.type == "cat_fb" then
        local mod = faMod * natMod
        local currentEnergy = 0
        local energyType = (Enum and Enum.PowerType and Enum.PowerType.Energy) or 3
        if type(UnitPower) == "function" then
            local ok, en = pcall(UnitPower, "player", energyType)
            if ok then currentEnergy = SafeNumber(en, 0) end
        end
        local extraEnergy = (stats.formKey == "CAT" and currentEnergy > cost) and (currentEnergy - cost) or 0
        local extraDmg = (extraEnergy * entry.energyMod) * mod
        local totalEnergyUsed = cost + extraEnergy

        result.mod = mod
        result.extraEnergy = extraEnergy
        result.extraDmg = extraDmg
        result.totalEnergyUsed = totalEnergyUsed
        result.comboPoints = {}

        for cp = 1, 5 do
            local minBaseNoExtra = (entry.minBase + (entry.perCP * cp) + (entry.apRatio * totalAP)) * mod
            local maxBaseNoExtra = (entry.maxBase + (entry.perCP * cp) + (entry.apRatio * totalAP)) * mod
            local avgNoExtra = (minBaseNoExtra + maxBaseNoExtra) / 2
            local minBase = minBaseNoExtra + extraDmg
            local maxBase = maxBaseNoExtra + extraDmg
            local avgHit = (minBase + maxBase) / 2
            result.comboPoints[cp] = {
                cp = cp,
                minDmg = minBase,
                maxDmg = maxBase,
                avgDmg = avgHit,
                avgBaseDmg = avgNoExtra,
                minPostArmor = minBase * armorMult,
                maxPostArmor = maxBase * armorMult,
                avgPostArmor = avgHit * armorMult,
                dpe = (totalEnergyUsed > 0) and (avgHit / totalEnergyUsed) or 0,
                dpeBase = (cost > 0) and (avgNoExtra / cost) or 0,
                dpeBasePostArmor = (cost > 0) and ((avgNoExtra * armorMult) / cost) or 0,
            }
        end

    elseif entry.type == "melee_strike" then
        local mult = entry.mult or 1.0
        local flat = entry.flatBonus or 0
        local minDmg = ((lowDmg * mult) + flat) * natMod
        local maxDmg = ((hiDmg * mult) + flat) * natMod
        local avgHit = (minDmg + maxDmg) / 2

        result.minDmg = minDmg
        result.maxDmg = maxDmg
        result.avgDmg = avgHit
        result.minPostArmor = minDmg * armorMult
        result.maxPostArmor = maxDmg * armorMult
        result.avgPostArmor = avgHit * armorMult
        result.efficiency = (cost > 0) and (avgHit / cost) or 0
        result.efficiencyPostArmor = (cost > 0) and (result.avgPostArmor / cost) or 0

    elseif entry.type == "ap_strike" then
        local apBonus = (entry.apRatio or 0) * totalAP
        local minDmg = ((entry.minBase or 0) + apBonus) * natMod
        local maxDmg = ((entry.maxBase or 0) + apBonus) * natMod
        local avgHit = (minDmg + maxDmg) / 2

        result.minDmg = minDmg
        result.maxDmg = maxDmg
        result.avgDmg = avgHit
        result.minPostArmor = minDmg * armorMult
        result.maxPostArmor = maxDmg * armorMult
        result.avgPostArmor = avgHit * armorMult
        result.efficiency = (cost > 0) and (avgHit / cost) or 0
        result.efficiencyPostArmor = (cost > 0) and (result.avgPostArmor / cost) or 0

    elseif entry.type == "melee_bleed" then
        local bleedTotal = (entry.baseBleed or 0) + ((entry.bleedAP or 0) * totalAP)
        local ticks = entry.ticks or 6
        local bleedTick = bleedTotal / ticks

        result.bleedTotal = bleedTotal
        result.bleedTick = bleedTick
        result.ticks = ticks
        result.duration = entry.duration or 18
        result.efficiency = (cost > 0) and (bleedTotal / cost) or 0
        result.efficiencyPostArmor = result.efficiency

    elseif entry.type == "rogue_evis" then
        result.comboPoints = {}
        for cp = 1, 5 do
            local apBonus = (entry.apPerCP or 0.03) * cp * totalAP
            local minDmg = (entry.minBase or 0) + ((entry.perCP or 0) * (cp - 1)) + apBonus
            local maxDmg = (entry.maxBase or 0) + ((entry.perCP or 0) * (cp - 1)) + apBonus
            local avgHit = (minDmg + maxDmg) / 2
            result.comboPoints[cp] = {
                cp = cp,
                minDmg = minDmg,
                maxDmg = maxDmg,
                avgDmg = avgHit,
                avgBaseDmg = avgHit,
                minPostArmor = minDmg * armorMult,
                maxPostArmor = maxDmg * armorMult,
                avgPostArmor = avgHit * armorMult,
                dpe = (cost > 0) and (avgHit / cost) or 0,
                dpeBase = (cost > 0) and (avgHit / cost) or 0,
                dpeBasePostArmor = (cost > 0) and ((avgHit * armorMult) / cost) or 0,
            }
        end

    elseif entry.type == "rogue_rupture" then
        result.comboPoints = {}
        local base5 = entry.base5 or 100
        for cp = 1, 5 do
            local scale = (0.20 + (0.16 * cp))
            local totalBleed = (base5 * scale) + (((entry.apRatio5 or 0.24) * (cp / 5)) * totalAP)
            local ticks = 3 + cp
            result.comboPoints[cp] = {
                cp = cp,
                perTick = totalBleed / ticks,
                totalBleed = totalBleed,
                dpe = (cost > 0) and (totalBleed / cost) or 0,
            }
        end

    elseif entry.type == "ranged_shot" then
        local rLow = stats.rangedLow or lowDmg
        local rHi = stats.rangedHi or hiDmg
        local flat = entry.flatBonus or 0
        local minDmg = rLow + flat
        local maxDmg = rHi + flat
        local avgHit = (minDmg + maxDmg) / 2
        local targets = entry.targets or 1

        result.targets = targets
        result.minDmg = minDmg
        result.maxDmg = maxDmg
        result.avgDmg = avgHit
        result.cleaveTotal = avgHit * targets
        result.minPostArmor = minDmg * armorMult
        result.maxPostArmor = maxDmg * armorMult
        result.avgPostArmor = avgHit * armorMult
        result.cleavePostArmor = result.avgPostArmor * targets
        result.efficiency = (cost > 0) and (avgHit / cost) or 0
        result.efficiencyPostArmor = (cost > 0) and (result.avgPostArmor / cost) or 0
        result.efficiencyCleave = (cost > 0) and (result.cleaveTotal / cost) or 0

    elseif entry.type == "ranged_arcane" then
        local rap = stats.rangedAP or totalAP
        local dmg = (entry.baseDmg or 0) + ((entry.rapRatio or 0.15) * rap)

        result.minDmg = dmg
        result.maxDmg = dmg
        result.avgDmg = dmg
        result.minPostArmor = dmg
        result.maxPostArmor = dmg
        result.avgPostArmor = dmg
        result.efficiency = (cost > 0) and (dmg / cost) or 0
        result.efficiencyPostArmor = result.efficiency

    elseif entry.type == "ranged_dot" then
        local rap = stats.rangedAP or totalAP
        local totalDot = (entry.baseTotal or 0) + ((entry.rapRatio or 0.10) * rap)
        local ticks = entry.ticks or 5

        result.totalDot = totalDot
        result.perTick = totalDot / ticks
        result.ticks = ticks
        result.duration = entry.duration or 15
        result.efficiency = (cost > 0) and (totalDot / cost) or 0
        result.efficiencyPostArmor = result.efficiency

    elseif entry.type == "spell_nuke" then
        local sp = (stats.spellPowerBySchool and stats.spellPowerBySchool[entry.school or 2]) or stats.maxSpellPower or 0
        local spBonus = (entry.spRatio or 0.43) * sp
        local minDmg = (entry.minBase or 0) + spBonus
        local maxDmg = (entry.maxBase or 0) + spBonus
        local avgHit = (minDmg + maxDmg) / 2
        local targets = entry.targets or 1
        local cleaveMult = entry.cleaveMult or targets

        result.targets = targets
        result.minDmg = minDmg
        result.maxDmg = maxDmg
        result.avgDmg = avgHit
        result.cleaveTotal = avgHit * cleaveMult
        result.dpm = (cost > 0) and (avgHit / cost) or 0
        result.dpmCleave = (cost > 0) and (result.cleaveTotal / cost) or 0

    elseif entry.type == "spell_dot" then
        local sp = (stats.spellPowerBySchool and stats.spellPowerBySchool[entry.school or 6]) or stats.maxSpellPower or 0
        local totalDot = (entry.baseTotal or 0) + ((entry.spRatio or 1.0) * sp)
        local ticks = entry.ticks or 6

        result.totalDot = totalDot
        result.perTick = totalDot / ticks
        result.ticks = ticks
        result.duration = entry.duration or 18
        result.dpm = (cost > 0) and (totalDot / cost) or 0

    elseif entry.type == "spell_hybrid" then
        local sp = (stats.spellPowerBySchool and stats.spellPowerBySchool[entry.school or 3]) or stats.maxSpellPower or 0
        local minDirect = (entry.minDirect or 0) + ((entry.directSP or 0.2) * sp)
        local maxDirect = (entry.maxDirect or 0) + ((entry.directSP or 0.2) * sp)
        local avgDirect = (minDirect + maxDirect) / 2
        local dotTotal = (entry.baseDot or 0) + ((entry.dotSP or 0.5) * sp)
        local ticks = entry.ticks or 4
        local totalDmg = avgDirect + dotTotal

        result.directHit = avgDirect
        result.dotTotal = dotTotal
        result.dotTick = dotTotal / ticks
        result.ticks = ticks
        result.duration = entry.duration or 12
        result.totalDmg = totalDmg
        result.dpm = (cost > 0) and (totalDmg / cost) or 0
    end

    return result
end

-- ============================================================================
-- DYNAMIC SKILL PRIORITY RANKING (DPR / DPE / DPM)
-- ============================================================================
function FeralCalc:GetSkillPriorityList(stats)
    stats = stats or self:GetMitigationStats()
    if not self.HighestKnownRankByName or not next(self.HighestKnownRankByName) then
        self:ScanSpellbook()
    end

    local known = self.HighestKnownRankByName or {}
    local hasAnyKnown = (next(known) ~= nil)
    local classFile = stats.classFile
    local formKey = stats.formKey

    local function GetKnownOrFallback(spellName)
        if known[spellName] then
            return known[spellName]
        end
        if not hasAnyKnown then
            return { name = spellName, rank = 1, spellID = nil, subText = "Rank 1" }
        end
        return nil
    end

    local list = {}
    local unitLabel = "DPR"
    local modeLabel = "Bear Form"

    if classFile == "DRUID" and formKey == "CAT" then
        unitLabel = "DPE"
        modeLabel = "Cat Form"
        local catOrder = { "Ravage", "Pounce", "Shred", "Rake", "Claw", "Rip", "Ferocious Bite" }
        for _, name in ipairs(catOrder) do
            local sp = GetKnownOrFallback(name)
            if sp then
                local calc = self:GetAbilityDamage(sp.spellID, sp.name, sp.subText)
                if calc then
                    if calc.type == "cat_strike" or calc.type == "cat_shred" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPE",
                            avgDmg = calc.avgDmg,
                            eff = calc.efficiency,
                            effPostArmor = calc.efficiencyPostArmor,
                        })
                    elseif calc.type == "cat_rake" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPE",
                            avgDmg = calc.totalDmg,
                            eff = calc.efficiency,
                            effPostArmor = calc.efficiencyPostArmor,
                        })
                    elseif calc.type == "cat_pounce" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPE",
                            avgDmg = calc.bleedTotal,
                            eff = calc.efficiency,
                            effPostArmor = calc.efficiency,
                        })
                    elseif calc.type == "cat_rip" and calc.comboPoints and calc.comboPoints[5] then
                        local cp5 = calc.comboPoints[5]
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("Rip 5CP (R%d)", calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPE",
                            avgDmg = cp5.totalBleed,
                            eff = cp5.dpe,
                            effPostArmor = cp5.dpe,
                        })
                    elseif calc.type == "cat_fb" and calc.comboPoints and calc.comboPoints[5] then
                        local cp5 = calc.comboPoints[5]
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("Ferocious 5CP (R%d)", calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPE",
                            avgDmg = cp5.avgBaseDmg,
                            eff = cp5.dpeBase,
                            effPostArmor = cp5.dpeBasePostArmor,
                        })
                    end
                end
            end
        end

    elseif classFile == "WARRIOR" then
        unitLabel = "DPR"
        modeLabel = "Warrior"
        local warOrder = { "Revenge", "Overpower", "Shield Slam", "Bloodthirst", "Mortal Strike", "Heroic Strike", "Cleave", "Whirlwind", "Thunder Clap" }
        for _, name in ipairs(warOrder) do
            local sp = GetKnownOrFallback(name)
            if sp then
                local calc = self:GetAbilityDamage(sp.spellID, sp.name, sp.subText)
                if calc then
                    if calc.type == "war_revenge" or calc.type == "war_shield_slam" or calc.type == "war_strike"
                        or calc.type == "melee_strike" or calc.type == "ap_strike" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPR",
                            avgDmg = calc.avgDmg,
                            eff = calc.efficiency,
                            effPostArmor = calc.efficiencyPostArmor,
                        })
                    elseif calc.type == "war_cleave" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("Cleave 2T (R%d)", calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPR",
                            avgDmg = calc.cleaveTotal,
                            eff = calc.efficiencyCleave,
                            effPostArmor = (calc.cost > 0) and (calc.cleavePostArmor / calc.cost) or 0,
                        })
                    elseif calc.type == "bear_swipe" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("%s 4T (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPR",
                            avgDmg = calc.cleaveTotal,
                            eff = calc.efficiencyCleave,
                            effPostArmor = (calc.cost > 0) and (calc.cleavePostArmor / calc.cost) or 0,
                        })
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("%s 1T (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPR",
                            avgDmg = calc.singleHit,
                            eff = calc.efficiencySingle,
                            effPostArmor = (calc.cost > 0) and (calc.singlePostArmor / calc.cost) or 0,
                        })
                    end
                end
            end
        end

    elseif classFile == "PALADIN" then
        unitLabel = "DPM"
        modeLabel = "Paladin"
        local palOrder = { "Seal of Fury", "Seal of Righteousness", "Seal of Command", "Judgement", "Consecration", "Holy Shield", "Exorcism", "Holy Shock", "Hammer of Wrath", "Holy Wrath" }
        for _, name in ipairs(palOrder) do
            local sp = GetKnownOrFallback(name)
            if sp then
                local calc = self:GetAbilityDamage(sp.spellID, sp.name, sp.subText)
                if calc then
                    if calc.type == "pal_consecration" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("Consecration 3T (R%d)", calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPM",
                            avgDmg = calc.cleave3,
                            eff = calc.dpm3,
                            effPostArmor = calc.dpm3,
                        })
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("Consecration 1T (R%d)", calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPM",
                            avgDmg = calc.totalHoly,
                            eff = calc.dpm1,
                            effPostArmor = calc.dpm1,
                        })
                    elseif calc.type == "pal_holy_shield" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("Holy Shield 4x (R%d)", calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPM",
                            avgDmg = calc.totalAllCharges,
                            eff = calc.dpm,
                            effPostArmor = calc.dpm,
                        })
                    elseif calc.type == "pal_seal_sof" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("Seal of Fury (R%d)", calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPM",
                            avgDmg = calc.totalDmg,
                            eff = calc.dpm,
                            effPostArmor = calc.dpm,
                        })
                    elseif calc.type == "pal_seal_sor" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("Seal of Right. (R%d)", calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPM",
                            avgDmg = calc.totalDmg,
                            eff = calc.dpm,
                            effPostArmor = calc.dpm,
                        })
                    elseif calc.type == "pal_seal_soc" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("Seal of Cmd (R%d)", calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPM",
                            avgDmg = calc.totalDmg,
                            eff = calc.dpm,
                            effPostArmor = calc.dpm,
                        })
                    elseif calc.type == "pal_judgement" then
                        local jCost = calc.cost or 30
                        local sealDefs = {
                            { name = "Seal of Fury", short = "SoF" },
                            { name = "Seal of Righteousness", short = "SoR" },
                            { name = "Seal of Command", short = "SoC" },
                        }
                        local emitted = false
                        for _, sd in ipairs(sealDefs) do
                            local sealSp = known[sd.name]
                            if sealSp then
                                local sCalc = self:GetAbilityDamage(sealSp.spellID, sealSp.name, sealSp.subText)
                                if sCalc and sCalc.judgeAvg then
                                    local eff = (jCost > 0) and (sCalc.judgeAvg / jCost) or 0
                                    table.insert(list, {
                                        name = calc.name,
                                        displayName = string.format("Judgement (%s R%d)", sd.short, sCalc.rank or 1),
                                        rank = calc.rank,
                                        cost = jCost,
                                        unit = "DPM",
                                        avgDmg = sCalc.judgeAvg,
                                        eff = eff,
                                        effPostArmor = eff,
                                    })
                                    emitted = true
                                end
                            end
                        end
                        if not emitted then
                            table.insert(list, {
                                name = calc.name,
                                displayName = string.format("Judgement (%s)", calc.sealLabel or "SoR"),
                                rank = calc.rank,
                                cost = jCost,
                                unit = "DPM",
                                avgDmg = calc.avgDmg,
                                eff = calc.dpm,
                                effPostArmor = calc.dpm,
                            })
                        end
                    elseif calc.type == "pal_holy_nuke" then
                        if (calc.targets or 1) > 1 then
                            table.insert(list, {
                                name = calc.name,
                                displayName = string.format("%s %dT (R%d)", calc.name, calc.targets, calc.rank),
                                rank = calc.rank,
                                cost = calc.cost,
                                unit = "DPM",
                                avgDmg = calc.cleaveTotal,
                                eff = calc.dpmCleave,
                                effPostArmor = calc.dpmCleave,
                            })
                        end
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPM",
                            avgDmg = calc.avgDmg,
                            eff = calc.dpm,
                            effPostArmor = calc.dpm,
                        })
                    end
                end
            end
        end

    elseif classFile == "HUNTER" then
        unitLabel = "DPM"
        modeLabel = "Hunter"
        local hunterOrder = { "Aimed Shot", "Multi-Shot", "Serpent Sting", "Arcane Shot", "Raptor Strike", "Mongoose Bite" }
        for _, name in ipairs(hunterOrder) do
            local sp = GetKnownOrFallback(name)
            if sp then
                local calc = self:GetAbilityDamage(sp.spellID, sp.name, sp.subText)
                if calc then
                    if calc.type == "ranged_shot" then
                        if (calc.targets or 1) > 1 then
                            table.insert(list, {
                                name = calc.name,
                                displayName = string.format("%s %dT (R%d)", calc.name, calc.targets, calc.rank),
                                rank = calc.rank,
                                cost = calc.cost,
                                unit = "DPM",
                                avgDmg = calc.cleaveTotal,
                                eff = calc.efficiencyCleave,
                                effPostArmor = (calc.cost > 0) and (calc.cleavePostArmor / calc.cost) or 0,
                            })
                        end
                        table.insert(list, {
                            name = calc.name,
                            displayName = (calc.targets or 1) > 1 and string.format("%s 1T (R%d)", calc.name, calc.rank) or string.format("%s (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPM",
                            avgDmg = calc.avgDmg,
                            eff = calc.efficiency,
                            effPostArmor = calc.efficiencyPostArmor,
                        })
                    elseif calc.type == "ranged_dot" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPM",
                            avgDmg = calc.totalDot,
                            eff = calc.efficiency,
                            effPostArmor = calc.efficiencyPostArmor,
                        })
                    else
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPM",
                            avgDmg = calc.avgDmg,
                            eff = calc.efficiency,
                            effPostArmor = calc.efficiencyPostArmor,
                        })
                    end
                end
            end
        end

    elseif classFile == "SHAMAN" or classFile == "WARLOCK" or classFile == "MAGE" or classFile == "PRIEST"
        or (classFile == "DRUID" and formKey ~= "BEAR" and formKey ~= "DIRE_BEAR" and formKey ~= "CAT") then
        unitLabel = "DPM"
        local pool = {}
        if classFile == "SHAMAN" then
            modeLabel = "Shaman"
            pool = { "Lightning Bolt", "Chain Lightning", "Flame Shock", "Earth Shock", "Frost Shock", "Stormstrike" }
        elseif classFile == "WARLOCK" then
            modeLabel = "Warlock"
            pool = { "Curse of Agony", "Corruption", "Siphon Life", "Immolate", "Shadow Bolt", "Soul Fire", "Searing Pain", "Shadowburn", "Drain Life" }
        elseif classFile == "MAGE" then
            modeLabel = "Mage"
            pool = { "Frostbolt", "Fireball", "Scorch", "Fire Blast", "Arcane Missiles" }
        elseif classFile == "PRIEST" then
            modeLabel = "Priest"
            pool = { "Shadow Word: Pain", "Mind Flay", "Holy Fire", "Smite", "Mind Blast" }
        else
            modeLabel = (formKey == "MOONKIN") and "Moonkin" or "Caster Druid"
            pool = { "Starfire", "Wrath", "Moonfire", "Insect Swarm" }
        end

        for _, name in ipairs(pool) do
            local sp = GetKnownOrFallback(name)
            if sp then
                local calc = self:GetAbilityDamage(sp.spellID, sp.name, sp.subText)
                if calc then
                    if calc.type == "spell_nuke" then
                        if (calc.targets or 1) > 1 then
                            table.insert(list, {
                                name = calc.name,
                                displayName = string.format("%s %dT (R%d)", calc.name, calc.targets, calc.rank),
                                rank = calc.rank,
                                cost = calc.cost,
                                unit = "DPM",
                                avgDmg = calc.cleaveTotal,
                                eff = calc.dpmCleave,
                                effPostArmor = calc.dpmCleave,
                            })
                        end
                        table.insert(list, {
                            name = calc.name,
                            displayName = (calc.targets or 1) > 1 and string.format("%s 1T (R%d)", calc.name, calc.rank) or string.format("%s (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPM",
                            avgDmg = calc.avgDmg,
                            eff = calc.dpm,
                            effPostArmor = calc.dpm,
                        })
                    elseif calc.type == "spell_dot" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPM",
                            avgDmg = calc.totalDot,
                            eff = calc.dpm,
                            effPostArmor = calc.dpm,
                        })
                    elseif calc.type == "spell_hybrid" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPM",
                            avgDmg = calc.totalDmg,
                            eff = calc.dpm,
                            effPostArmor = calc.dpm,
                        })
                    elseif calc.type == "melee_strike" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPM",
                            avgDmg = calc.avgDmg,
                            eff = calc.efficiency,
                            effPostArmor = calc.efficiencyPostArmor,
                        })
                    end
                end
            end
        end

    elseif classFile == "ROGUE" then
        unitLabel = "DPE"
        modeLabel = "Rogue"
        local rogueOrder = { "Ambush", "Backstab", "Riposte", "Rupture", "Garrote", "Eviscerate", "Sinister Strike", "Ghostly Strike", "Hemorrhage" }
        for _, name in ipairs(rogueOrder) do
            local sp = GetKnownOrFallback(name)
            if sp then
                local calc = self:GetAbilityDamage(sp.spellID, sp.name, sp.subText)
                if calc then
                    if calc.type == "melee_strike" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPE",
                            avgDmg = calc.avgDmg,
                            eff = calc.efficiency,
                            effPostArmor = calc.efficiencyPostArmor,
                        })
                    elseif calc.type == "melee_bleed" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPE",
                            avgDmg = calc.bleedTotal,
                            eff = calc.efficiency,
                            effPostArmor = calc.efficiency,
                        })
                    elseif calc.type == "rogue_rupture" and calc.comboPoints and calc.comboPoints[5] then
                        local cp5 = calc.comboPoints[5]
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("Rupture 5CP (R%d)", calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPE",
                            avgDmg = cp5.totalBleed,
                            eff = cp5.dpe,
                            effPostArmor = cp5.dpe,
                        })
                    elseif calc.type == "rogue_evis" and calc.comboPoints and calc.comboPoints[5] then
                        local cp5 = calc.comboPoints[5]
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("Eviscerate 5CP (R%d)", calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPE",
                            avgDmg = cp5.avgBaseDmg,
                            eff = cp5.dpeBase,
                            effPostArmor = cp5.dpeBasePostArmor,
                        })
                    end
                end
            end
        end

    else
        -- Default / Druid Bear & Dire Bear Form
        unitLabel = "DPR"
        modeLabel = "Bear Form"
        local bearOrder = { "Primal Bite", "Maul", "Lacerate", "Swipe" }
        for _, name in ipairs(bearOrder) do
            local sp = GetKnownOrFallback(name)
            if sp then
                local calc = self:GetAbilityDamage(sp.spellID, sp.name, sp.subText)
                if calc then
                    if calc.type == "bear_strike" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPR",
                            avgDmg = calc.avgDmg,
                            eff = calc.efficiency,
                            effPostArmor = calc.efficiencyPostArmor,
                        })
                    elseif calc.type == "bear_lacerate" and calc.stacks then
                        local s5 = calc.stacks[5]
                        if s5 then
                            table.insert(list, {
                                name = calc.name,
                                displayName = string.format("Lacerate 5x (R%d)", calc.rank),
                                rank = calc.rank,
                                cost = calc.cost,
                                unit = "DPR",
                                avgDmg = s5.totalBleed,
                                eff = s5.dpr,
                                effPostArmor = s5.dpr,
                            })
                        end
                    elseif calc.type == "bear_swipe" then
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("Swipe 3T (R%d)", calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPR",
                            avgDmg = calc.cleaveTotal,
                            eff = calc.efficiencyCleave,
                            effPostArmor = (calc.cost > 0) and (calc.cleavePostArmor / calc.cost) or 0,
                        })
                        table.insert(list, {
                            name = calc.name,
                            displayName = string.format("Swipe 1T (R%d)", calc.rank),
                            rank = calc.rank,
                            cost = calc.cost,
                            unit = "DPR",
                            avgDmg = calc.singleHit,
                            eff = calc.efficiencySingle,
                            effPostArmor = (calc.cost > 0) and (calc.singlePostArmor / calc.cost) or 0,
                        })
                    end
                end
            end
        end
    end

    table.sort(list, function(a, b)
        if math.abs((a.eff or 0) - (b.eff or 0)) > 0.001 then
            return (a.eff or 0) > (b.eff or 0)
        end
        return (a.avgDmg or 0) > (b.avgDmg or 0)
    end)

    return list, unitLabel, modeLabel
end

-- ============================================================================
-- DYNAMIC THREAT PRIORITY RANKING (TPR for Bear/Warrior, TPM for Paladin/Shaman)
-- ============================================================================
function FeralCalc:GetThreatPriorityList(stats)
    stats = stats or self:GetMitigationStats()
    if not self.HighestKnownRankByName or not next(self.HighestKnownRankByName) then
        self:ScanSpellbook()
    end

    local known = self.HighestKnownRankByName or {}
    local hasAnyKnown = (next(known) ~= nil)
    local classFile = stats.classFile
    local formKey = stats.formKey
    local talents = stats.talents or {}

    local function GetKnownOrFallback(spellName)
        if known[spellName] then
            return known[spellName]
        end
        if not hasAnyKnown then
            return { name = spellName, rank = 1, spellID = nil, subText = "Rank 1" }
        end
        return nil
    end

    local list = {}
    local unitLabel = "TPR"
    local modeLabel = "Bear Threat"

    if classFile == "WARRIOR" then
        unitLabel = "TPR"
        local isDefStance = (formKey == "DEFENSIVE_STANCE")
        local stanceMult = isDefStance and (1.30 * (1 + 0.03 * (talents.defiance or 0)))
            or ((formKey == "BERSERKER_STANCE" or formKey == "BATTLE_STANCE") and 0.80 or 1.00)
        modeLabel = isDefStance and "Warrior (Def)" or "Warrior"

        local revengeFlat = { [1]=155, [2]=195, [3]=235, [4]=275, [5]=315, [6]=355 }
        local slamFlat    = { [1]=175, [2]=200, [3]=225, [4]=250 }
        local hsFlat      = { [1]=20, [2]=32, [3]=45, [4]=60, [5]=78, [6]=98, [7]=118, [8]=145, [9]=175 }

        local warPool = { "Revenge", "Shield Slam", "Sunder Armor", "Heroic Strike", "Thunder Clap", "Cleave" }
        for _, name in ipairs(warPool) do
            local sp = GetKnownOrFallback(name)
            if sp then
                local calc = self:GetAbilityDamage(sp.spellID, sp.name, sp.subText)
                if calc then
                    local cost = calc.cost or 0
                    if calc.type == "war_revenge" then
                        local threat = ((calc.avgDmg or 0) + (revengeFlat[calc.rank or 1] or 155)) * stanceMult
                        table.insert(list, {
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            unit = "TPR",
                            threat = threat,
                            eff = (cost > 0) and (threat / cost) or 0,
                        })
                    elseif calc.type == "war_shield_slam" then
                        local threat = ((calc.avgDmg or 0) + (slamFlat[calc.rank or 1] or 175)) * stanceMult
                        table.insert(list, {
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            unit = "TPR",
                            threat = threat,
                            eff = (cost > 0) and (threat / cost) or 0,
                        })
                    elseif calc.type == "war_sunder" then
                        local threat = (calc.entry.flatThreat or 260) * stanceMult
                        table.insert(list, {
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            unit = "TPR",
                            threat = threat,
                            eff = (cost > 0) and (threat / cost) or 0,
                        })
                    elseif calc.type == "war_strike" then
                        local threat = ((calc.avgDmg or 0) + (hsFlat[calc.rank or 1] or 20)) * stanceMult
                        table.insert(list, {
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            unit = "TPR",
                            threat = threat,
                            eff = (cost > 0) and (threat / cost) or 0,
                        })
                    elseif calc.type == "bear_swipe" then
                        local t4 = (calc.cleaveTotal or 0) * 1.75 * stanceMult
                        local t1 = (calc.singleHit or 0) * 1.75 * stanceMult
                        table.insert(list, {
                            displayName = string.format("Thunder Clap 4T (R%d)", calc.rank),
                            unit = "TPR",
                            threat = t4,
                            eff = (cost > 0) and (t4 / cost) or 0,
                        })
                        table.insert(list, {
                            displayName = string.format("Thunder Clap 1T (R%d)", calc.rank),
                            unit = "TPR",
                            threat = t1,
                            eff = (cost > 0) and (t1 / cost) or 0,
                        })
                    elseif calc.type == "war_cleave" then
                        local threat = ((calc.cleaveTotal or 0) + 100) * stanceMult
                        table.insert(list, {
                            displayName = string.format("Cleave 2T (R%d)", calc.rank),
                            unit = "TPR",
                            threat = threat,
                            eff = (cost > 0) and (threat / cost) or 0,
                        })
                    end
                end
            end
        end

    elseif classFile == "PALADIN" then
        unitLabel = "TPM"
        local hasRF = (formKey == "PALADIN_RF")
        local _, rfMult = self:GetRighteousFuryMultipliers(talents)
        modeLabel = hasRF and "Paladin [RF]" or "Paladin"

        local palPool = { "Seal of Fury", "Seal of Righteousness", "Seal of Command", "Judgement", "Holy Shield", "Consecration", "Exorcism", "Holy Shock", "Hammer of Wrath", "Holy Wrath" }
        for _, name in ipairs(palPool) do
            local sp = GetKnownOrFallback(name)
            if sp then
                local calc = self:GetAbilityDamage(sp.spellID, sp.name, sp.subText)
                if calc then
                    local cost = calc.cost or 0
                    if calc.type == "pal_holy_shield" then
                        local threat = (calc.totalAllCharges or 0) * 1.20 * rfMult
                        table.insert(list, {
                            displayName = string.format("Holy Shield 4x (R%d)", calc.rank),
                            unit = "TPM",
                            threat = threat,
                            eff = (cost > 0) and (threat / cost) or 0,
                        })
                    elseif calc.type == "pal_consecration" then
                        local t3 = (calc.cleave3 or 0) * rfMult
                        local t1 = (calc.totalHoly or 0) * rfMult
                        table.insert(list, {
                            displayName = string.format("Consecration 3T (R%d)", calc.rank),
                            unit = "TPM",
                            threat = t3,
                            eff = (cost > 0) and (t3 / cost) or 0,
                        })
                        table.insert(list, {
                            displayName = string.format("Consecration 1T (R%d)", calc.rank),
                            unit = "TPM",
                            threat = t1,
                            eff = (cost > 0) and (t1 / cost) or 0,
                        })
                    elseif calc.type == "pal_seal_sof" then
                        local threat = (calc.totalDmg or 0) * rfMult
                        table.insert(list, {
                            displayName = string.format("Seal of Fury (R%d)", calc.rank),
                            unit = "TPM",
                            threat = threat,
                            eff = (cost > 0) and (threat / cost) or 0,
                        })
                    elseif calc.type == "pal_seal_sor" then
                        local threat = (calc.totalDmg or 0) * rfMult
                        table.insert(list, {
                            displayName = string.format("Seal of Right. (R%d)", calc.rank),
                            unit = "TPM",
                            threat = threat,
                            eff = (cost > 0) and (threat / cost) or 0,
                        })
                    elseif calc.type == "pal_seal_soc" then
                        local threat = (calc.totalDmg or 0) * rfMult
                        table.insert(list, {
                            displayName = string.format("Seal of Cmd (R%d)", calc.rank),
                            unit = "TPM",
                            threat = threat,
                            eff = (cost > 0) and (threat / cost) or 0,
                        })
                    elseif calc.type == "pal_judgement" then
                        local sealDefs = {
                            { name = "Seal of Fury", short = "SoF" },
                            { name = "Seal of Righteousness", short = "SoR" },
                            { name = "Seal of Command", short = "SoC" },
                        }
                        local emitted = false
                        for _, sd in ipairs(sealDefs) do
                            local sealSp = known[sd.name]
                            if sealSp then
                                local sCalc = self:GetAbilityDamage(sealSp.spellID, sealSp.name, sealSp.subText)
                                if sCalc and sCalc.judgeAvg then
                                    local threat = sCalc.judgeAvg * rfMult
                                    table.insert(list, {
                                        displayName = string.format("Judgement (%s R%d)", sd.short, sCalc.rank or 1),
                                        unit = "TPM",
                                        threat = threat,
                                        eff = (cost > 0) and (threat / cost) or 0,
                                    })
                                    emitted = true
                                end
                            end
                        end
                        if not emitted then
                            local threat = (calc.avgDmg or 0) * rfMult
                            table.insert(list, {
                                displayName = string.format("Judgement (%s)", calc.sealLabel or "SoR"),
                                unit = "TPM",
                                threat = threat,
                                eff = (cost > 0) and (threat / cost) or 0,
                            })
                        end
                    elseif calc.type == "pal_holy_nuke" then
                        if (calc.targets or 1) > 1 then
                            local tc = (calc.cleaveTotal or 0) * rfMult
                            table.insert(list, {
                                displayName = string.format("%s %dT (R%d)", calc.name, calc.targets, calc.rank),
                                unit = "TPM",
                                threat = tc,
                                eff = (cost > 0) and (tc / cost) or 0,
                            })
                        end
                        local threat = (calc.avgDmg or 0) * rfMult
                        table.insert(list, {
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            unit = "TPM",
                            threat = threat,
                            eff = (cost > 0) and (threat / cost) or 0,
                        })
                    end
                end
            end
        end

    elseif classFile == "SHAMAN" then
        unitLabel = "TPM"
        modeLabel = "Shaman Threat"
        local shamPool = { "Earth Shock", "Lightning Bolt", "Chain Lightning", "Flame Shock", "Frost Shock", "Stormstrike" }
        for _, name in ipairs(shamPool) do
            local sp = GetKnownOrFallback(name)
            if sp then
                local calc = self:GetAbilityDamage(sp.spellID, sp.name, sp.subText)
                if calc then
                    local cost = calc.cost or 0
                    if calc.name == "Earth Shock" then
                        local threat = (calc.avgDmg or 0) * 2.0 -- Earth Shock causes 2x high threat
                        table.insert(list, {
                            displayName = string.format("Earth Shock 2x (R%d)", calc.rank),
                            unit = "TPM",
                            threat = threat,
                            eff = (cost > 0) and (threat / cost) or 0,
                        })
                    elseif calc.type == "spell_nuke" then
                        if (calc.targets or 1) > 1 then
                            local tc = (calc.cleaveTotal or 0)
                            table.insert(list, {
                                displayName = string.format("%s %dT (R%d)", calc.name, calc.targets, calc.rank),
                                unit = "TPM",
                                threat = tc,
                                eff = (cost > 0) and (tc / cost) or 0,
                            })
                        end
                        local t1 = (calc.avgDmg or 0)
                        table.insert(list, {
                            displayName = (calc.targets or 1) > 1 and string.format("%s 1T (R%d)", calc.name, calc.rank) or string.format("%s (R%d)", calc.name, calc.rank),
                            unit = "TPM",
                            threat = t1,
                            eff = (cost > 0) and (t1 / cost) or 0,
                        })
                    elseif calc.type == "spell_hybrid" then
                        local threat = (calc.totalDmg or 0)
                        table.insert(list, {
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            unit = "TPM",
                            threat = threat,
                            eff = (cost > 0) and (threat / cost) or 0,
                        })
                    elseif calc.type == "melee_strike" then
                        local threat = (calc.avgDmg or 0)
                        table.insert(list, {
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            unit = "TPM",
                            threat = threat,
                            eff = (cost > 0) and (threat / cost) or 0,
                        })
                    end
                end
            end
        end

    elseif classFile == "DRUID" and (formKey == "BEAR" or formKey == "DIRE_BEAR") then
        -- Druid Bear / Dire Bear Form
        unitLabel = "TPR"
        modeLabel = "Bear Threat"
        local bearThreatMult = 1.30 * (1 + 0.03 * (talents.feralInstinct or 0))
        local lacerateFlat = { [1]=180, [2]=230, [3]=285 }
        local bearPool = { "Maul", "Primal Bite", "Lacerate", "Swipe" }

        for _, name in ipairs(bearPool) do
            local sp = GetKnownOrFallback(name)
            if sp then
                local calc = self:GetAbilityDamage(sp.spellID, sp.name, sp.subText)
                if calc then
                    local cost = calc.cost or 0
                    if calc.type == "bear_strike" then
                        local mult = (calc.name == "Maul") and 1.75 or 1.30
                        local threat = (calc.avgDmg or 0) * mult * bearThreatMult
                        table.insert(list, {
                            displayName = string.format("%s (R%d)", calc.name, calc.rank),
                            unit = "TPR",
                            threat = threat,
                            eff = (cost > 0) and (threat / cost) or 0,
                        })
                    elseif calc.type == "bear_lacerate" and calc.stacks and calc.stacks[5] then
                        local flat = lacerateFlat[calc.rank or 1] or 285
                        local bleedThreat = (calc.stacks[5].totalBleed or 0) * 0.5
                        local threat = (flat + bleedThreat) * bearThreatMult
                        table.insert(list, {
                            displayName = string.format("Lacerate 5x (R%d)", calc.rank),
                            unit = "TPR",
                            threat = threat,
                            eff = (cost > 0) and (threat / cost) or 0,
                        })
                    elseif calc.type == "bear_swipe" then
                        local t3 = (calc.cleaveTotal or 0) * bearThreatMult
                        local t1 = (calc.singleHit or 0) * bearThreatMult
                        table.insert(list, {
                            displayName = string.format("Swipe 3T (R%d)", calc.rank),
                            unit = "TPR",
                            threat = t3,
                            eff = (cost > 0) and (t3 / cost) or 0,
                        })
                        table.insert(list, {
                            displayName = string.format("Swipe 1T (R%d)", calc.rank),
                            unit = "TPR",
                            threat = t1,
                            eff = (cost > 0) and (t1 / cost) or 0,
                        })
                    end
                end
            end
        end

    else
        -- Hunter, Warlock, Mage, Priest, Rogue, Cat/Caster Druid
        local dmgList, dmgUnit, dmgMode = self:GetSkillPriorityList(stats)
        unitLabel = (dmgUnit == "DPE") and "TPE" or "TPM"
        modeLabel = dmgMode .. " Threat"
        for _, item in ipairs(dmgList) do
            local threatMult = 1.00
            if item.name == "Searing Pain" then
                threatMult = 2.00
            elseif classFile == "ROGUE" or (classFile == "DRUID" and formKey == "CAT") then
                threatMult = 0.71
            end
            local threat = (item.avgDmg or 0) * threatMult
            local eff = ((item.cost or 0) > 0) and (threat / item.cost) or ((item.eff or 0) * threatMult)
            table.insert(list, {
                displayName = item.displayName,
                unit = unitLabel,
                threat = threat,
                eff = eff,
            })
        end
    end

    table.sort(list, function(a, b)
        if math.abs((a.eff or 0) - (b.eff or 0)) > 0.001 then
            return (a.eff or 0) > (b.eff or 0)
        end
        return (a.threat or 0) > (b.threat or 0)
    end)

    return list, unitLabel, modeLabel
end

-- ============================================================================
-- DEBUG / DIAGNOSTIC DUMP (/ft debug and /fc debug)
-- ============================================================================
function FeralCalc:DumpDebugInfo()
    self:Print("=== WoW: Forever Live Tank Diagnostic Dump ===")
    local stats = self:GetMitigationStats()
    self:Print(string.format(
        "Class: %s | Form/Stance: %s (Index=%d)",
        stats.className, stats.formName, stats.formIndex or 0
    ))
    self:Print(string.format(
        "UnitDamage: %.1f - %.1f (Avg=%.1f, Speed=%.2fs, PercentMod=%.2f)",
        stats.lowDmg, stats.hiDmg, stats.avgDmg, stats.mainSpeed, stats.percentMod
    ))
    self:Print(string.format(
        "AttackPower: %d | Crit: %.2f%% | Melee Hit: +%.2f%% (Mod=+%.2f%%, Rating=+%.2f%%) | Spell Hit: +%.2f%% (Mod=+%.2f%%, Rating=+%.2f%%, SchoolTal=+%.1f%%) | Forever=%s",
        stats.totalAP, stats.meleeCritPct,
        stats.meleeHitPct, stats.hitMod or 0, stats.meleeHitRating or 0,
        stats.spellHitPct, stats.spellHitMod or 0, stats.spellHitRating or 0, stats.talentSpellHit or 0,
        tostring(stats.isForever)
    ))
    if stats.classFile == "PALADIN" and stats.paladinSP then
        local p = stats.paladinSP
        self:Print(string.format(
            "Paladin Holy SP: +%d (General=%d, HolyOnly=%d) | HolyDPS=+%.1f | RF=%s (ImpRF %d/3, %.2fx Holy, ActiveTPS=+%.1f)",
            p.holySP or 0, p.generalSP or 0, p.holyOnlySP or 0, p.holyDPS or 0,
            p.hasRF and "ON" or "OFF", p.impRFRank or 0, p.activeRfHolyMult or 1.0, p.activeHolyTPS or 0
        ))
    end
    self:Print(string.format(
        "UnitArmor: Effective=%d (Base=%d) -> DR60=%.2f%%, DR63=%.2f%%",
        stats.effectiveArmor, stats.baseArmor, stats.dr60Pct, stats.dr63Pct
    ))
    self:Print(string.format(
        "Defense: %d (%d+%.1f) [Rating=+%.1f, GearFlat=+%d, Talent=+%d, Src=%s] | Dodge=%.2f%% | Parry=%.2f%% | Block=%.2f%% | Miss=%.2f%% | Table=%.2f%%",
        stats.totalDefense, stats.baseDefense, stats.armorDefense,
        stats.defenseFromRating or 0, stats.defenseFromGearFlat or 0, stats.defenseFromTalents or 0, tostring(stats.defenseSource or "?"),
        stats.dodgePct, stats.parryPct, stats.blockPct, stats.bossMissPct, stats.combatTablePct
    ))
    self:Print(string.format(
        "HP5: %d (Gear=%d, Buff=%d, %.1f HPS) | 1%% Dodge Break-Even: %.0f post-armor DPS",
        math.floor((stats.totalHP5 or stats.gearHP5 or 0) + 0.5),
        math.floor((stats.gearOnlyHP5 or 0) + 0.5),
        math.floor((stats.buffHP5 or 0) + 0.5),
        stats.gearHPS or 0,
        stats.hp5BreakEvenPostArmorDPS or 0
    ))

    self:Print("--- Discovered Talents ---")
    local tabSummary = {}
    for k, pts in pairs(stats.talents.tabPoints or {}) do
        local tName = (stats.talents.tabNames and stats.talents.tabNames[k]) or ("Tab " .. tostring(k))
        table.insert(tabSummary, string.format("%s=%d", tName, pts))
    end
    self:Print(string.format("  Trees: %s | IsTankSpec=%s", (#tabSummary > 0 and table.concat(tabSummary, ", ") or "none"), tostring(self:IsTankSpecByTalents(stats.classFile, stats.talents))))
    if #stats.talents.discovered == 0 then
        self:Print("  (No active or tracked talents found)")
    else
        for _, t in ipairs(stats.talents.discovered) do
            self:Print(string.format(
                "  [Tree/Tab %s, Node/Idx %s] %s: %d/%d",
                tostring(t.tab), tostring(t.index), t.name, t.rank, t.maxRank
            ))
        end
    end

    self:Print("--- Spellbook Tank/Feral Spell IDs ---")
    local allSpells = self:ScanSpellbook()
    local foundSpells = 0
    for _, sp in ipairs(allSpells) do
        if self:GetSpellEntry(sp.spellID, sp.name, sp.subText) then
            foundSpells = foundSpells + 1
            self:Print(string.format(
                "  %s (%s) -> SpellID = %s",
                sp.name, sp.subText ~= "" and sp.subText or "No Rank", tostring(sp.spellID)
            ))
        end
    end
    if foundSpells == 0 then
        self:Print("  (No tracked Tank/Feral spells found in current spellbook)")
    end
end
