local SM_Common_TimeDilationDrive = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_TimeDilationDrive.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TimeDilationDrive/SMC_Common_TimeDilationDrive"):New()
SM_Common_TimeDilationDrive.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TimeDilationDrive/SL_Common_TimeDilationDrive"):New()

function SM_Common_TimeDilationDrive:OnInitialize(MainModuleConfig)
end

function SM_Common_TimeDilationDrive:OnUnInitialize()
end

function SM_Common_TimeDilationDrive:RequestGamePause(reason)
  self.SubSystems.TimeDilationDriveSystem:RequestGamePause(reason)
end

function SM_Common_TimeDilationDrive:CancelGamePause(reason)
  self.SubSystems.TimeDilationDriveSystem:CancelGamePause(reason)
end

function SM_Common_TimeDilationDrive:IsGamePaused(reason)
  return self.SubSystems.TimeDilationDriveSystem:IsGamePaused(reason)
end

return SM_Common_TimeDilationDrive
