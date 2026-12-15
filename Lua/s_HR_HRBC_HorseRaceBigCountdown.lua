local s_HR_HRBC_HorseRaceBigCountdown = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_HR_HRBC_HorseRaceBigCountdown:OnConstruct(waitingList)
end

function s_HR_HRBC_HorseRaceBigCountdown:OnInitialize(waitingList)
  self.ProxyHandle = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HorseRaceBigCountdown,
    WidgetName = "UMG_HorseRace_CountDown"
  })
end

function s_HR_HRBC_HorseRaceBigCountdown:OnUnInitialize()
end

function s_HR_HRBC_HorseRaceBigCountdown:OnActive()
end

function s_HR_HRBC_HorseRaceBigCountdown:OnClear(waitingList)
end

function s_HR_HRBC_HorseRaceBigCountdown:OnSystemFunctionActive(Params, SystemFunction)
  self.ViewModel:OpenWidget("UMG_HorseRace_CountDown")
  self.ProxyHandle:OnSystemFunctionActiveFinish()
end

function s_HR_HRBC_HorseRaceBigCountdown:OnSystemFunctionDeActive(Params, SystemFunction)
  self.ViewModel:CloseWidget("UMG_HorseRace_CountDown")
  self.ProxyHandle:OnSystemFunctionDeActiveFinish()
end

function s_HR_HRBC_HorseRaceBigCountdown:TryExitSystem()
  if self.ProxyHandle then
    self.ProxyHandle:TryExitSystem()
  end
end

return s_HR_HRBC_HorseRaceBigCountdown
