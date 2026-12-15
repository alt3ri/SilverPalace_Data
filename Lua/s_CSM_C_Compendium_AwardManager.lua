local s_CSM_C_Compendium_AwardManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_CSM_C_Compendium_AwardManager.AwardLoadState = _SP.SPUtil.MakeConst({
  ConfigNotReady = "ConfigNotReady",
  Requesting = "Requesting",
  Ready = "Ready",
  Failed = "Failed"
})
s_CSM_C_Compendium_AwardManager.AwardState = _SP.SPUtil.MakeConst({
  NotReady = "NotReady",
  Unreached = "Unreached",
  Claimable = "Claimable",
  Claimed = "Claimed"
})
s_CSM_C_Compendium_AwardManager.AwardRequestType = _SP.SPUtil.MakeConst({Single = "Single", All = "All"})
s_CSM_C_Compendium_AwardManager.ErrorCode = _SP.SPUtil.MakeConst({
  ConfigNotReady = -2001,
  InvalidConfig = -2002,
  InvalidHistory = -2003,
  RequestInFlight = -2004,
  InvalidRequest = -2005,
  ResponseMismatch = -2006,
  NetworkSystemNotReady = -2007
})

function s_CSM_C_Compendium_AwardManager:OnConstruct()
  self.CompendiumDataNetWork = nil
  self.CompendiumTypeConfigMap = {}
  self.AwardGroupTierMap = {}
  self.AwardIDToTierMap = {}
  self.InvalidAwardGroupMap = {}
  self.ClaimedAwardIDSet = {}
  self.AwardStateSignatureMap = {}
  self.InFlightRequest = nil
  self.CompendiumEntryChangedBindID = nil
  self.LoadState = self.AwardLoadState.ConfigNotReady
  self.LastErrorCode = nil
  self.DataVersion = 0
  self.bConfigReady = self:BuildAwardConfigIndexes()
  self.bHasUsableSnapshot = false
  if not self.bConfigReady then
    self.LastErrorCode = self.ErrorCode.ConfigNotReady
  end
end

function s_CSM_C_Compendium_AwardManager:OnInitialize()
  self.CompendiumEntryChangedBindID = self.ParentSubModule:RegisterCompendiumEntryDetailedChangedEvent(self, self.OnCompendiumEntriesDetailedChanged)
end

function s_CSM_C_Compendium_AwardManager:OnInitializeNetworkData()
  if not self.ParentSubModule:IsCompendiumNetworkLifecycleEnabled() then
    return
  end
  self.CompendiumDataNetWork = self.ParentSubModule:GetSubModuleSystem("Compendium_NetWork")
  if not self.CompendiumDataNetWork then
    self:HandleFullRequestFailure(self.ErrorCode.NetworkSystemNotReady)
  end
end

function s_CSM_C_Compendium_AwardManager:OnUnInitialize()
  if self.CompendiumEntryChangedBindID then
    self.ParentSubModule:UnRegisterCompendiumEntryDetailedChangedEvent(self.CompendiumEntryChangedBindID)
    self.CompendiumEntryChangedBindID = nil
  end
  self.CompendiumDataNetWork = nil
  self.CompendiumTypeConfigMap = {}
  self.AwardGroupTierMap = {}
  self.AwardIDToTierMap = {}
  self.InvalidAwardGroupMap = {}
  self.ClaimedAwardIDSet = {}
  self.AwardStateSignatureMap = {}
  self.InFlightRequest = nil
  self.LoadState = self.AwardLoadState.ConfigNotReady
  self.LastErrorCode = nil
  self.DataVersion = 0
  self.bConfigReady = false
  self.bHasUsableSnapshot = false
end

function s_CSM_C_Compendium_AwardManager:NormalizePositiveInteger(Value)
  local NumberValue = tonumber(Value)
  local IntegerValue = NumberValue and math.tointeger(NumberValue) or nil
  return IntegerValue and IntegerValue > 0 and IntegerValue or nil
end

function s_CSM_C_Compendium_AwardManager:CopyArray(SourceArray)
  local Result = {}
  for Index, Value in ipairs(SourceArray or {}) do
    Result[Index] = Value
  end
  return Result
end

