if not LegolandoUtil then return end
if LegolandoUtil.Item then return end

LegolandoUtil.Item = {}
local LU = LegolandoUtil
local LI = LU.Item
local LSec = LU.Secret


local LOAD_RETRY_ATTEMPTS = 5

-- __ ! DO NOT call with COLON ! __
--  LI.CreateDebugHandler 🗸(GOOD)
--  LI:CreateDebugHandler ✗(BAD)
-- ________________________________
function LI.CreateItemLoader(debug)
    local itemLoader = {}
    itemLoader.addedItems = {}
    
    function itemLoader:drint(...)
        if not debug then return end
        print(...)
    end

    function itemLoader:AppendItemID(...)
        local candidates = {...}
        if not candidates or next(candidates) == nil then
            print("LegoItem->AppendItemID: no candidates")
            return
        end
        for i, itemID in ipairs(candidates) do
            local validID = LSec.ScrubSecret(C_Item.GetItemInfoInstant(itemID))
            if validID then validID = tonumber(validID) end
            if validID and self.addedItems[validID] == nil then
                -- false upon adding, true when loaded
                self.addedItems[validID] = {}
                self.addedItems[validID].loaded = false
                self.addedItems[validID].retriesRemaining = LOAD_RETRY_ATTEMPTS
                self:drint("ItemLoader: added", validID, "to addedItems table")
            end
        end
        self:RequestLoadAddedItems()
    end


    function itemLoader:FlagItemAsLoaded(itemID, loadTable)
        self:drint("ItemLoader: succesfully loaded:", itemID)
        loadTable.loaded = true
        if self.onLoadCallback then
            self.onLoadCallback(itemID)
        end
    end

    function itemLoader:RequestLoadAddedItems()
        for validID, loadTable in pairs(self.addedItems) do
            local isCached = LSec.ScrubSecret(C_Item.IsItemDataCachedByID(validID))
            if isCached == true then
                self:FlagItemAsLoaded(validID, loadTable)
            elseif isCached == false then
                loadTable.loaded = false
            end
            if loadTable.loaded == false then
                C_Item.RequestLoadItemDataByID(validID)
                self:drint("ItemLoader: requesting load for:", validID)
            end
        end
    end

    itemLoader.eventFrame = CreateFrame("Frame")
    local eventFrame = itemLoader.eventFrame
    eventFrame:RegisterEvent("ITEM_DATA_LOAD_RESULT")
    eventFrame:SetScript("OnEvent", function(self, event, itemID, success)
        if event ~= "ITEM_DATA_LOAD_RESULT" then return end
        if not itemID then return end
        local addedItems = itemLoader.addedItems
        if next(addedItems) == nil then return end
        local lookupItem = addedItems[itemID]
        if lookupItem and lookupItem.loaded == false then
            local cached = LSec.ScrubSecret(C_Item.IsItemDataCachedByID(itemID))
            if success and not cached then itemLoader:drint("ItemLoader: loading successful, but itemID somehow not cached?") end
            if success and cached then
                itemLoader:FlagItemAsLoaded(itemID, lookupItem)
            elseif lookupItem.retriesRemaining > 0 then
                itemLoader:drint("ItemLoader: failed load:", itemID, "\nRetrying(" .. lookupItem.retriesRemaining .. " tries remaining)")
                C_Item.RequestLoadItemDataByID(itemID)
                lookupItem.retriesRemaining = lookupItem.retriesRemaining - 1
            end
        end
    end)

    function itemLoader:SetOnLoadCallback(callback)
        if not callback then return end
        itemLoader.onLoadCallback = callback
    end

    function itemLoader:GetLoaded()
        local loadedItems = {}
        for itemID, loadTable in pairs(self.addedItems) do
            if loadTable.loaded == true then
                loadedItems[itemID] = true
            end
        end
        return loadedItems
    end

    function itemLoader:GetPending()
        local pendingItems = {}
        for itemID, loadTable in pairs(self.addedItems) do
            if loadTable.loaded == false then
                pendingItems[tonumber(itemID)] = true
            end
        end
        return pendingItems
    end

    function itemLoader:PrintAll()
        for itemID, loadTable in pairs(self.addedItems) do
            print("itemID:", itemID, " loaded:", loadTable.loaded, " retries remaining:", loadTable.retriesRemaining)
        end
    end
	return itemLoader;
end