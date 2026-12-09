local T = Angleur_Translate

local colorYello = CreateColor(1.0, 0.82, 0.0)
local colorBlu = CreateColor(0.61, 0.85, 0.92)
local colorGreen = CreateColor(0, 1, 0)

-- 'ang' is the angleur namespace
local addonName, ang = ...

ang.pr = CreateFromMixins(CallbackRegistryMixin)
ang.pr:OnLoad()
ang.pr:SetUndefinedEventsAllowed(true)
local pr = ang.pr

function Angleur_SharePrivateRegistryWithPlugins()
    return ang.pr
end

ang.logicVars = {}
ang.retail = {}
ang.mists = {}
ang.vanilla = {}
ang.camelot = {}
ang.addonLoaded = false

ang.loadedPlugins = {}
ang.loadedPlugins.undang = false
ang.loadedPlugins.niche = false

ang.otherAddons = {}
ang.otherAddons.opie = false
ang.otherAddons.plater = false
ang.otherAddons.toyboxEnhanced = false

angleurDelayers = CreateFramePool("Frame", angleurDelayers, nil, function(framePool, frame)
    frame:ClearAllPoints()
    frame:SetScript("OnUpdate", nil)
    frame:Hide()
end)

Angleur_ReusablePictureTooltip = CreateFrame("GameTooltip", "Angleur_ReusablePictureTooltip", UIParent, "Legolando_PictureTooltipTemplate_Angleur")
Angleur_ReusableSleepAnimFrame = CreateFrame("Frame", "Angleur_ReusableSleepAnimationFrame", UIParent, "Legolando_SleepAnimFrameTemplate_Angleur")
Angleur_ReusableFrameAnchorableTooltip = CreateFrame("GameTooltip", "Angleur_ReusableFrameAnchorTooltip", UIParent, "Legolando_FrameAnchorableTooltipTemplate_Angleur")

