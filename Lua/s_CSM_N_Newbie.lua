local s_CSM_N_Newbie = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_N_Newbie:OnConstruct()
  self.NewbieUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.NewbieStageUnlockDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DataStore = _SP.MakeClass("Module/CommonSubModule/SubModule_Newbie/Data/It_Newbie_DataStore").New(self)
  self.NewbieGetDataHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_NEWBIE_GET_DATA_RESPONSE.cmd, self, self.OnNewbieGetDataRsp)
  self.NewbieProgressUpdateHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_NEWBIE_PROGRESS_UPDATE_NTF.cmd, self, self.OnNewbieProgressUpdateNtf)
  self.NewbieClaimEventRewardHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_NEWBIE_CLAIM_NEWBIE_REWARD_RESPONSE.cmd, self, self.OnNewbieClaimEventRewardRsp)
  self.NewbieClaimStageHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_NEWBIE_CLAIM_STAGE_REWARD_RESPONSE.cmd, self, self.OnNewbieClaimStageRsp)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishEventHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_CSM_N_Newbie:OnEstablish()
  _SP.Logger.Log("s_CSM_N_Newbie:OnEstablish")
  if self.WaitingListHandle and not self.bDataReady then
    _SP.Logger.Log("s_CSM_N_Newbie:OnEstablish, re-send newbie data request")
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_NEWBIE_GET_DATA_REQUEST, {}, false)
  end
end

function s_CSM_N_Newbie:InitNewbieNetwork(WaitingList)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList(self.SubSystemName .. " WaitNewbieNetworkData")
  else
    _SP.Logger.LogWarn("s_CSM_N_Newbie:InitNewbieNetwork Invalid Param")
  end
  self.bDataReady = false
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_NEWBIE_GET_DATA_REQUEST, {}, false)
end

function s_CSM_N_Newbie:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self.NewbieGetDataHandle)
  _SP.NetWork:UnRegisterNetHandler(self.NewbieProgressUpdateHandle)
  _SP.NetWork:UnRegisterNetHandler(self.NewbieClaimEventRewardHandle)
  _SP.NetWork:UnRegisterNetHandler(self.NewbieClaimStageHandle)
  _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventHandle)
  self.DataStore = nil
end

