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
    local DD_ElementTable = {}
    local itemDDWithLoader
    -- ________________ Setting up the generic dropdown ________________
    -- parent, savedVarTable, reference, title, defaultText, elementTable, isSelectedCallback, setSelectedCallback, onClickCallback
    do
        local frameParent = dropdownSetupTable.frameParent
        local savedVarTable = dropdownSetupTable.savedVarTable
        local reference = dropdownSetupTable.reference
        local title = dropdownSetupTable.title
        local defaultText = dropdownSetupTable.defaultText
        local isSelectedCallback = dropdownSetupTable.isSelectedCallback
        local setSelectedCallback = dropdownSetupTable.setSelectedCallback
        local onClickCallback = dropdownSetupTable.onClickCallback
        itemDDWithLoader = LUI.SetupGenericBlizzMenuDropdown(frameParent, savedVarTable, reference, title, defaultText, DD_ElementTable, isSelectedCallback, setSelectedCallback, onClickCallback)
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


    local function _iterate_possibility_table(possibility)
        local ownedTable = {}
        local DD_ElementTable = {}
        local priority = 1
        for i, item in ipairs(possibility) do
            local isUsable = LSec.ScrubSecret(C_Item.IsUsableItem(item.itemID))
            if item.loaded == true and isUsable then
                local itemCount = LSec.ScrubSecret(C_Item.GetItemCount(item.itemID))
                if itemCount > 0 then
                    ownedTable[item.itemID] = priority
                    DD_ElementTable[priority] = item.name
                    priority = priority + 1
                end
            end
        end
        return ownedTable, DD_ElementTable
    end
    function itemDDWithLoader:RefreshOwnedItems()
        ownedItems, DD_ElementTable = _iterate_possibility_table(possibilityTable)
    end


    function itemDDWithLoader:GetSelectedItem(index)
        local itemID = ownedItems[index] 
        local _, itemTable = LU.ScanTablesInsideTableForFieldValue_AndReturnFoundInnerTable(possibilityTable, "itemID", itemID)
        if not itemTable then
            LU.RaiseError("LegoUtil-ItemDDWithLoader: Owned item couldn't be located on possibility table")
            return
        end
        local localisedName = LSec.ScrubSecret(C_Item.GetItemNameByID(itemID))
        local icon = itemTable.icon
        return localisedName, icon
    end

    function itemDDWithLoader:Refresh()
        self:RefreshOwnedItems()
        self:RefreshElements(DD_ElementTable)
    end


    function itemDDWithLoader:GetBestUsableItem()
        self:RefreshOwnedItems()
        if next(ownedItems) == nil then return end
        local playerChosenBaitID = AngleurConfig.chosenBaitID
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