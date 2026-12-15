local SM_BW_GameBigWorldTime = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_GameBigWorldTime.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_GameBigWorldTime/SMC_BW_GameBigWorldTime"):New()
SM_BW_GameBigWorldTime.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_GameBigWorldTime/SL_BW_GameBigWorldTime"):New()

function SM_BW_GameBigWorldTime:OnConstruct()
end

function SM_BW_GameBigWorldTime:OnInitialize()
end

function SM_BW_GameBigWorldTime:OnUnInitialize()
end

function SM_BW_GameBigWorldTime:NeedAutoTickSystem()
  return true
end

function SM_BW_GameBigWorldTime:RegisterGameTimeChange(LuaObject, Callback)
  return self:GetGameBigWorldTimeSystem().OnGameTimeChangeDelegate:Register(LuaObject, Callback)
end

function SM_BW_GameBigWorldTime:UnregisterGameTimeChange(bindID)
  return self:GetGameBigWorldTimeSystem().OnGameTimeChangeDelegate:UnRegister(bindID)
end

function SM_BW_GameBigWorldTime:RegisterGameTimePeriodChange(LuaObject, Callback)
  return self:GetGameBigWorldTimeSystem().OnGameTimePeriodChangeDelegate:Register(LuaObject, Callback)
end

function SM_BW_GameBigWorldTime:UnregisterGameTimePeriodChange(bindID)
  return self:GetGameBigWorldTimeSystem().OnGameTimePeriodChangeDelegate:UnRegister(bindID)
end

function SM_BW_GameBigWorldTime:RegisterGameWeatherChange(LuaObject, Callback)
  return self:GetGameBigWorldTimeSystem().OnGameWeatherChangeDelegate:Register(LuaObject, Callback)
end

function SM_BW_GameBigWorldTime:UnregisterGameWeatherChange(BindID)
  return self:GetGameBigWorldTimeSystem().OnGameWeatherChangeDelegate:UnRegister(BindID)
end

function SM_BW_GameBigWorldTime:RequestPushGameTimeWeather(SlipToTime, NewWeather, PerformanceStyle, bLockTOD, LockReason)
  return self:GetGameBigWorldTimeSystem():RequestPushGameTimeWeather(SlipToTime, NewWeather, PerformanceStyle, bLockTOD, LockReason)
end

function SM_BW_GameBigWorldTime:NpcTimeCheck(TargetTime)
  return self:GetGameBigWorldTimeSystem():NpcTimeCheck(TargetTime)
end

function SM_BW_GameBigWorldTime:Send_CS_GAMETIME_ALIGN_REQ_Req()
  return self:GetGameBigWorldTimeSystem():Send_CS_GAMETIME_ALIGN_REQ_Req()
end

function SM_BW_GameBigWorldTime:UpdateTOD()
  return self:GetGameBigWorldTimeSystem():UpdateTOD()
end

function SM_BW_GameBigWorldTime:CalcTimePeriod(Time)
  return self:GetGameBigWorldTimeSystem():CalcTimePeriod(Time)
end

function SM_BW_GameBigWorldTime:GetPeriodWeather(TimePeriod)
  return self:GetGameBigWorldTimeSystem():GetPeriodWeather(TimePeriod)
end

function SM_BW_GameBigWorldTime:GetCurrentGameTime()
  return self:GetGameBigWorldTimeSystem():GetCurrentGameTime()
end

function SM_BW_GameBigWorldTime:GetCurrentGameTimePeriod()
  return self:GetGameBigWorldTimeSystem():GetCurrentGameTimePeriod()
end

function SM_BW_GameBigWorldTime:GetCurrentGameWeather()
  return self:GetGameBigWorldTimeSystem():GetCurrentGameWeather()
end

function SM_BW_GameBigWorldTime:IsTODLocked()
  return self:GetGameBigWorldTimeSystem().bIsTODLocked == true
end

function SM_BW_GameBigWorldTime:IsCurrentTodMatched(BeginTime, EndTime, Weather)
  return self:GetGameBigWorldTimeSystem():IsCurrentTodMatched(BeginTime, EndTime, Weather)
end

function SM_BW_GameBigWorldTime:GetGameBigWorldTimeSystem()
  return self:GetSubModuleSystem("GameBigWorldTime")
end

return SM_BW_GameBigWorldTime
