local lt_CSM_TN_StepTarget_DungeonChestCount = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskNav/StepTarget/lt_CSM_TN_StepTarget_Base")

function lt_CSM_TN_StepTarget_DungeonChestCount:OnConstruct_CallFromBase(StepTargetUIConfig, WaitingList)
  self.WaitingChestTypeMap = {}
  self.ChestInfoList = {}
  self.MapID = 0
  self.bDestroyed = false
  self.CollectionModule = self:GetOtherSubModule("CollectionObjectSystem")
  local ParamList1 = StepTargetUIConfig and StepTargetUIConfig.ParamList1
  local ParamList2 = StepTargetUIConfig and StepTargetUIConfig.ParamList2
  if ParamList1 then
    for _, DungeonInfo_String in ipairs(ParamList1) do
      local SplitArray = _SP.SPUtil.split(DungeonInfo_String, "=")
      if SplitArray and SplitArray[1] and SplitArray[2] then
        local ChestType = tonumber(SplitArray[1])
        local TransID = tonumber(SplitArray[2])
        if ChestType and TransID and self:IsValidCollectionCategory(ChestType) then
          self.ChestInfoList[#self.ChestInfoList + 1] = {ChestType = ChestType, TransID = TransID}
          self.WaitingChestTypeMap[ChestType] = 0
        end
      end
    end
  end
  if ParamList2 then
    local MapID = tonumber(ParamList2[1])
    if MapID then
      self.MapID = MapID
    end
  end
  for _, ChestInfo in ipairs(self.ChestInfoList) do
    local TargetInfo = {
      TransID = ChestInfo.TransID,
      CurProgress = 0,
      MaxProgress = 0,
      bIsFinished = false,
      bHideProgress = true
    }
    ChestInfo.TargetInfo = TargetInfo
    ChestInfo.TargetIndex = self:AddTargetInfo(TargetInfo)
  end
  if 0 == #self.ChestInfoList or not self.CollectionModule then
    return
  end
  self.OnCollectionStatisticsHandle = self.CollectionModule:RegisterOnCollectionStatisticsDelegate(self, self.OnCollectionStatisticsChanged)
  self.OnCollectionStateRefreshHandle = self.CollectionModule:RegisterOnCollectionStateRefreshDelegate(self, self.OnCollectionStateRefresh)
  if WaitingList then
    self.WaitingListHandle_RefreshAllChestInfo = WaitingList:RegisterWaitingList("lt_CSM_TN_StepTarget_DungeonChestCount:OnConstruct_CallFromBase")
  end
  self:RefreshAllChestInfo()
end

function lt_CSM_TN_StepTarget_DungeonChestCount:OnDestruct_CallFromBase()
  self.bDestroyed = true
  if self.CollectionModule then
    if self.OnCollectionStatisticsHandle then
      self.CollectionModule:UnRegisterOnCollectionStatisticsDelegate(self.OnCollectionStatisticsHandle)
      self.OnCollectionStatisticsHandle = nil
    end
    if self.OnCollectionStateRefreshHandle then
      self.CollectionModule:UnRegisterOnCollectionStateRefreshDelegate(self.OnCollectionStateRefreshHandle)
      self.OnCollectionStateRefreshHandle = nil
    end
  end
  if self.WaitingListHandle_RefreshAllChestInfo then
    self.WaitingListHandle_RefreshAllChestInfo:OnWaitingOver()
    self.WaitingListHandle_RefreshAllChestInfo = nil
  end
end

function lt_CSM_TN_StepTarget_DungeonChestCount:OnCollectionStateRefresh()
  if self.bDestroyed then
    return
  end
  self:RefreshAllChestInfo()
end

function lt_CSM_TN_StepTarget_DungeonChestCount:OnCollectionStatisticsChanged(MapID, Categories, TotalCounts, CompletedCounts)
  if self.bDestroyed then
    if self.WaitingListHandle_RefreshAllChestInfo then
      self.WaitingListHandle_RefreshAllChestInfo:OnWaitingOver()
      self.WaitingListHandle_RefreshAllChestInfo = nil
    end
    return
  end
  if MapID ~= self.MapID then
    return
  end
  for Index, Category in ipairs(Categories) do
    if self.WaitingChestTypeMap[Category] then
      for _, ChestInfo in ipairs(self.ChestInfoList) do
        if ChestInfo.ChestType == Category then
          self:ApplyChestStat(ChestInfo, TotalCounts[Index], CompletedCounts[Index])
        end
      end
      _SP.Logger.Log("lt_CSM_TN_StepTarget_DungeonChestCount:OnCollectionStatisticsChanged", MapID, Category, TotalCounts[Index], CompletedCounts[Index])
      self.WaitingChestTypeMap[Category] = 1
    end
  end
  local bIsFinished = true
  for _, value in pairs(self.WaitingChestTypeMap) do
    if 1 ~= value then
      bIsFinished = false
      break
    end
  end
  if bIsFinished and self.WaitingListHandle_RefreshAllChestInfo then
    self.WaitingListHandle_RefreshAllChestInfo:OnWaitingOver()
    self.WaitingListHandle_RefreshAllChestInfo = nil
  end
end

function lt_CSM_TN_StepTarget_DungeonChestCount:RefreshAllChestInfo()
  if self.bDestroyed or not self.CollectionModule then
    return
  end
  local CategoryList = {}
  for _, ChestInfo in ipairs(self.ChestInfoList) do
    CategoryList[#CategoryList + 1] = ChestInfo.ChestType
  end
  self:QueryChestStat(CategoryList)
end

function lt_CSM_TN_StepTarget_DungeonChestCount:IsValidCollectionCategory(ChestType)
  local CategoryConfig = _SP.DataManager.DataEnumTypeConfig.CollectionCategory
  if not CategoryConfig then
    return true
  end
  for _, Category in pairs(CategoryConfig) do
    if Category == ChestType then
      return true
    end
  end
  return false
end

function lt_CSM_TN_StepTarget_DungeonChestCount:QueryChestStat(CategoryList)
  if not self.CollectionModule or self.bDestroyed then
    return
  end
  local MapID = self.MapID
  if not MapID or MapID <= 0 then
    for _, ChestInfo in ipairs(self.ChestInfoList) do
      self:ApplyChestStat(ChestInfo, 0, 0)
    end
    return
  end
  self.CollectionModule:QueryCollectionStatistics(MapID, CategoryList)
end

function lt_CSM_TN_StepTarget_DungeonChestCount:ApplyChestStat(ChestInfo, TotalCount, CompletedCount)
  if self.bDestroyed then
    return
  end
  local TargetInfo = self:GetTargetInfo(ChestInfo.TargetIndex)
  if not TargetInfo then
    return
  end
  TotalCount = TotalCount or 0
  CompletedCount = CompletedCount or 0
  TotalCount = math.max(0, TotalCount)
  CompletedCount = math.max(0, math.min(CompletedCount, TotalCount))
  if TotalCount > 0 then
    TargetInfo.bIsFinished = TotalCount <= CompletedCount
    TargetInfo.bHideProgress = false
    self:SetTargetProgress(ChestInfo.TargetIndex, CompletedCount, TotalCount)
    return
  end
  local bChanged = 0 ~= TargetInfo.CurProgress or 0 ~= TargetInfo.MaxProgress or TargetInfo.bIsFinished ~= false
  TargetInfo.CurProgress = 0
  TargetInfo.MaxProgress = 0
  TargetInfo.bIsFinished = false
  TargetInfo.bHideProgress = true
  if bChanged then
    self.ParentSystem:OnProgressChanged(self.TaskType, self.StepID, ChestInfo.TargetIndex, 0, 0)
  end
end

function lt_CSM_TN_StepTarget_DungeonChestCount:OnTargetInfoListRebuilt_CallFromBase()
  if self.bDestroyed then
    return
  end
  for _, ChestInfo in ipairs(self.ChestInfoList) do
    if ChestInfo.TargetInfo then
      ChestInfo.TargetIndex = self:GetTargetIndexByTargetInfo(ChestInfo.TargetInfo)
    end
  end
end

return lt_CSM_TN_StepTarget_DungeonChestCount
