local SM_MP_MindPalace = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_MP_MindPalace.SubModuleConfig = _SP.MakeClass("Module/MainModule_MindPalace/SM_MP_MindPalace/SMC_MP_MindPalace"):New()
SM_MP_MindPalace.SystemListConfig = _SP.MakeClass("Module/MainModule_MindPalace/SM_MP_MindPalace/SL_MP_MindPalace"):New()

function SM_MP_MindPalace:OnConstruct(MainModuleConfig)
end

function SM_MP_MindPalace:OnInitialize(MainModuleConfig)
end

function SM_MP_MindPalace:OnUnInitialize()
end

function SM_MP_MindPalace:NeedAutoTickSystem()
  return true
end

return SM_MP_MindPalace
