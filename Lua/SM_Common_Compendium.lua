local SM_Common_Compendium = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Compendium.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Compendium/SMC_Common_Compendium"):New()
SM_Common_Compendium.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Compendium/SL_Common_Compendium"):New()
SM_Common_Compendium.DisplayState = {
  Locked = "Locked",
  Collecting = "Collecting",
  Collected = "Collected",
  Uncollected = "Uncollected"
}

local function CopyArray(SourceArray)
  local Result = {}
  if type(SourceArray) ~= "table" then
    return Result
  end
  for Index, Value in ipairs(SourceArray or {}) do
    Result[Index] = Value
  end
  return Result
end

local function CopyEntryChanges(SourceChanges)
  local Result = {}
  for Index, SourceChange in ipairs(SourceChanges or {}) do
    Result[Index] = {
      CompendiumID = SourceChange.CompendiumID,
      CompendiumType = SourceChange.CompendiumType,
      CompendiumTypeId = SourceChange.CompendiumTypeId,
      OldState = SourceChange.OldState,
      NewState = SourceChange.NewState,
      DataVersion = SourceChange.DataVersion
    }
  end
  return Result
end

function SM_Common_Compendium:OnConstruct(MainModuleConfig)
  self.CompendiumDataReadyEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CompendiumEntryChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CompendiumEntryDetailedChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CompendiumTypeProgressChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CompendiumLoadSnapshotChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CompendiumAwardLoadSnapshotChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CompendiumAwardDataChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_Common_Compendium:IsCompendiumNetworkLifecycleEnabled()
  local ModuleType = self.MainModuleConfig and self.MainModuleConfig.ModuleType
  return _SP.NetWork:IsNetMode() or ModuleType == _SP.CommonDefine.ModuleType.UINavigationTest
end

function SM_Common_Compendium:IsCompendiumDataReady()
  local Manager = self:GetSubModuleSystem("Compendium_Manager")
  return nil ~= Manager and Manager:IsDataReady()
end

function SM_Common_Compendium:RegisterCompendiumDataReadyEvent(LuaObject, Callback)
  return self.CompendiumDataReadyEvent:Register(LuaObject, Callback)
end

function SM_Common_Compendium:UnRegisterCompendiumDataReadyEvent(BindID)
  self.CompendiumDataReadyEvent:UnRegister(BindID)
end

function SM_Common_Compendium:RegisterCompendiumEntryChangedEvent(LuaObject, Callback)
  return self.CompendiumEntryChangedEvent:Register(LuaObject, Callback)
end

function SM_Common_Compendium:UnRegisterCompendiumEntryChangedEvent(BindID)
  self.CompendiumEntryChangedEvent:UnRegister(BindID)
end

function SM_Common_Compendium:RegisterCompendiumEntryDetailedChangedEvent(LuaObject, Callback)
  return self.CompendiumEntryDetailedChangedEvent:Register(LuaObject, Callback)
end

function SM_Common_Compendium:UnRegisterCompendiumEntryDetailedChangedEvent(BindID)
  self.CompendiumEntryDetailedChangedEvent:UnRegister(BindID)
end

function SM_Common_Compendium:RegisterCompendiumTypeProgressChangedEvent(LuaObject, Callback)
  return self.CompendiumTypeProgressChangedEvent:Register(LuaObject, Callback)
end

function SM_Common_Compendium:UnRegisterCompendiumTypeProgressChangedEvent(BindID)
  self.CompendiumTypeProgressChangedEvent:UnRegister(BindID)
end

function SM_Common_Compendium:NotifyCompendiumDataReady()
  self.CompendiumDataReadyEvent:Broadcast()
end

function SM_Common_Compendium:NotifyCompendiumEntriesChanged(CompendiumIDs)
  self.CompendiumEntryChangedEvent:Broadcast(CopyArray(CompendiumIDs))
end

function SM_Common_Compendium:RegisterCompendiumLoadSnapshotChangedEvent(LuaObject, Callback)
  return self.CompendiumLoadSnapshotChangedEvent:Register(LuaObject, Callback)
