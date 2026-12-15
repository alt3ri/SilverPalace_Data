local s_CSM_GE_GlobalEvent = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GE_GlobalEvent:OnConstruct()
  self.DataStore = _SP.MakeClass("Module/CommonSubModule/SubModule_GlobalEvent/Data/It_GlobalEvent_DataStore").New()
  self.OnUnlockConditionChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.UnlockConditionQueryRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_UNLOCK_DATA_GET.cmd, self, self.OnUnlockConditionQueryRsp)
  self.UnlockConditionUpdateHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_UNLOCK_CONDITION_UPDATE_NTF.cmd, self, self.OnUnlockConditionUpdate)
  self.UnlockFeatureUpdateHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_UNLOCK_FEATURE_UPDATE_NTF.cmd, self, self.OnUnlockFeatureUpdateNtf)
  self.UnlockFeaturePlayAnimationRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_UNLOCK_FEATURE_PLAY_ANIMATION_RSP.cmd, self, self.OnUnlockFeaturePlayAnimationRsp)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self.WaitingPopupFeatureIDs = {}
end

function s_CSM_GE_GlobalEvent:OnInitializeNetworkData(WaitingList)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_UNLOCK_DATA_GET, {}, false)
  self.WaitUnlockConditionQueryRspHandle = WaitingList:RegisterWaitingList("WaitUnlockConditionQueryRsp")
end

function s_CSM_GE_GlobalEvent:OnEstablish()
  _SP.Logger.Log("[GlobalEvent] s_CSM_GE_GlobalEvent:OnEstablish")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_UNLOCK_DATA_GET, {}, false)
end

function s_CSM_GE_GlobalEvent:OnInitialize()
  self.ObserverHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.SystemFunctionController.Config.SystemFunctionType.MiddlePopupSystemUnlockUI)
  if self.ObserverHandle then
    self.ObserverHandle_UnlockUIActive = self.ObserverHandle:RegisterOnSystemFunctionActive(self, self.OnMiddlePopupSystemUnlockUIActive)
  end
  local BottomPopupModule = self:GetOtherSubModule("BottomPopup")
  if BottomPopupModule then
    self.BottomPopupTipShowHandle = BottomPopupModule:RegisterOnTipShow(self, self.OnBottomPopupTipShow)
  end
end

function s_CSM_GE_GlobalEvent:OnActive()
  for _, v in pairs(self.WaitingPopupFeatureIDs) do
    self:ShowSystemUnlockPopup(v)
  end
end

function s_CSM_GE_GlobalEvent:OnUnInitialize()
  if self.WaitUnlockConditionQueryRspHandle ~= nil then
    self.WaitUnlockConditionQueryRspHandle:OnWaitingOver()
    self.WaitUnlockConditionQueryRspHandle = nil
  end
  _SP.NetWork:UnRegisterNetHandler(self.UnlockConditionQueryRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.UnlockConditionUpdateHandle)
  _SP.NetWork:UnRegisterNetHandler(self.UnlockFeatureUpdateHandle)
  _SP.NetWork:UnRegisterNetHandler(self.UnlockFeaturePlayAnimationRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishHandle)
  self.DataStore = nil
  self.WaitingPopupFeatureIDs = nil
  if self.ObserverHandle then
    self.ObserverHandle:UnRegisterOnSystemFunctionActive(self.ObserverHandle_UnlockUIActive)
    self.ObserverHandle = nil
  end
  local BottomPopupModule = self:GetOtherSubModule("BottomPopup")
  if BottomPopupModule and self.BottomPopupTipShowHandle then
    BottomPopupModule:UnRegisterOnTipShow(self.BottomPopupTipShowHandle)
  end
end

function s_CSM_GE_GlobalEvent:OnUnlockConditionQueryRsp(MsgInfo)
  if 0 == MsgInfo.result then
    self.DataStore:InitDataTable()
    self.WaitingPopupFeatureIDs = self.DataStore:InitServerData(MsgInfo)
    self:InitSystemFunctionUnlockState()
    self:BuildPendingUnlockFinishEventMap()
  else
    _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:OnUnlockConditionQueryRsp:Fail, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
  if nil ~= self.WaitUnlockConditionQueryRspHandle then
    self.WaitUnlockConditionQueryRspHandle:OnWaitingOver()
    self.WaitUnlockConditionQueryRspHandle = nil
  end
end

