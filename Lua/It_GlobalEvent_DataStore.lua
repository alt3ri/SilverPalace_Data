local It_GlobalEvent_DataStore = {}

function It_GlobalEvent_DataStore:OnConstruct()
  self.UnlockConditionInfo = {}
  self.UnlockFeatureInfo = {}
end

function It_GlobalEvent_DataStore:InitDataTable()
  if next(self.UnlockFeatureInfo) then
    _SP.Logger.Log("[GlobalEvent] It_GlobalEvent_DataStore:InitDataTable has been initialized")
    return
  end
  local RawFeatureUnlockTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable)
  if RawFeatureUnlockTable then
    for _, v in pairs(RawFeatureUnlockTable) do
      local UnlockFeatureInfo = {
        FeatureID = v.ID,
        IsRead = false,
        UnlockState = false
      }
      self.UnlockFeatureInfo[v.ID] = UnlockFeatureInfo
    end
  end
end

function It_GlobalEvent_DataStore:InitServerData(MsgInfo)
  _SP.Logger.Log("[GlobalEvent] s_CSM_GE_GlobalEvent:InitServerData")
  for _, v in pairs(MsgInfo.unlock_condition_list or {}) do
    local UnlockConditionInfo = self:_FindOrAddUnlockCondition(v)
    if UnlockConditionInfo then
      UnlockConditionInfo.UnlockState = true
      _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:InitServerData Init UnlockConditionID:%q State:%q", v, true)
    else
      _SP.Logger.LogWarn("[GlobalEvent] s_CSM_GE_GlobalEvent:InitServerData: UnlockConditionID:%q not found in client table", v)
    end
  end
  for _, v in pairs(MsgInfo.unlock_feature_list or {}) do
    if self.UnlockFeatureInfo[v.feature_id] then
      self.UnlockFeatureInfo[v.feature_id].UnlockState = true
      if true == v.is_read then
        self.UnlockFeatureInfo[v.feature_id].IsRead = true
      end
    end
  end
  local WaitingPopupFeatureIDs = {}
  for _, v in pairs(self.UnlockFeatureInfo) do
    if v.UnlockState == true and v.IsRead == false then
      table.insert(WaitingPopupFeatureIDs, v.FeatureID)
    end
  end
  return WaitingPopupFeatureIDs
end

function It_GlobalEvent_DataStore:UpdateUnlockData(MsgInfo)
  _SP.Logger.Log("[GlobalEvent] s_CSM_GE_GlobalEvent:UpdateUnlockData")
  local NewUnlockConditionIDs = {}
  if MsgInfo.unlock_condition_list then
    local ServerIDList = {}
    for _, v in pairs(MsgInfo.unlock_condition_list) do
      ServerIDList[v] = true
      local UnlockConditionInfo = self:_FindOrAddUnlockCondition(v)
      if UnlockConditionInfo and UnlockConditionInfo.UnlockState == false then
        UnlockConditionInfo.UnlockState = true
        NewUnlockConditionIDs[v] = v
        _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:UpdateUnlockData UpdateUnlockData UnlockConditionID:%q State:%q", v, true)
      end
    end
    for k, v in pairs(self.UnlockConditionInfo) do
      if true ~= ServerIDList[k] and true == v.UnlockState then
        v.UnlockState = false
        _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_GlobalEvent:UpdateUnlockData UpdateUnlockData UnlockConditionID:%q State:%q", v, false)
      end
    end
  else
    _SP.Logger.Log("[GlobalEvent] s_CSM_GE_GlobalEvent:UpdateUnlockData MsgInfo.unlock_condition_list is nil")
  end
  return NewUnlockConditionIDs
end

function It_GlobalEvent_DataStore:_FindOrAddUnlockCondition(ID)
  if nil == ID then
    _SP.Logger.LogWarn("[GlobalEvent] It_GlobalEvent_DataStore:_FindOrAddUnlockCondition invalid param")
    return
  end
  if nil == self.UnlockConditionInfo[ID] then
    local UnlockConditionInfo = {ID = ID, UnlockState = false}
    self.UnlockConditionInfo[ID] = UnlockConditionInfo
    return UnlockConditionInfo
  end
  return self.UnlockConditionInfo[ID]
end

function It_GlobalEvent_DataStore:GetUnlockConditionInfo(ID)
  return self.UnlockConditionInfo[ID]
end

function It_GlobalEvent_DataStore:GetUnlockFeatureInfo(FeatureID)
  return self.UnlockFeatureInfo[FeatureID]
end

function It_GlobalEvent_DataStore:SetFeatureRead(FeatureID)
  if self.UnlockFeatureInfo[FeatureID] then
    self.UnlockFeatureInfo[FeatureID].IsRead = true
  end
end

function It_GlobalEvent_DataStore:UpdateUnlockFeatureData(UnlockFeatureList)
  _SP.Logger.Log("[GlobalEvent] It_GlobalEvent_DataStore:UpdateUnlockFeatureData")
  local NewUnlockFeatureIDs = {}
  local WaitingPopupFeatureID = {}
  for _, v in pairs(UnlockFeatureList) do
    local UnlockFeatureInfo = self.UnlockFeatureInfo[v.feature_id]
    if UnlockFeatureInfo then
      if UnlockFeatureInfo.UnlockState == false then
        UnlockFeatureInfo.UnlockState = true
        table.insert(NewUnlockFeatureIDs, v.feature_id)
        _SP.Logger.LogFormat("[GlobalEvent] It_GlobalEvent_DataStore:UpdateUnlockFeatureData FeatureID:%q UnlockState:%q", v.feature_id, true)
      end
      if UnlockFeatureInfo.UnlockState == true and false == UnlockFeatureInfo.IsRead then
        table.insert(WaitingPopupFeatureID, v.feature_id)
      end
      if true == v.is_read and false == UnlockFeatureInfo.IsRead then
        UnlockFeatureInfo.IsRead = true
        _SP.Logger.LogFormat("[GlobalEvent] It_GlobalEvent_DataStore:UpdateUnlockFeatureData FeatureID:%q IsRead:%q", v.feature_id, true)
      end
    end
  end
  return NewUnlockFeatureIDs, WaitingPopupFeatureID
end

return It_GlobalEvent_DataStore
