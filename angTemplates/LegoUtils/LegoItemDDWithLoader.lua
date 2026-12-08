local LU = LegolandoUtil
if not LU then return end
if LU.ItemDDWithLoader then return end

local LUI = LU.UI
local LI = LU.Item
local LSec = LU.Secret
if not LUI or not LI or not LSec then
    LU.RaiseError("LegoUtil-ItemDDWithLoader: Missing library(s): LegoUI/LegoItem/LegoSecret")
end

LU.ItemDDWithLoader = {}
local L_IDWL = LegolandoUtil.ItemDDWithLoader

function L_IDWL.SetupItemDDWithLoader(possibilityTable, dropdownSetupTable, debug)
    local ownedItems = {}
    
    -- DD_ElementTable = {[1] = "Nightcrawlers", [2] = "Shiny Bauble", ... } --> Item names ordered by priority(from possibility table)
    local DD_ElementTable = {}
    -- DD_ItemIDTable = {[1] = "6530", [2] = "6529", ... } --> Item IDs ordered by priority(mirrors DD_ElementTable) | Used to get itemID from setSelectedCallback
    local DD_ItemIDTable = {}
    local itemDDWithLoader
    -- ________________ Setting up the generic dropdown ________________
    -- parent, savedVarTable, reference, title, defaultText, elementTable, isSelectedCallback, setSelectedCallback, onClickCallback
    do
        local frameParent = dropdownSetupTable.frameParent
        local savedVarTable = dropdownSetupTable.savedVarTable
        local reference = dropdownSetupTable.reference
        local title = dropdownSetupTable.title
        local defaultText = dropdownSetupTable.defaultText
        local isSelectedCallback = function(dd_id, savedVarTable, reference)
            local isSelected = DD_ItemIDTable[dd_id] == savedVarTable[reference]
            return isSelected
        end
        -- unlike usual application of genericdropdown, we want to save itemID instead of dd_id
        local setSelectedCallback = function(dd_id, savedVarTable, reference)
            local itemID = DD_ItemIDTable[dd_id]
            if itemID then
                savedVarTable[reference] = itemID
            end
        end
        local emptyMessage = dropdownSetupTable.emptyMessage
        local onClickAdditionalCallback = dropdownSetupTable.onClickAdditionalCallback
        local onClickCallback = function(self, button, down)
            if emptyMessage and down and button == "LeftButton" then
                if next(DD_ElementTable) == nil then 
                    print(emptyMessage)
                end 
            end
            if onClickAdditionalCallback then onClickAdditionalCallback() end
        end
        itemDDWithLoader = LUI.SetupGenericBlizzMenuDropdown(frameParent, savedVarTable, reference, title, defaultText, DD_ElementTable, isSelectedCallback, setSelectedCallback, onClickCallback, true)
        -- Need to save these here too to use in :GetBestUsableItem() later
        itemDDWithLoader.savedVarTable = savedVarTable
        itemDDWithLoader.reference = reference
    end
    -- _________________________________________________________________

    
        -- ________________ Setting up the item loader ________________
    itemDDWithLoader.itemLoader = LI.CreateItemLoader(false) 
    itemDDWithLoader.itemLoader.onLoadCallback = function(itemID)
        local found, innerTable = LU.ScanTablesInsideTableForFieldValue_AndReturnFoundInnerTable(possibilityTable, "itemID", itemID)
        if found and innerTable then
            innerTable.loaded = true
            -- This is done to localise the names 
            local localizedName = LSec.ScrubSecret(C_Item.GetItemNameByID(itemID))
            if localizedName then
                innerTable.name = localizedName
            end
        end
    end
    do
        for i, itemTable in ipairs(possibilityTable) do
            itemDDWithLoader.itemLoader:AppendItemID(itemTable.itemID)
        end
    end
    -- ____________________________________________________________


    local function _iterate_possibility_table_and_update_other_tables()
        local ownedTable = {}
        local DD_ElementTable = {}
        local DD_ItemIDTable = {}
        local priority = 1
        for i, item in ipairs(possibilityTable) do
            local isUsable = LSec.ScrubSecret(C_Item.IsUsableItem(item.itemID))
            local playerCanUse = LSec.ScrubSecret(C_PlayerInfo.CanUseItem(item.itemID))
            if item.loaded == true and isUsable and playerCanUse then
                local itemCount = LSec.ScrubSecret(C_Item.GetItemCount(item.itemID))
                if itemCount > 0 then
                    ownedTable[item.itemID] = priority
                    DD_ElementTable[priority] = item.name
                    DD_ItemIDTable[priority] = item.itemID
                    priority = priority + 1
                end
            end
        end
        return ownedTable, DD_ElementTable, DD_ItemIDTable
    end
    function itemDDWithLoader:RefreshOwnedItems()
        ownedItems, DD_ElementTable, DD_ItemIDTable = _iterate_possibility_table_and_update_other_tables()
    end


    function itemDDWithLoader:Refresh()
        self:RefreshOwnedItems()
        self:RefreshElements(DD_ElementTable)
    end

    itemDDWithLoader:HookScript("OnEnter", function(self)
        self:Refresh()
    end)


    function itemDDWithLoader:GetBestUsableItem()
        self:RefreshOwnedItems()
        if next(ownedItems) == nil then return end
        local teeburu = self.savedVarTable
        local reference = self.reference
        if not teeburu or not reference then
            LU.RaiseError("LegoUtil-ItemDDWithLoader: savedVarTable or reference missing")
            return
        end
        local playerChosenBaitID = teeburu[reference]
        if playerChosenBaitID and playerChosenBaitID ~= 0 and ownedItems[playerChosenBaitID] then
            local _, itemTable = LU.ScanTablesInsideTableForFieldValue_AndReturnFoundInnerTable(possibilityTable, "itemID", playerChosenBaitID)
            if itemTable then
                self:drint("LegoUtil-ItemDDWithLoader: player chosen item is applicable. Activating.")
                return itemTable.name, itemTable.icon
            else
                LU.RaiseError("LegoUtil-ItemDDWithLoader: Unexpected Error")
                return
            end
        end
        for itemID, priority in pairs(ownedItems) do
            if priority == 1 then
                local _, itemTable = LU.ScanTablesInsideTableForFieldValue_AndReturnFoundInnerTable(possibilityTable, "itemID", itemID)
                if itemTable then
                    self:drint("LegoUtil-ItemDDWithLoader: Can't use player chosen item. Activating the next best option.")
                    return itemTable.name, itemTable.icon
                else
                    LU.RaiseError("LegoUtil-ItemDDWithLoader: Unexpected Error")
                    return
                end
            end
        end
        self:drint("LegoUtil-ItemDDWithLoader: Can't use player chosen item, or any next best option. Deactivating.")
    end

    function itemDDWithLoader:ddump(tbl)
        if not debug then return end
        DevTools_Dump(tbl)
    end
    function itemDDWithLoader:drint(...)
        if not debug then return end
        print(...)
    end


    return itemDDWithLoader
end