function s_CSM_C_Compendium_AwardManager:IsAwardContentValid(AwardConfig)
  if type(AwardConfig) ~= "table" or 0 == #AwardConfig then
    return false
  end
  for _, AwardItem in ipairs(AwardConfig) do
    local Parts = _SP.SPUtil.split(tostring(AwardItem), "=")
    if not (2 == #Parts and self:NormalizePositiveInteger(Parts[1])) or not self:NormalizePositiveInteger(Parts[2]) then
      return false
    end
  end
  return true
end

function s_CSM_C_Compendium_AwardManager:MarkInvalidAwardGroup(InvalidGroupMap, CompendiumTypeId, ErrorField)
  local InvalidGroupId = CompendiumTypeId or 0
  local Diagnostic = InvalidGroupMap[InvalidGroupId]
  if not Diagnostic then
    Diagnostic = {
      ValidationState = "InvalidConfig",
      ErrorCode = self.ErrorCode.InvalidConfig,
      MissingFields = {}
    }
    InvalidGroupMap[InvalidGroupId] = Diagnostic
  end
  for _, ExistingField in ipairs(Diagnostic.MissingFields) do
    if ExistingField == ErrorField then
      return
    end
  end
  Diagnostic.MissingFields[#Diagnostic.MissingFields + 1] = ErrorField
  table.sort(Diagnostic.MissingFields)
end

function s_CSM_C_Compendium_AwardManager:BuildAwardConfigIndexes()
  local CompendiumTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CompendiumTypeTable)
  local CompendiumAwardTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CompendiumAwardTable)
  if type(CompendiumTypeTable) ~= "table" or type(CompendiumAwardTable) ~= "table" then
    _SP.Logger.Log("s_CSM_C_Compendium_AwardManager:BuildAwardConfigIndexes config is not ready")
    return false
  end
  local NewCompendiumTypeConfigMap = {}
  for _, CompendiumTypeRow in pairs(CompendiumTypeTable) do
    local CompendiumTypeId = self:NormalizePositiveInteger(CompendiumTypeRow and CompendiumTypeRow.ID)
    local CompendiumType = self:NormalizePositiveInteger(CompendiumTypeRow and CompendiumTypeRow.CompendiumType)
    local Order = tonumber(CompendiumTypeRow and CompendiumTypeRow.Order)
    if CompendiumTypeId and CompendiumType and Order and Order >= 0 then
      NewCompendiumTypeConfigMap[CompendiumTypeId] = {CompendiumType = CompendiumType, Order = Order}
    end
  end
  local CandidateGroupMap = {}
  local InvalidGroupMap = {}
  local AwardIDOccurrenceMap = {}
  local AwardIDGroupSetMap = {}
  for _, AwardRow in pairs(CompendiumAwardTable) do
    local AwardID = self:NormalizePositiveInteger(AwardRow and AwardRow.ID)
    local CompendiumTypeId = self:NormalizePositiveInteger(AwardRow and AwardRow.CompendiumID)
    local Target = self:NormalizePositiveInteger(AwardRow and AwardRow.Target)
    local GroupCandidate = CompendiumTypeId and CandidateGroupMap[CompendiumTypeId] or nil
    if CompendiumTypeId and not GroupCandidate then
      GroupCandidate = {
        TierList = {},
        TargetSet = {}
      }
      CandidateGroupMap[CompendiumTypeId] = GroupCandidate
    end
    if AwardID then
      AwardIDOccurrenceMap[AwardID] = (AwardIDOccurrenceMap[AwardID] or 0) + 1
      if CompendiumTypeId and NewCompendiumTypeConfigMap[CompendiumTypeId] then
        local GroupSet = AwardIDGroupSetMap[AwardID]
        if not GroupSet then
          GroupSet = {}
          AwardIDGroupSetMap[AwardID] = GroupSet
        end
        GroupSet[CompendiumTypeId] = true
      end
    end
    local ErrorField
    if not CompendiumTypeId or not NewCompendiumTypeConfigMap[CompendiumTypeId] then
      ErrorField = "CompendiumID"
    elseif not AwardID or GroupCandidate.AwardIDSet and GroupCandidate.AwardIDSet[AwardID] then
      ErrorField = "ID"
    elseif not Target or GroupCandidate.TargetSet[Target] then
      ErrorField = "Target"
    elseif not self:IsAwardContentValid(AwardRow.Award) then
      ErrorField = "Award"
    end
    if ErrorField then
      self:MarkInvalidAwardGroup(InvalidGroupMap, CompendiumTypeId, ErrorField)
      _SP.Logger.LogCfgError("P_CompendiumAwardTable", AwardID, ErrorField, "s_CSM_C_Compendium_AwardManager:BuildAwardConfigIndexes rejected invalid award group=%s", tostring(CompendiumTypeId))
    else
      GroupCandidate.AwardIDSet = GroupCandidate.AwardIDSet or {}
      GroupCandidate.AwardIDSet[AwardID] = true
      GroupCandidate.TargetSet[Target] = true
      GroupCandidate.TierList[#GroupCandidate.TierList + 1] = {
        AwardID = AwardID,
        CompendiumTypeId = CompendiumTypeId,
        Target = Target
      }
    end
  end
  for AwardID, OccurrenceCount in pairs(AwardIDOccurrenceMap) do
    if OccurrenceCount > 1 then
      for CompendiumTypeId in pairs(AwardIDGroupSetMap[AwardID] or {}) do
        self:MarkInvalidAwardGroup(InvalidGroupMap, CompendiumTypeId, "ID")
        _SP.Logger.LogCfgError("P_CompendiumAwardTable", AwardID, "ID", "s_CSM_C_Compendium_AwardManager:BuildAwardConfigIndexes duplicate AwardID affects group=%s", tostring(CompendiumTypeId))
      end
    end
  end
  local NewAwardGroupTierMap = {}
  local NewAwardIDToTierMap = {}
  for CompendiumTypeId, GroupCandidate in pairs(CandidateGroupMap) do
    if not InvalidGroupMap[CompendiumTypeId] then
      table.sort(GroupCandidate.TierList, function(Left, Right)
        if Left.Target ~= Right.Target then
          return Left.Target < Right.Target
        end
        return Left.AwardID < Right.AwardID
      end)
      NewAwardGroupTierMap[CompendiumTypeId] = GroupCandidate.TierList
      for _, Tier in ipairs(GroupCandidate.TierList) do
        NewAwardIDToTierMap[Tier.AwardID] = Tier
      end
    elseif self.AwardGroupTierMap[CompendiumTypeId] then
      NewAwardGroupTierMap[CompendiumTypeId] = self.AwardGroupTierMap[CompendiumTypeId]
      for _, Tier in ipairs(NewAwardGroupTierMap[CompendiumTypeId]) do
        NewAwardIDToTierMap[Tier.AwardID] = Tier
      end
    end
  end
  self.CompendiumTypeConfigMap = NewCompendiumTypeConfigMap
  self.AwardGroupTierMap = NewAwardGroupTierMap
  self.AwardIDToTierMap = NewAwardIDToTierMap
  self.InvalidAwardGroupMap = InvalidGroupMap
  self.bConfigReady = true
  _SP.Logger.Log("s_CSM_C_Compendium_AwardManager:BuildAwardConfigIndexes completed, groups=%s, tiers=%s, invalid_groups=%s", tostring(self:CountTableEntries(self.AwardGroupTierMap)), tostring(self:CountTableEntries(self.AwardIDToTierMap)), tostring(self:CountTableEntries(self.InvalidAwardGroupMap)))
  return true
