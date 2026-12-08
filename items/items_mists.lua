local T = Angleur_Translate

local LU = LegolandoUtil
local LI = LU.Item
local LUI = LU.UI
local L_IDWL = LU.ItemDDWithLoader

local debugChannel = 3
local colorDebug = CreateColor(1, 0.41, 0) -- orange

-- 'ang' is the angleur namespace
local addonName, ang = ...
local pr = ang.pr
local gameVersion = ang.gameVersion

ang.mists.items = {}
local mistsItems = ang.mists.items

local done = false
function mistsItems:AdjustCloseButton(extraItemsFrame)
    if done then return end
    for i=1, ang.extraItems.slotCount, 1 do
        extraItemsFrame[i].closeButton:SetSize(29, 31)
        extraItemsFrame[i].closeButton:AdjustPointsOffset(3, 4)
    end
    done = true
end


-- _____ PORT TO LIB _____



-- _______________________

local baitPossibilities = {
    [1] = {itemID = 111111}, 
    [2] = {name= T["Shiny Bauble"], itemID = 6529, icon = 134335, fishingLevel=0,},
    [3] = {itemID = 222222},
    [4] = {name = T["Nightcrawlers"], itemID = 6530, icon = 134324, fishingLevel=50,},
    [5] = {itemID = 333333},
    [6] = {name = "Aquadynamic Fish Lens", itemID = 6811, icon = 134440, fishingLevel=50,},
    [7] = {name = T["Bright Baubles"], itemID = 6532, icon = 134139, fishingLevel=100},
    [8] = {name = T["Flesh Eating Worm"], itemID = 7307, icon = 134324, fishingLevel=100},
    [9] = {name = T["Aquadynamic Fish Attractor"], itemID = 6533, icon = 133982, fishingLevel=100},
    [10] = {name = T["Feathered Lure"], itemID = 62673, icon = 135992, fishingLevel=100},
    [11] = {name = T["Sharpened Fish Hook"], itemID = 34861, icon = 134226, fishingLevel=100},
    [12] = {name = T["Glow Worm"], itemID = 46006, icon = 237147, fishingLevel=100},
    [13] = {name = T["Heat-Treated Spinning Lure"], itemID = 68049, icon = 135811, fishingLevel=250},
    [14] = {name = T["Camper's Lure"], itemID = 291005, icon = 134895, fishingLevel=50},
}
-- /dump C_PlayerInfo.CanUseItem(7307)

AngleurItems = {
    ownedBait = {},
    baitApplied = false
}

--______________________________ DON'T PORT TO A LIBRARY _____________________________________
function Angleur_LoadItems()
    GetTimePreciseSec()
    
end

local itemDDWithLoader
function AngleurItems_SetupBaitDropdown(parent)
    local dropDownSetupTable = {
        frameParent = parent,
        savedVarTable = AngleurConfig,
        reference = "chosenBaitID",
        title = T["Bait"],
        defaultText = T["Choose Bait"],
        isSelectedCallback = nil,
        setSelectedCallback = nil,
        onClickAdditionalCallback = nil,
        emptyMessage = T["Angleur: No applicable bait items found in your inventory." 
        .. "\nIf you DO have bait, and are still getting this message, please contact the developer. " 
        .. "You can find the discord link to the bottom right of the Config Panel."]
    }
    itemDDWithLoader = L_IDWL.SetupItemDDWithLoader(baitPossibilities, dropDownSetupTable)
    parent.dropDown = itemDDWithLoader
    itemDDWithLoader:SetParent(parent)
    itemDDWithLoader:ClearAllPoints()
    itemDDWithLoader:SetPoint("LEFT", parent.checkbox, "RIGHT", 5, 0)
    local x, y = itemDDWithLoader:GetSize()
    itemDDWithLoader :SetSize(90, y)
    if not AngleurConfig.baitEnabled then 
        itemDDWithLoader:Hide()
    end
end

local function CheckTableSpell(table ,spell)
    local matchFound = false
    for i, value in pairs(table) do
        if spell == value then
            matchFound = true
            break
        end
    end
    return matchFound
end

-- WHERE TO FIND: Refer to my templates -> "How to find Temporary Enchant ID on Wowhead" guide
local baitEnchantIDTable = {
    263, -- Shiny Bauble
    264, -- Nightcrawlers, Aquadynamic Fish Lens
    265, -- Bright Baubles, Flesh Eating Worm
    266, -- Aquadynamic Fish Attractor, Feathered Lure, Sharpened Fish Hook
    3868, -- Glow Worm
    4225, -- Heat-Treated Spinning Lure
    8773, -- Camper's Lure
}

local MAINHAND_SLOT = 16
local RETAIL_ROD_SLOT = 28
-- Implement later: fish without rod in mists(where does the bait go?)
function AngleurItems_CheckBaitEnchant()
    -- GetWeaponEnchantInfo() --> DEPRECATED, SOON TO BE REMOVED
    -- REPLACE WITH THIS: PaperDollInfo.GetTemporaryEnchantmentInfo()
    local baitEnchantSlot = MAINHAND_SLOT
    if gameVersion == 1 then
        baitEnchantSlot = RETAIL_ROD_SLOT
    end
    local enchantID
    if gameVersion == 1 then
        local enchantInfo = C_PaperDollInfo.GetTemporaryEnchantmentInfo(baitEnchantSlot)
        enchantID = Angleur_ScrubSecret(enchantInfo.enchantID)
    else
        local _, _, _, id = GetWeaponEnchantInfo()
        enchantID = id
    end
    if enchantID then
        if CheckTableSpell(baitEnchantIDTable, enchantID) then
            AngleurItems.baitApplied = true
        else
            AngleurItems.baitApplied = false
        end
    else
        AngleurItems.baitApplied = false
    end
end
--____________________________________________________________________________________________


function AngleurItems_GetBestApplicableBait()
    local name, icon = itemDDWithLoader:GetBestUsableItem()
    return name, icon
end


function AngleurItems_UpdateBaitDD()
    itemDDWithLoader:Refresh()
end

pr:RegisterCallback("ConfigPanel_Show", function(ownerID)
    AngleurItems_UpdateBaitDD()
end)



SLASH_BITEMLOADERTEST1 = "/itesty"
SlashCmdList["BITEMLOADERTEST"] = function()
    -- AngleurItems_SetupBaitDropdown(Angleur.configPanel.tab1.contents.baitEnable)
end


