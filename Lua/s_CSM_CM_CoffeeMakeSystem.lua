local s_CSM_CM_CoffeeMakeSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CM_CoffeeMakeSystem:OnConstruct()
  self.CoffeeStageDataMap = {}
  self.StageInfoRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_COFFEE_STAGE_INFO.cmd, self, self.OnStageInfoRsp)
  self.StartStageRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_COFFEE_START_STAGE.cmd, self, self.OnStartStageRsp)
  self.ClaimRewardRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_COFFEE_CLAIM_REWARD.cmd, self, self.OnClaimRepeatableRewardRsp)
  self.Delegate_RepeatableRewardClaimed = _SP.DeclarationUtil.LuaDelegate()
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetDisConnectedEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self.bNetDataValid = false
end

function s_CSM_CM_CoffeeMakeSystem:OnInitialize()
  self.bReadyToEnterMap = false
end

function s_CSM_CM_CoffeeMakeSystem:OnUnInitialize()
  self.CoffeeStageDataMap = nil
  _SP.NetWork:UnRegisterNetHandler(self.StageInfoRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.StartStageRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.ClaimRewardRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.NetDisConnectedEventID)
end

function s_CSM_CM_CoffeeMakeSystem:OnEstablish()
  _SP.Logger.Log("s_CSM_CM_CoffeeMakeSystem:OnEstablish")
  if self.WaitingListHandle and not self.bNetDataValid then
    _SP.Logger.Log("s_CSM_CM_CoffeeMakeSystem:OnEstablish, re-send stage info request")
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_COFFEE_STAGE_INFO, {}, false)
  end
end

function s_CSM_CM_CoffeeMakeSystem:InitNetData(WaitingList)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList("InitNetData_" .. self.SubSystemName)
  end
  self.bNetDataValid = false
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_COFFEE_STAGE_INFO, {}, false)
end

function s_CSM_CM_CoffeeMakeSystem:OnStageInfoRsp(MsgInfo)
  _SP.Logger.Log("[CoffeeMake]s_CSM_CM_CoffeeMakeSystem:OnStageInfoRsp")
  if self.WaitingListHandle ~= nil then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  if 0 == MsgInfo.result then
    self.bNetDataValid = true
    self:UpdateStageData(MsgInfo)
  else
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeSystem:OnStageInfoRsp failed, result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    self:_ShowErrorToast(MsgInfo.result)
  end
end

function s_CSM_CM_CoffeeMakeSystem:UpdateStageData(MsgInfo)
  for _, StageInfo in pairs(MsgInfo.stages) do
    local StageData = self.CoffeeStageDataMap[StageInfo.stage_id]
    if not StageData then
      StageData = {
        StageID = StageInfo.stage_id,
        Status = StageInfo.status,
        BestScore = StageInfo.best_score,
        IndexStar = {
          0,
          0,
          0
        }
      }
      for _, v in pairs(StageInfo.index_star) do
        StageData.IndexStar[v] = 1
      end
      self.CoffeeStageDataMap[StageInfo.stage_id] = StageData
    else
      StageData.Status = StageInfo.status
      StageData.BestScore = StageInfo.best_score
      StageData.IndexStar = {
        0,
        0,
        0
      }
      for _, v in pairs(StageInfo.index_star) do
        StageData.IndexStar[v] = 1
      end
    end
  end
end

function s_CSM_CM_CoffeeMakeSystem:GetStageDataByID(StageID)
  return self.CoffeeStageDataMap[StageID]
end

function s_CSM_CM_CoffeeMakeSystem:GetAllStageData()
  return self.CoffeeStageDataMap
end

function s_CSM_CM_CoffeeMakeSystem:RequestStartStage(StageID)
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeSystem:RequestStartStage StageID=%q", StageID)
  if _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.CoffeeMake then
    local StageData = self:GetStageDataByID(StageID)
    if not StageData then
      _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeSystem:RequestStartStage cannot find StageData, StageID=%q", StageID)
      return
    end
    if StageData.Status < 1 then
      _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeSystem:RequestStartStage Stage is not unlocked, StageID=%q", StageID)
      return
    end
  end
  if self.bReadyToEnterMap == true then
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeSystem:RequestStartStage Already in entering process")
    return
  end
  local ReqBody = {stage_id = StageID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_COFFEE_START_STAGE, ReqBody, false)
end

function s_CSM_CM_CoffeeMakeSystem:OnStartStageRsp(MsgInfo)
  _SP.Logger.Log("[CoffeeMake]s_CSM_CM_CoffeeMakeSystem:OnStartStageRsp")
  if 0 == MsgInfo.result then
    local TargetMapID = math.floor(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CoffeeConfig, "MapID") or 0)
    if not TargetMapID or 0 == TargetMapID then
      _SP.Logger.LogCfgError("P_CoffeeConfig", "MapID", nil, "[CoffeeMake]s_CSM_CM_CoffeeMakeSystem:OnStartStageRsp TargetMapID not found in P_CoffeeConfig")
      return
    end
    local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    if not WorldRegionModule then
      _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeSystem:OnStartStageRsp, WorldRegionModule is nil")
      return
    end
    _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeSystem:OnStartStageRsp, SwitchMap to %q", TargetMapID)
    self.bReadyToEnterMap = true
    WorldRegionModule:TravelToMap(TargetMapID)
  else
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeSystem:OnStartStageRsp failed, result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    self:_ShowErrorToast(MsgInfo.result)
  end
end

function s_CSM_CM_CoffeeMakeSystem:RequestClaimRepeatableReward(StageID, ReceiveTime)
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeSystem:RequestClaimRepeatableReward StageID=%q, ReceiveTime=%q", StageID, ReceiveTime)
  ReceiveTime = ReceiveTime or 1
  local ReqBody = {stage_id = StageID, receive_times = ReceiveTime}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_COFFEE_CLAIM_REWARD, ReqBody, true)
end

function s_CSM_CM_CoffeeMakeSystem:OnClaimRepeatableRewardRsp(MsgInfo)
  _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CM_CoffeeMakeSystem:OnClaimRepeatableRewardRsp result=%q", MsgInfo.result)
  if 0 == MsgInfo.result then
    self.Delegate_RepeatableRewardClaimed:ExecuteIfBind(MsgInfo.rewards)
  else
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CM_CoffeeMakeSystem:OnClaimRepeatableRewardRsp failed, result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    self:_ShowErrorToast(MsgInfo.result)
  end
end

function s_CSM_CM_CoffeeMakeSystem:ExitGameplay()
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if WorldRegionModule then
    local FinishEnterMapMsg = WorldRegionModule:GetCurrentFinishEnterMapMsg()
    _SP.Logger.LogFormat("s_CSM_CM_CoffeeMakeSystem:ExitGameplay, back to mapid=%d", FinishEnterMapMsg.world_map_id)
    WorldRegionModule:TravelToMap(FinishEnterMapMsg.world_map_id)
  else
    _SP.Logger.LogWarn("s_CSM_CM_CoffeeMakeSystem:ExitGameplay, WorldRegionModule is nil")
  end
end

function s_CSM_CM_CoffeeMakeSystem:_ShowErrorToast(ErrorCode)
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    PopupModule:ShowErrorCodeToast(ErrorCode)
  end
end

return s_CSM_CM_CoffeeMakeSystem