-- Need to initialize AngleurAudio outside for 'Angleur_TempCVars's sake
AngleurAudio = {
    checkboxes = {},
    ultraFocusWhen = nil,
}
-- Tables that will be initialised: 
--   AngleurConfig = { ... }
--   AngleurClassicConfig = { ... }
--   AngleurCharacter = { ... }
--   Angleur_TinyOptions = { ... }
--   AngleurAudio = { ... }
--   AngleurMinimapButton = { ... }
--   AngleurTutorial = { ... }
function Init_AngleurSavedVariables()
    -- AngleurConfig
    if AngleurConfig == nil then
        AngleurConfig = {}
    end
    if AngleurConfig.ultraFocusAudioEnabled == nil then
        AngleurConfig.ultraFocusAudioEnabled = false
    end
    if AngleurConfig.ultraFocusAutoLootEnabled == nil then
        AngleurConfig.ultraFocusAutoLootEnabled = false
    end
    if AngleurConfig.chosenRaft == nil then
        AngleurConfig.chosenRaft = {toyID = 0, name = 0, dropDownID = 0}
    end
    if AngleurConfig.chosenCrateBobber == nil then
        AngleurConfig.chosenCrateBobber = {toyID = 0, name = 0, dropDownID = 0}
    end
    -- chosenBait = 0 --> no bait 
    if AngleurConfig.chosenBaitID == nil then
        AngleurConfig.chosenBaitID = 0
    end
    if AngleurConfig.doubleClickChosenID == nil then
        AngleurConfig.doubleClickChosenID = 2
    end
    if AngleurConfig.recastEnabled == nil then
        AngleurConfig.recastEnabled = false
    end

    -- AngleurClassicConfig
    local gameVersion = ang.gameVersion
    -- |FOREVER Bobber Scanner Removal|
    if gameVersion == 2 or gameVersion == 3 then
        if AngleurClassicConfig == nil then
            AngleurClassicConfig = {}
        end
        if AngleurClassicConfig.softInteract == nil then
            AngleurClassicConfig.softInteract = {}
        end
        if AngleurClassicConfig.softInteract.enabled == nil then
            AngleurClassicConfig.softInteract.enabled = false
        end
        if AngleurClassicConfig.softInteract.bobberScanner == nil then
            AngleurClassicConfig.softInteract.bobberScanner = false
        end
        if AngleurClassicConfig.softInteract.warningSound == nil then
            AngleurClassicConfig.softInteract.warningSound = false
        end
        if AngleurClassicConfig.softInteract.recastWhenOOB == nil then
            AngleurClassicConfig.softInteract.recastWhenOOB = false
        end
    end

    -- AngleurCharacter
    if AngleurCharacter == nil then
        AngleurCharacter = {}
    end
    if AngleurCharacter.sleeping == nil then
        AngleurCharacter.sleeping = false
    end
    if AngleurCharacter.angleurSet == nil then
        AngleurCharacter.angleurSet = false
    end

    -- Angleur_TinyOptions
    if Angleur_TinyOptions == nil then
        Angleur_TinyOptions = {}
    end
    if Angleur_TinyOptions.lootProtectionEnabled == nil then
        Angleur_TinyOptions.lootProtectionEnabled = true
    end
    if Angleur_TinyOptions.turnOffSoftInteract == nil then
        Angleur_TinyOptions.turnOffSoftInteract = true
    end
    if Angleur_TinyOptions.allowDismount == nil then
        Angleur_TinyOptions.allowDismount = false
    end
    if Angleur_TinyOptions.swimRelease == nil then
        Angleur_TinyOptions.swimRelease = true
    end
    if Angleur_TinyOptions.softTargetIcon == nil then
        Angleur_TinyOptions.softTargetIcon = true
    end
    if Angleur_TinyOptions.poleSleep == nil then
        Angleur_TinyOptions.poleSleep = true
    end
    if Angleur_TinyOptions.doubleClickWindow == nil then
        Angleur_TinyOptions.doubleClickWindow = 0.4
    end
    if Angleur_TinyOptions.visualScale == nil then
        Angleur_TinyOptions.visualScale = 1
    end
    if Angleur_TinyOptions.loginDisabled == nil then
        Angleur_TinyOptions.loginDisabled = false
    end
    if Angleur_TinyOptions.errorsDisabled == nil then
        Angleur_TinyOptions.errorsDisabled = true
    end
    if Angleur_TinyOptions.softIcon == nil then
        Angleur_TinyOptions.softIcon = true
    end
    if Angleur_TinyOptions.debugLevel == nil then
        Angleur_TinyOptions.debugLevel = 0
    end
    ang.debugLevel = Angleur_TinyOptions.debugLevel
    
    -- AngleurAudio
    if AngleurAudio == nil then
        AngleurAudio = {}
    end
    if AngleurAudio.ultraFocusMaster == nil then
        AngleurAudio.ultraFocusMaster = 1
    end
    if AngleurAudio.ultraFocusMusic == nil then
        AngleurAudio.ultraFocusMusic = 0
    end
    if AngleurAudio.ultraFocusSFX == nil then
        AngleurAudio.ultraFocusSFX = 1
    end
    if AngleurAudio.ultraFocusAmbience == nil then
        AngleurAudio.ultraFocusAmbience = 0
    end
    if AngleurAudio.ultraFocusDialog == nil then
        AngleurAudio.ultraFocusDialog = 0
    end
    -- Dropdown --
    if AngleurAudio.ultraFocusWhen == nil then
        AngleurAudio.ultraFocusWhen = 1
    end
    --------------
    if AngleurAudio.checkboxes == nil then
        AngleurAudio.checkboxes = {}
    end
    if AngleurAudio.checkboxes.toggleBG == nil then
        AngleurAudio.checkboxes.toggleBG = true
    end
    if AngleurAudio.checkboxes.recastReminder == nil then
        AngleurAudio.checkboxes.recastReminder = false
    end

    -- AngleurMinimapButton
    if AngleurMinimapButton == nil then
        AngleurMinimapButton = {}
    end
    if AngleurMinimapButton.show == nil then
        AngleurMinimapButton.show = true
    end

    -- AngleurTutorial
    if AngleurTutorial == nil then
        AngleurTutorial = {}
    end
    if AngleurTutorial.part == nil then
        AngleurTutorial.part = 1
    end
    if AngleurTutorial.attemptsRemaining == nil then
        AngleurTutorial.attemptsRemaining = 3
    end
    
    -- ___ Keybind Buttons ___
    Angleur_AngleurKey.savedVarTable = AngleurConfig
    Angleur_AngleurKey.keybindRef = "angleurKey"
    Angleur_AngleurKey.baseRef = "angleurKey_Base"

    Angleur_RecastKey.savedVarTable = AngleurConfig
    Angleur_RecastKey.keybindRef = "recastKey"
    -- _______________________
end

-- ************************************************************************************************************************************************************************************
-- *** TODO: Separate Vanilla and Forever for FishingPoleTable and FishingSpellTable once forever hits a year old(blizz might still add missing vanilla rods and spells to forever) ***
-- ************************************************************************************************************************************************************************************

-- Shared Vanilla and Forever
AngleurVanillaForever_FishingPoleTable = {
    -- Vanilla(and some shared Forever)
    6256,
    6365,
    6366,
    6367,
    12225,
    19022,
    19970,
    25978,
    44050,
    45120,
    45858,
    45991,
    45992,
    46337,
    52678,

    -- Forever only
    285094,
}

