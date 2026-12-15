local s_CSM_TM_TextMask = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_TM_TextMask:OnConstruct()
  self.GlobalEventModule = nil
  self.RevealedTextMaskIDSet = {}
  self.MaskGroupIDToMaskIDList = nil
  self.MaskIDToMaskGroupID = nil
  self.MustUseAfterUnmaskIndexMap = {}
  self.bRevealedIDListSynced = false
  self.LastTextMaskRevealedIDListQueryResult = nil
  self.TextMaskRevealRequestQueue = {}
  self.PendingTextMaskIDList = nil
  self.PendingRequestedMaskIDList = nil
  self.OnTextMaskRevealResultDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTextMaskStateChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTextMaskRevealedIDListQueryResultDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TextMaskAddRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TEXT_MASK_ADD_RSP.cmd, self, self.OnTextMaskRevealRsp)
  self.TextMaskQueryRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TEXT_MASK_QUERY_RSP.cmd, self, self.OnTextMaskRevealedIDListRsp)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnNetworkEstablished)
end

function s_CSM_TM_TextMask:OnInitialize()
  self.GlobalEventModule = self.ParentSubModule:GetOtherSubModule("GlobalEvent")
  self:_BuildMustUseAfterUnmaskIndexMap()
end

function s_CSM_TM_TextMask:OnActive()
  self:ReqTextMaskRevealedIDList()
end

function s_CSM_TM_TextMask:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self.TextMaskAddRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.TextMaskQueryRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishHandle)
  self.GlobalEventModule = nil
  self.RevealedTextMaskIDSet = nil
  self.MaskGroupIDToMaskIDList = nil
  self.MaskIDToMaskGroupID = nil
  self.MustUseAfterUnmaskIndexMap = nil
  self.bRevealedIDListSynced = nil
  self.LastTextMaskRevealedIDListQueryResult = nil
  self.TextMaskRevealRequestQueue = nil
  self.PendingTextMaskIDList = nil
  self.PendingRequestedMaskIDList = nil
  self.OnTextMaskRevealResultDelegate = nil
  self.OnTextMaskStateChangedDelegate = nil
  self.OnTextMaskRevealedIDListQueryResultDelegate = nil
end

function s_CSM_TM_TextMask:OnNetworkEstablished()
  self.PendingTextMaskIDList = nil
  self.PendingRequestedMaskIDList = nil
  self.bRevealedIDListSynced = false
  self.LastTextMaskRevealedIDListQueryResult = nil
  self.OnTextMaskRevealedIDListQueryResultDelegate:Broadcast(nil, nil)
  self:ReqTextMaskRevealedIDList()
  self:_SendNextTextMaskRevealRequest()
end

function s_CSM_TM_TextMask:ReqTextMaskRevealedIDList()
  _SP.Logger.LogFormat("s_CSM_TM_TextMask:ReqTextMaskRevealedIDList send CS_TEXT_MASK_QUERY_REQ")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TEXT_MASK_QUERY_REQ, {}, false)
  return true
end