function s_CSM_GE_GlobalEvent:InitSystemFunctionUnlockState()
  local FeatureUnlockTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable)
  if not FeatureUnlockTable then
    _SP.Logger.LogCfgError("P_UnlockFeatureTable", nil, nil, "[GlobalEvent] s_CSM_GE_GlobalEvent:InitSystemFunctionUnlockState: P_UnlockFeatureTable not found")
    return
  end
  _SP.Logger.Log("[GlobalEvent] s_CSM_GE_GlobalEvent:InitSystemFunctionUnlockState")
  for _, v in pairs(FeatureUnlockTable) do
    if v.ClientSystemType ~= nil then
      local FeatureInfo = self.DataStore:GetUnlockFeatureInfo(v.ID)
      if FeatureInfo and FeatureInfo.UnlockState == true then
        _SP.SystemFunctionController:SetSystemFunctionUnlockState(v.ClientSystemType, 1, "GlobalEvent")
        _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:InitSystemFunctionUnlockState ClientSystemType:%q Unlocked", v.ClientSystemType)
      else
        _SP.SystemFunctionController:SetSystemFunctionUnlockState(v.ClientSystemType, 0, "GlobalEvent")
        _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:InitSystemFunctionUnlockState ClientSystemType:%q Blocked", v.ClientSystemType)
      end
    end
  end
end

function s_CSM_GE_GlobalEvent:OnUnlockConditionUpdate(MsgInfo)
  _SP.Logger.Log("[GlobalEvent] s_CSM_GE_GlobalEvent:OnUnlockConditionUpdate")
  local ChangedUnlockConditionList = self.DataStore:UpdateUnlockData(MsgInfo)
  self:UpdatePendingUnlockFinishEvent(ChangedUnlockConditionList)
  for _, UnlockConditionID in pairs(ChangedUnlockConditionList) do
    local UnlockConditionInfo = self.DataStore:GetUnlockConditionInfo(UnlockConditionID)
    if UnlockConditionInfo then
      self:TryShowRegionUnlockPopup(UnlockConditionInfo)
      self.OnUnlockConditionChangeDelegate:Broadcast(UnlockConditionID, UnlockConditionInfo.UnlockState)
    end
  end
end

function s_CSM_GE_GlobalEvent:TryShowRegionUnlockPopup(UnlockConditionInfo)
  if UnlockConditionInfo.UnlockState ~= true then
    return
  end
  local RawUnlockConditionData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockConditionTable, UnlockConditionInfo.ID)
  if RawUnlockConditionData and RawUnlockConditionData.FinishDesc then
    local MiddlePopupModule = self:GetOtherSubModule("MiddleUpPopModule")
    if not MiddlePopupModule then
      _SP.Logger.LogWarn("[GlobalEvent] s_CSM_GE_GlobalEvent:TryShowRegionUnlockPopup MiddleUpPopModule is nil")
      return
    end
    local ShowData = {
      nil,
      tonumber(RawUnlockConditionData.FinishDesc)
    }
    MiddlePopupModule:ShowMiddlePopUp(MiddlePopupModule.SubModuleConfig.UMGType.RegionUnlock, ShowData)
  end
end

function s_CSM_GE_GlobalEvent:IsFeatureUnlocked(FeatureID)
  local FeatureInfo = self.DataStore:GetUnlockFeatureInfo(FeatureID)
  return nil ~= FeatureInfo and FeatureInfo.UnlockState
end

function s_CSM_GE_GlobalEvent:IsUnlockConditionReached(UnlockConditionID)
  local Info = self.DataStore:GetUnlockConditionInfo(UnlockConditionID)
  if Info then
    return Info.UnlockState
  end
  return false
end