AngleurVanillaForever_FishingSpellTable = {
    -- __ Rank 1 to 4 ___
    7620,
    7731,
    7732,
    18248,
    -- __________________

    -- Misc
    33095,
    51294,
    88868,

    -- Forever only
    -- __ UNKNOWN | Called 'Fishing' (Diamond Icon on Wowhead) __
    1240948, -- Rank 1
    1240959, -- Rank 2
    1240970, -- Rank 3
    1240983, -- Rank 4 
    -- __________________________________________________________
}

AngleurMoP_FishingPoleTable = {
    6256, --Fishing Pole
    6365, --Strong Fishing Pole
    6366, --Darkwood Fishing Pole
    6367, --Big Iron Fishing Pole
    12225, --Blump Family Fishing Pole
    19022, --Nat Pagle's Extreme Angler FC-5000
    19970, --Arcanite Fishing Pole
    25978, --Seth's Graphite Fishing Pole
    44050, --Mastercraft Kalu'ak Fishing Pole
    45120, --Basic Fishing Pole
    45858, --Nat's Lucky Fishing Pole
    45991, --Bone Fishing Pole
    45992, --Jeweled Fishing Pole
    46337, --Staat's Fishing Pole
    52678, --Jonathan's Fishing Pole
    -----------------
    --MoP Additions--
    -----------------
    84661, --Dragon Fishing Pole  
    84660, --Pandaren Fishing Pole
}
AngleurMoP_FishingSpellTable = {
    7620,
    7731,
    7732,
    18248,
    33095,
    51294,
    88868,
    --MoP Additions
    110410,
    131474,
    131476,
    131490,
    --Skumblade Spear Fishing
    139505,
    --MoP Uncategorized
    62734,
    131475,
    131477,
    131478,
    131479,
    131480,
    131481,
    131482,
    131483,
    131484,
    131491,
    --MoP NPC Abilities
    63275,
}

AngleurRetail_FishingSpellTable = {
    -- MAIN Main Fishing Spells
    7620, 131476,
    -- Other Basic Fishing Spells
    51294, 18248, 131474, 33095, 7732, 7731, 110410, 88868, 131490,
    -- Skumblade Spear Fishing
    139505,


    -- [DNT] Fishing (Brain channel version)
    1252746,


    -- ___ ADDED IN Draenor ___
    -- Named just "Fishing" on wowhead, Don't know what it does
    158743,

    -- ___ ADDED IN Legion ___
    -- Named just "Fishing" on wowhead, Don't know what it does
    219847, 227511,

    -- ___ ADDED IN BFA ___
    -- Named just "Fishing" on wowhead, Don't know what it does
    262860,
    -- Bear Fishing
    249045,
    -- Hot-Spring Gulper Fishing
    301092,
    -- Compressed Ocean Fishing
    295727,

    -- ___ ADDED IN Shadowlands ___
    -- Fishing Portal
    361269,
    
    -- ___ ADDED IN Dragonflight ___
    -- Ice Fishing
    377895,
    -- Disgusting Vat Fishing
    405274,
    -- "Fishing" - curiously named with quotes on Wowhead
    398703,
    -- Named just "Fishing" on wowhead, Don't know what it does
    377831,
    
    -- ___ ADDED IN TWW ___
    -- Named just "Fishing" on wowhead, Don't know what it does
    437890, 438491, 463743,
    -- __ ADDED IN MIDNIGHT__
    -- Void Hole Fishing
    1224771,
    -- "Ice Hole Fishing" - Curse of Ulatek? According to wowhead at least
    1294463,
    -- Named just "Fishing" on wowhead, Don't know what it does
    1303761, 1239040, 1239227, 1241356, 1286703, 1303612, 1282907, 1239033,
    
}

-- 1 : Retail | 2 : MoP(Or Cata) | 3 : Vanilla | (0: None, fail)
function Angleur_CheckVersion()
    if WOW_PROJECT_ID == WOW_PROJECT_MAINLINE then
        -- ___ temporary measure for FOREVER ___
        if LE_EXPANSION_LEVEL_CURRENT == LE_EXPANSION_MIDNIGHT then
            return 1
        elseif LE_EXPANSION_LEVEL_CURRENT == LE_EXPANSION_CLASSIC then
            return 4
        end
        -- _____________________________________
    elseif WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC or WOW_PROJECT_ID == 19 then
        return 2
    elseif WOW_PROJECT_ID == WOW_PROJECT_CLASSIC or WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC then
        return 3
    -- Temporary failsafe for WOW_PROJECT_CAMELOT(name might change so we try == 18 anyway)
    elseif WOW_PROJECT_ID == WOW_PROJECT_CAMELOT or WOW_PROJECT_ID == 18 then
        return 4
    end
    return 0
