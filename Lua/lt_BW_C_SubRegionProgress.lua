local lt_BW_C_SubRegionProgress = {}

function lt_BW_C_SubRegionProgress:OnConstruct(SubRegionID)
  self.SubRegionID = SubRegionID
  self.SubRegionProgressData = {}
  self.ProgressValue = {}
  self.ProgressPercent = 0
  self.CompletedSequences = 0
  self.TotalSequences = 0
  self.TotalSequencesIds = {}
  self.SafetyValue = 0
end

function lt_BW_C_SubRegionProgress:GetSafetyValue()
  return self.SafetyValue
end

function lt_BW_C_SubRegionProgress:SetSafetyValue(SafetyValue)
  self.SafetyValue = SafetyValue
end

function lt_BW_C_SubRegionProgress:GetProgressPercent()
  return self.ProgressPercent
end

function lt_BW_C_SubRegionProgress:SetProgressPercent(ProgressPercent)
  self.ProgressPercent = ProgressPercent
end

function lt_BW_C_SubRegionProgress:GetProgressValue()
  return self.ProgressValue
end

function lt_BW_C_SubRegionProgress:SetProgressValue(ProgressValue)
  if #ProgressValue <= 0 then
    self.ProgressValue = {}
  else
    self.ProgressValue = ProgressValue
  end
end

function lt_BW_C_SubRegionProgress:SetTotalSequences(TotalSequences)
  self.TotalSequences = TotalSequences
end

function lt_BW_C_SubRegionProgress:SetTotalSequenceIds(TotalSequencesIds, TotalSequences)
  self.TotalSequencesIds = TotalSequencesIds
end

function lt_BW_C_SubRegionProgress:CalculateTotalProgress()
  local completedSequences = 0
  local sequenceCount = 0
  if self.SubRegionProgressData then
    for type, sequences in pairs(self.SubRegionProgressData) do
      local value = 1
      local totalValue = 0
      local regionProgressTypeData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RegionProgressTypeRegistTable, type)
      if regionProgressTypeData then
        value = regionProgressTypeData.Weight
      end
      for _, sequenceData in pairs(sequences) do
        sequenceCount = sequenceCount + 1
        if nil ~= regionProgressTypeData and 1 == regionProgressTypeData.IsTask then
          local param = sequenceData.ParamNum
          if param > 0 then
            totalValue = totalValue + sequenceData.ParamNum * value
          else
          end
        end
      end
      completedSequences = completedSequences + totalValue
    end
  end
  local uninitializedCount = math.max(0, self.TotalSequences - sequenceCount)
  local progressPercent = 0
  if self.TotalSequences > 0 then
    progressPercent = math.min(completedSequences / self.TotalSequences * 100, 100)
    if completedSequences > 0 and progressPercent <= 1 then
      progressPercent = 1
    end
  end
  self.ProgressPercent = progressPercent
  self.CompletedSequences = completedSequences
  return progressPercent, completedSequences
end

function lt_BW_C_SubRegionProgress:IsCompleted()
  return self.ProgressPercent >= 100
end

function lt_BW_C_SubRegionProgress:GetSequenceData(RegionRegistType, SequenceID)
  if not self.SubRegionProgressData[RegionRegistType] then
    return nil
  end
  return self.SubRegionProgressData[RegionRegistType][SequenceID]
end

function lt_BW_C_SubRegionProgress:GetAllSequenceData()
  return self.SubRegionProgressData
end

function lt_BW_C_SubRegionProgress:UpdateSequenceData(Path, RegionRegistType, SequenceID, ParamNum, NeedNum)
  if not self.SubRegionProgressData[RegionRegistType] then
    self.SubRegionProgressData[RegionRegistType] = {}
  end
  if not self.SubRegionProgressData[RegionRegistType][SequenceID] then
    self.SubRegionProgressData[RegionRegistType][SequenceID] = _SP.MakeClass(Path).New(SequenceID, ParamNum, NeedNum, RegionRegistType)
  else
    self.SubRegionProgressData[RegionRegistType][SequenceID]:Update(ParamNum, NeedNum)
  end
end

function lt_BW_C_SubRegionProgress:GetProgressPercent()
  return self.ProgressPercent
end

function lt_BW_C_SubRegionProgress:GetSequenceCompletion()
  return self.CompletedSequences, self.TotalSequences
end

function lt_BW_C_SubRegionProgress:GetSortedSequenceProgress()
  local unsortedProgress = {}
  for regionRegistType, sequences in pairs(self.SubRegionProgressData) do
    local totalValue = 0
    local completedValue = 0
    local ProgressPercent = 0
    for sequenceID, sequenceData in pairs(sequences) do
      local isCompleted = sequenceData:GetIsCompleted()
      if false == isCompleted then
        completedValue = completedValue + sequenceData.ParamNum
        totalValue = totalValue + sequenceData.NeedNum
        local ret = completedValue / totalValue
        ProgressPercent = math.min(ret * 100, 100)
      end
    end
    if completedValue < totalValue then
      unsortedProgress[regionRegistType] = {
        TotalSequences = totalValue,
        CompletedSequences = completedValue,
        ProgressPercent = ProgressPercent
      }
    end
  end
  for type, sequences in pairs(self.TotalSequencesIds) do
    if self.SubRegionProgressData[type] == nil then
      unsortedProgress[type] = {
        TotalSequences = sequences,
        CompletedSequences = 0,
        ProgressPercent = 0
      }
    end
  end
  local sortedKeys = {}
  for regionRegistType in pairs(unsortedProgress) do
    table.insert(sortedKeys, regionRegistType)
  end
  if 0 == #sortedKeys then
    return {}
  end
  table.sort(sortedKeys, function(a, b)
    return unsortedProgress[a].ProgressPercent > unsortedProgress[b].ProgressPercent
  end)
  local sortedResult = {}
  for index, regionRegistType in ipairs(sortedKeys) do
    sortedResult[index] = {
      TotalSequences = unsortedProgress[regionRegistType].TotalSequences,
      CompletedSequences = unsortedProgress[regionRegistType].CompletedSequences,
      ProgressPercent = unsortedProgress[regionRegistType].ProgressPercent,
      RegionRegistType = regionRegistType
    }
  end
  return sortedResult
end

function lt_BW_C_SubRegionProgress:GetProgressSummary()
  local initializedCount = 0
  for _, sequences in pairs(self.SubRegionProgressData) do
    for _ in pairs(sequences) do
      initializedCount = initializedCount + 1
    end
  end
  return {
    SubRegionID = self.SubRegionID,
    ProgressValue = self.ProgressValue,
    ProgressPercent = self.ProgressPercent,
    CompletedSequences = self.CompletedSequences,
    TotalSequences = self.TotalSequences,
    InitializedSequences = initializedCount,
    UninitializedSequences = math.max(0, self.TotalSequences - initializedCount)
  }
end

return lt_BW_C_SubRegionProgress
