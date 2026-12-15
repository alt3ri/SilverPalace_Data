local SM_BW_NPCCrowd = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_NPCCrowd.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_NPCCrowd/SMC_BW_NPCCrowd"):New()
SM_BW_NPCCrowd.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_NPCCrowd/SL_BW_NPCCrowd"):New()

function SM_BW_NPCCrowd:NeedAutoTickSystem()
  return true
end

function SM_BW_NPCCrowd:OnConstruct(MainModuleConfig)
end

function SM_BW_NPCCrowd:OnInitialize(MainModuleConfig)
end

function SM_BW_NPCCrowd:OnUnInitialize()
end

return SM_BW_NPCCrowd
