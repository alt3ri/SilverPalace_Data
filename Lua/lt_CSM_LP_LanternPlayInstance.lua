local lt_CSM_LP_LanternPlayInstance = {}
lt_CSM_LP_LanternPlayInstance.LayerType = {Preparing = 1, Playing = 2}

function lt_CSM_LP_LanternPlayInstance:OnConstruct_Base(PuzzleID, OwnedSystem)
  self.PuzzleID = PuzzleID
  self.OwnedSystem = OwnedSystem
  self.bPuzzleInstanceReady = false
  self.bGameSystemStart = false
  self.CurrentLayer = self.LayerType.Preparing
  self.PuzzleStateChangeHandle = nil
  self.PuzzleModule = self.OwnedSystem.ParentSubModule:GetOtherSubModule("PuzzleModule")
  if nil == self.PuzzleModule then
    _SP.Logger.LogError(string.format("lt_CSM_LP_LanternPlayInstance:OnConstruct_Base, PuzzleModule not found, PuzzleID:%d", self.PuzzleID))
    return
  end
  self.PuzzleInstance = self.PuzzleModule:GetPuzzleInstance(self.PuzzleID)
  if nil == self.PuzzleInstance then
    _SP.Logger.LogError(string.format("lt_CSM_LP_LanternPlayInstance:OnConstruct_Base, PuzzleInstance not found, external system must create it first, PuzzleID:%d", self.PuzzleID))
    return
  end
  if self.PuzzleInstance:IsPuzzleObjectsReady() then
    self:OnPuzzleObjectReady()
  elseif not self.PuzzleInstance.OnPuzzleObjectsReady:IsBinded() then
    self.PuzzleInstance.OnPuzzleObjectsReady:Bind(self, self.OnPuzzleObjectReady)
  end
  _SP.Logger.Log(string.format("lt_CSM_LP_LanternPlayInstance:OnConstruct_Base, PuzzleID:%d", self.PuzzleID))
end

function lt_CSM_LP_LanternPlayInstance:Destroy()
  _SP.Logger.Log(string.format("lt_CSM_LP_LanternPlayInstance:Destroy, PuzzleID:%d", self.PuzzleID))
  if self.PuzzleInstance ~= nil and self.PuzzleInstance.OnPuzzleObjectsReady:IsBinded() then
    self.PuzzleInstance.OnPuzzleObjectsReady:UnBind()
  end
  self.OwnedSystem = nil
  self.PuzzleModule = nil
  self.PuzzleInstance = nil
end

function lt_CSM_LP_LanternPlayInstance:SetGameSystemStart(bStart)
  self.bGameSystemStart = bStart
  if bStart then
    self:TryNotifySystemReady()
  end
end

function lt_CSM_LP_LanternPlayInstance:GetInstancePlaying()
  return self.CurrentLayer == self.LayerType.Playing
end

function lt_CSM_LP_LanternPlayInstance:OnPuzzleObjectReady()
  self.bPuzzleInstanceReady = true
  _SP.Logger.Log(string.format("lt_CSM_LP_LanternPlayInstance:OnPuzzleObjectReady, PuzzleID:%d", self.PuzzleID))
  self:TryNotifySystemReady()
end

function lt_CSM_LP_LanternPlayInstance:TryNotifySystemReady()
  if self.bPuzzleInstanceReady and self.bGameSystemStart then
    self.OwnedSystem:OnInstanceReady(self.PuzzleID)
  end
end

function lt_CSM_LP_LanternPlayInstance:StartPlay()
  _SP.Logger.Log(string.format("lt_CSM_LP_LanternPlayInstance:StartPlay, PuzzleID:%d", self.PuzzleID))
  self.CurrentLayer = self.LayerType.Playing
  self.PuzzleStateChangeHandle = self.PuzzleModule:RegisterPuzzleStateChange(self, self.OnPuzzleStateChange)
  if self.PuzzleModule ~= nil then
    self.PuzzleModule:ActivatePuzzle(self.PuzzleID)
  end
end

function lt_CSM_LP_LanternPlayInstance:OnPuzzleStateChange(PuzzleID, PuzzleState)
  if PuzzleID ~= self.PuzzleID then
    return
  end
  if self.PuzzleModule.SubModuleConfig.PuzzleState.FinishSuccess == PuzzleState then
    self:EndPlay(true)
  elseif self.PuzzleModule.SubModuleConfig.PuzzleState.FinishFailure == PuzzleState then
    self:EndPlay(false)
  end
end

function lt_CSM_LP_LanternPlayInstance:EndPlay(bIsSuccess)
  _SP.Logger.Log(string.format("lt_CSM_LP_LanternPlayInstance:EndPlay, PuzzleID:%d, bIsSuccess:%s", self.PuzzleID, tostring(bIsSuccess)))
  if self.PuzzleStateChangeHandle ~= nil then
    self.PuzzleModule:UnregisterPuzzleStateChange(self.PuzzleStateChangeHandle)
    self.PuzzleStateChangeHandle = nil
  end
  self.OwnedSystem.OnLanternPlayEnd:ExecuteIfBind(bIsSuccess)
  self.OwnedSystem:FinishLanternPlay(bIsSuccess)
end

function lt_CSM_LP_LanternPlayInstance:FinishPlay(bIsSuccess)
  _SP.Logger.Log(string.format("lt_CSM_LP_LanternPlayInstance:FinishPlay, PuzzleID:%d, bIsSuccess:%s", self.PuzzleID, tostring(bIsSuccess)))
  self.PuzzleInstance = nil
end

function lt_CSM_LP_LanternPlayInstance:OnFastTick(DeltaTime)
end

return lt_CSM_LP_LanternPlayInstance