end

ang.gameVersion = Angleur_CheckVersion()
-- USE TO CHECK VERSIONS
-- /run print(WOW_PROJECT_ID == WOW_PROJECT_MAINLINE and "Retail" 
-- or WOW_PROJECT_ID == WOW_PROJECT_CATACLYSM_CLASSIC and "Cata"
-- or WOW_PROJECT_ID == WOW_PROJECT_CLASSIC and "Vanilla" or "I don't know")

function Angleur_SingleDelayer(delay, timeElapsed, elapsedThreshhold, delayFrame, cycleFunk, endFunk)
    delayFrame:SetScript("OnUpdate", function(self, elapsed)
        timeElapsed = timeElapsed + elapsed
        if timeElapsed > elapsedThreshhold then
            if cycleFunk then
                if cycleFunk() == true then
                    -- If cycleFunk returns true the delayer is stopped, and the script set to nil. endFunk is not executed..
                    self:SetScript("OnUpdate", nil)
                    return
                end
            end
            delay = delay - timeElapsed
            timeElapsed = 0
        end
        
        if delay <= 0 then
            self:SetScript("OnUpdate", nil)
            if endFunk then endFunk() end
            return
        end
    end)
end

angleurCombatDelayFrame = CreateFrame("Frame")
angleurCombatDelayFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
angleurFunctionsQueueTable = {}
function Angleur_CombatDelayer(funk)
    if InCombatLockdown() then
        --print("triggered")
        table.insert(angleurFunctionsQueueTable, funk)
        angleurCombatDelayFrame:SetScript("OnEvent", function()
            for i, funktion in pairs(angleurFunctionsQueueTable) do
                funktion()
                --print("executed: ", funktion)
            end
            angleurFunctionsQueueTable = {}
            angleurCombatDelayFrame:SetScript("OnEvent", nil)
        end)
    else
        funk()
    end
end

function Angleur_PoolDelayer(delay, timeElapsed, elapsedThreshhold, delayFramePool, cycleFunk, endFunk, uniqueIdentifier)
    -- ______________________________________________________________________________________________________
    -- ____________________________________ (Optional) OVERRIDE SYSTEM ______________________________________
    -- ______________________________________________________________________________________________________
    -- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ unique Identifier --> optional argument ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    -- If optional argument is provided, there will only be a SINGLE INSTANCEe of that type of delayer
    -- running at one time, and any calls of Angleur_PoolDelayer with that specific 'uniqueIdentifier' 
    -- argument will release the one beforehand, overriding it.
    -- ______________________________________________________________________________________________________
    if uniqueIdentifier then
        for poolFrame in delayFramePool:EnumerateActive() do
            if poolFrame.uniqueIdentifier and poolFrame.uniqueIdentifier == uniqueIdentifier then
                -- print("overriding same type delayer", uniqueIdentifier)
                delayFramePool:Release(poolFrame)
            end
        end
    end
    local delayFrame = delayFramePool:Acquire()
    delayFrame.uniqueIdentifier = uniqueIdentifier
    delayFrame:Show()
    delayFrame:SetScript("OnUpdate", function(self, elapsed)
        timeElapsed = timeElapsed + elapsed
        if timeElapsed > elapsedThreshhold then 
            if cycleFunk then 
                if cycleFunk() == true then
                    delayFramePool:Release(self)
                    return
                end
            end
            delay = delay - timeElapsed
            timeElapsed = 0
        end
        if delay <= 0 then
            if endFunk then endFunk() end
            delayFramePool:Release(self)
            return
        end
    end)
    -- Keep this part commented
    -- local count = 0
    -- local uniques = {}
    -- local uniqCount = 0
    -- for delayFrame in delayFramePool:EnumerateActive() do
    --     count = count + 1
    --     local uniqID = delayFrame.uniqueIdentifier
    --     if uniqID then
    --         for i, v in pairs(uniques) do
    --             if v == uniqID then
    --                 print("ERROR: More than one widget with the same unique identifier detected. This isn't supposed to happen.")
    --                 return
    --             end
    --         end
    --         table.insert(uniques, uniqID)
    --         uniqCount = uniqCount + 1
    --     end
    -- end
    -- print("Total number of widgets: ", count)
    -- print("Widgets with different uniqueIdentifiers: ", uniqCount)
    -- print("Table of active unique identifiers:")
    -- DevTools_Dump(uniques)
end

