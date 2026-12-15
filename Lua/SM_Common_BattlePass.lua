local SM_Common_BattlePass = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BattlePass.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BattlePass/SMC_Common_BattlePass"):New()
SM_Common_BattlePass.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BattlePass/SL_Common_BattlePass"):New()

function SM_Common_BattlePass:OnConstruct()
end

function SM_Common_BattlePass:OnInitialize()
end

function SM_Common_BattlePass:OnUnInitialize()
end

function SM_Common_BattlePass:RegisterBattlePassDataUpdate(LuaObject, Callback, ...)
  return self:GetBattlePassSystem().OnBattlePassDataUpdateDelegate:Register(LuaObject, Callback)
end

function SM_Common_BattlePass:UnregisterBattlePassDataUpdate(BindID)
  return self:GetBattlePassSystem().OnBattlePassDataUpdateDelegate:UnRegister(BindID)
end

function SM_Common_BattlePass:GetBattlePassUpdateParam(BattlePassID)
  return self:GetBattlePassSystem():GetBattlePassUpdateParam(BattlePassID)
end

function SM_Common_BattlePass:RequestClaimBattlePassReward(BattlePassID, LuaObject, Callback)
  return self:GetBattlePassSystem():RequestClaimBattlePassReward(BattlePassID, LuaObject, Callback)
end

function SM_Common_BattlePass:GetBattlePassLevel(BattlePassID)
  return self:GetBattlePassSystem():GetBattlePassLevel(BattlePassID)
end

function SM_Common_BattlePass:GetBattlePassLevelExp(BattlePassID)
  return self:GetBattlePassSystem():GetBattlePassLevelExp(BattlePassID)
end

function SM_Common_BattlePass:GetBattlePassLevelTotalExp(BattlePassID)
  return self:GetBattlePassSystem():GetBattlePassLevelTotalExp(BattlePassID)
end

function SM_Common_BattlePass:GetBattlePassHasTotalExp(BattlePassID)
  return self:GetBattlePassSystem():GetBattlePassHasTotalExp(BattlePassID)
end

function SM_Common_BattlePass:GetBattlePassClaimedRewardLevel(BattlePassID)
  return self:GetBattlePassSystem():GetBattlePassClaimedRewardLevel(BattlePassID)
end

function SM_Common_BattlePass:GetBattlePassMaxLevel(BattlePassID)
  return self:GetBattlePassSystem():GetBattlePassMaxLevel(BattlePassID)
end

function SM_Common_BattlePass:GetBattlePassMaxExp(BattlePassID)
  return self:GetBattlePassSystem():GetBattlePassMaxExp(BattlePassID)
end

function SM_Common_BattlePass:GetNextLandmarkLevelRow(BattlePassID)
  return self:GetBattlePassSystem():GetNextLandmarkLevelRow(BattlePassID)
end

function SM_Common_BattlePass:GetBattlePassSystem()
  return self:GetSubModuleSystem("BattlePass")
end

function SM_Common_BattlePass:IsInBattlePassTime(BattlePassID)
  local BattlePassConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BattlePass, BattlePassID)
  if not BattlePassConfig then
    return false, 0, 0
  end
  local StartTimeStr = _SP.GameTimeClockSystem:ConvertTimeByTimeType(BattlePassConfig.StartTime, BattlePassConfig.StartTimeType)
  local EndTimeStr = _SP.GameTimeClockSystem:ConvertTimeByTimeType(BattlePassConfig.EndTime, BattlePassConfig.EndTimeType)
  local StartTime = tonumber(_SP.GameTimeClockSystem:TimeStringToStamp(StartTimeStr))
  local EndTime = tonumber(_SP.GameTimeClockSystem:TimeStringToStamp(EndTimeStr))
  local CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  local bInTime = StartTime <= CurTime and EndTime > CurTime
  return bInTime, StartTime, EndTime
end

return SM_Common_BattlePass
