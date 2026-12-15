local MainModule_BattleSandbox = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_BattleSandbox.MainModuleConfig = _SP.MakeClass("Module/MainModule_BattleSandbox/MainModuleConfig_BattleSandbox"):New()
MainModule_BattleSandbox.SubModuleListConfig = _SP.MakeClass("Module/MainModule_BattleSandbox/SubModuleList_BattleSandbox"):New()

function MainModule_BattleSandbox:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_BattleSandbox:OnConstruct(FromModule, ToModule)
end

function MainModule_BattleSandbox:OnInitialize(FromModule, ToModule)
end

return MainModule_BattleSandbox
