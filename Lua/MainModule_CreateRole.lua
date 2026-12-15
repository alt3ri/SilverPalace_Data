local MainModule_CreateRole = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_CreateRole.MainModuleConfig = _SP.MakeClass("Module/MainModule_CreateRole/MainModuleConfig_CreateRole"):New()
MainModule_CreateRole.SubModuleListConfig = _SP.MakeClass("Module/MainModule_CreateRole/SubModuleList_CreateRole"):New()

function MainModule_CreateRole:OnConstruct(FromModule, ToModule)
end

function MainModule_CreateRole:OnInitialize(FromModule, ToModule)
end

function MainModule_CreateRole:OnUnInitialize()
end

function MainModule_CreateRole:GetMainModuleConfig()
  return self.MainModuleConfig
end

return MainModule_CreateRole
