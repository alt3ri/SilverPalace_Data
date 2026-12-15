local SM_S_MindPalaceGameplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_S_MindPalaceGameplay.SubModuleConfig = _SP.MakeClass("Module/MainModule_Story/SM_S_MindPalaceGameplay/SMC_S_MindPalaceGameplay"):New()
SM_S_MindPalaceGameplay.SystemListConfig = _SP.MakeClass("Module/MainModule_Story/SM_S_MindPalaceGameplay/SL_S_MindPalaceGameplay"):New()

function SM_S_MindPalaceGameplay:OnConstruct(MainModuleConfig)
end

function SM_S_MindPalaceGameplay:OnInitialize(MainModuleConfig)
end

function SM_S_MindPalaceGameplay:OnUnInitialize()
end

return SM_S_MindPalaceGameplay
