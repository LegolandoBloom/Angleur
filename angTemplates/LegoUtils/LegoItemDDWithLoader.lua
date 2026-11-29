local LU = LegolandoUtil
if not LU then return end
if LU.ItemDDWithLoader then return end

if not LU.UI or not LU.Item then
    LU.RaiseError("LegoUtil ItemDDWithLoader: Missing library(s): LegoUI & LegoItem")
end

LegolandoUtil.ItemDDWithLoader = {}
local L_IDWL = LegolandoUtil.ItemDDWithLoader