function s_CSM_N_Newbie:OnNewbieGetDataRsp(MsgInfo)
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  if 0 == MsgInfo.result then
    self.bDataReady = true
    self.DataStore:InitDataTable()
    self.DataStore:InitServerData(MsgInfo)
  else
    _SP.Logger.LogFormat("s_CSM_N_Newbie:OnNewbieGetDataRsp:Fail, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_N_Newbie:OnNewbieProgressUpdateNtf(MsgInfo)
  _SP.Logger.Log("s_CSM_N_Newbie:OnNewbieProgressUpdateNtf")
  local NewUnlockedStageList = self.DataStore:UpdateEvent(MsgInfo)
  self.NewbieUpdateDelegate:Broadcast()
  if next(NewUnlockedStageList) then
    self.NewbieStageUnlockDelegate:Broadcast(NewUnlockedStageList)
  end
end

function s_CSM_N_Newbie:RequestClaimNewbieEventReward(NewbieID)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  local NewbieInfo = self.DataStore:GetNewbieInfo(NewbieID)
  if nil == NewbieInfo then
    _SP.Logger.LogWarn("s_CSM_N_Newbie:RequestNewbieReward NewbieID is nil")
    return
  end
  if NewbieInfo.bFinished == false then
    _SP.Logger.LogWarn("s_CSM_N_Newbie:RequestNewbieReward NewbieID %q not finished, cannot claim reward", NewbieID)
    return
  end
  if NewbieInfo.IsRewardGet == true then
    _SP.Logger.LogWarn("s_CSM_N_Newbie:RequestNewbieReward NewbieID %q reward already received", NewbieID)
    return
  end
  local RequestBody = {newbie_id = NewbieID}
  _SP.Logger.LogFormat("s_CSM_N_Newbie:RequestNewbieReward, NewbieID:%q", NewbieID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_NEWBIE_CLAIM_NEWBIE_REWARD_REQUEST, RequestBody, true)
end

function s_CSM_N_Newbie:OnNewbieClaimEventRewardRsp(MsgInfo)
  if 0 == MsgInfo.result then
    _SP.Logger.LogFormat("s_CSM_N_Newbie:OnNewbieClaimEventRewardRsp:Success, NewbieID:%q", MsgInfo.newbie_id)
    self.DataStore:UpdateEventReward(MsgInfo)
    self.NewbieUpdateDelegate:Broadcast()
  elseif MsgInfo.result ~= _SP.MsgEnum.EnmTextCode.ENM_TEXT_ITEM_HOLD_MAX and MsgInfo.result ~= _SP.MsgEnum.EnmTextCode.ENM_TEXT_PACKAGE_FULL then
    _SP.Logger.LogWarn("s_CSM_N_Newbie:OnNewbieClaimEventRewardRsp:Fail, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_N_Newbie:RequestClaimNewbieStageReward(NewbieStageID)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  local NewbieStageInfo = self.DataStore:GetNewbieStageInfo(NewbieStageID)
  if nil == NewbieStageInfo then
    _SP.Logger.LogWarn("s_CSM_N_Newbie:RequestClaimNewbieStageReward NewbieStageID %q not found", NewbieStageID)
    return
  end
  if NewbieStageInfo.IsRewardGet == true then
    _SP.Logger.LogWarn("s_CSM_N_Newbie:RequestClaimNewbieStageReward NewbieStageID %q reward already received", NewbieStageID)
    return
  end
  local RequestBody = {stage_id = NewbieStageID}
  _SP.Logger.LogFormat("s_CSM_N_Newbie:RequestClaimNewbieStageReward, NewbieStageID:%q", NewbieStageID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_NEWBIE_CLAIM_STAGE_REWARD_REQUEST, RequestBody, true)
end

function s_CSM_N_Newbie:OnNewbieClaimStageRsp(MsgInfo)
  if 0 == MsgInfo.result then
    _SP.Logger.LogFormat("s_CSM_N_Newbie:OnNewbieClaimStageRsp:Success, NewbieStageID:%q", MsgInfo.stage_id)
    self.DataStore:UpdateStageReward(MsgInfo)
    self.NewbieUpdateDelegate:Broadcast()
  elseif MsgInfo.result ~= _SP.MsgEnum.EnmTextCode.ENM_TEXT_ITEM_HOLD_MAX and MsgInfo.result ~= _SP.MsgEnum.EnmTextCode.ENM_TEXT_PACKAGE_FULL then
    _SP.Logger.LogWarn("s_CSM_N_Newbie:OnNewbieClaimStageRsp:Fail, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_N_Newbie:IsDataValid()
  return self.bDataReady
end

function s_CSM_N_Newbie:GetNewbieStageInfoByID(NewbieStageID)
  return self.DataStore:GetNewbieStageInfo(NewbieStageID)
end

function s_CSM_N_Newbie:GetNewbieInfoByID(NewbieID)
  return self.DataStore:GetNewbieInfo(NewbieID)
end

function s_CSM_N_Newbie:DebugPrintNewbieInfo(NewbieID)
  local NewbieInfo = self:GetNewbieInfoByID(NewbieID)
  if NewbieInfo then
    _SP.Logger.LogFormat("s_CSM_N_Newbie: Info [ID:%q]--- Progress: %q/%q, bFinished: %q, IsRewardGet: %q", NewbieID, NewbieInfo.Progress, NewbieInfo.Target, NewbieInfo.bFinished, NewbieInfo.IsRewardGet)
  end
end

function s_CSM_N_Newbie:DebugPrintNewbieStage(NewbieStageID)
  local NewbieStageInfo = self:GetNewbieStageInfoByID(NewbieStageID)
  if NewbieStageInfo then
    _SP.Logger.LogFormat("s_CSM_N_Newbie: Stage Info [ID:%q]--- Progress: %q/%q, IsRewardGet: %q", NewbieStageInfo.ID, NewbieStageInfo.Progress, NewbieStageInfo.Target, NewbieStageInfo.IsRewardGet)
  end
end

return s_CSM_N_Newbie