end

function s_CSM_C_Compendium_AwardManager:RebuildAwardConfigIndexes()
  local bRebuilt = self:BuildAwardConfigIndexes()
  if not bRebuilt then
    self.bConfigReady = false
    self.LoadState = self.AwardLoadState.ConfigNotReady
    self.LastErrorCode = self.ErrorCode.ConfigNotReady
    self.ParentSubModule:NotifyCompendiumAwardLoadSnapshotChanged(self:GetLoadSnapshot())
    return false
  end
  local bAwardStateChanged = self:RefreshAllAwardStateSignatures()
  if bAwardStateChanged then
    self.DataVersion = self.DataVersion + 1
    self.ParentSubModule:NotifyCompendiumAwardDataChanged(self:GetAllConfiguredCompendiumTypeIds(), self:GetAllConfiguredAwardIDs(), self.DataVersion)
  end
  self.LoadState = self.bHasUsableSnapshot and self.AwardLoadState.Ready or self.AwardLoadState.Requesting
  self.LastErrorCode = nil
  self.ParentSubModule:NotifyCompendiumAwardLoadSnapshotChanged(self:GetLoadSnapshot())
  return true
end

function s_CSM_C_Compendium_AwardManager:CountTableEntries(Data)
  local Count = 0
  for _ in pairs(Data or {}) do
    Count = Count + 1
  end
  return Count
end

function s_CSM_C_Compendium_AwardManager:GetLoadSnapshot()
  return {
    LoadState = self.LoadState,
    ErrorCode = self.LastErrorCode,
    DataVersion = self.DataVersion,
    bHasUsableSnapshot = self.bHasUsableSnapshot == true
  }
