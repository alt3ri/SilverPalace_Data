local entity_GF_StageActionBase = {
  ActionConfig = nil,
  DelayStartTime = 0,
  DelayEndTime = 0,
  ElapsedTime = 0,
  bStarted = false,
  bEnded = nil,
  OnCompleteObj = nil,
  OnCompleteCallback = nil
}

function entity_GF_StageActionBase:OnInit(config, parentSystem)
  self.ActionConfig = config or {}
  self.DelayStartTime = self.ActionConfig.DelayStartTime / 1000 or 0
  self.DelayEndTime = self.ActionConfig.DelayEndTime / 1000 or 0
  self.ElapsedTime = 0
  self.bStarted = false
  self.bEnded = nil
  self.ParentSystem = parentSystem
  if self._DoInit then
    self:_DoInit()
  end
end

function entity_GF_StageActionBase:OnStart()
  if self.DelayStartTime <= 0 then
    self.bStarted = true
    if self._DoStart then
      self:_DoStart()
    end
  end
end

function entity_GF_StageActionBase:OnTick(DeltaTime)
  self.ElapsedTime = self.ElapsedTime + DeltaTime
  if not self.bStarted and self.ElapsedTime >= self.DelayStartTime then
    self.bStarted = true
    if self._DoStart then
      self:_DoStart()
    end
  end
  if self.bStarted and self.bEnded == nil and self._DoTick then
    self:_DoTick(DeltaTime)
  end
  if self.bEnded == false and self.ElapsedTime >= self.DelayEndTime then
    self.bEnded = true
    if self._DoEnd then
      self:_DoEnd()
    end
  end
end

function entity_GF_StageActionBase:OnEnd()
  if self.DelayEndTime <= 0 then
    self.bEnded = true
    if self._DoEnd then
      self:_DoEnd()
    end
    return
  end
  self.bEnded = false
  self.ElapsedTime = 0
end

function entity_GF_StageActionBase:SetOnCompleteCallback(obj, callback)
  self.OnCompleteObj = obj
  self.OnCompleteCallback = callback
end

function entity_GF_StageActionBase:_NotifyComplete()
  if self.OnCompleteCallback ~= nil then
    self.OnCompleteCallback(self.OnCompleteObj, self)
  end
end

return entity_GF_StageActionBase
