local lt_WP_WPG_EndlessStageDataHandle = {}

function lt_WP_WPG_EndlessStageDataHandle:OnConstruct(GroupID, StageDataClassPath)
  self.GroupID = GroupID
  self.StageDataClassPath = StageDataClassPath
  self.WPG_EndlessStageData = {}
  self.WPG_EndlessStage = {}
  self:InitData()
end

function lt_WP_WPG_EndlessStageDataHandle:OnUnInitialize()
  self.WPG_EndlessStageData = nil
end

function lt_WP_WPG_EndlessStageDataHandle:InitData()
  self.WPG_EndlessStage = {}
  local ChallengeEndlessTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPEndlessContent)
  for _, Row in pairs(ChallengeEndlessTable) do
    if Row.GroupID == self.GroupID then
      local Bound = Row.EndlessCountLowerBound
      self.WPG_EndlessStage[#self.WPG_EndlessStage + 1] = Bound
      self.WPG_EndlessStageData[Bound] = _SP.MakeClass(self.StageDataClassPath).New(Row)
    end
  end
  table.sort(self.WPG_EndlessStage, function(a, b)
    return a < b
  end)
  for i = 1, #self.WPG_EndlessStage do
    local Bound = self.WPG_EndlessStage[i]
    if i + 1 <= #self.WPG_EndlessStage then
      self.WPG_EndlessStageData[Bound]:SetRangeRight(self.WPG_EndlessStage[i + 1])
    else
      self.WPG_EndlessStageData[Bound]:SetRangeRight(math.maxinteger)
    end
  end
end

function lt_WP_WPG_EndlessStageDataHandle:GetValueByType(Wave, DataType)
  local Result = 0
  local CurWaveStages = 0
  for i = 1, #self.WPG_EndlessStage do
    local Bound = self.WPG_EndlessStage[i]
    if Wave >= Bound then
      CurWaveStages = CurWaveStages + 1
    end
  end
  for i = 1, CurWaveStages do
    local Bound = self.WPG_EndlessStage[i]
    if self.WPG_EndlessStageData[Bound]:IsInRange(Wave) then
      Result = Result + self.WPG_EndlessStageData[Bound]:Func(Wave, DataType)
    else
      Result = Result + self.WPG_EndlessStageData[Bound]:Max(DataType)
    end
  end
  return Result
end

return lt_WP_WPG_EndlessStageDataHandle
