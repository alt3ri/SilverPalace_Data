local lt_BW_C_SequenceData = {}

function lt_BW_C_SequenceData:OnConstruct(SequenceID, ParamNum, NeedNum, RegionRegistType)
  self.SequenceID = SequenceID
  self.ParamNum = ParamNum or 0
  self.NeedNum = NeedNum or 0
  self.IsCompleted = false
  self.RegionRegistType = RegionRegistType
  self:CalculateProgress()
end

function lt_BW_C_SequenceData:Update(ParamNum, NeedNum)
  self.ParamNum = ParamNum or self.ParamNum
  self.NeedNum = NeedNum or self.NeedNum
  self:CalculateProgress()
end

function lt_BW_C_SequenceData:CalculateProgress()
  if self.ParamNum >= self.NeedNum then
    self.IsCompleted = true
  end
  if self.NeedNum > 0 then
    self.ProgressPercent = math.min(self.ParamNum / self.NeedNum * 100, 100)
  else
    self.ProgressPercent = 100
    self.IsCompleted = true
  end
end

function lt_BW_C_SequenceData:GetProgressPercent()
  return self.ProgressPercent
end

function lt_BW_C_SequenceData:GetIsCompleted()
  return self.IsCompleted
end

function lt_BW_C_SequenceData:GetCompletionRate()
  if self.NeedNum > 0 then
    return math.min(self.ParamNum / self.NeedNum, 1.0)
  end
  return 1.0
end

function lt_BW_C_SequenceData:GetCompletionText()
  return string.format("%d/%d", self.ParamNum, self.NeedNum)
end

function lt_BW_C_SequenceData:GetProgressSummary()
  return {
    SequenceID = self.SequenceID,
    ProgressPercent = self.ProgressPercent,
    IsCompleted = self.IsCompleted,
    ParamNum = self.ParamNum,
    NeedNum = self.NeedNum,
    CompletionRate = self:GetCompletionRate(),
    CompletionText = self:GetCompletionText()
  }
end

return lt_BW_C_SequenceData