end

function SM_Common_Compendium:UnRegisterCompendiumLoadSnapshotChangedEvent(BindID)
  self.CompendiumLoadSnapshotChangedEvent:UnRegister(BindID)
end

function SM_Common_Compendium:NotifyCompendiumEntriesDetailedChanged(EntryChanges)
  self.CompendiumEntryDetailedChangedEvent:Broadcast(CopyEntryChanges(EntryChanges))
end

function SM_Common_Compendium:NotifyCompendiumTypeProgressChanged(CompendiumTypes)
  self.CompendiumTypeProgressChangedEvent:Broadcast(CopyArray(CompendiumTypes))
end

function SM_Common_Compendium:NotifyCompendiumLoadSnapshotChanged(LoadSnapshot)
  self.CompendiumLoadSnapshotChangedEvent:Broadcast({
    LoadState = LoadSnapshot.LoadState,
    ErrorCode = LoadSnapshot.ErrorCode,
    DataVersion = LoadSnapshot.DataVersion,
    bHasUsableSnapshot = LoadSnapshot.bHasUsableSnapshot
  })
end

function SM_Common_Compendium:RegisterCompendiumAwardLoadSnapshotChangedEvent(LuaObject, Callback)
  return self.CompendiumAwardLoadSnapshotChangedEvent:Register(LuaObject, Callback)
end

function SM_Common_Compendium:UnRegisterCompendiumAwardLoadSnapshotChangedEvent(BindID)
  self.CompendiumAwardLoadSnapshotChangedEvent:UnRegister(BindID)
end

function SM_Common_Compendium:NotifyCompendiumAwardLoadSnapshotChanged(LoadSnapshot)
  self.CompendiumAwardLoadSnapshotChangedEvent:Broadcast({
    LoadState = LoadSnapshot.LoadState,
    ErrorCode = LoadSnapshot.ErrorCode,
    DataVersion = LoadSnapshot.DataVersion,
    bHasUsableSnapshot = LoadSnapshot.bHasUsableSnapshot
  })
end

function SM_Common_Compendium:RegisterCompendiumAwardDataChangedEvent(LuaObject, Callback)
  return self.CompendiumAwardDataChangedEvent:Register(LuaObject, Callback)
end

function SM_Common_Compendium:UnRegisterCompendiumAwardDataChangedEvent(BindID)
  self.CompendiumAwardDataChangedEvent:UnRegister(BindID)
end

function SM_Common_Compendium:RegisterCompendiumAwardChangedEvent(LuaObject, Callback)
  return self:RegisterCompendiumAwardDataChangedEvent(LuaObject, Callback)
end

function SM_Common_Compendium:UnRegisterCompendiumAwardChangedEvent(BindID)
  self:UnRegisterCompendiumAwardDataChangedEvent(BindID)
end

function SM_Common_Compendium:NotifyCompendiumAwardDataChanged(CompendiumTypeIds, AwardIDs, DataVersion)
  self.CompendiumAwardDataChangedEvent:Broadcast({
    AffectedCompendiumTypeIds = CopyArray(CompendiumTypeIds),
    AffectedAwardIDs = CopyArray(AwardIDs),
    DataVersion = DataVersion
  })
end

function SM_Common_Compendium:OnInitialize(MainModuleConfig)
end

function SM_Common_Compendium:OnUnInitialize()
  if self.CompendiumDataReadyEvent then
    self.CompendiumDataReadyEvent:RemoveAll()
  end
  if self.CompendiumEntryChangedEvent then
    self.CompendiumEntryChangedEvent:RemoveAll()
  end
  if self.CompendiumEntryDetailedChangedEvent then
    self.CompendiumEntryDetailedChangedEvent:RemoveAll()
  end
  if self.CompendiumTypeProgressChangedEvent then
    self.CompendiumTypeProgressChangedEvent:RemoveAll()
  end
  if self.CompendiumLoadSnapshotChangedEvent then
    self.CompendiumLoadSnapshotChangedEvent:RemoveAll()
  end
  if self.CompendiumAwardLoadSnapshotChangedEvent then
    self.CompendiumAwardLoadSnapshotChangedEvent:RemoveAll()
  end
  if self.CompendiumAwardDataChangedEvent then
    self.CompendiumAwardDataChangedEvent:RemoveAll()
  end
