local MainModule_CoffeeMake = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_CoffeeMake.MainModuleConfig = _SP.MakeClass("Module/MainModule_CoffeeMake/MainModuleConfig_CoffeeMake"):New()
MainModule_CoffeeMake.SubModuleListConfig = _SP.MakeClass("Module/MainModule_CoffeeMake/SubModuleList_CoffeeMake"):New()

function MainModule_CoffeeMake:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_CoffeeMake:OnInitialize(FromModule, ToModule)
end

return MainModule_CoffeeMake