function Angleur_BetaPrint(debugChannel, text, ...)
    if Angleur_TinyOptions.errorsDisabled == true then return end
    if type(ang.debugLevel) == "table" then
        local matched = false
        for i, v in pairs(ang.debugLevel) do
            if v == debugChannel then
                matched = true
            end
        end
        if matched == false then return end
    elseif ang.debugLevel ~= 0 and ang.debugLevel ~= debugChannel then
        return
    end
    print(text, ...)
end

function Angleur_BetaDump(debugChannel, dump)
    if Angleur_TinyOptions.errorsDisabled == true then return end
    if type(ang.debugLevel) == "table" then
        local matched = false
        for i, v in pairs(ang.debugLevel) do
            if v == debugChannel then
                matched = true
            end
        end
        if matched == false then return end
    elseif ang.debugLevel ~= 0 and ang.debugLevel ~= debugChannel then
        return
    end
    DevTools_Dump(dump)
end

function Angleur_BetaTableToString(debugChannel, tbl)
    if type(ang.debugLevel) == "table" then
        local matched = false
        for i, v in pairs(ang.debugLevel) do
            if v == debugChannel then
                matched = true
            end
        end
        if matched == false then return end
    elseif ang.debugLevel ~= 0 and ang.debugLevel ~= debugChannel then
        return
    end
    if Angleur_TinyOptions.errorsDisabled == false then
        local tableToString = ""
        for i, v in pairs(tbl) do
            local element = "[" .. tostring(i) .. ":" .. tostring(v) .. "]"
            tableToString = tableToString .. "  " .. element
        end
        print(tableToString)
    end
end

--**************************[1]****************************
--**           Loading & Unloading of Angleur            **
--**************************[1]****************************
function Angleur_OnLoad(self)
    self.toyButton:SetAttribute("type", "macro")
    self.toyButton:RegisterForClicks("AnyDown", "AnyUp")
    self:RegisterEvent("ADDON_LOADED")
    self:RegisterEvent("PLAYER_ENTERING_WORLD")
    self:RegisterEvent("PLAYER_LOGOUT")
    self:RegisterEvent("ADDONS_UNLOADING")
    self:RegisterEvent("PLAYER_STARTED_MOVING")
    self:RegisterEvent("PLAYER_REGEN_DISABLED")
    self:RegisterEvent("PLAYER_DEAD")
    self:RegisterEvent("PLAYER_REGEN_ENABLED")
    self:SetScript("OnEvent", Angleur_EventLoader)
    self:SetScript("OnUpdate", Angleur_OnUpdate)
end


local function _onLogin()
    if AngleurCharacter.sleeping == false then
        Angleur_EquipAngleurSet(false)
    end
    if not Angleur_TinyOptions.loginDisabled then
        print(T[colorBlu:WrapTextInColorCode("Angleur: ") .. "Thank you for using Angleur!"])
        print(T["To access the configuration menu, type "] .. colorYello:WrapTextInColorCode("/angleur ") .. T["or "] .. colorYello:WrapTextInColorCode("/angang") .. ".")
        if AngleurCharacter.sleeping == true then
            print(T[colorBlu:WrapTextInColorCode("Angleur: ") .. "Sleeping. To continue using, type " .. colorYello:WrapTextInColorCode("/angsleep ") .. "again,"])
            print(T["or " .. colorYello:WrapTextInColorCode("Right-Click ") .. "the Visual Button."])    
        elseif AngleurCharacter.sleeping == false then
            print(T[colorBlu:WrapTextInColorCode("Angleur: ") .. "Is awake. To temporarily disable, type " .. colorYello:WrapTextInColorCode("/angsleep ")])
            print(T["or " .. colorYello:WrapTextInColorCode("Right-Click ") .. "the Visual Button."])
        end
    end
end
local function _onReload()
    if AngleurCharacter.sleeping == true then
        if not Angleur_TinyOptions.loginDisabled then
            print(T[colorBlu:WrapTextInColorCode("Angleur: ") .. "Sleeping. To continue using, type " .. colorYello:WrapTextInColorCode("/angsleep ") .. "again,"])
            print(T["or " .. colorYello:WrapTextInColorCode("Right-Click ") .. "the Visual Button."])
        end
    end
end



-- |FOREVER Bobber Scanner Removal|
local function _load_forever()
    if ang.gameVersion ~= 4 then return end
    -- Order: LoadItems & BaitEnchant back-to-back
    Angleur_LoadItems()
    AngleurItems_CheckBaitEnchant()
end