function s_CSM_GE_GlobalEvent:GetUnlockConditionUnFinishDesc(UnlockConditionID, try)
  local unlock_condition = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockConditionTable, UnlockConditionID)
  if nil == unlock_condition then
    if not try then
      _SP.Logger.LogCfgError("P_UnlockConditionTable", UnlockConditionID, nil, "[GlobalEvent] s_CSM_GE_GlobalEvent:GetUnlockConditionUnFinishDesc: unlock condition not found")
    end
    return nil, nil
  end
  local trans_id = unlock_condition.UnFinishDesc
  if nil == trans_id or trans_id <= 0 then
    return trans_id, nil
  end
  local finish_events = unlock_condition.FinishEvents
  if type(finish_events) ~= "table" or #finish_events <= 0 then
    return trans_id, nil
  end
  local finish_event_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GlobalEventFinish_Unlock)
  if nil == finish_event_table then
    _SP.Logger.LogCfgError("P_GlobalEventFinish_Unlock", nil, nil, "[GlobalEvent] s_CSM_GE_GlobalEvent:GetUnlockConditionUnFinishDesc: table not found")
    return trans_id, nil
  end
  local params = {}
  for _, finish_event_id in ipairs(finish_events) do
    local finish_event = finish_event_table[finish_event_id]
    if nil == finish_event then
      _SP.Logger.LogCfgError("P_GlobalEventFinish_Unlock", finish_event_id, "NeedCount", "[GlobalEvent] s_CSM_GE_GlobalEvent:GetUnlockConditionUnFinishDesc: finish event not found")
    elseif nil ~= finish_event.NeedCount then
      params[#params + 1] = finish_event.NeedCount
    end
  end
  if #params <= 0 then
    return trans_id, nil
  end
  return trans_id, params
end

function s_CSM_GE_GlobalEvent:OnUnlockFeatureUpdateNtf(MsgInfo)
  _SP.Logger.Log("[GlobalEvent] s_CSM_GE_GlobalEvent:OnUnlockFeatureUpdateNtf")
  local NewUnlockFeatureIDs
  NewUnlockFeatureIDs, self.WaitingPopupFeatureIDs = self.DataStore:UpdateUnlockFeatureData(MsgInfo.unlock_feature_list)
  for _, FeatureID in pairs(NewUnlockFeatureIDs) do
    local FeatureInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable, FeatureID)
    if FeatureInfo and FeatureInfo.ClientSystemType then
      _SP.SystemFunctionController:SetSystemFunctionUnlockState(FeatureInfo.ClientSystemType, 1, "GlobalEvent")
      _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:OnUnlockFeatureUpdateNtf FeatureID:%q ClientSystemType:%q Unlocked", FeatureID, FeatureInfo.ClientSystemType)
    end
  end
  for _, v in pairs(self.WaitingPopupFeatureIDs) do
    self:ShowSystemUnlockPopup(v)
  end
end

function s_CSM_GE_GlobalEvent:ShowSystemUnlockPopup(FeatureID)
  local FeatureInfo = self.DataStore:GetUnlockFeatureInfo(FeatureID)
  if not FeatureInfo or FeatureInfo.IsRead == true then
    _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:ShowSystemUnlockPopup FeatureID:%q is read", FeatureID)
    return
  end
  _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:ShowSystemUnlockPopup FeatureID:%q", FeatureID)
  self.DataStore:SetFeatureRead(FeatureID)
  local FeatureCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable, FeatureID)
  if FeatureCfg then
    if FeatureCfg.Popup == _SP.DataManager.DataEnumTypeConfig.SystemUnlockPopType.Unlock_FullScreen then
      local MiddlePopupModule = self:GetOtherSubModule("MiddleUpPopModule")
      if not MiddlePopupModule then
        _SP.Logger.LogWarn("[GlobalEvent] s_CSM_GE_GlobalEvent:ShowSystemUnlockPopup MiddleUpPopModule is nil")
        return
      end
      MiddlePopupModule:ShowMiddlePopUp(MiddlePopupModule.SubModuleConfig.UMGType.SystemUnlock, {FeatureID})
    elseif FeatureCfg.Popup == _SP.DataManager.DataEnumTypeConfig.SystemUnlockPopType.Unlock_LevelB then
      local BottomPopupModule = self:GetOtherSubModule("BottomPopup")
      if not BottomPopupModule then
        _SP.Logger.LogWarn("[GlobalEvent] s_CSM_GE_GlobalEvent:ShowSystemUnlockPopup BottomPopupModule is nil")
        return
      end
      local Info = {
        TipType = BottomPopupModule.SubModuleConfig.BottomPopupType.SystemUnlock,
        Data = {FeatureID = FeatureID}
      }
      BottomPopupModule:PushNewTip(Info)
    else
      _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:ShowSystemUnlockPopup FeatureID:%q ShowUnlockPopupType:%s is not valid", FeatureID, tostring(FeatureCfg.ShowUnlockPopup))
    end
  end
end

function s_CSM_GE_GlobalEvent:OnMiddlePopupSystemUnlockUIActive(SystemFunctionType, Params)
  if not Params.ActiveParams or not Params.ActiveParams.MiddlePopupSystemUnlockUI then
    return
  end
  local FeatureID = Params.ActiveParams.MiddlePopupSystemUnlockUI[1]
  _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:OnMiddlePopupSystemUnlockUIActive FeatureID:%q", FeatureID)
  if FeatureID then
    self:ReqPlayUnlockFeatureAnimation(FeatureID)
  else
    _SP.Logger.LogWarn("[GlobalEvent] s_CSM_GE_GlobalEvent:OnMiddlePopupSystemUnlockUIActive FeatureID is nil")
  end
