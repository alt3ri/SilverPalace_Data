local MainModule_WantedPoster = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_WantedPoster.MainModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/MainModuleConfig_WantedPoster"):New()
MainModule_WantedPoster.SubModuleListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SubModuleList_WantedPoster"):New()

function MainModule_WantedPoster:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_WantedPoster:OnInitialize(FromModule, ToModule)
  _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.Ride, "MainModule_WantedPoster")
  _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.Capture, "MainModule_WantedPoster")
  _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.Focus, "MainModule_WantedPoster")
end

function MainModule_WantedPoster:OnUnInitialize()
end

function MainModule_WantedPoster:GetDefaultInitializeSubModuleGroup()
  return {"CommonUI"}
end

return MainModule_WantedPoster