-- |FOREVER Bobber Scanner Removal|
local function _load_not_forever_or_retail()
    if ang.gameVersion == 1 or ang.gameVersion == 4 then return end
    -- Order: Anywhere in PLAYER_ENTERING_WORLD
    Angleur_BobberScanner_HandleGamepad(false, T["Angleur Bobber Scanner: Gamepad Detected! Cast fishing once to trigger cursor mode, then place it in the indicated box."])
    -- Order: LoadItems & BaitEnchant back-to-back
    Angleur_LoadItems()
    AngleurItems_CheckBaitEnchant()
end

local function _load_retail()
    if ang.gameVersion ~= 1 then return end
    -- Order: CombatDelayer(LoadToys) & ExtraToyAuras back-to-back
    Angleur_CombatDelayer(function()Angleur_LoadToys()end)
    Angleur_ExtraToyAuras()

    -- Order: After LoadToys()
    Angleur_Auras()
end
local function _load_mists()
    if ang.gameVersion ~= 2 then return end  
    -- Order: CombatDelayer(LoadToys) & ExtraToyAuras back-to-back
    Angleur_CombatDelayer(function()Angleur_LoadToys()end)
    Angleur_ExtraToyAuras()
end


-- Angleur_TempCVarHandler:Release("autoLootDefault")
Angleur_TempCVars = {
    SoftTargetInteract = {
        active = false, cached = nil, setTo = "3", updating = false,
    },
    SoftTargetInteractRange = {
        active = false, cached = nil, setTo = "15", updating = false,
    },
    SoftTargetInteractRangeIsHard = {
        active = false, cached = nil, setTo = "0", updating = false,
    },
    -- |FOREVER Bobber Scanner Removal|
    -- Only for Forever for now, until classic gets the soft interact fixes patched
    SoftTargetInteractArc = {
        active = false, cached = nil, setTo = "2", updating = false,
    },
    -- Ultra Focus Temp Auto Loot
    autoLootDefault = {
        active = false, cached = nil, setTo = "1", updating = false,
    },
    -- Ultra Focus Background
    Sound_EnableSoundWhenGameIsInBG = {
        active = false, cached = nil, setTo = "1", updating = false,
    },
    -- Ultra Focus Audio Regular
    Sound_EnableMusic = {
        active = false, cached = nil, setTo = "1", updating = false,
    },
    Sound_EnableAmbience = {
        active = false, cached = nil, setTo = "1", updating = false,
    },
    Sound_EnableDialog = {
        active = false, cached = nil, setTo = "1", updating = false,
    },
    Sound_EnableSFX = {
        active = false, cached = nil, setTo = "1", updating = false,
    },
    Sound_EnableAllSound = {
        active = false, cached = nil, setTo = "1", updating = false,
    },
    -- Angleur_TempCVars["Sound_MasterVolume"].setTo =  Angleur_TinyOptions.ultraFocusMaster --> must be assigned every time ultraFocusMaster is changed 
    -- Also goes for the other sliders!
    Sound_MasterVolume = {
        active = false, cached = nil, setTo = AngleurAudio.ultraFocusMaster, updating = false,
    },
    Sound_MusicVolume = {
        active = false, cached = nil, setTo = AngleurAudio.ultraFocusMusic, updating = false,
    },
    Sound_SFXVolume = {
        active = false, cached = nil, setTo = AngleurAudio.ultraFocusSFX, updating = false,
    },
    Sound_AmbienceVolume = {
        active = false, cached = nil, setTo = AngleurAudio.ultraFocusAmbience, updating = false,
    },
    Sound_DialogVolume = {
        active = false, cached = nil, setTo = AngleurAudio.ultraFocusDialog, updating = false,
    },

    -- !!  INITIALIZED in bobberscanner.lua  !!
    -- cameraDistanceMaxZoomFactor = {
    --     active = false, cached = nil, setTo = AngleurAudio.ultraFocusDialog, updating = false,
    -- },
}
Angleur_TempCVarHandler = CreateFrame("Frame", "Angleur_CVarHandler", UIParent, "Legolando_TempCVarHandlerTemplate_Angleur")
Angleur_TempCVarHandler.tempCVarsTable = Angleur_TempCVars
Angleur_TempCVarHandler:Init()
local function _cvars_load()
    -- Need to re-assign here because when table is first created Saved Vars haven't loaded yet
    Angleur_TempCVars["Sound_MasterVolume"].setTo =  AngleurAudio.ultraFocusMaster
    Angleur_TempCVars["Sound_MusicVolume"].setTo =  AngleurAudio.ultraFocusMusic
    Angleur_TempCVars["Sound_SFXVolume"].setTo =  AngleurAudio.ultraFocusSFX
    Angleur_TempCVars["Sound_AmbienceVolume"].setTo =  AngleurAudio.ultraFocusAmbience
    Angleur_TempCVars["Sound_DialogVolume"].setTo =  AngleurAudio.ultraFocusDialog
    -- Order: Anywhere in PLAYER_ENTERING_WORLD
    if Angleur_TinyOptions.softIcon == true then
        C_CVar.SetCVar("SoftTargetIconGameObject", "1")
    elseif Angleur_TinyOptions.softIcon == false then
        C_CVar.SetCVar("SoftTargetIconGameObject", "0")
    end
    if GetCVar("autoLootDefault") == "1" then
        Angleur.configPanel.tab1.contents.ultraFocus.autoLoot:greyOut()
        AngleurConfig.ultraFocusAutoLootEnabled = false
    end
