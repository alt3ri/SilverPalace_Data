local MainModule_CasinoBalatro = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_CasinoBalatro.MainModuleConfig = _SP.MakeClass("Module/MainModule_CasinoBalatro/MainModuleConfig_CasinoBalatro"):New()
MainModule_CasinoBalatro.SubModuleListConfig = _SP.MakeClass("Module/MainModule_CasinoBalatro/SubModuleList_CasinoBalatro"):New()

function MainModule_CasinoBalatro:OnConstruct()
  if not _SP.NetWork or not _SP.NetWork:IsNetMode() then
    local fakeNetWorkManager = require("Module/MainModule_UINavigationTest/GlobalSystem/g_UINavigationFakeNetWorkManager"):New()
    fakeNetWorkManager:OnInitialize(_SP.NetWork)
    _SP.NetWork = fakeNetWorkManager
  end
end

function MainModule_CasinoBalatro:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_CasinoBalatro:GetBalatroPlayerID()
  if not self.SubModules or not self.SubModules.BalatroFlowControl then
    return 1
  end
  return self.SubModules.BalatroFlowControl:GetBalatroPlayerID()
end

function MainModule_CasinoBalatro:OnInitialize(FromModule, ToModule)
  _SP.SPUtil.ShowMouseCursor(true, "CasinoBalatro")
end

function MainModule_CasinoBalatro:OnUnInitialize()
  _SP.SPUtil.ShowMouseCursor(false, "CasinoBalatro")
end

return MainModule_CasinoBalatro
