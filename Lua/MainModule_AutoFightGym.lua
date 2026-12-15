local MainModule_AutoFightGym = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_AutoFightGym.MainModuleConfig = _SP.MakeClass("Module/MainModule_AutoFightGym/MainModuleConfig_AutoFightGym"):New()
MainModule_AutoFightGym.SubModuleListConfig = _SP.MakeClass("Module/MainModule_AutoFightGym/SubModuleList_AutoFightGym"):New()

function MainModule_AutoFightGym:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_AutoFightGym:OnInitialize(FromModule, ToModule)
end

return MainModule_AutoFightGym
