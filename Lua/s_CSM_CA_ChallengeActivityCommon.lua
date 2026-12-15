local s_CSM_CA_ChallengeActivityCommon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CA_ChallengeActivityCommon:OnConstruct()
  self.DataStore = _SP.MakeClass("Module/CommonSubModule/SubModule_ChallengeActivity/Data/It_CSM_CA_ChallengeActivityDataStore").New()
  self.WaitingListHandleMap = {}
  self.StartRequestPending = {}
  self.ClaimRequestPending = {}
  self.bReadyToEnterMap = nil
  self.LevelInfoRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHALLENGE_STAGE_DATA_RSP.cmd, self, self.OnLevelInfoRsp)
  self.StartLevelRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHALLENGE_STAGE_START_LEVEL_RSP.cmd, self, self.OnStartLevelRsp)
  self.ClaimRewardRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHALLENGE_STAGE_REWARD_RSP.cmd, self, self.OnClaimRewardRsp)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_CSM_CA_ChallengeActivityCommon:OnUnInitialize()
  for ActivityID in pairs(self.WaitingListHandleMap) do
    self:_FinishWaiting(ActivityID)
  end
  self.WaitingListHandleMap = nil
  _SP.NetWork:UnRegisterNetHandler(self.LevelInfoRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.StartLevelRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.ClaimRewardRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.NetEstablishEventID)
  self.DataStore:OnUnInitialize()
  self.DataStore = nil
  self.StartRequestPending = nil
  self.ClaimRequestPending = nil
  self.bReadyToEnterMap = nil
end

function s_CSM_CA_ChallengeActivityCommon:OnEstablish()
  self.StartRequestPending = {}
  self.ClaimRequestPending = {}
  for ActivityID, _ in pairs(self.WaitingListHandleMap) do
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHALLENGE_STAGE_DATA_REQ, {activity_id = ActivityID}, false)
  end
end

function s_CSM_CA_ChallengeActivityCommon:IsActivityAvailable(ActivityID)
  local ActivityModule = self:GetOtherSubModule("Activity")
  if not ActivityModule then
    _SP.Logger.LogWarn("[ChallengeActivity] Activity module is not found")
    return false
  end
  return ActivityModule:IsActivityUnlocked(ActivityID)
end

function s_CSM_CA_ChallengeActivityCommon:InitNetData(ActivityID, WaitingList)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if not ActivityID then
    _SP.Logger.LogWarn("[ChallengeActivity] InitNetData unsupported ActivityID=%s", tostring(ActivityID))
    return
  end
  if not self:IsActivityAvailable(ActivityID) then
    _SP.Logger.LogWarn("[ChallengeActivity] InitNetData unavailable ActivityID=%s", tostring(ActivityID))
    return
  end
  if WaitingList and not self.WaitingListHandleMap[ActivityID] then
    self.WaitingListHandleMap[ActivityID] = WaitingList:RegisterWaitingList(string.format("[ChallengeActivity]InitNetData_ActivityID=%s_%s", tostring(ActivityID), self.SubSystemName))
  end
  self.DataStore:FindOrAddActivityData(ActivityID).bNetDataValid = false
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHALLENGE_STAGE_DATA_REQ, {activity_id = ActivityID}, false)
end

function s_CSM_CA_ChallengeActivityCommon:OnLevelInfoRsp(MsgInfo)
  local ActivityID = MsgInfo.activity_id
  self:_FinishWaiting(ActivityID)
  if 0 == MsgInfo.result then
    self.DataStore:ApplyFullData(ActivityID, MsgInfo.level_datas, MsgInfo.reward_states)
  else
    _SP.Logger.LogWarn("[ChallengeActivity] query data failed, ActivityID=%s result=%q", tostring(ActivityID), _SP.NetWork:GetErrorMessage(MsgInfo.result))
    self:_ShowErrorToast(MsgInfo.result)
  end
end

function s_CSM_CA_ChallengeActivityCommon:IsLevelAvailable(ActivityID, LevelID)
  local ActivityData = self.DataStore.ActivityDataMap[ActivityID]
  if not (ActivityData and ActivityData.bNetDataValid) or not self:IsActivityAvailable(ActivityID) then
    return false
  end
  local LevelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ChallengeStageActivityLevel, LevelID)
  if not LevelRow then
    _SP.Logger.LogCfgError("P_ChallengeStageActivityLevel", LevelID, "LevelID", "[ChallengeActivity] level config is not found")
    return false
  end
  local PrevLevelID = LevelRow.PreLevelID
  if PrevLevelID and PrevLevelID > 0 then
    local PrevLevelData = ActivityData.LevelDataMap[PrevLevelID]
    if not PrevLevelData or PrevLevelData.BestScore <= 0 then
      _SP.Logger.LogWarn("[ChallengeActivity] previous level is not completed, LevelID=%s", tostring(PrevLevelID))
      return false
    end
  end
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    _SP.Logger.LogWarn("[ChallengeActivity] server time is not valid")
    return false
  end
  local LevelData = ActivityData.LevelDataMap[LevelID]
  if not LevelData or _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() < LevelData.StartTime then
    _SP.Logger.LogWarn("[ChallengeActivity] level is not open, LevelID=%s", tostring(LevelID))
    return false
  end
  _SP.Logger.LogFormat("[ChallengeActivity] level is available, ActivityID=%s, LevelID=%s", tostring(ActivityID), tostring(LevelID))
  return true
