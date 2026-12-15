local SM_Common_ChallengeActivity = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ChallengeActivity.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ChallengeActivity/SMC_Common_ChallengeActivity"):New()
SM_Common_ChallengeActivity.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ChallengeActivity/SL_Common_ChallengeActivity"):New()

function SM_Common_ChallengeActivity:GetActivityID(SystemName)
  local Value = self.SubModuleConfig.ActivityIDMap[SystemName]
  if not Value then
    _SP.Logger.LogWarn("[ChallengeActivity] activity config %s is not found in SMC_Common_ChallengeActivity.ActivityIDMap", tostring(SystemName))
    return
  end
  local ActivityID = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_ChallengeStageActivityConfig, Value))
  if not ActivityID then
    _SP.Logger.LogCfgError("P_ChallengeStageActivityConfig", Value, "Key", "[ChallengeActivity] activity config is not found")
    return
  end
  return ActivityID
end

function SM_Common_ChallengeActivity:InitNetData(ActivityID, WaitingList)
  self:GetCommonSystem():InitNetData(ActivityID, WaitingList)
end

function SM_Common_ChallengeActivity:IsActivityDataValid(ActivityID)
  return self:GetCommonSystem():IsActivityDataValid(ActivityID)
end

function SM_Common_ChallengeActivity:GetLevelInfo(ActivityID, LevelID)
  return self:GetCommonSystem():GetLevelInfo(ActivityID, LevelID)
end

function SM_Common_ChallengeActivity:IsLevelAvailable(ActivityID, LevelID)
  return self:GetCommonSystem():IsLevelAvailable(ActivityID, LevelID)
end

function SM_Common_ChallengeActivity:RequestStartLevel(ActivityID, LevelID)
  return self:GetCommonSystem():RequestStartLevel(ActivityID, LevelID)
end

function SM_Common_ChallengeActivity:GetActivityInfo(ActivityID)
  return self:GetCommonSystem().DataStore.ActivityDataMap[ActivityID]
end

function SM_Common_ChallengeActivity:RequestClaimReward(ActivityID)
  return self:GetCommonSystem():RequestClaimReward(ActivityID)
end

function SM_Common_ChallengeActivity:GetCommonSystem()
  return self:GetSubModuleSystem("Common")
end

return SM_Common_ChallengeActivity
