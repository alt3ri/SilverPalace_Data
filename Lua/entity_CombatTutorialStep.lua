local entity_CombatTutorialStep = {
  TutorialStepID = 0,
  TutorialStepIndex = 0,
  TutorialStepConfig = nil,
  TargetType = 0,
  TargetTypeParam = 0,
  bSkipped = false,
  TargetMonsterInstID = nil,
  NextTargetID = nil,
  bResetPlayerPos = false,
  ResetTeamIdx = nil,
  TargetQuestID = nil,
  QuestHeadlineText = nil,
  QuestDescText = nil,
  QuestExtraDescText = nil,
  CurrentProgress = 0,
  bIsFinished = false,
  bRunOnBegin = false
}

local function OptionalInt(Value)
  local NumberValue = tonumber(Value)
  if nil == NumberValue or NumberValue <= 0 then
    return nil
  end
  return NumberValue
end

function entity_CombatTutorialStep:InitWithConfig(StepID, StepCfg, CombatTutorialSystem)
  self.TutorialStepID = StepID
  self.TutorialStepConfig = StepCfg
  if nil == CombatTutorialSystem then
    _SP.Logger.LogError("entity_CombatTutorialStep:InitWithConfig CombatTutorialSystem is nil, StepID=" .. tostring(StepID))
    return
  end
  self.CombatTutorialSystem = CombatTutorialSystem
  self.TargetType = tonumber(StepCfg.TargetType) or 0
  if self.TargetType <= 0 then
    _SP.Logger.LogCfgError("C_CombatSteps", StepID, "TargetType", "entity_CombatTutorialStep:InitWithConfig TargetType is missing or invalid, this step will never be advanced by battle events")
  end
  local TargetTypeParam = tonumber(StepCfg.TargetTypeParam)
  self.TargetTypeParam = nil ~= TargetTypeParam and TargetTypeParam > 0 and TargetTypeParam or 0
  self.bSkipped = self.TargetTypeParam <= 0
  if self.bSkipped then
    _SP.Logger.LogCfgError("C_CombatSteps", StepID, "TargetTypeParam", "entity_CombatTutorialStep:InitWithConfig TargetTypeParam is 0/empty, this step is skipped entirely (the other steps in the group still progress)")
  end
  self.TargetMonsterInstID = OptionalInt(StepCfg.TargetMonsterInstID)
  self.NextTargetID = OptionalInt(StepCfg.NextTargetID)
  self.bResetPlayerPos = nil ~= OptionalInt(StepCfg.ResetPlayerPosInTarget)
  self.ResetTeamIdx = OptionalInt(StepCfg.ResetTeamIdxInTarget)
  self.TargetQuestID = OptionalInt(StepCfg.TargetQuestID)
  self.QuestHeadlineText = OptionalInt(StepCfg.QuestHeadlineText)
  self.QuestDescText = OptionalInt(StepCfg.QuestDescText)
  self.QuestExtraDescText = OptionalInt(StepCfg.QuestExtraDescText)
  self.ControllerQuestExtraDescText = OptionalInt(StepCfg.ControllerQuestExtraDescText)
  self.MobileQuestExtraDescText = OptionalInt(StepCfg.MobileQuestExtraDescText)
  if nil ~= self.TargetQuestID and (nil == self.QuestHeadlineText or nil == self.QuestDescText) then
    _SP.Logger.LogCfgError("C_CombatSteps", StepID, "QuestHeadlineText/QuestDescText", "entity_CombatTutorialStep:InitWithConfig TargetQuestID is set but the guide texts are empty, the combat guide UI is not wired up in this version, log only")
  end
  self.CurrentProgress = 0
  self.bIsFinished = false
  self.bRunOnBegin = false
end

function entity_CombatTutorialStep:OnBegin()
  self.bRunOnBegin = true
  self.CurrentProgress = 0
  self.bIsFinished = false
  _SP.Logger.LogFormat("entity_CombatTutorialStep:OnBegin StepID:%d TargetType:%d TargetTypeParam:%d MonsterInstID:%s", self.TutorialStepID, self.TargetType, self.TargetTypeParam, tostring(self.TargetMonsterInstID))
  self.CombatTutorialSystem:BeginTutorialStep(self)
end

function entity_CombatTutorialStep:OnCombatTargetType(TargetType)
  if self.bSkipped or self.bIsFinished or not self.bRunOnBegin then
    return
  end
  if TargetType ~= self.TargetType then
    return
  end
  self.CurrentProgress = self.CurrentProgress + 1
  _SP.Logger.LogFormat("entity_CombatTutorialStep:OnCombatTargetType StepID:%d TargetType:%d Progress:%d/%d", self.TutorialStepID, TargetType, self.CurrentProgress, self.TargetTypeParam)
  if self.CurrentProgress >= self.TargetTypeParam then
    self.bIsFinished = true
  end
end

function entity_CombatTutorialStep:IsStepFinished()
  return self.bIsFinished
end

function entity_CombatTutorialStep:IsSkipped()
  return self.bSkipped == true
end

function entity_CombatTutorialStep:IsGroupTerminator()
  return self.NextTargetID == nil
end

function entity_CombatTutorialStep:OnEnd()
  self.bRunOnBegin = false
  self.CombatTutorialSystem:OnTutorialStepEnd(self)
end

function entity_CombatTutorialStep:OnReset()
  self.bRunOnBegin = false
  self.bIsFinished = false
  self.CurrentProgress = 0
end

return entity_CombatTutorialStep
