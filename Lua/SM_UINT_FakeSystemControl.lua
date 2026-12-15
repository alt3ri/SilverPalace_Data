local SM_UINT_FakeSystemControl = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_UINT_FakeSystemControl.SubModuleConfig = _SP.MakeClass("Module/MainModule_UINavigationTest/SM_UINT_FakeSystemControl/SMC_UINT_FakeSystemControl"):New()
SM_UINT_FakeSystemControl.SystemListConfig = _SP.MakeClass("Module/MainModule_UINavigationTest/SM_UINT_FakeSystemControl/SL_UINT_FakeSystemControl"):New()

function SM_UINT_FakeSystemControl:OnConstruct(MainModuleConfig)
end

function SM_UINT_FakeSystemControl:OnInitialize(MainModuleConfig)
  for key, value in pairs(_SP.SystemFunctionController.Config.SystemFunctionConfig) do
    _SP.SystemFunctionController:SetSystemFunctionUnlockState(key, 1, "GlobalEvent")
  end
  if _SP.NetWork and not _SP.NetWork:IsNetMode() and _SP.ModuleManager.CurrentModule.SubModules.Guide then
    _SP.ModuleManager.CurrentModule.SubModules.Guide.SubSystems.Dispatcher:GM_StopTriggerGuide()
  end
end

function SM_UINT_FakeSystemControl:OnUnInitialize()
end

return SM_UINT_FakeSystemControl
