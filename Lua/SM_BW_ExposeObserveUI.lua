local SM_BW_ExposeObserveUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_BW_ExposeObserveUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_ExposeObserveUI/SMC_BW_ExposeObserveUI"):New()
SM_BW_ExposeObserveUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_ExposeObserveUI/SL_BW_ExposeObserveUI"):New()

function SM_BW_ExposeObserveUI:OnConstruct(MainModuleConfig)
  self.MultiCastDelegate_OnBarrageTurnStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_BW_ExposeObserveUI:OnInitialize(MainModuleConfig)
  self.MainSystem = self:GetSubModuleSystem("Main")
end

function SM_BW_ExposeObserveUI:OnUnInitialize()
end

function SM_BW_ExposeObserveUI:ObserveUITick(DeltaTime)
  self.MainSystem:ObserveUITick(DeltaTime)
end

return SM_BW_ExposeObserveUI
