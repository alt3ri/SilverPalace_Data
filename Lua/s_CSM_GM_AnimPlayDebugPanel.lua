local s_CSM_GM_AnimPlayDebugPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local WhiteBoxClipRuntimeDebugCVar = "SP.AnimPlay.EnableWhiteBoxClipRuntimeDebug"
local DebugTabName = "AnimPlay"
local WhiteBoxClipRuntimeDebugEntryName = "\231\153\189\231\155\146\229\137\170\232\190\145\233\162\132\232\167\136"

function s_CSM_GM_AnimPlayDebugPanel:OnInitialize()
end

function s_CSM_GM_AnimPlayDebugPanel:UpdateWhiteBoxClipRuntimeDebugCheckBoxValue(bEnabled)
end

function s_CSM_GM_AnimPlayDebugPanel:SetWhiteBoxClipRuntimeDebugEnabled(bEnabled)
end

function s_CSM_GM_AnimPlayDebugPanel:OnWhiteBoxClipRuntimeDebugChanged(bEnabled)
end

return s_CSM_GM_AnimPlayDebugPanel
