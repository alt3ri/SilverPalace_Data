local entity_GF_FightStage = {}

function entity_GF_FightStage:SetOnStageCompleteCallback(obj, callback)
  self.OnStageCompleteObj = obj
  self.OnStageCompleteCallback = callback
end

function entity_GF_FightStage:OnInit(stageConfig, parentSystem)
  self.ActionConfigs = stageConfig.StageActions
  self.Actions = {}
  self.PendingCompleteCount = 0
  self.OnStageCompleteObj = nil
  self.OnStageCompleteCallback = nil
  self.ParentSystem = parentSystem
end

function entity_GF_FightStage:OnStart()
  self.PendingCompleteCount = 0
  for _, action in ipairs(self.Actions) do
    self.PendingCompleteCount = self.PendingCompleteCount + 1
    action:SetOnCompleteCallback(self, self._OnActionComplete)
  end
  if 0 == self.PendingCompleteCount then
    self:_NotifyStageComplete()
    return
  end
  for _, action in ipairs(self.Actions) do
    action:OnStart()
  end
end

function entity_GF_FightStage:OnTick(DeltaTime)
  for _, action in ipairs(self.Actions) do
    action:OnTick(DeltaTime)
  end
end

function entity_GF_FightStage:OnEnd()
  for _, action in ipairs(self.Actions) do
    action:OnEnd()
  end
  self.Actions = {}
  self.PendingCompleteCount = 0
end

function entity_GF_FightStage:_OnActionComplete(action)
  if action.bIsMainAction and self.ActionConfigs.StageEndType == UE.EFightStageEndType.eMainAction then
    self:_NotifyStageComplete()
  else
    self.PendingCompleteCount = self.PendingCompleteCount - 1
    if self.PendingCompleteCount <= 0 then
      self:_NotifyStageComplete()
    end
  end
end

function entity_GF_FightStage:_NotifyStageComplete()
  if self.OnStageCompleteCallback ~= nil then
    self.OnStageCompleteCallback(self.OnStageCompleteObj)
  end
end

return entity_GF_FightStage