end

function s_CSM_C_Compendium_AwardManager:SetTransientErrorCode(ErrorCode)
  if self.LastErrorCode == ErrorCode then
    return
  end
  self.LastErrorCode = ErrorCode
  self.ParentSubModule:NotifyCompendiumAwardLoadSnapshotChanged(self:GetLoadSnapshot())
end

function s_CSM_C_Compendium_AwardManager:BeginFullRequest()
  self.LoadState = self.AwardLoadState.Requesting
  self.LastErrorCode = nil
  self.ParentSubModule:NotifyCompendiumAwardLoadSnapshotChanged(self:GetLoadSnapshot())
end

function s_CSM_C_Compendium_AwardManager:HandleFullRequestFailure(ErrorCode)
  self.LoadState = self.AwardLoadState.Failed
  self.LastErrorCode = tonumber(ErrorCode)
  local bAwardStateChanged = self:RefreshAllAwardStateSignatures()
  if bAwardStateChanged then
    self.DataVersion = self.DataVersion + 1
  end
  self.ParentSubModule:NotifyCompendiumAwardLoadSnapshotChanged(self:GetLoadSnapshot())
  if bAwardStateChanged then
    self.ParentSubModule:NotifyCompendiumAwardDataChanged(self:GetAllConfiguredCompendiumTypeIds(), self:GetAllConfiguredAwardIDs(), self.DataVersion)
  end
end

function s_CSM_C_Compendium_AwardManager:ReplaceClaimedAwardsByNetwork(AwardClaimedList)
  if type(AwardClaimedList) ~= "table" then
    self:HandleFullRequestFailure(self.ErrorCode.InvalidHistory)
    return false
  end
  local NewClaimedAwardIDSet = {}
  for _, AwardIDValue in ipairs(AwardClaimedList) do
    local AwardID = self:NormalizePositiveInteger(AwardIDValue)
    if not AwardID then
      self:HandleFullRequestFailure(self.ErrorCode.InvalidHistory)
      return false
    end
    NewClaimedAwardIDSet[AwardID] = true
    if not self.AwardIDToTierMap[AwardID] then
      _SP.Logger.LogCfgError("P_CompendiumAwardTable", AwardID, "ID", "s_CSM_C_Compendium_AwardManager:ReplaceClaimedAwardsByNetwork unknown server AwardID")
    end
  end
  local bHistoryChanged = not self:AreSetsEqual(self.ClaimedAwardIDSet, NewClaimedAwardIDSet)
  local bFirstSnapshot = not self.bHasUsableSnapshot
  local bHadInFlightRequest = self.InFlightRequest ~= nil
  self.ClaimedAwardIDSet = NewClaimedAwardIDSet
  self.bHasUsableSnapshot = true
  self.LoadState = self.AwardLoadState.Ready
  self.LastErrorCode = nil
  self.InFlightRequest = nil
  local bAwardStateChanged = self:RefreshAllAwardStateSignatures()
  if bHistoryChanged or bFirstSnapshot or bAwardStateChanged then
    self.DataVersion = self.DataVersion + 1
  end
  self.ParentSubModule:NotifyCompendiumAwardLoadSnapshotChanged(self:GetLoadSnapshot())
  if bHistoryChanged or bFirstSnapshot or bAwardStateChanged or bHadInFlightRequest then
    self.ParentSubModule:NotifyCompendiumAwardDataChanged(self:GetAllConfiguredCompendiumTypeIds(), self:GetAllConfiguredAwardIDs(), self.DataVersion)
  end
  return true
end

function s_CSM_C_Compendium_AwardManager:AreSetsEqual(LeftSet, RightSet)
  for Key in pairs(LeftSet or {}) do
    if not RightSet[Key] then
      return false
    end
  end
  for Key in pairs(RightSet or {}) do
    if not LeftSet[Key] then
      return false
    end
  end
  return true
end

function s_CSM_C_Compendium_AwardManager:GetGroupProgress(CompendiumTypeId)
  local TypeConfig = self.CompendiumTypeConfigMap[CompendiumTypeId]
  if not TypeConfig then
    return nil
  end
  return self.ParentSubModule:GetCompendiumTypeProgress(TypeConfig.CompendiumType, CompendiumTypeId)
end

