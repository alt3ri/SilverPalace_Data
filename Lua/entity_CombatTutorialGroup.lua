local entity_CombatTutorialGroup = {
  TutorialGroupID = 0,
  TutorialGroupIndex = 0,
  TutorialStepList = nil,
  TutorialStepCount = 0,
  TutorialStepIndex = 0,
  bIsFinished = false,
  StepDelayRemain = nil
}

function entity_CombatTutorialGroup:InitWithConfig(GroupID, StepList, CombatTutorialSystem)
  self.TutorialGroupID = GroupID
  if nil == CombatTutorialSystem then
    _SP.Logger.LogError("entity_CombatTutorialGroup:InitWithConfig CombatTutorialSystem is nil, GroupID=" .. tostring(GroupID))
    return
  end
  self.CombatTutorialSystem = CombatTutorialSystem
  self.TutorialStepList = StepList or {}
  self.TutorialStepCount = #self.TutorialStepList
  self.TutorialStepIndex = 0
  self.bIsFinished = false
  self.StepDelayRemain = nil
  for Index, Step in ipairs(self.TutorialStepList) do
    Step.TutorialStepIndex = Index
  end
end

function entity_CombatTutorialGroup:GetCurrentStep()
  if self.TutorialStepList == nil or nil == self.TutorialStepIndex then
    return nil
  end
  return self.TutorialStepList[self.TutorialStepIndex]
end

function entity_CombatTutorialGroup:OnStart()
  _SP.Logger.LogFormat("entity_CombatTutorialGroup:OnStart GroupID:%d StepCount:%d", self.TutorialGroupID, self.TutorialStepCount)
  self.bIsFinished = false
  self.StepDelayRemain = nil
  self.TutorialStepIndex = 0
  if 0 == self.TutorialStepCount then
    self:OnEnd()
    return
  end
  self:RunNextStep()
end

function entity_CombatTutorialGroup:RunNextStep()
  while true do
    self.TutorialStepIndex = self.TutorialStepIndex + 1
    local Step = self.TutorialStepList ~= nil and self.TutorialStepList[self.TutorialStepIndex] or nil
    if nil == Step then
      self:OnEnd()
      return
    end
    if not Step:IsSkipped() then
      Step:OnBegin()
      return
    end
    _SP.Logger.LogFormat("entity_CombatTutorialGroup:RunNextStep skipping a step whose TargetTypeParam is 0/empty, GroupID:%d StepID:%d", self.TutorialGroupID, Step.TutorialStepID)
    if Step:IsGroupTerminator() then
      self:OnEnd()
      return
    end
  end
end

function entity_CombatTutorialGroup:OnCombatTargetType(TargetType)
  if self.bIsFinished or self.StepDelayRemain ~= nil then
    return
  end
  local CurrentStep = self:GetCurrentStep()
  if nil == CurrentStep then
    return
  end
  CurrentStep:OnCombatTargetType(TargetType)
  if not CurrentStep:IsStepFinished() then
    return
  end
  CurrentStep:OnEnd()
  local DelayTime = nil ~= self.CombatTutorialSystem and self.CombatTutorialSystem:GetDefaultDelayStepEndTime() or 0
  if DelayTime > 0 then
    self.StepDelayRemain = DelayTime
    return
  end
  self:AdvanceAfterStep(CurrentStep)
end

function entity_CombatTutorialGroup:AdvanceAfterStep(Step)
  if Step:IsGroupTerminator() then
    self:OnEnd()
    return
  end
  self:RunNextStep()
end

function entity_CombatTutorialGroup:OnTick(DeltaTime)
  if self.bIsFinished or self.StepDelayRemain == nil then
    return
  end
  self.StepDelayRemain = self.StepDelayRemain - DeltaTime
  if self.StepDelayRemain > 0 then
    return
  end
  self.StepDelayRemain = nil
  local CurrentStep = self:GetCurrentStep()
  if nil ~= CurrentStep then
    self:AdvanceAfterStep(CurrentStep)
  end
end

function entity_CombatTutorialGroup:OnEnd()
  self.bIsFinished = true
  _SP.Logger.LogFormat("entity_CombatTutorialGroup:OnEnd GroupID:%d", self.TutorialGroupID)
  if self.CombatTutorialSystem ~= nil then
    self.CombatTutorialSystem:OnTutorialGroupEnd(self)
  end
end

function entity_CombatTutorialGroup:IsGroupFinished()
  return self.bIsFinished
end

function entity_CombatTutorialGroup:OnReset()
  for _, Step in ipairs(self.TutorialStepList or {}) do
    Step:OnReset()
  end
  self.TutorialStepIndex = 0
  self.bIsFinished = false
  self.StepDelayRemain = nil
end

return entity_CombatTutorialGroup