end

local enum_Triggers = {
    [1] = "Cast/Reel",
    [2] = "Sleep/Wake"
}
-- trigger: "Cast/Reel" | "Sleep/Wake"
function Angleur_TempCVars_ToggleUltraFocusAudio(enable, trigger)
    if trigger == "ForceRelease" then
        Angleur_TempCVarHandler:Release("Sound_EnableMusic", "Sound_EnableAmbience", "Sound_EnableDialog", "Sound_EnableSFX", "Sound_EnableAllSound")
        Angleur_TempCVarHandler:Release("Sound_MasterVolume", "Sound_SFXVolume", "Sound_MusicVolume", "Sound_DialogVolume", "Sound_AmbienceVolume")
        return
    end
    if trigger ~= enum_Triggers[AngleurAudio.ultraFocusWhen] then return end
    -- When trigger is "Sleep/Wake"
        -- if: Sleeping:False AND enable:False(Release) --> Return. We don't want to release when awake      
        -- if: Sleeping:True AND enable:True(Activate) --> Return. We don't want to activate when asleep
    if trigger == "Sleep/Wake" and AngleurCharacter.sleeping == enable then return end
    if enable == true and AngleurConfig.ultraFocusAudioEnabled == true then
        Angleur_TempCVarHandler:Set("Sound_EnableMusic", "Sound_EnableAmbience", "Sound_EnableDialog", "Sound_EnableSFX", "Sound_EnableAllSound")
        Angleur_TempCVarHandler:Set("Sound_MasterVolume", "Sound_SFXVolume", "Sound_MusicVolume", "Sound_DialogVolume", "Sound_AmbienceVolume")
    elseif enable == false then
        Angleur_TempCVarHandler:Release("Sound_EnableMusic", "Sound_EnableAmbience", "Sound_EnableDialog", "Sound_EnableSFX", "Sound_EnableAllSound")
        Angleur_TempCVarHandler:Release("Sound_MasterVolume", "Sound_SFXVolume", "Sound_MusicVolume", "Sound_DialogVolume", "Sound_AmbienceVolume")
    end
end