function s_CSM_C_Compendium_AwardManager:GetTierAwardState(Tier, Progress)
  if self.ClaimedAwardIDSet[Tier.AwardID] then
    return self.AwardState.Claimed
  end
  if not self.bHasUsableSnapshot then
    return self.AwardState.NotReady
  end
  if not (Progress and Progress.LoadSnapshot) or not Progress.LoadSnapshot.bHasUsableSnapshot then
    return self.AwardState.NotReady
  end
  if Progress.CollectedCount >= Tier.Target then
    return self.AwardState.Claimable
  end
  return self.AwardState.Unreached
end

function s_CSM_C_Compendium_AwardManager:BuildTierViewData(Tier, Progress)
  local InFlight = self.InFlightRequest
  local bInFlight = nil ~= InFlight and (InFlight.AwardID == Tier.AwardID or InFlight.RequestType == self.AwardRequestType.All and InFlight.CompendiumTypeId == Tier.CompendiumTypeId)
  return {
    AwardID = Tier.AwardID,
    CompendiumTypeId = Tier.CompendiumTypeId,
    Target = Tier.Target,
    AwardState = self:GetTierAwardState(Tier, Progress),
    bInFlight = bInFlight,
    DataVersion = self.DataVersion
  }
end

function s_CSM_C_Compendium_AwardManager:GetAwardGroupViewData(CompendiumTypeId)
  local NormalizedTypeId = self:NormalizePositiveInteger(CompendiumTypeId)
  local TypeConfig = NormalizedTypeId and self.CompendiumTypeConfigMap[NormalizedTypeId] or nil
  if not TypeConfig then
    return nil
  end
  local InvalidConfig = self.InvalidAwardGroupMap[NormalizedTypeId]
  local TierList = self.AwardGroupTierMap[NormalizedTypeId] or {}
  local Progress = self:GetGroupProgress(NormalizedTypeId)
  local bProgressAvailable = nil ~= Progress and nil ~= Progress.LoadSnapshot and Progress.LoadSnapshot.bHasUsableSnapshot == true
  local AwardTierList = {}
  local ClaimableCount = self.bHasUsableSnapshot and bProgressAvailable and 0 or nil
  if not InvalidConfig then
    for _, Tier in ipairs(TierList) do
      local TierViewData = self:BuildTierViewData(Tier, Progress)
      AwardTierList[#AwardTierList + 1] = TierViewData
      if nil ~= ClaimableCount and TierViewData.AwardState == self.AwardState.Claimable then
        ClaimableCount = ClaimableCount + 1
      end
    end
  end
  local InFlight = self.InFlightRequest
  return {
    CompendiumTypeId = NormalizedTypeId,
    ValidationState = InvalidConfig and "InvalidConfig" or self.bConfigReady and "Valid" or "ConfigNotReady",
    ErrorCode = InvalidConfig and InvalidConfig.ErrorCode or nil,
    MissingFields = self:CopyArray(InvalidConfig and InvalidConfig.MissingFields or {}),
    bHasAwardConfig = not InvalidConfig and #TierList > 0,
    TotalCount = bProgressAvailable and Progress.TotalCount or nil,
    CollectedCount = bProgressAvailable and Progress.CollectedCount or nil,
    bProgressAvailable = bProgressAvailable,
    ClaimableCount = ClaimableCount,
    bClaimAllInFlight = nil ~= InFlight and InFlight.RequestType == self.AwardRequestType.All and InFlight.CompendiumTypeId == NormalizedTypeId,
    AwardTierList = AwardTierList,
    LoadSnapshot = self:GetLoadSnapshot()
  }
end

function s_CSM_C_Compendium_AwardManager:GetAwardGroupViewDataList()
  local CompendiumTypeIds = {}
  for CompendiumTypeId, TierList in pairs(self.AwardGroupTierMap) do
    if #TierList > 0 and not self.InvalidAwardGroupMap[CompendiumTypeId] then
      CompendiumTypeIds[#CompendiumTypeIds + 1] = CompendiumTypeId
    end
  end
  table.sort(CompendiumTypeIds, function(LeftTypeId, RightTypeId)
    local LeftOrder = self.CompendiumTypeConfigMap[LeftTypeId].Order
    local RightOrder = self.CompendiumTypeConfigMap[RightTypeId].Order
    if LeftOrder ~= RightOrder then
      return LeftOrder < RightOrder
    end
    return LeftTypeId < RightTypeId
  end)
  local Result = {}
  for _, CompendiumTypeId in ipairs(CompendiumTypeIds) do
    Result[#Result + 1] = self:GetAwardGroupViewData(CompendiumTypeId)
  end
  return Result
end

function s_CSM_C_Compendium_AwardManager:GetAwardTierViewDataList(CompendiumTypeId)
  local GroupViewData = self:GetAwardGroupViewData(CompendiumTypeId)
  return GroupViewData and GroupViewData.AwardTierList or {}
end

function s_CSM_C_Compendium_AwardManager:GetAwardTierViewData(AwardID)
  local Tier = self.AwardIDToTierMap[self:NormalizePositiveInteger(AwardID)]
  if not Tier or self.InvalidAwardGroupMap[Tier.CompendiumTypeId] then
    return nil
  end
  return self:BuildTierViewData(Tier, self:GetGroupProgress(Tier.CompendiumTypeId))
end

function s_CSM_C_Compendium_AwardManager:IsAwardClaimed(AwardID)
  return self.ClaimedAwardIDSet[self:NormalizePositiveInteger(AwardID)] == true
end

function s_CSM_C_Compendium_AwardManager:RequestClaimAward(AwardID)
  if self.InFlightRequest then
    self:SetTransientErrorCode(self.ErrorCode.RequestInFlight)
    return false
  end
  local TierViewData = self:GetAwardTierViewData(AwardID)
  if not TierViewData or TierViewData.AwardState ~= self.AwardState.Claimable or not self.CompendiumDataNetWork then
    self:SetTransientErrorCode(self.ErrorCode.InvalidRequest)
    return false
  end
  local RequestContext = {
    RequestType = self.AwardRequestType.Single,
    CompendiumTypeId = TierViewData.CompendiumTypeId,
    AwardID = TierViewData.AwardID
  }
  self.InFlightRequest = RequestContext
  self:SetTransientErrorCode(nil)
  self:NotifyTransientAwardChange({
    TierViewData.CompendiumTypeId
  }, {
    TierViewData.AwardID
  })
  local bRequestSent = self.CompendiumDataNetWork:RequestClaimCompendiumAward(TierViewData.AwardID)
  if not bRequestSent and self.InFlightRequest == RequestContext then
    self.InFlightRequest = nil
    self:SetTransientErrorCode(self.ErrorCode.NetworkSystemNotReady)
    self:NotifyTransientAwardChange({
      TierViewData.CompendiumTypeId
    }, {
      TierViewData.AwardID
    })
    return false
  end
  return true
end

function s_CSM_C_Compendium_AwardManager:RequestClaimAllAwards(CompendiumTypeId)
  if self.InFlightRequest then
    self:SetTransientErrorCode(self.ErrorCode.RequestInFlight)
    return false
  end
  local GroupViewData = self:GetAwardGroupViewData(CompendiumTypeId)
  if not (GroupViewData and GroupViewData.bHasAwardConfig and GroupViewData.ClaimableCount) or GroupViewData.ClaimableCount <= 0 or not self.CompendiumDataNetWork then
    self:SetTransientErrorCode(self.ErrorCode.InvalidRequest)
    return false
  end
  local ClaimableAwardIDs = {}
  for _, TierViewData in ipairs(GroupViewData.AwardTierList) do
    if TierViewData.AwardState == self.AwardState.Claimable then
      ClaimableAwardIDs[#ClaimableAwardIDs + 1] = TierViewData.AwardID
    end
  end
  local RequestContext = {
    RequestType = self.AwardRequestType.All,
    CompendiumTypeId = GroupViewData.CompendiumTypeId,
    ClaimableAwardIDs = self:CopyArray(ClaimableAwardIDs)
  }
  self.InFlightRequest = RequestContext
  self:SetTransientErrorCode(nil)
  self:NotifyTransientAwardChange({
    GroupViewData.CompendiumTypeId
  }, ClaimableAwardIDs)
  local bRequestSent = self.CompendiumDataNetWork:RequestClaimAllCompendiumAwards(GroupViewData.CompendiumTypeId)
  if not bRequestSent and self.InFlightRequest == RequestContext then
    self.InFlightRequest = nil
    self:SetTransientErrorCode(self.ErrorCode.NetworkSystemNotReady)
    self:NotifyTransientAwardChange({
      GroupViewData.CompendiumTypeId
    }, ClaimableAwardIDs)
    return false
  end
  return true
end

function s_CSM_C_Compendium_AwardManager:HandleClaimAwardResponse(MsgInfo)
  local Context = self.InFlightRequest
  local AwardID = self:NormalizePositiveInteger(MsgInfo and MsgInfo.award_id)
  if not Context then
    _SP.Logger.Log("s_CSM_C_Compendium_AwardManager:HandleClaimAwardResponse ignored without in-flight request, award_id=%s", tostring(AwardID))
    return
  end
  if Context.RequestType ~= self.AwardRequestType.Single or AwardID ~= Context.AwardID then
    self.InFlightRequest = nil
    self.LoadState = self.AwardLoadState.Failed
    self.LastErrorCode = self.ErrorCode.ResponseMismatch
    self.ParentSubModule:NotifyCompendiumAwardLoadSnapshotChanged(self:GetLoadSnapshot())
    self:NotifyTransientAwardChange({
      Context.CompendiumTypeId
    }, Context.AwardID and {
      Context.AwardID
    } or Context.ClaimableAwardIDs or {})
    return
  end
  self.InFlightRequest = nil
  if 0 ~= tonumber(MsgInfo.result) then
    self.LoadState = self.AwardLoadState.Failed
    self.LastErrorCode = tonumber(MsgInfo.result)
    self.ParentSubModule:NotifyCompendiumAwardLoadSnapshotChanged(self:GetLoadSnapshot())
    self:NotifyTransientAwardChange({
      Context.CompendiumTypeId
    }, {
      Context.AwardID
    })
    return
  end
  local bChanged = not self.ClaimedAwardIDSet[AwardID]
  self.ClaimedAwardIDSet[AwardID] = true
  self.LoadState = self.AwardLoadState.Ready
  self.LastErrorCode = nil
  if bChanged then
    self.DataVersion = self.DataVersion + 1
  end
  self:RefreshAwardStateSignature(Context.CompendiumTypeId)
  self.ParentSubModule:NotifyCompendiumAwardLoadSnapshotChanged(self:GetLoadSnapshot())
  self.ParentSubModule:NotifyCompendiumAwardDataChanged({
    Context.CompendiumTypeId
  }, {
    Context.AwardID
  }, self.DataVersion)
end

function s_CSM_C_Compendium_AwardManager:HandleClaimAllAwardsResponse(MsgInfo)
  local Context = self.InFlightRequest
  if not Context then
    _SP.Logger.Log("s_CSM_C_Compendium_AwardManager:HandleClaimAllAwardsResponse ignored without in-flight request")
    return
  end
  if Context.RequestType ~= self.AwardRequestType.All then
    self.InFlightRequest = nil
    self.LoadState = self.AwardLoadState.Failed
    self.LastErrorCode = self.ErrorCode.ResponseMismatch
    self.ParentSubModule:NotifyCompendiumAwardLoadSnapshotChanged(self:GetLoadSnapshot())
    self:NotifyTransientAwardChange({
      Context.CompendiumTypeId
    }, Context.AwardID and {
      Context.AwardID
    } or Context.ClaimableAwardIDs or {})
    return
  end
  self.InFlightRequest = nil
  if 0 ~= tonumber(MsgInfo and MsgInfo.result) then
    self.LoadState = self.AwardLoadState.Failed
    self.LastErrorCode = tonumber(MsgInfo.result)
    self.ParentSubModule:NotifyCompendiumAwardLoadSnapshotChanged(self:GetLoadSnapshot())
    self:NotifyTransientAwardChange({
      Context.CompendiumTypeId
    }, Context.ClaimableAwardIDs or {})
    return
  end
  local ReturnedGroupIDs = MsgInfo and MsgInfo.award_claimed or {}
  local ReturnedGroupID = type(ReturnedGroupIDs) == "table" and 1 == #ReturnedGroupIDs and self:NormalizePositiveInteger(ReturnedGroupIDs[1]) or nil
  if ReturnedGroupID ~= Context.CompendiumTypeId then
    self.LoadState = self.AwardLoadState.Failed
    self.LastErrorCode = self.ErrorCode.ResponseMismatch
    self.ParentSubModule:NotifyCompendiumAwardLoadSnapshotChanged(self:GetLoadSnapshot())
    self:NotifyTransientAwardChange({
      Context.CompendiumTypeId
    }, Context.ClaimableAwardIDs or {})
    return
  end
  local bChanged = false
  for _, AwardID in ipairs(Context.ClaimableAwardIDs or {}) do
    if not self.ClaimedAwardIDSet[AwardID] then
      self.ClaimedAwardIDSet[AwardID] = true
      bChanged = true
    end
  end
  self.LoadState = self.AwardLoadState.Ready
  self.LastErrorCode = nil
  if bChanged then
    self.DataVersion = self.DataVersion + 1
  end
  self:RefreshAwardStateSignature(Context.CompendiumTypeId)
  self.ParentSubModule:NotifyCompendiumAwardLoadSnapshotChanged(self:GetLoadSnapshot())
  self.ParentSubModule:NotifyCompendiumAwardDataChanged({
    Context.CompendiumTypeId
  }, Context.ClaimableAwardIDs or {}, self.DataVersion)
end

function s_CSM_C_Compendium_AwardManager:OnDisconnected()
  local Context = self.InFlightRequest
  self.InFlightRequest = nil
  if Context then
    self:NotifyTransientAwardChange({
      Context.CompendiumTypeId
    }, Context.AwardID and {
      Context.AwardID
    } or Context.ClaimableAwardIDs or {})
  end
end

function s_CSM_C_Compendium_AwardManager:OnCompendiumEntriesDetailedChanged(EntryChanges)
  local AffectedGroupSet = {}
  for _, EntryChange in ipairs(EntryChanges or {}) do
    if EntryChange.CompendiumTypeId then
      AffectedGroupSet[EntryChange.CompendiumTypeId] = true
    end
  end
  local ChangedGroupIDs = {}
  local ChangedAwardIDs = {}
  local ChangedAwardIDSet = {}
  for CompendiumTypeId in pairs(AffectedGroupSet) do
    local bChanged = self:RefreshAwardStateSignature(CompendiumTypeId)
    if bChanged then
      ChangedGroupIDs[#ChangedGroupIDs + 1] = CompendiumTypeId
      for _, Tier in ipairs(self.AwardGroupTierMap[CompendiumTypeId] or {}) do
        if not ChangedAwardIDSet[Tier.AwardID] then
          ChangedAwardIDSet[Tier.AwardID] = true
          ChangedAwardIDs[#ChangedAwardIDs + 1] = Tier.AwardID
        end
      end
    end
  end
  if 0 == #ChangedGroupIDs then
    return
  end
  self.DataVersion = self.DataVersion + 1
  table.sort(ChangedGroupIDs)
  table.sort(ChangedAwardIDs)
  self.ParentSubModule:NotifyCompendiumAwardDataChanged(ChangedGroupIDs, ChangedAwardIDs, self.DataVersion)
end

function s_CSM_C_Compendium_AwardManager:RefreshAwardStateSignature(CompendiumTypeId)
  local TierList = self.AwardGroupTierMap[CompendiumTypeId] or {}
  local Progress = self:GetGroupProgress(CompendiumTypeId)
  local SignatureParts = {}
  for _, Tier in ipairs(TierList) do
    SignatureParts[#SignatureParts + 1] = string.format("%d=%s", Tier.AwardID, self:GetTierAwardState(Tier, Progress))
  end
  local NewSignature = table.concat(SignatureParts, ";")
  local OldSignature = self.AwardStateSignatureMap[CompendiumTypeId]
  self.AwardStateSignatureMap[CompendiumTypeId] = NewSignature
  return nil ~= OldSignature and OldSignature ~= NewSignature
end

function s_CSM_C_Compendium_AwardManager:RefreshAllAwardStateSignatures()
  local bChanged = false
  for CompendiumTypeId in pairs(self.AwardGroupTierMap) do
    if self:RefreshAwardStateSignature(CompendiumTypeId) then
      bChanged = true
    end
  end
  return bChanged
end

function s_CSM_C_Compendium_AwardManager:NotifyTransientAwardChange(CompendiumTypeIds, AwardIDs)
  self.ParentSubModule:NotifyCompendiumAwardDataChanged(CompendiumTypeIds, AwardIDs, self.DataVersion)
end

function s_CSM_C_Compendium_AwardManager:GetAllConfiguredCompendiumTypeIds()
  local Result = {}
  for CompendiumTypeId in pairs(self.AwardGroupTierMap) do
    Result[#Result + 1] = CompendiumTypeId
  end
  table.sort(Result)
  return Result
end

function s_CSM_C_Compendium_AwardManager:GetAllConfiguredAwardIDs()
  local Result = {}
  for AwardID in pairs(self.AwardIDToTierMap) do
    Result[#Result + 1] = AwardID
  end
  table.sort(Result)
  return Result
end

return s_CSM_C_Compendium_AwardManager
