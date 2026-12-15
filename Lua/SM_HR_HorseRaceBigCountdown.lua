local SM_HR_HorseRaceBigCountdown = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_HR_HorseRaceBigCountdown.SubModuleConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_HorseRaceBigCountdown/SMC_HR_HorseRaceBigCountdown"):New()
SM_HR_HorseRaceBigCountdown.SystemListConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_HorseRaceBigCountdown/SL_HR_HorseRaceBigCountdown"):New()

function SM_HR_HorseRaceBigCountdown:OnInitialize(MainModuleConfig)
end

function SM_HR_HorseRaceBigCountdown:OnUnInitialize()
end

function SM_HR_HorseRaceBigCountdown:TryExitSystem()
  local System = self:GetSubModuleSystem("HorseRaceBigCountdown")
  if System then
    System:TryExitSystem()
  end
end

return SM_HR_HorseRaceBigCountdown