end

function s_CSM_CA_ChallengeActivityCommon:RequestStartLevel(ActivityID, LevelID)
  if not (ActivityID and LevelID) or not self:IsLevelAvailable(ActivityID, LevelID) then
    return false
  end
  if self.StartRequestPending[ActivityID] then
    _SP.Logger.LogWarn("[ChallengeActivity] start request is pending, ActivityID=%s", tostring(ActivityID))
    return false
  end
  self.StartRequestPending[ActivityID] = true
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHALLENGE_STAGE_START_LEVEL_REQ, {activity_id = ActivityID, level_id = LevelID}, false)
  return true
end

function s_CSM_CA_ChallengeActivityCommon:OnStartLevelRsp(MsgInfo)
  local ActivityID = MsgInfo.activity_id
  if not ActivityID then
    return
  end
  self.StartRequestPending[ActivityID] = nil
  if 0 == MsgInfo.result then
    local LevelData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ChallengeStageActivityLevel, MsgInfo.level_id)
    if not LevelData then
      _SP.Logger.LogWarn("[ChallengeActivity] level data is not found, LevelID=%s", tostring(MsgInfo.level_id))
      return
    end
    local TargetMapID = LevelData.TargetMapID
    if TargetMapID and TargetMapID > 0 then
      local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
      if not WorldRegionModule then
        _SP.Logger.LogWarn("[ChallengeActivity] WorldRegionModule is not found")
        return
      end
      self.bReadyToEnterMap = true
      WorldRegionModule:TravelToMap(TargetMapID)
      _SP.Logger.LogFormat("[ChallengeActivity] StartLevelSucceeded, ActivityID=%s, TargetMapID=%s", tostring(ActivityID), tostring(TargetMapID))
    else
      _SP.Logger.LogFormat("[ChallengeActivity] StartLevelSucceeded, ActivityID=%s", tostring(ActivityID))
    end
  else
    _SP.Logger.LogWarn("[ChallengeActivity] start level failed, ActivityID=%s result=%q", tostring(ActivityID), _SP.NetWork:GetErrorMessage(MsgInfo.result))
    self:_ShowErrorToast(MsgInfo.result)
  end
end

function s_CSM_CA_ChallengeActivityCommon:RequestClaimReward(ActivityID)
  local ActivityData = ActivityID and self.DataStore.ActivityDataMap[ActivityID] or nil
  if not (ActivityData and ActivityData.bNetDataValid) or not self:IsActivityAvailable(ActivityID) then
    return
  end
  if self.ClaimRequestPending[ActivityID] then
    _SP.Logger.LogWarn("[ChallengeActivity] claim request is pending, ActivityID=%s", tostring(ActivityID))
    return
  end
  local bHasClaimableReward = false
  for _, RewardInfo in pairs(ActivityData.TotalStarRewardMap) do
    if RewardInfo.bCompleted and not RewardInfo.bClaimed then
      bHasClaimableReward = true
      break
    end
  end
  if not bHasClaimableReward then
    _SP.Logger.LogWarn("[ChallengeActivity] no claimable reward, ActivityID=%s", tostring(ActivityID))
    return
  end
  self.ClaimRequestPending[ActivityID] = true
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHALLENGE_STAGE_REWARD_REQ, {activity_id = ActivityID}, true)
end

function s_CSM_CA_ChallengeActivityCommon:OnClaimRewardRsp(MsgInfo)
  local ActivityID = MsgInfo and tonumber(MsgInfo.activity_id)
  if not ActivityID then
    return
  end
  self.ClaimRequestPending[ActivityID] = nil
  if 0 == MsgInfo.result then
    self.DataStore:MarkClaimableRewardsClaimed(ActivityID)
  elseif MsgInfo.result ~= _SP.MsgEnum.EnmTextCode.ENM_TEXT_ITEM_HOLD_MAX and MsgInfo.result ~= _SP.MsgEnum.EnmTextCode.ENM_TEXT_PACKAGE_FULL then
    _SP.Logger.LogWarn("[ChallengeActivity] claim reward failed, ActivityID=%s result=%q", tostring(ActivityID), _SP.NetWork:GetErrorMessage(MsgInfo.result))
    self:_ShowErrorToast(MsgInfo.result)
  end
end

function s_CSM_CA_ChallengeActivityCommon:_FinishWaiting(ActivityID)
  local WaitingListHandle = self.WaitingListHandleMap[ActivityID]
  if WaitingListHandle then
    WaitingListHandle:OnWaitingOver()
    self.WaitingListHandleMap[ActivityID] = nil
  end
end

function s_CSM_CA_ChallengeActivityCommon:IsActivityDataValid(ActivityID)
  return self.DataStore:IsActivityDataValid(ActivityID)
end

function s_CSM_CA_ChallengeActivityCommon:GetLevelInfo(ActivityID, LevelID)
  return self.DataStore:GetLevelInfo(ActivityID, LevelID)
end

function s_CSM_CA_ChallengeActivityCommon:_ShowErrorToast(ErrorCode)
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    PopupModule:ShowErrorCodeToast(ErrorCode)
  end
end

return s_CSM_CA_ChallengeActivityCommon
