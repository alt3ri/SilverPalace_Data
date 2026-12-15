local MainModule_NPCFlow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_NPCFlow.MainModuleConfig = _SP.MakeClass("Module/MainModule_NPCFlow/MainModuleConfig_NPCFlow"):New()
MainModule_NPCFlow.SubModuleListConfig = _SP.MakeClass("Module/MainModule_NPCFlow/SubModuleList_NPCFlow"):New()

function MainModule_NPCFlow:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_NPCFlow:OnConstruct()
end

function MainModule_NPCFlow:OnInitialize(FromModule, ToModule)
end

function MainModule_NPCFlow:OnUnInitialize()
end

return MainModule_NPCFlow