end

function s_CSM_GE_GlobalEvent:OnBottomPopupTipShow(TipsInfo)
  local BottomPopupModule = self:GetOtherSubModule("BottomPopup")
  if not BottomPopupModule then
    return
  end
  if TipsInfo.TipType ~= BottomPopupModule.SubModuleConfig.BottomPopupType.SystemUnlock then
    return
  end
  local FeatureID = TipsInfo.Data and TipsInfo.Data.FeatureID
  _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:OnBottomPopupTipShow FeatureID:%q", tostring(FeatureID))
  if FeatureID then
    self:ReqPlayUnlockFeatureAnimation(FeatureID)
  else
    _SP.Logger.LogWarn("[GlobalEvent] s_CSM_GE_GlobalEvent:OnBottomPopupTipShow FeatureID is nil")
  end
end

function s_CSM_GE_GlobalEvent:ReqPlayUnlockFeatureAnimation(FeatureID)
  _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:ReqPlayUnlockFeatureAnimation FeatureID:%q", FeatureID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_UNLOCK_FEATURE_PLAY_ANIMATION_REQ, {feature_id = FeatureID}, false)
end

function s_CSM_GE_GlobalEvent:OnUnlockFeaturePlayAnimationRsp(MsgInfo)
  if 0 == MsgInfo.result then
    _SP.Logger.Log("[GlobalEvent] s_CSM_GE_GlobalEvent:OnUnlockFeaturePlayAnimationRsp Success")
  else
    _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:OnUnlockFeaturePlayAnimationRsp:Fail, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_GE_GlobalEvent:BuildPendingUnlockFinishEventMap()
  local P_GlobalEventFinish_Unlock = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GlobalEventFinish_Unlock)
  if not P_GlobalEventFinish_Unlock then
    _SP.Logger.LogCfgError("P_GlobalEventFinish_Unlock", nil, nil, "[GlobalEvent] P_GlobalEventFinish_Unlock not found")
    return
  end
  local EventMap = {}
  local TypeMap = self.SubModuleConfig.FinishEventSubTypeMap
  for ID, v in pairs(P_GlobalEventFinish_Unlock) do
    if TypeMap[v.SubType] == true then
      EventMap[ID] = {
        ID = ID,
        Args = v.Args,
        SubType = v.SubType
      }
    end
  end
  local UnlockConditionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_UnlockConditionTable)
  if not UnlockConditionTable then
    _SP.Logger.LogCfgError("P_UnlockConditionTable", nil, nil, "[GlobalEvent] P_UnlockConditionTable not found")
    return {}
  end
  for _, v in pairs(UnlockConditionTable) do
    for _, FinishEventID in pairs(v.FinishEvents) do
      if EventMap[FinishEventID] then
        EventMap[FinishEventID].UnlockConditionID = v.ID
      end
    end
  end
  for k, v in pairs(EventMap) do
    if not v.UnlockConditionID or self:IsUnlockConditionReached(v.UnlockConditionID) then
      EventMap[k] = nil
    else
      _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:BuildPendingUnlockFinishEventMap EventID:%q UnlockConditionID:%q, SubType:%q", k, v.UnlockConditionID, v.SubType)
    end
  end
  _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:BuildPendingUnlockFinishEventMap Length:%s", tostring(_SP.SPUtil.CountTableNum(EventMap)))
  self.PendingUnlockFinishEventMap = EventMap
end

function s_CSM_GE_GlobalEvent:UpdatePendingUnlockFinishEvent(ChangedUnlockConditionList)
  local ConditionEventMap = {}
  for _, v in pairs(self.PendingUnlockFinishEventMap or {}) do
    if not ConditionEventMap[v.UnlockConditionID] then
      ConditionEventMap[v.UnlockConditionID] = {}
    end
    ConditionEventMap[v.UnlockConditionID][#ConditionEventMap[v.UnlockConditionID] + 1] = v
  end
  for _, UnlockConditionID in pairs(ChangedUnlockConditionList) do
    if ConditionEventMap[UnlockConditionID] then
      for _, Event in pairs(ConditionEventMap[UnlockConditionID]) do
        self.PendingUnlockFinishEventMap[Event.ID] = nil
      end
    end
  end
end

function s_CSM_GE_GlobalEvent:GetClientEventByType(SubType)
  local EventList = {}
  for _, v in pairs(self.PendingUnlockFinishEventMap or {}) do
    if v.SubType == SubType then
      EventList[#EventList + 1] = v
    end
  end
  return EventList
end

return s_CSM_GE_GlobalEvent
