local MainModule_VersionUpdate = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_VersionUpdate.MainModuleConfig = _SP.MakeClass("StartUpDev/MainModule_VersionUpdate/MainModuleConfig_VersionUpdate"):New()
MainModule_VersionUpdate.SubModuleListConfig = _SP.MakeClass("StartUpDev/MainModule_VersionUpdate/SubModuleList_VersionUpdate"):New()

function MainModule_VersionUpdate:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_VersionUpdate:OnConstruct(FromModule, ToModule)
  _SP.Logger.Log("MainModule_VersionUpdate:OnConstruct")
end

function MainModule_VersionUpdate:OnInitialize(FromModule, ToModule)
  _SP.Logger.Log("MainModule_VersionUpdate:OnInitialize")
  _SP.SPUtil.ShowMouseCursor(true, "MainModule_VersionUpdate")
  _SP.WorldStateSystem:OnUISystemStart()
end

function MainModule_VersionUpdate:IsMainModuleInitializeBySelf()
  return true
end

function MainModule_VersionUpdate:OnUnInitialize(FromModule, ToModule)
  _SP.Logger.Log("MainModule_VersionUpdate:OnUnInitialize")
  _SP.SPUtil.ShowMouseCursor(false, "MainModule_VersionUpdate")
end

return MainModule_VersionUpdate
