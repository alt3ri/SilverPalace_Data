local SM_HR_HorseRaceEndUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_HR_HorseRaceEndUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_HorseRaceEndUI/SMC_HR_HorseRaceEndUI"):New()
SM_HR_HorseRaceEndUI.SystemListConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_HorseRaceEndUI/SL_HR_HorseRaceEndUI"):New()

function SM_HR_HorseRaceEndUI:OnInitialize(MainModuleConfig)
  self.ProxHandle = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HorseRaceEndUI,
    WidgetName = "UMG_HorseRace_Finish"
  })
end

function SM_HR_HorseRaceEndUI:OnUnInitialize()
end

function SM_HR_HorseRaceEndUI:OnSystemFunctionActive(Params, SystemFunctionType)
  self:GetViewModel():OpenWidget("UMG_HorseRace_Finish")
end

function SM_HR_HorseRaceEndUI:OnSystemFunctionDeActive()
  self:GetViewModel():CloseWidget("UMG_HorseRace_Finish")
end

function SM_HR_HorseRaceEndUI:TryExitSystem()
  if self.ProxHandle then
    self.ProxHandle:TryExitSystem()
  end
end

return SM_HR_HorseRaceEndUI
