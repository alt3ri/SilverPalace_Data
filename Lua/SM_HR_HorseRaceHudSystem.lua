local SM_HR_HorseRaceHudSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_HR_HorseRaceHudSystem.SubModuleConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_HorseRaceHudSystem/SMC_HR_HorseRaceHudSystem"):New()
SM_HR_HorseRaceHudSystem.SystemListConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_HorseRaceHudSystem/SL_HR_HorseRaceHudSystem"):New()

function SM_HR_HorseRaceHudSystem:OnConstruct(MainModuleConfig)
end

function SM_HR_HorseRaceHudSystem:OnInitialize(MainModuleConfig)
end

function SM_HR_HorseRaceHudSystem:OnUnInitialize()
end

function SM_HR_HorseRaceHudSystem:GetParticipantIDList()
  return self:GetHudSystem():GetParticipantIDList()
end

function SM_HR_HorseRaceHudSystem:GetParticipantNameByID(ParticipantID)
  return self:GetHudSystem():GetParticipantNameByID(ParticipantID)
end

function SM_HR_HorseRaceHudSystem:GetParticipantRankByID(ParticipantID)
  return self:GetHudSystem():GetParticipantRankByID(ParticipantID)
end

function SM_HR_HorseRaceHudSystem:GetPlayerBestRank()
  return self:GetHudSystem():GetPlayerBestRank()
end

function SM_HR_HorseRaceHudSystem:GetParticipantInfoByID(ParticipantID)
  return self:GetHudSystem():GetParticipantInfoByID(ParticipantID)
end

function SM_HR_HorseRaceHudSystem:GetAllRank()
  return self:GetHudSystem():GetAllRank()
end

function SM_HR_HorseRaceHudSystem:RegisterOnRankChanged(LuaObject, Callback, ...)
  return self:GetHudSystem().OnRankChangedDelegate:Register(LuaObject, Callback, ...)
end

function SM_HR_HorseRaceHudSystem:UnRegisterOnRankChanged(BindID)
  self:GetHudSystem().OnRankChangedDelegate:UnRegister(BindID)
end

function SM_HR_HorseRaceHudSystem:RegisterOnBuffChanged(LuaObject, Callback, ...)
  return self:GetHudSystem().OnBuffChangedDelegate:Register(LuaObject, Callback, ...)
end

function SM_HR_HorseRaceHudSystem:UnRegisterOnBuffChanged(BindID)
  self:GetHudSystem().OnBuffChangedDelegate:UnRegister(BindID)
end

function SM_HR_HorseRaceHudSystem:RegisterOnLapChanged(LuaObject, Callback, ...)
  return self:GetHudSystem().OnLapChangedDelegate:Register(LuaObject, Callback, ...)
end

function SM_HR_HorseRaceHudSystem:UnRegisterOnLapChanged(BindID)
  self:GetHudSystem().OnLapChangedDelegate:UnRegister(BindID)
end

function SM_HR_HorseRaceHudSystem:ShouldShowBeginningUI()
  return self:GetHudSystem().bShowBeginningUI
end

function SM_HR_HorseRaceHudSystem:GetHudSystem()
  return self:GetSubModuleSystem("HorseRaceHudSystem")
end

return SM_HR_HorseRaceHudSystem
