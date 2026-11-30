if not LegolandoUtil then return end
if LegolandoUtil.UI then return end

LegolandoUtil.UI = {}

local LU = LegolandoUtil
local LUI = LU.UI

function LUI.SetupGenericBlizzMenuDropdown(parent, savedVarTable, reference, title, defaultText, elementTable, isSelectedCallback, setSelectedCallback, onClickCallback)
    if not savedVarTable or not reference then
        LU.RaiseError("LUI.SetupGenericDropdown: Table or reference missing")
        return
    end
    if not elementTable then
        LU.RaiseError("LUI.SetupGenericDropdown: Element table missing")
        return
    end
    
    local function BlizzMenuDD_IsSelected(index)
        local isSelected = index == savedVarTable[reference]
        if not isSelected then return false end
        if isSelectedCallback then
            isSelectedCallback(index)
        end
        return true
    end
    local function BlizzMenuDD_SetSelected(index)
        savedVarTable[reference] = index
        if setSelectedCallback then
            setSelectedCallback(index)
        end
    end
    local dropdown = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    dropdown.elementTable = elementTable
    local function BlizzMenuDD_GeneratorFunction(dd, rootDescription)
        if not dd.elementTable or next(dd.elementTable) == nil then return end
        dd:drint("Generator function called.")
        dd:drint("Length of Element Table:", #(dd.elementTable))
        dd:drint("Element Table:")
        dd:ddump(dd.elementTable)
        rootDescription:CreateTitle(title)
        for index = 1, #(dd.elementTable) do
            dd:drint("index:", index)
            local elementdescription = rootDescription:CreateRadio(dd.elementTable[index], BlizzMenuDD_IsSelected, BlizzMenuDD_SetSelected, index)
        end
    end

    dropdown:SetDefaultText(defaultText)
    dropdown:SetupMenu(BlizzMenuDD_GeneratorFunction)

    function dropdown:RefreshElements(newElementTable)
        if not newElementTable or type(newElementTable) ~="table" then
            LU.RaiseError("LegoUI RefreshElements: missing/invalid argument: newElementTable") 
        end
        if next(newElementTable) == nil then 
            self:drint("LegoUI RefreshElements: newElementTable invalid, returning.")
            return
        end
        self:drint("Refreshing Elements, new table:")
        self:ddump(newElementTable)
        self.elementTable = newElementTable
        self:SetupMenu(BlizzMenuDD_GeneratorFunction)
    end

    if onClickCallback then
        dropdown:RegisterForClicks("AnyUp", "AnyDown")
        dropdown:HookScript("OnClick", onClickCallback)
    end


    function dropdown:ddump(tbl)
        if not self.debug then return end
        DevTools_Dump(tbl)
    end
    function dropdown:drint(...)
        if not self.debug then return end
        print(...)
    end

    function dropdown:Debug()
        self.debug = true
    end

    return dropdown
end