function s_CSM_TM_TextMask:OnTextMaskRevealedIDListRsp(MsgInfo)
  local RevealedIDLogList = {}
  for _, MaskID in ipairs(MsgInfo.ids or {}) do
    RevealedIDLogList[#RevealedIDLogList + 1] = tostring(MaskID)
  end
  _SP.Logger.LogFormat("s_CSM_TM_TextMask:OnTextMaskRevealedIDListRsp receive SC_TEXT_MASK_QUERY_RSP result=%s ids=[%s]", tostring(MsgInfo.result), table.concat(RevealedIDLogList, ","))
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogWarn("s_CSM_TM_TextMask:OnTextMaskRevealedIDListRsp failed, result = %s, errorMsg = %s", tostring(MsgInfo.result), tostring(_SP.NetWork:GetErrorMessage(MsgInfo.result)))
    self.LastTextMaskRevealedIDListQueryResult = MsgInfo.result
    self.OnTextMaskRevealedIDListQueryResultDelegate:Broadcast(false, MsgInfo.result)
    return
  end
  local NewRevealedTextMaskIDSet = {}
  for _, MaskID in ipairs(MsgInfo.ids or {}) do
    local NumericMaskID = tonumber(MaskID)
    if nil ~= NumericMaskID and NumericMaskID > 0 and 0 == NumericMaskID % 1 then
      NewRevealedTextMaskIDSet[NumericMaskID] = true
    end
  end
  local OldRevealedTextMaskIDSet = self.RevealedTextMaskIDSet or {}
  local ChangedMaskIDs = self:_CollectChangedRevealedMaskIDs(OldRevealedTextMaskIDSet, NewRevealedTextMaskIDSet)
  self.RevealedTextMaskIDSet = NewRevealedTextMaskIDSet
  for _, MaskID in ipairs(ChangedMaskIDs) do
    local bRevealed = self:_IsMaskIDRevealedInSet(MaskID, NewRevealedTextMaskIDSet)
    self.OnTextMaskStateChangedDelegate:Broadcast(MaskID, bRevealed)
  end
  self.bRevealedIDListSynced = true
  self.LastTextMaskRevealedIDListQueryResult = MsgInfo.result
  self.OnTextMaskRevealedIDListQueryResultDelegate:Broadcast(true, MsgInfo.result)
end

function s_CSM_TM_TextMask:RegisterTextMaskRevealedIDListQueryResult(LuaObject, Callback)
  local BindID = self.OnTextMaskRevealedIDListQueryResultDelegate:Register(LuaObject, Callback)
  if self.bRevealedIDListSynced then
    Callback(LuaObject, true, 0)
  elseif self.LastTextMaskRevealedIDListQueryResult ~= nil then
    Callback(LuaObject, false, self.LastTextMaskRevealedIDListQueryResult)
  end
  return BindID
end

function s_CSM_TM_TextMask:UnRegisterTextMaskRevealedIDListQueryResult(BindID)
  self.OnTextMaskRevealedIDListQueryResultDelegate:UnRegister(BindID)
end

function s_CSM_TM_TextMask:_SendNextTextMaskRevealRequest()
  if self.PendingTextMaskIDList ~= nil then
    return
  end
  local RequestEntry = self.TextMaskRevealRequestQueue[1]
  if nil == RequestEntry then
    return
  end
  local MaskIDList = RequestEntry.SendIDList
  self.PendingTextMaskIDList = MaskIDList
  self.PendingRequestedMaskIDList = RequestEntry.RequestedIDList
  local MaskIDLogList = {}
  for _, MaskID in ipairs(MaskIDList) do
    MaskIDLogList[#MaskIDLogList + 1] = tostring(MaskID)
  end
  _SP.Logger.LogFormat("s_CSM_TM_TextMask:_SendNextTextMaskRevealRequest send CS_TEXT_MASK_ADD_REQ ids=[%s]", table.concat(MaskIDLogList, ","))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TEXT_MASK_ADD_REQ, {ids = MaskIDList}, true)
end

function s_CSM_TM_TextMask:OnTextMaskRevealRsp(MsgInfo)
  local MaskIDList = self.PendingTextMaskIDList
  local MaskIDLogList = {}
  for _, MaskID in ipairs(MaskIDList or {}) do
    MaskIDLogList[#MaskIDLogList + 1] = tostring(MaskID)
  end
  _SP.Logger.LogFormat("s_CSM_TM_TextMask:OnTextMaskRevealRsp receive SC_TEXT_MASK_ADD_RSP ids=[%s] result=%s", table.concat(MaskIDLogList, ","), tostring(MsgInfo.result))
  if nil == MaskIDList then
    _SP.Logger.LogWarn("s_CSM_TM_TextMask:OnTextMaskRevealRsp received without a pending request")
    return
  end
  local RequestedMaskIDList = self.PendingRequestedMaskIDList or MaskIDList
  self.PendingTextMaskIDList = nil
  self.PendingRequestedMaskIDList = nil
  table.remove(self.TextMaskRevealRequestQueue, 1)
  if 0 == MsgInfo.result then
    local NewRevealedTextMaskIDSet = {}
    for MaskID in pairs(self.RevealedTextMaskIDSet or {}) do
      NewRevealedTextMaskIDSet[MaskID] = true
    end
    for _, MaskID in ipairs(MaskIDList) do
      NewRevealedTextMaskIDSet[MaskID] = true
    end
    local ChangedMaskIDs = self:_CollectChangedRevealedMaskIDs(self.RevealedTextMaskIDSet or {}, NewRevealedTextMaskIDSet, MaskIDList)
    self.RevealedTextMaskIDSet = NewRevealedTextMaskIDSet
    for _, MaskID in ipairs(ChangedMaskIDs) do
      self.OnTextMaskStateChangedDelegate:Broadcast(MaskID, true)
    end
    for _, MaskID in ipairs(RequestedMaskIDList) do
      self.OnTextMaskRevealResultDelegate:Broadcast(MaskID, MsgInfo.result)
    end
  else
    _SP.Logger.LogWarn("s_CSM_TM_TextMask:OnTextMaskRevealRsp failed, ids=[%s], result=%s, errorMsg=%s", table.concat(MaskIDLogList, ","), tostring(MsgInfo.result), tostring(_SP.NetWork:GetErrorMessage(MsgInfo.result)))
    for _, MaskID in ipairs(RequestedMaskIDList) do
      self.OnTextMaskRevealResultDelegate:Broadcast(MaskID, MsgInfo.result)
    end
  end
  self:_SendNextTextMaskRevealRequest()
end

function s_CSM_TM_TextMask:ReqTextMaskReveal(MaskIDList)
  if type(MaskIDList) ~= "table" or 0 == #MaskIDList then
    _SP.Logger.LogWarn("s_CSM_TM_TextMask:ReqTextMaskReveal invalid MaskIDList")
    return false
  end
  local NumericMaskIDList = {}
  for Index = 1, #MaskIDList do
    local NumericMaskID = tonumber(MaskIDList[Index])
    if nil == NumericMaskID or NumericMaskID <= 0 then
      _SP.Logger.LogWarn("s_CSM_TM_TextMask:ReqTextMaskReveal invalid MaskID at index=%s", tostring(Index))
      return false
    end
    if nil == self:GetTextMaskConfig(NumericMaskID) then
      return false
    end
    NumericMaskIDList[#NumericMaskIDList + 1] = NumericMaskID
  end
  local RequestedMaskIDSet = {}
  local RequestedMaskIDList = {}
  local SendMaskIDSet = {}
  local SendMaskIDList = {}
  for _, NumericMaskID in ipairs(NumericMaskIDList) do
    if true ~= RequestedMaskIDSet[NumericMaskID] then
      RequestedMaskIDSet[NumericMaskID] = true
      RequestedMaskIDList[#RequestedMaskIDList + 1] = NumericMaskID
    end
    for _, GroupMaskID in ipairs(self:_GetMaskIDListWithGroup(NumericMaskID)) do
      if true ~= SendMaskIDSet[GroupMaskID] then
        SendMaskIDSet[GroupMaskID] = true
        SendMaskIDList[#SendMaskIDList + 1] = GroupMaskID
      end
    end
  end
  table.sort(RequestedMaskIDList)
  table.sort(SendMaskIDList)
  self.TextMaskRevealRequestQueue[#self.TextMaskRevealRequestQueue + 1] = {RequestedIDList = RequestedMaskIDList, SendIDList = SendMaskIDList}
  self:_SendNextTextMaskRevealRequest()
  return true
end

function s_CSM_TM_TextMask:IsTextMaskUnlockConditionReached(MaskID)
  local Row = self:GetTextMaskConfig(MaskID)
  if nil == Row then
    return false
  end
  local ConditionID, bHasCondition = self:GetUnlockConditionID(Row)
  if not bHasCondition then
    return true
  end
  if nil == ConditionID then
    return false
  end
  return self:IsUnlockConditionReached(ConditionID)
end

function s_CSM_TM_TextMask:IsTextMaskPlayerRevealed(MaskID)
  local Row = self:GetTextMaskConfig(MaskID)
  if nil == Row then
    return false
  end
  local NumericMaskID = tonumber(Row.ID)
  return self:_IsMaskIDRevealedByServer(NumericMaskID)
end

function s_CSM_TM_TextMask:_EnsureMaskGroupIndex()
  if self.MaskGroupIDToMaskIDList ~= nil and nil ~= self.MaskIDToMaskGroupID then
    return self.MaskGroupIDToMaskIDList
  end
  local MaskGroupIDToMaskIDList = {}
  local MaskIDToMaskGroupID = {}
  self.MaskGroupIDToMaskIDList = MaskGroupIDToMaskIDList
  self.MaskIDToMaskGroupID = MaskIDToMaskGroupID
  local TextMaskTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TextMaskTable)
  if nil == TextMaskTable then
    _SP.Logger.LogWarn("s_CSM_TM_TextMask:_EnsureMaskGroupIndex P_TextMaskTable is nil")
    return MaskGroupIDToMaskIDList
  end
  for RowKey, Row in pairs(TextMaskTable) do
    if type(Row) == "table" then
      local NumericMaskID = tonumber(Row.ID)
      if nil == NumericMaskID then
        NumericMaskID = tonumber(RowKey)
      end
      if nil ~= NumericMaskID and NumericMaskID > 0 and 0 == NumericMaskID % 1 then
        local MaskGroupID = self:_ParseMaskGroupID(Row.MaskGroupID, NumericMaskID, true)
        if nil ~= MaskGroupID and nil == MaskIDToMaskGroupID[NumericMaskID] then
          local MaskIDList = MaskGroupIDToMaskIDList[MaskGroupID]
          if nil == MaskIDList then
            MaskIDList = {}
            MaskGroupIDToMaskIDList[MaskGroupID] = MaskIDList
          end
          MaskIDList[#MaskIDList + 1] = NumericMaskID
          MaskIDToMaskGroupID[NumericMaskID] = MaskGroupID
        end
      end
    end
  end
  for _, MaskIDList in pairs(MaskGroupIDToMaskIDList) do
    table.sort(MaskIDList)
  end
  return MaskGroupIDToMaskIDList
end

function s_CSM_TM_TextMask:_BuildMustUseAfterUnmaskIndexMap()
  local MustUseAfterUnmaskIndexMap = {}
  self.MustUseAfterUnmaskIndexMap = MustUseAfterUnmaskIndexMap
  local TextMaskTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TextMaskTable)
  if nil == TextMaskTable then
    _SP.Logger.LogWarn("s_CSM_TM_TextMask:_BuildMustUseAfterUnmaskIndexMap P_TextMaskTable is nil")
    return
  end
  for RowKey, Row in pairs(TextMaskTable) do
    if type(Row) == "table" and Row.IsMustUseAfterUnmaskIndex == true then
      local RowID = tonumber(Row.ID)
      if nil == RowID then
        RowID = tonumber(RowKey)
      end
      local BeforeUnmaskIndex = tonumber(Row.BeforeUnmaskIndex)
      local AfterUnmaskIndex = tonumber(Row.AfterUnmaskIndex)
      if nil == BeforeUnmaskIndex or BeforeUnmaskIndex <= 0 or 0 ~= BeforeUnmaskIndex % 1 then
        _SP.Logger.LogWarn("s_CSM_TM_TextMask:_BuildMustUseAfterUnmaskIndexMap invalid BeforeUnmaskIndex, ID=%s, value=%s", tostring(RowID), tostring(Row.BeforeUnmaskIndex))
      elseif nil == AfterUnmaskIndex or AfterUnmaskIndex <= 0 or 0 ~= AfterUnmaskIndex % 1 then
        _SP.Logger.LogWarn("s_CSM_TM_TextMask:_BuildMustUseAfterUnmaskIndexMap invalid AfterUnmaskIndex, ID=%s, value=%s", tostring(RowID), tostring(Row.AfterUnmaskIndex))
      else
        MustUseAfterUnmaskIndexMap[BeforeUnmaskIndex] = AfterUnmaskIndex
      end
    end
  end
end

function s_CSM_TM_TextMask:_ParseMaskGroupID(RawMaskGroupID, MaskID, bLogInvalid)
  if nil == RawMaskGroupID then
    return nil
  end
  if type(RawMaskGroupID) ~= "number" and type(RawMaskGroupID) ~= "string" then
    if bLogInvalid then
      _SP.Logger.LogWarn("s_CSM_TM_TextMask:_ParseMaskGroupID invalid MaskGroupID type for MaskID=%s, type=%s", tostring(MaskID), type(RawMaskGroupID))
    end
    return nil
  end
  local NumericMaskGroupID = tonumber(RawMaskGroupID)
  if nil == NumericMaskGroupID or NumericMaskGroupID <= 0 or 0 ~= NumericMaskGroupID % 1 then
    if bLogInvalid then
      _SP.Logger.LogWarn("s_CSM_TM_TextMask:_ParseMaskGroupID invalid MaskGroupID for MaskID=%s, value=%s", tostring(MaskID), tostring(RawMaskGroupID))
    end
    return nil
  end
  return NumericMaskGroupID
end

function s_CSM_TM_TextMask:_GetMaskIDListWithGroup(MaskID)
  local NumericMaskID = tonumber(MaskID)
  if nil == NumericMaskID or NumericMaskID <= 0 or 0 ~= NumericMaskID % 1 then
    return {}
  end
  self:_EnsureMaskGroupIndex()
  local MaskGroupID = self.MaskIDToMaskGroupID[NumericMaskID]
  if nil == MaskGroupID then
    return {NumericMaskID}
  end
  local GroupMaskIDList = self.MaskGroupIDToMaskIDList[MaskGroupID]
  if nil == GroupMaskIDList or 0 == #GroupMaskIDList then
    return {NumericMaskID}
  end
  local ResultList = {}
  local MaskIDSet = {}
  for _, GroupMaskID in ipairs(GroupMaskIDList) do
    if true ~= MaskIDSet[GroupMaskID] then
      MaskIDSet[GroupMaskID] = true
      ResultList[#ResultList + 1] = GroupMaskID
    end
  end
  if true ~= MaskIDSet[NumericMaskID] then
    MaskIDSet[NumericMaskID] = true
    ResultList[#ResultList + 1] = NumericMaskID
  end
  table.sort(ResultList)
  return ResultList
end

function s_CSM_TM_TextMask:_CollectMaskIDAndGroupToSet(MaskIDSet, MaskID)
  for _, GroupMaskID in ipairs(self:_GetMaskIDListWithGroup(MaskID)) do
    MaskIDSet[GroupMaskID] = true
  end
end

function s_CSM_TM_TextMask:_IsMaskIDRevealedInSet(MaskID, RevealedTextMaskIDSet)
  local NumericMaskID = tonumber(MaskID)
  if nil == NumericMaskID or NumericMaskID <= 0 or 0 ~= NumericMaskID % 1 then
    return false
  end
  local TargetSet = RevealedTextMaskIDSet
  if nil == TargetSet then
    TargetSet = self.RevealedTextMaskIDSet
  end
  if nil == TargetSet then
    return false
  end
  if true == TargetSet[NumericMaskID] then
    return true
  end
  self:_EnsureMaskGroupIndex()
  local MaskGroupID = self.MaskIDToMaskGroupID[NumericMaskID]
  if nil == MaskGroupID then
    return false
  end
  for _, GroupMaskID in ipairs(self.MaskGroupIDToMaskIDList[MaskGroupID] or {}) do
    if true == TargetSet[GroupMaskID] then
      return true
    end
  end
  return false
end

function s_CSM_TM_TextMask:_IsMaskIDRevealedByServer(MaskID)
  return self:_IsMaskIDRevealedInSet(MaskID, self.RevealedTextMaskIDSet)
end

function s_CSM_TM_TextMask:_CollectChangedRevealedMaskIDs(OldRevealedTextMaskIDSet, NewRevealedTextMaskIDSet, SeedMaskIDList)
  local CandidateMaskIDSet = {}
  if nil ~= SeedMaskIDList then
    for _, MaskID in ipairs(SeedMaskIDList) do
      self:_CollectMaskIDAndGroupToSet(CandidateMaskIDSet, MaskID)
    end
  else
    for MaskID in pairs(OldRevealedTextMaskIDSet or {}) do
      self:_CollectMaskIDAndGroupToSet(CandidateMaskIDSet, MaskID)
    end
    for MaskID in pairs(NewRevealedTextMaskIDSet or {}) do
      self:_CollectMaskIDAndGroupToSet(CandidateMaskIDSet, MaskID)
    end
  end
  local ChangedMaskIDList = {}
  for MaskID in pairs(CandidateMaskIDSet) do
    local bOldRevealed = self:_IsMaskIDRevealedInSet(MaskID, OldRevealedTextMaskIDSet or {})
    local bNewRevealed = self:_IsMaskIDRevealedInSet(MaskID, NewRevealedTextMaskIDSet or {})
    if bOldRevealed ~= bNewRevealed then
      ChangedMaskIDList[#ChangedMaskIDList + 1] = MaskID
    end
  end
  table.sort(ChangedMaskIDList)
  return ChangedMaskIDList
end

function s_CSM_TM_TextMask:GetTextMaskConfig(MaskID)
  local NumericMaskID = tonumber(MaskID)
  if nil == NumericMaskID then
    _SP.Logger.LogWarn("s_CSM_TM_TextMask:GetTextMaskConfig invalid MaskID: %s", tostring(MaskID))
    return nil
  end
  local Row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TextMaskTable, NumericMaskID)
  if nil == Row then
    _SP.Logger.LogCfgError("P_TextMaskTable", NumericMaskID, nil, "TextMask config not found")
  end
  return Row
end

function s_CSM_TM_TextMask:GetUnlockConditionID(Row)
  local ConditionKeys
  if nil ~= Row then
    ConditionKeys = Row.UnlockConditionTableKey
  end
  if nil == ConditionKeys then
    return nil, false
  end
  if type(ConditionKeys) == "number" then
    if ConditionKeys > 0 then
      return ConditionKeys, true
    end
    return nil, false
  end
  if type(ConditionKeys) ~= "table" then
    return nil, true
  end
  if #ConditionKeys > 1 then
    _SP.Logger.LogWarn("s_CSM_TM_TextMask:GetUnlockConditionID multiple conditions are not supported")
    return nil, true
  end
  for _, ConditionID in ipairs(ConditionKeys) do
    local NumericConditionID = tonumber(ConditionID)
    if nil ~= NumericConditionID and NumericConditionID > 0 then
      return NumericConditionID, true
    end
  end
  if #ConditionKeys > 0 then
    return nil, true
  end
  return nil, false
end

function s_CSM_TM_TextMask:IsUnlockConditionReached(UnlockConditionID)
  local NumericConditionID = tonumber(UnlockConditionID)
  if nil == NumericConditionID then
    return false
  end
  if NumericConditionID <= 0 then
    return false
  end
  local GlobalEventModule = self.GlobalEventModule
  if nil == GlobalEventModule then
    GlobalEventModule = self.ParentSubModule:GetOtherSubModule("GlobalEvent")
  end
  if nil == GlobalEventModule then
    _SP.Logger.LogWarn("s_CSM_TM_TextMask:IsUnlockConditionReached GlobalEvent module not found")
    return false
  end
  if type(GlobalEventModule.IsUnlockConditionReached) ~= "function" then
    _SP.Logger.LogWarn("s_CSM_TM_TextMask:IsUnlockConditionReached GlobalEvent module not found")
    return false
  end
  return GlobalEventModule:IsUnlockConditionReached(NumericConditionID) == true
end

function s_CSM_TM_TextMask:ResolveTextMaskRow(Row)
  local NumericMaskID = tonumber(Row.ID)
  local bUnlocked = nil ~= NumericMaskID and self:_IsMaskIDRevealedByServer(NumericMaskID)
  if not bUnlocked then
    local ConditionID, bHasCondition = self:GetUnlockConditionID(Row)
    bUnlocked = not bHasCondition
    if bHasCondition and nil ~= ConditionID then
      bUnlocked = self:IsUnlockConditionReached(ConditionID)
    end
  end
  local TransID = Row.BeforeUnmaskIndex
  if bUnlocked then
    TransID = Row.AfterUnmaskIndex
  end
  return bUnlocked, TransID
end

function s_CSM_TM_TextMask:GetTextMaskTransID(MaskID)
  local Row = self:GetTextMaskConfig(MaskID)
  if nil == Row then
    return nil
  end
  local _, TransID = self:ResolveTextMaskRow(Row)
  return TransID
end

function s_CSM_TM_TextMask:GetTextMaskRevealedTransID(MaskID)
  local Row = self:GetTextMaskConfig(MaskID)
  if nil == Row then
    return nil
  end
  return tonumber(Row.AfterUnmaskIndex)
end

function s_CSM_TM_TextMask:MustUseAfterUnmaskIndex(TransID)
  local NumericTransID = tonumber(TransID)
  if nil == NumericTransID or NumericTransID <= 0 or 0 ~= NumericTransID % 1 then
    return false, nil
  end
  local AfterUnmaskIndex = self.MustUseAfterUnmaskIndexMap[NumericTransID]
  if nil == AfterUnmaskIndex then
    return false, nil
  end
  return true, AfterUnmaskIndex
end

function s_CSM_TM_TextMask:GetUnlockConditionTableKeyByTransID(TransID)
  local NumericTransID = tonumber(TransID)
  if nil == NumericTransID then
    return false, nil
  end
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(NumericTransID, true)
  if type(Text) ~= "string" then
    return false, nil
  end
  local bHasTextMaskTag = nil ~= string.find(Text, "<TextMask .->")
  if not bHasTextMaskTag then
    return false, nil
  end
  local MaskID = string.match(Text, "<TextMask MaskID=\"([^\"]+)\">")
  local NumericMaskID = tonumber(MaskID)
  if nil == NumericMaskID then
    _SP.Logger.LogWarn("s_CSM_TM_TextMask:GetUnlockConditionTableKeyByTransID invalid MaskID: %s", tostring(MaskID))
    return false, nil
  end
  local Row = self:GetTextMaskConfig(NumericMaskID)
  if nil == Row then
    return false, nil
  end
  local UnlockConditionTableKey, bHasUnlockConditionTableKey = self:GetUnlockConditionID(Row)
  return bHasUnlockConditionTableKey, UnlockConditionTableKey
end

function s_CSM_TM_TextMask:GetTextMaskText(MaskID)
  local TransID = self:GetTextMaskTransID(MaskID)
  if nil == TransID then
    return nil
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(TransID)
end

function s_CSM_TM_TextMask:GetUnlockConditionTextsByMaskID(MaskID)
  local TextInfos = {}
  local Row = self:GetTextMaskConfig(MaskID)
  if nil == Row then
    _SP.Logger.LogWarn("s_CSM_TM_TextMask:GetUnlockConditionTextsByMaskID P_TextMaskTable config is nil, MaskID=%s", tostring(MaskID))
    return TextInfos
  end
  local ConditionIDs = Row.UnlockConditionTableKey
  if type(ConditionIDs) == "number" then
    ConditionIDs = {ConditionIDs}
  end
  if type(ConditionIDs) ~= "table" or 0 == #ConditionIDs then
    _SP.Logger.LogWarn("s_CSM_TM_TextMask:GetUnlockConditionTextsByMaskID UnlockConditionTableKey is empty or invalid, MaskID=%s", tostring(MaskID))
    return TextInfos
  end
  for _, ConditionID in ipairs(ConditionIDs) do
    local NumericConditionID = tonumber(ConditionID)
    if nil ~= NumericConditionID and NumericConditionID > 0 and 0 == NumericConditionID % 1 then
      local ConditionRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockConditionTable, NumericConditionID)
      if nil == ConditionRow then
        _SP.Logger.LogCfgError("P_UnlockConditionTable", NumericConditionID, nil, "TextMask unlock condition config not found")
      else
        local TransID = tonumber(ConditionRow.UnFinishDesc)
        if nil ~= TransID and TransID > 0 and 0 == TransID % 1 then
          local Text = _SP.MultiLanguageManager:GetLanguageTransData(TransID)
          if type(Text) == "string" and "" ~= Text then
            TextInfos[#TextInfos + 1] = {TransID = TransID, Text = Text}
          end
        end
      end
    end
  end
  return TextInfos
end

function s_CSM_TM_TextMask:GetTextMaskInfoByTransID(TransID)
  local NumericTransID = tonumber(TransID)
  if nil == NumericTransID then
    return false, false, nil, nil, nil, nil
  end
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(NumericTransID, true)
  if type(Text) ~= "string" then
    return false, false, nil, nil, nil, nil
  end
  local bHasTextMaskTag = nil ~= string.find(Text, "<TextMask .->")
  local bHasImageTag = nil ~= string.find(Text, "<img id=\"[^\"]+\"/>")
  if not bHasTextMaskTag then
    return false, bHasImageTag, nil, nil, nil, nil
  end
  local MaskID = string.match(Text, "<TextMask MaskID=\"([^\"]+)\">")
  local NumericMaskID = tonumber(MaskID)
  if nil == NumericMaskID then
    _SP.Logger.LogWarn("s_CSM_TM_TextMask:GetTextMaskInfoByTransID invalid MaskID: %s", tostring(MaskID))
    return true, bHasImageTag, nil, nil, nil, nil
  end
  local Row = self:GetTextMaskConfig(NumericMaskID)
  if nil == Row then
    return true, bHasImageTag, nil, nil, nil, nil
  end
  local bUnlocked, CurrentTransID = self:ResolveTextMaskRow(Row)
  local UnlockConditionTableKey = self:GetUnlockConditionID(Row)
  return true, bHasImageTag, bUnlocked, CurrentTransID, UnlockConditionTableKey, tonumber(Row.ID)
end

return s_CSM_TM_TextMask