local firstMove = true
local helpTipCloseText = "|cnHIGHLIGHT_FONT_COLOR:The |r|cnNORMAL_FONT_COLOR:Interact Key|r|cnHIGHLIGHT_FONT_COLOR: allows you to interact with NPCs and objects using a keypress|n|n|r|cnRED_FONT_COLOR:Assign an Interact Key binding under Control options|r"
function Angleur_EventLoader(self, event, unit, ...)
    local arg4, arg5 = ...
    if event == "ADDON_LOADED" and unit == "Angleur" then
        Init_AngleurSavedVariables()
        Angleur_SetTab1(self.configPanel.tab1.contents)
        Angleur_SetTab3(self.configPanel.tab3.contents)
        self.visual.texture:SetTexture("Interface/AddOns/Angleur/imagesClassic/UI_Profession_Fishing")
        if ang.gameVersion == 1 then
            Angleur_LoadMidnight()
        end
        ang.addonLoaded = true
    elseif event == "PLAYER_ENTERING_WORLD" then
        -- return if zone change
        if unit == false and arg4 == false then return end
        -- ________________ FOREVER-EQSET-BUGFIX-LOGINMETHOD ________________
        -- Angleur_FixClassicEqSetBugOnLogin: must be called before 
        --      _onLogin as _onLogin calls EquipAngleurSet() 
        --      (the first possible call of EquipAngleurSet)
        -- Angleur_FixClassicEqSetBugOnLogin()
        -- __________________________________________________________________
        if unit == true then
            _onLogin()
        elseif arg4 == true then
            _onReload()
        end

        --Check if the Plugins of Angleur have loaded
        ang.loadedPlugins.undang = C_AddOns.IsAddOnLoaded("Angleur_Underlight")
        ang.loadedPlugins.niche = C_AddOns.IsAddOnLoaded("Angleur_NicheOptions")
        -- Angleur_Niche_Recently_Updated -> Global to check whether user has the new Niche Options, if not ask them to update. 
        if ang.loadedPlugins.niche and not Angleur_Niche_Recently_Updated then
            ang.loadedPlugins.niche = false
            print(T["Angleur: Angleur_NicheOptions is NOT up to date. Please update it do the latest version if you want to use the plugin."])
            Angleur_NicheOptions:Hide()
        end

        -- Check if clashing addons have loaded
        ang.otherAddons.opie = C_AddOns.IsAddOnLoaded("OPie")
        ang.otherAddons.plater = C_AddOns.IsAddOnLoaded("Plater")
        ang.otherAddons.toyboxEnhanced = C_AddOns.IsAddOnLoaded("ToyBoxEnhanced")
        Angleur_BetaPrint(0, colorBlu:WrapTextInColorCode("Angleur_Init: ") .. ": Clashing Addon Load Status:")
        Angleur_BetaPrint(0, colorGreen:WrapTextInColorCode("OPie: "), ang.otherAddons.opie)
        Angleur_BetaPrint(0, colorGreen:WrapTextInColorCode("Plater: "), ang.otherAddons.plater)
        Angleur_BetaPrint(0, colorGreen:WrapTextInColorCode("ToyBoxEnhanced: "), ang.otherAddons.toyboxEnhanced)

        --__________________________________________________________________________
        -- Can't set Tab 2 on "ADDON_LOADED" because we need data from NicheOptions
        --      for CreateSlots, and we need CreateSlots to be before SetTab2
        --__________________________________________________________________________
        Angleur_LoadExtraItems(self.configPanel.tab2.contents.extraItems)
        Angleur_SetTab2(self.configPanel.tab2)
        --__________________________________________________________________________
        -- We also need CreateSlots Before ExtraItems_Load
        
        -- Version based load functions
        _load_retail()
        _load_not_forever_or_retail()
        _load_mists()
        _load_forever()
        _cvars_load()

        Angleur.visual:Init()
        HelpTip:Hide(UIParent, helpTipCloseText)
        Angleur_ExtraItems_Auras()
        if AngleurMinimapButton.show then
            Angleur_InitMinimapButton()
        end
        Angleur_LoadAddonsTab()
        ---------------------------------------------------------
        Angleur_EquipmentManager()
        if ang.gameVersion ~= 1 then
            -- MUST load BETWEEN EquipmentManager() & SetSleep() 
            AngleurClassic_CheckFishingPoleEquipped()
        end
        Angleur_SetSleep()
        ---------------------------------------------------------
        
        if AngleurTutorial.part > 1 and AngleurConfig.chosenMethod == "oneKey" and not AngleurConfig.angleurKey then
            Angleur.configPanel:Show()
            Angleur.configPanel.tab1.contents.fishingMethod.oneKey.contents.angleurKey.warning:Show()
        end
        Angleur_FirstInstall()
    elseif event == "PLAYER_LOGOUT" then
        Angleur_Unload()
    elseif event == "PLAYER_REGEN_DISABLED" then
        ClearOverrideBindings(self)
        Angleur_TempCVarHandler:Release("autoLootDefault")
        if Angleur_TinyOptions.turnOffSoftInteract then Angleur_TempCVarHandler:Release("SoftTargetInteract", "SoftTargetInteractRange", "SoftTargetInteractRangeIsHard") end
        if ang.gameVersion == 4 then Angleur_TempCVarHandler:Release("SoftTargetInteractArc") end
        Angleur_TempCVars_ToggleUltraFocusAudio(false, "Cast/Reel")
        if ang.gameVersion == 1 or ang.gameVersion == 2 then
            Angleur_ToyBoxOverlay_Deactivate()
        end
        Angleur_AdvancedAnglingPanel:Hide()
    elseif event == "PLAYER_DEAD" then
        if ang.gameVersion == 1 or ang.gameVersion == 2 then
            Angleur_ToyBoxOverlay_Deactivate()
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
    elseif event == "PLAYER_STARTED_MOVING" then
        -- |FOREVER Bobber Scanner Removal|
        -- now Set soft interact cvars for forever as well
        if (ang.gameVersion ~= 1 and ang.gameVersion ~= 4) then return end
        if InCombatLockdown() then return end
        if firstMove == true and AngleurCharacter.sleeping == false then
            firstMove = false
            if Angleur_TinyOptions.turnOffSoftInteract == false then
                Angleur_TempCVarHandler:Set("SoftTargetInteract", "SoftTargetInteractRange", "SoftTargetInteractRangeIsHard")
            end
        end
    end
end

function Angleur_Unload()
    Angleur_TempCVarHandler:ReleaseAll()
end