end

function SM_Common_Compendium:GetCompendiumIdsInGroup(CompendiumType, GroupId)
  if nil == GroupId then
    _SP.Logger.Log("SM_Common_Compendium:GetCompendiumIdsInGroup GroupId is nil, CompendiumType = %q", CompendiumType)
    return self:GetCompendiumIdsByType(CompendiumType)
  end
  local HandleSystem = self:FindHandleSystemByCompendiumType(CompendiumType)
  if not HandleSystem then
    _SP.Logger.Log("SM_Common_Compendium:GetCompendiumIdsInGroup HandleSystem is nil, CompendiumType = %q", CompendiumType)
    return {}
  end
  if not HandleSystem:HasGroup() then
    _SP.Logger.Log("SM_Common_Compendium:GetCompendiumIdsInGroup HandleSystem has no group or GroupId is nil, CompendiumType = %q, GroupId = %q", CompendiumType, GroupId)
    return {}
  end
  return CopyArray(HandleSystem:GetCompendiumIdsByGroupId(GroupId))
end

function SM_Common_Compendium:GetCompendiumDataListByTypeAndGroupId(CompendiumType, GroupId)
  if nil == GroupId then
    return self:GetCompendiumDataListByType(CompendiumType)
  end
  local CompendiumIds = self:GetCompendiumIdsInGroup(CompendiumType, GroupId)
  local CompendiumDataList = {}
  for _, CompendiumId in ipairs(CompendiumIds) do
    local CompendiumData = self:FindCompendiumEntryData(CompendiumId)
    if CompendiumData then
      CompendiumDataList[#CompendiumDataList + 1] = CompendiumData
    end
  end
  return CompendiumDataList
end

function SM_Common_Compendium:GetCompendiumGroupIds(CompendiumType)
  local HandleSystem = self:FindHandleSystemByCompendiumType(CompendiumType)
  if not HandleSystem then
    _SP.Logger.Log("SM_Common_Compendium:GetCompendiumGroupIds HandleSystem is nil, CompendiumType = %q", CompendiumType)
    return {}
  end
  if not HandleSystem:HasGroup() then
    return {}
  end
  return CopyArray(HandleSystem:GetGroupIds())
end

function SM_Common_Compendium:GetCompendiumDataListByType(CompendiumType)
  local AllCompendiumData = {}
  local HandleSystem = self:FindHandleSystemByCompendiumType(CompendiumType)
  if HandleSystem then
    local AllCompendiumIds = HandleSystem:GetAllCompendiumIds()
    for _, CompendiumId in ipairs(AllCompendiumIds) do
      local CompendiumData = self:FindCompendiumEntryData(CompendiumId)
      if CompendiumData then
        AllCompendiumData[#AllCompendiumData + 1] = CompendiumData
      end
    end
  end
  return AllCompendiumData
end

function SM_Common_Compendium:GetCompendiumIdsByType(CompendiumType)
  local HandleSystem = self:FindHandleSystemByCompendiumType(CompendiumType)
  if not HandleSystem then
    _SP.Logger.Log("SM_Common_Compendium:GetCompendiumIdsByType HandleSystem is nil, CompendiumType = %q", CompendiumType)
    return {}
  end
  return CopyArray(HandleSystem:GetAllCompendiumIds())
end

function SM_Common_Compendium:GetUnlockedCompendiumIdsByType(CompendiumType)
  local AllCompendiumIds = self:GetCompendiumIdsByType(CompendiumType)
  local UnlockedCompendiumIds = {}
  for _, CompendiumId in ipairs(AllCompendiumIds) do
    if self:IsCompendiumUnlocked(CompendiumId) then
      UnlockedCompendiumIds[#UnlockedCompendiumIds + 1] = CompendiumId
    end
  end
  return UnlockedCompendiumIds
end

function SM_Common_Compendium:GetCompendiumCountAndUnlockedCountByType(CompendiumType)
  local Progress = self:GetCompendiumTypeProgress(CompendiumType)
  return Progress.TotalCount, Progress.CollectedCount
end

function SM_Common_Compendium:GetCompendiumTypeProgress(CompendiumType, GroupId)
  local CompendiumIds = nil ~= GroupId and self:GetCompendiumIdsInGroup(CompendiumType, GroupId) or self:GetCompendiumIdsByType(CompendiumType)
  local Progress = {
    CompendiumType = CompendiumType,
    GroupId = GroupId,
    TotalCount = #CompendiumIds,
    CollectedCount = 0,
    CollectingCount = 0,
    LockedCount = 0,
    bDataReady = self:IsCompendiumDataReady(),
    LoadSnapshot = self:GetCompendiumLoadSnapshot(),
    ConfigSnapshot = self:GetWantedCompendiumConfigSnapshot(CompendiumType)
  }
  local UnlockState = _SP.MsgEnum.EnmCompendiumUnlockState
  for _, CompendiumId in ipairs(CompendiumIds) do
    local State = self:GetCompendiumStateById(CompendiumId)
    if State == UnlockState.ENM_CUS_UNLOCKED then
      Progress.CollectedCount = Progress.CollectedCount + 1
    elseif State == UnlockState.ENM_CUS_COLLECTING then
      Progress.CollectingCount = Progress.CollectingCount + 1
    else
      Progress.LockedCount = Progress.LockedCount + 1
    end
  end
  return Progress
end

function SM_Common_Compendium:FindCompendiumEntryData(CompendiumID)
  local Manager = self:GetSubModuleSystem("Compendium_Manager")
  if not Manager then
    _SP.Logger.LogError("SM_Common_Compendium:FindCompendiumEntryData Manager is nil")
    return
  end
  return Manager:GetCompendiumData(CompendiumID)
end

function SM_Common_Compendium:GetCompendiumRelatedCompendiumIDs(CompendiumID)
  local CompendiumData = self:FindCompendiumEntryData(CompendiumID)
  if not CompendiumData then
    _SP.Logger.Log("SM_Common_Compendium:GetCompendiumRelatedCompendiumIDs CompendiumData is nil, CompendiumID = " .. tostring(CompendiumID))
    return {}
  end
  return CopyArray(CompendiumData.RelatedCompendiumIDs)
end

function SM_Common_Compendium:GetCompendiumContentIds(CompendiumID)
  local CompendiumData = self:FindCompendiumEntryData(CompendiumID)
  if not CompendiumData then
    _SP.Logger.Log("SM_Common_Compendium:GetCompendiumContentIds CompendiumData is nil, CompendiumID = " .. tostring(CompendiumID))
    return {
      Type = nil,
      ContentIds = {}
    }
  end
  return {
    Type = CompendiumData.CompendiumType,
    ContentIds = CopyArray(CompendiumData.ContentIds)
  }
end

function SM_Common_Compendium:GetCompendiumStateById(CompendiumID)
  local CompendiumData = self:FindCompendiumEntryData(CompendiumID)
  if not CompendiumData then
    _SP.Logger.Log("SM_Common_Compendium:GetCompendiumState CompendiumData is nil, CompendiumID = " .. tostring(CompendiumID))
    return _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_LOCKED
  end
  return CompendiumData.State
end

function SM_Common_Compendium:IsCompendiumUnlocked(CompendiumID)
  return self:GetCompendiumStateById(CompendiumID) == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED
end

function SM_Common_Compendium:GetCompendiumDisplayStateById(CompendiumID)
  local CompendiumData = self:FindCompendiumEntryData(CompendiumID)
  if not CompendiumData then
    return self.DisplayState.Locked
  end
  local UnlockState = _SP.MsgEnum.EnmCompendiumUnlockState
  if CompendiumData.State == UnlockState.ENM_CUS_UNLOCKED then
    return self.DisplayState.Collected
  end
  local CompendiumType = CompendiumData.CompendiumType
  local CompendiumTypeConfig = _SP.DataManager.DataEnumTypeConfig.CompendiumType
  if CompendiumType == CompendiumTypeConfig.Book or CompendiumType == CompendiumTypeConfig.WantedStory or CompendiumType == CompendiumTypeConfig.WantedAdventure then
    return self.DisplayState.Uncollected
  end
  if CompendiumData.State == UnlockState.ENM_CUS_COLLECTING then
    return self.DisplayState.Collecting
  end
  return self.DisplayState.Locked
end

function SM_Common_Compendium:GetCompendiumEntryViewData(CompendiumID)
  local CompendiumData = self:FindCompendiumEntryData(CompendiumID)
  if not CompendiumData then
    return nil
  end
  return {
    CompendiumID = CompendiumData.CompendiumID,
    CompendiumType = CompendiumData.CompendiumType,
    CompendiumTypeId = CompendiumData.CompendiumTypeId,
    ContentType = CompendiumData.ContentType,
    State = CompendiumData.State,
    DisplayState = self:GetCompendiumDisplayStateById(CompendiumID),
    bCollected = self:IsCompendiumUnlocked(CompendiumID),
    ContentIds = CopyArray(CompendiumData.ContentIds),
    RelatedCompendiumIDs = CopyArray(CompendiumData.RelatedCompendiumIDs),
    Order = CompendiumData.Order
  }
end

function SM_Common_Compendium:GetCompendiumEntryViewDataList(CompendiumType, GroupId)
  local CompendiumIds = nil ~= GroupId and self:GetCompendiumIdsInGroup(CompendiumType, GroupId) or self:GetCompendiumIdsByType(CompendiumType)
  local ViewDataList = {}
  for _, CompendiumID in ipairs(CompendiumIds) do
    local ViewData = self:GetCompendiumEntryViewData(CompendiumID)
    if ViewData then
      ViewDataList[#ViewDataList + 1] = ViewData
    end
  end
  return ViewDataList
end

function SM_Common_Compendium:GetCompendiumEntryViewDataListByType(CompendiumType)
  return self:GetCompendiumEntryViewDataList(CompendiumType, nil)
end

function SM_Common_Compendium:GetCompendiumEntryViewDataListByTypeAndGroupId(CompendiumType, GroupId)
  return self:GetCompendiumEntryViewDataList(CompendiumType, GroupId)
end

function SM_Common_Compendium:GetCompendiumIDByContentID(CompendiumType, ContentType, ContentID)
  local HandleSystem = self:FindHandleSystemByCompendiumType(CompendiumType)
  if not HandleSystem or not HandleSystem.GetCompendiumIDByContentID then
    return nil
  end
  return HandleSystem:GetCompendiumIDByContentID(ContentType, ContentID)
end

function SM_Common_Compendium:GetCompendiumContentMapping(CompendiumID)
  local CompendiumData = self:FindCompendiumEntryData(CompendiumID)
  if not CompendiumData then
    return nil
  end
  local HandleSystem = self:FindHandleSystemByCompendiumType(CompendiumData.CompendiumType)
  if not HandleSystem or not HandleSystem.GetContentMappingByCompendiumID then
    return nil
  end
  local ContentMapping = HandleSystem:GetContentMappingByCompendiumID(CompendiumID)
  if not ContentMapping then
    return nil
  end
  return {
    CompendiumType = CompendiumData.CompendiumType,
    ContentType = ContentMapping.ContentType,
    ContentID = ContentMapping.ContentID
  }
end

function SM_Common_Compendium:GetWantedCompendiumConfigSnapshot(CompendiumType)
  local HandleSystem = self:FindHandleSystemByCompendiumType(CompendiumType)
  if not HandleSystem or not HandleSystem.GetConfigSnapshot then
    return nil
  end
  return HandleSystem:GetConfigSnapshot()
end

function SM_Common_Compendium:GetWantedCompendiumEntryViewData(CompendiumID)
  local CompendiumData = self:FindCompendiumEntryData(CompendiumID)
  if not CompendiumData then
    return nil
  end
  local HandleSystem = self:FindHandleSystemByCompendiumType(CompendiumData.CompendiumType)
  if not HandleSystem or not HandleSystem.GetWantedEntryViewData then
    return nil
  end
  return HandleSystem:GetWantedEntryViewData(CompendiumID)
end

function SM_Common_Compendium:GetWantedCompendiumEntryViewDataList(CompendiumType, Filter, GroupId)
  local HandleSystem = self:FindHandleSystemByCompendiumType(CompendiumType)
  if not HandleSystem or not HandleSystem.GetWantedEntryViewDataList then
    return {}
  end
  return HandleSystem:GetWantedEntryViewDataList(Filter, GroupId)
end

function SM_Common_Compendium:GetWantedCompendiumTypeProgress(CompendiumType, GroupId)
  return self:GetCompendiumTypeProgress(CompendiumType, GroupId)
end

function SM_Common_Compendium:RebuildWantedCompendiumConfig(CompendiumType)
  local HandleSystem = self:FindHandleSystemByCompendiumType(CompendiumType)
  if not HandleSystem or not HandleSystem.RebuildContentIndexes then
    return false
  end
  local CompendiumDataList = self:GetCompendiumDataListByType(CompendiumType)
  return HandleSystem:RebuildContentIndexes(CompendiumDataList)
end

function SM_Common_Compendium:GetWantedCompendiumUncollectedState(CompendiumType, ContentType, ContentID)
  local CompendiumID = self:GetCompendiumIDByContentID(CompendiumType, ContentType, ContentID)
  local LoadSnapshot = self:GetCompendiumLoadSnapshot()
  local bStateAvailable = LoadSnapshot.bHasUsableSnapshot == true and nil ~= CompendiumID
  return {
    CompendiumID = CompendiumID,
    bStateAvailable = bStateAvailable,
    bUncollected = bStateAvailable and not self:IsCompendiumUnlocked(CompendiumID) or false
  }
end

function SM_Common_Compendium:GetWantedBlessUncollectedState(BlessID)
  local WantedBlessType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedBless
  return self:GetWantedCompendiumUncollectedState(WantedBlessType, WantedBlessType, BlessID)
end

function SM_Common_Compendium:GetWantedGemUncollectedState(GemID)
  local WantedGemType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedGem
  return self:GetWantedCompendiumUncollectedState(WantedGemType, WantedGemType, GemID)
end

function SM_Common_Compendium:GetWantedRelicUncollectedState(RelicID)
  local WantedRelicType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedRelic
  return self:GetWantedCompendiumUncollectedState(WantedRelicType, WantedRelicType, RelicID)
end

function SM_Common_Compendium:GetCompendiumGroupIdByEntryId(CompendiumID)
  local CompendiumData = self:FindCompendiumEntryData(CompendiumID)
  return CompendiumData and CompendiumData.CompendiumTypeId or nil
end

function SM_Common_Compendium:SortCompendiumIdsByStateAndOrder(CompendiumIds)
  table.sort(CompendiumIds, function(a, b)
    local aData = self:FindCompendiumEntryData(a)
    local bData = self:FindCompendiumEntryData(b)
    if not aData or not bData then
      _SP.Logger.Log("SM_Common_Compendium:SortCompendiumIdsByStateAndOrder CompendiumData is nil, CompendiumId = %q or %q", a, b)
      return false
    end
    if aData.State ~= bData.State then
      return aData.State > bData.State
    end
    if aData.Order ~= bData.Order then
      return aData.Order < bData.Order
    end
    return aData.CompendiumID < bData.CompendiumID
  end)
end

function SM_Common_Compendium:IsCompendiumTypeSupported(CompendiumType)
  return self.SubModuleConfig.TypeToHandleSystemMap[CompendiumType] ~= nil
end

function SM_Common_Compendium:FindHandleSystemByCompendiumType(CompendiumType)
  local HandleSystemName = self.SubModuleConfig.TypeToHandleSystemMap[CompendiumType]
  if not HandleSystemName then
    _SP.Logger.Log("SM_Common_Compendium:FindHandleSystemByCompendiumType HandleSystemName is nil, CompendiumType = %q", CompendiumType)
    return
  end
  return self:GetSubModuleSystem(HandleSystemName)
end

function SM_Common_Compendium:GetCompendiumLastRequestErrorCode()
  local Manager = self:GetSubModuleSystem("Compendium_Manager")
  return Manager and Manager:GetLastRequestErrorCode() or nil
end

function SM_Common_Compendium:GetCompendiumLoadSnapshot()
  local Manager = self:GetSubModuleSystem("Compendium_Manager")
  if not Manager then
    return {
      LoadState = "ConfigNotReady",
      ErrorCode = -1,
      DataVersion = 0,
      bHasUsableSnapshot = false
    }
  end
  return Manager:GetLoadSnapshot()
end

function SM_Common_Compendium:RequestCompendiumDataIfNeed(bForce)
  local Manager = self:GetSubModuleSystem("Compendium_Manager")
  if not Manager then
    _SP.Logger.LogError("SM_Common_Compendium:RequestCompendiumDataIfNeed Manager is nil")
    return false
  end
  return Manager:RequestCompendiumDataIfNeed(bForce)
end

function SM_Common_Compendium:GetCompendiumAwardLoadSnapshot()
  local AwardManager = self:GetSubModuleSystem("Compendium_AwardManager")
  if not AwardManager then
    return {
      LoadState = "ConfigNotReady",
      ErrorCode = -2001,
      DataVersion = 0,
      bHasUsableSnapshot = false
    }
  end
  return AwardManager:GetLoadSnapshot()
end

function SM_Common_Compendium:RebuildCompendiumAwardConfig()
  local AwardManager = self:GetSubModuleSystem("Compendium_AwardManager")
  if not AwardManager then
    _SP.Logger.LogError("SM_Common_Compendium:RebuildCompendiumAwardConfig AwardManager is nil")
    return false
  end
  return AwardManager:RebuildAwardConfigIndexes()
end

function SM_Common_Compendium:GetCompendiumAwardGroupViewDataList()
  local AwardManager = self:GetSubModuleSystem("Compendium_AwardManager")
  return AwardManager and AwardManager:GetAwardGroupViewDataList() or {}
end

function SM_Common_Compendium:GetCompendiumAwardGroupViewData(CompendiumTypeId)
  local AwardManager = self:GetSubModuleSystem("Compendium_AwardManager")
  return AwardManager and AwardManager:GetAwardGroupViewData(CompendiumTypeId) or nil
end

function SM_Common_Compendium:GetCompendiumAwardTierViewDataList(CompendiumTypeId)
  local AwardManager = self:GetSubModuleSystem("Compendium_AwardManager")
  return AwardManager and AwardManager:GetAwardTierViewDataList(CompendiumTypeId) or {}
end

function SM_Common_Compendium:GetCompendiumAwardTierViewData(AwardID)
  local AwardManager = self:GetSubModuleSystem("Compendium_AwardManager")
  return AwardManager and AwardManager:GetAwardTierViewData(AwardID) or nil
end

function SM_Common_Compendium:IsCompendiumAwardClaimed(AwardID)
  local AwardManager = self:GetSubModuleSystem("Compendium_AwardManager")
  if not AwardManager then
    return false, false
  end
  local LoadSnapshot = AwardManager:GetLoadSnapshot()
  if not LoadSnapshot.bHasUsableSnapshot then
    return false, false
  end
  return true, AwardManager:IsAwardClaimed(AwardID)
end

function SM_Common_Compendium:RequestClaimCompendiumAward(AwardID)
  local AwardManager = self:GetSubModuleSystem("Compendium_AwardManager")
  return nil ~= AwardManager and AwardManager:RequestClaimAward(AwardID)
end

function SM_Common_Compendium:RequestClaimAllCompendiumAwards(CompendiumTypeId)
  local AwardManager = self:GetSubModuleSystem("Compendium_AwardManager")
  return nil ~= AwardManager and AwardManager:RequestClaimAllAwards(CompendiumTypeId)
end

return SM_Common_Compendium
