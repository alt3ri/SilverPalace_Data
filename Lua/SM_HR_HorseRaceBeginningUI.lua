local SM_HR_HorseRaceBeginningUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_HR_HorseRaceBeginningUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_HorseRaceBeginningUI/SMC_HR_HorseRaceBeginningUI"):New()
SM_HR_HorseRaceBeginningUI.SystemListConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_HorseRaceBeginningUI/SL_HR_HorseRaceBeginningUI"):New()

function SM_HR_HorseRaceBeginningUI:OnInitialize(MainModuleConfig)
  self.ProxHandle = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HorseRaceBeginningUI,
    WidgetName = "UMG_HorseRace_Loading"
  })
end

function SM_HR_HorseRaceBeginningUI:OnUnInitialize()
end

function SM_HR_HorseRaceBeginningUI:OnSystemFunctionActive(Params, SystemFunctionType)
  local HorseRaceHudSystem = self:GetOtherSubModule("HorseRaceHudSystem")
  if HorseRaceHudSystem and HorseRaceHudSystem:ShouldShowBeginningUI() then
    self:GetViewModel():OpenWidget("UMG_HorseRace_Loading")
  else
    self:TryExitSystem()
  end
end

function SM_HR_HorseRaceBeginningUI:OnSystemFunctionDeActive()
  self:GetViewModel():CloseWidget("UMG_HorseRace_Loading")
end

function SM_HR_HorseRaceBeginningUI:TryExitSystem()
  if self.ProxHandle then
    self.ProxHandle:TryExitSystem()
  end
end

return SM_HR_HorseRaceBeginningUI
