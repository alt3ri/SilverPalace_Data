local s_CSM_S_StoreClientRedDot = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local CHECK_INTERVAL = 1
local LOCAL_CACHE_VERSION = "1"
local LOCAL_CACHE_READ_VALUE = "1"

function s_CSM_S_StoreClientRedDot:OnConstruct(waitingList)
  self._LogTag = "s_CSM_S_StoreClientRedDot"
  self._Entries = {}
  self._NextCheckTime = nil
  self._CheckTimer = nil
  self._UserChgBindID = nil
  self._RedDotUIModule = nil
  self._NewRedDotConfigType = nil
  _SP.Logger.LogFormat("%s:OnConstruct done", self._LogTag)
end

function s_CSM_S_StoreClientRedDot:OnInitialize(waitingList)
  self:_InitializeEntries()
  if next(self._Entries) == nil then
    _SP.Logger.LogFormat("%s:OnInitialize no StoreItem subtab under Recommond, skip", self._LogTag)
    return
  end
  self:_InitializeRedDotNodes()
  if nil == self._NewRedDotConfigType then
    return
  end
  self._CheckTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self._CheckTimer:Bind(self, self._OnCheckTimer)
  if nil ~= _SP.LocalCacheManager then
    self._UserChgBindID = _SP.LocalCacheManager:RegisterOnUserChgDelegate(self, self._OnUserChanged)
  end
  self:_RefreshAll("OnInitialize")
  _SP.Logger.LogFormat("%s:OnInitialize done entryCount[%s]", self._LogTag, tostring(_SP.SPUtil.CountTableNum(self._Entries)))
end

function s_CSM_S_StoreClientRedDot:OnUnInitialize()
  if self._CheckTimer ~= nil then
    self._CheckTimer:Reset()
    self._CheckTimer:UnBind()
    self._CheckTimer = nil
  end
  if nil ~= self._UserChgBindID and nil ~= _SP.LocalCacheManager then
    _SP.LocalCacheManager:UnRegisterOnUserChgDelegate(self._UserChgBindID)
  end
  self._UserChgBindID = nil
  self._Entries = {}
  self._NextCheckTime = nil
  self._RedDotUIModule = nil
  self._NewRedDotConfigType = nil
  _SP.Logger.LogFormat("%s:OnUnInitialize done", self._LogTag)
end

function s_CSM_S_StoreClientRedDot:OnCoreTick(DeltaTime)
  if self._CheckTimer ~= nil and self._CheckTimer:IsStart() then
    self._CheckTimer:TickEvent(DeltaTime)
  end
end

function s_CSM_S_StoreClientRedDot:MarkRead(SubStoreID)
  local Entry = self._Entries[SubStoreID]
  if nil == Entry or not self:_IsUserReady() then
    return
  end
  if not self:_IsRead(SubStoreID) then
    _SP.LocalCacheManager:SaveUserSetting(LOCAL_CACHE_VERSION, _SP.LocalCacheManager.SystemType.StoreSubTabNew, tostring(SubStoreID), LOCAL_CACHE_READ_VALUE)
    _SP.Logger.LogFormat("%s:MarkRead SubStoreID[%s]", self._LogTag, tostring(SubStoreID))
  end
  self:_SetEntryActive(SubStoreID, Entry, false, "MarkRead")
end

function s_CSM_S_StoreClientRedDot:_InitializeEntries()
  local TableReader = self.ParentSubModule.SubSystems.StoreTableReader
  if nil == TableReader then
    _SP.Logger.LogWarn("%s:_InitializeEntries StoreTableReader is nil", self._LogTag)
    return
  end
  local SubStoreTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NewSubStoreTable)
  if nil == SubStoreTable then
    _SP.Logger.LogWarn("%s:_InitializeEntries C_NewSubStoreTable is nil", self._LogTag)
    return
  end
  local ChargeTypeEnum = _SP.DataManager.DataEnumTypeConfig.ChargeType
  local SubStoreIds = TableReader:GetSubStoreIdsByChargeType(ChargeTypeEnum.Recommond)
  for i = 1, #SubStoreIds do
    local SubStoreID = SubStoreIds[i]
    local Row = SubStoreTable[SubStoreID]
    if nil ~= Row and Row.ChargeType == ChargeTypeEnum.StoreItem then
      self._Entries[SubStoreID] = {
        StartStamp = self:_ToStamp(Row.Start_Time),
        EndStamp = self:_ToStamp(Row.End_Time),
        bActive = false
      }
    end
  end
end

