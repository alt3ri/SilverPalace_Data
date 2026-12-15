local lt_BW_CUI_StepQueue = {}

function lt_BW_CUI_StepQueue:OnConstruct()
  self.StepQueue = {}
  self.CurIndex = 0
  self.LastIndex = self.CurIndex
end

function lt_BW_CUI_StepQueue:PushStepActionList(ActionList)
  self.StepQueue[self.LastIndex] = ActionList
  self.LastIndex = self.LastIndex + 1
end

function lt_BW_CUI_StepQueue:TickStep(DeltaTime)
  local ActionList = self.StepQueue[self.CurIndex]
  if not ActionList then
    return true
  end
  local FinishCount = 0
  for _, Action in ipairs(ActionList) do
    local Alpha = Action:UpdateStep(DeltaTime)
    if Alpha >= 1 then
      FinishCount = FinishCount + 1
    end
  end
  if FinishCount >= #ActionList then
    self.StepQueue[self.CurIndex] = nil
    self.CurIndex = self.CurIndex + 1
    for _, Action in ipairs(ActionList) do
      Action:UnInitialize()
    end
  end
  return self.CurIndex == self.LastIndex
end

function lt_BW_CUI_StepQueue:Clear()
  self.StepQueue = {}
  self.CurIndex = 0
  self.LastIndex = 0
end

function lt_BW_CUI_StepQueue:AbortAll()
  for _, ActionList in pairs(self.StepQueue) do
    if type(ActionList) == "table" then
      for _, Action in ipairs(ActionList) do
        if type(Action) == "table" and type(Action.UnInitialize) == "function" then
          Action:UnInitialize()
        end
      end
    end
  end
  self:Clear()
end

return lt_BW_CUI_StepQueue