function s_CSM_S_StoreClientRedDot:_InitializeRedDotNodes()
  self._RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if self._RedDotUIModule == nil then
    _SP.Logger.LogWarn("%s:_InitializeRedDotNodes RedDotUI is nil", self._LogTag)
    return
  end
  local RedDotConfig = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  if nil == RedDotConfig.Store_SubTabOpen_New then
    _SP.Logger.LogCfgError("C_RedDotTable", nil, "NodeEnum", "%s:_InitializeRedDotNodes Store_SubTabOpen_New is not exported", self._LogTag)
    return
  end
  self._NewRedDotConfigType = RedDotConfig.Store_SubTabOpen_New
  local RecommendChargeType = _SP.DataManager.DataEnumTypeConfig.ChargeType.Recommond
  for SubStoreID, _ in pairs(self._Entries) do
    self._RedDotUIModule:AddMultiLayerDynamicRedDotNode({
      {
        RedDotConfigType = RedDotConfig.ChargeGoodsTab_New,
        DynamicId = RecommendChargeType
      },
      {
        RedDotConfigType = self._NewRedDotConfigType,
        DynamicId = SubStoreID
      }
    })
  end
end

function s_CSM_S_StoreClientRedDot:_RefreshAll(Reason)
  if self._NewRedDotConfigType == nil then
    return
  end
  if not _SP.GameTimeClockSystem:IsServerTimeValid() or not self:_IsUserReady() then
    self._NextCheckTime = nil
    self:_StartTimer()
    return
  end
  local Now = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  local NextCheckTime
  for SubStoreID, Entry in pairs(self._Entries) do
    local bStarted = nil == Entry.StartStamp or Now >= Entry.StartStamp
    local bEnded = nil ~= Entry.EndStamp and Now >= Entry.EndStamp
    self:_SetEntryActive(SubStoreID, Entry, bStarted and not bEnded and not self:_IsRead(SubStoreID), Reason)
    if not bStarted and (nil == NextCheckTime or NextCheckTime > Entry.StartStamp) then
      NextCheckTime = Entry.StartStamp
    end
    if not bEnded and nil ~= Entry.EndStamp and (nil == NextCheckTime or NextCheckTime > Entry.EndStamp) then
      NextCheckTime = Entry.EndStamp
    end
  end
  self._NextCheckTime = NextCheckTime
  if nil ~= NextCheckTime then
    self:_StartTimer()
  else
    self:_StopTimer()
  end
end

function s_CSM_S_StoreClientRedDot:_OnCheckTimer()
  if self._NextCheckTime ~= nil and _SP.GameTimeClockSystem:IsServerTimeValid() and _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() < self._NextCheckTime then
    return
  end
  self:_RefreshAll("OnCheckTimer")
end

function s_CSM_S_StoreClientRedDot:_OnUserChanged()
  self:_RefreshAll("OnUserChanged")
end

function s_CSM_S_StoreClientRedDot:_StartTimer()
  if self._CheckTimer ~= nil and not self._CheckTimer:IsStart() then
    self._CheckTimer:Start(true, CHECK_INTERVAL)
    _SP.Logger.LogFormat("%s:_StartTimer NextCheckTime[%s]", self._LogTag, tostring(self._NextCheckTime))
  end
end

function s_CSM_S_StoreClientRedDot:_StopTimer()
  if self._CheckTimer ~= nil and self._CheckTimer:IsStart() then
    self._CheckTimer:Reset()
    _SP.Logger.LogFormat("%s:_StopTimer", self._LogTag)
  end
end

function s_CSM_S_StoreClientRedDot:_SetEntryActive(SubStoreID, Entry, bActive, Reason)
  if Entry.bActive == bActive or self._RedDotUIModule == nil then
    return
  end
  Entry.bActive = bActive
  self._RedDotUIModule:SetRedDotActive(self._NewRedDotConfigType, SubStoreID, bActive, Reason)
end

function s_CSM_S_StoreClientRedDot:_IsUserReady()
  return _SP.LocalCacheManager ~= nil and nil ~= _SP.LocalCacheManager.CurUserId
end

function s_CSM_S_StoreClientRedDot:_IsRead(SubStoreID)
  local Value = _SP.LocalCacheManager:GetLCUserSetting(LOCAL_CACHE_VERSION, _SP.LocalCacheManager.SystemType.StoreSubTabNew, tostring(SubStoreID))
  return Value == LOCAL_CACHE_READ_VALUE
end

function s_CSM_S_StoreClientRedDot:_ToStamp(TimeString)
  if nil == TimeString or "" == TimeString then
    return nil
  end
  return _SP.GameTimeClockSystem:TimeStringToStamp(TimeString)
end

return s_CSM_S_StoreClientRedDot
