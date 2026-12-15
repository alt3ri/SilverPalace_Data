local s_CSM_Barista_BaristaSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_CSM_Barista_BaristaSystem.CommandNames = {
  Idle = "Idle",
  Distribute = "Distribute",
  Extract = "Extract",
  FrothMilk = "FrothMilk",
  SelectBean = "SelectBean"
}
s_CSM_Barista_BaristaSystem.ELoadState = {
  None = 0,
  Loading = 1,
  Loaded = 2,
  Active = 3
}

function s_CSM_Barista_BaristaSystem:OnConstruct(WaitingList)
  self.CurrentPuzzleID = nil
  self.CurrentPuzzleInstance = nil
  self.LoadState = self.ELoadState.None
  self.bStartRequested = false
  self.bInitPhaseLoaded = false
  self.LoadWaitingHandle = nil
  self.IgnorePlotHandles = {}
end

function s_CSM_Barista_BaristaSystem:OnInitialize(WaitingList)
  self.PuzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  if self.PuzzleModule == nil then
    _SP.Logger.LogWarn("s_CSM_Barista_BaristaSystem:OnInitialize, PuzzleModule not found")
  end
  self.CommandHandlers = {
    [self.CommandNames.Idle] = self.OnIdle,
    [self.CommandNames.Distribute] = self.OnDistribute,
    [self.CommandNames.Extract] = self.OnExtract,
    [self.CommandNames.FrothMilk] = self.OnFrothMilk,
    [self.CommandNames.SelectBean] = self.OnSelectBean
  }
  if nil ~= WaitingList then
    self:LoadInstance(WaitingList)
  end
end

function s_CSM_Barista_BaristaSystem:OnClear(WaitingList)
  self:LeaveBarista()
  if self.LoadWaitingHandle and self.LoadWaitingHandle.ToAch then
    self.LoadWaitingHandle:OnWaitingOver()
  end
  self.LoadWaitingHandle = nil
  if nil ~= self.CurrentPuzzleID and nil ~= self.PuzzleModule then
    self.PuzzleModule:DestroyPuzzleInstance(self.CurrentPuzzleID)
  end
  self.CurrentPuzzleID = nil
  self.CurrentPuzzleInstance = nil
  self.LoadState = self.ELoadState.None
  self.bStartRequested = false
  self.bInitPhaseLoaded = false
end

function s_CSM_Barista_BaristaSystem:OnUnInitialize()
end

function s_CSM_Barista_BaristaSystem:LoadInstance(WaitingList)
  if self.CurrentPuzzleInstance ~= nil then
    _SP.Logger.LogWarn(string.format("s_CSM_Barista_BaristaSystem:LoadInstance, already loaded PuzzleID=%d", self.CurrentPuzzleID))
    return
  end
  if nil == self.PuzzleModule then
    _SP.Logger.LogError("s_CSM_Barista_BaristaSystem:LoadInstance, PuzzleModule is nil")
    return
  end
  self.CurrentPuzzleID = self.ParentSubModule.SubModuleConfig.PuzzleID
  self.LoadState = self.ELoadState.Loading
  self.bInitPhaseLoaded = nil ~= WaitingList
  if nil ~= WaitingList then
    self.LoadWaitingHandle = WaitingList:RegisterWaitingList(self.SubSystemName .. "_Load")
  end
  self.PuzzleModule:CreatePuzzleInstance(self.CurrentPuzzleID)
  self.CurrentPuzzleInstance = self.PuzzleModule:GetPuzzleInstance(self.CurrentPuzzleID)
  if self.CurrentPuzzleInstance ~= nil then
    if self.CurrentPuzzleInstance:IsPuzzleObjectsReady() then
      self:OnPuzzleObjectReady()
    elseif not self.CurrentPuzzleInstance.OnPuzzleObjectsReady:IsBinded() then
      self.CurrentPuzzleInstance.OnPuzzleObjectsReady:Bind(self, self.OnPuzzleObjectReady)
    end
    _SP.Logger.Log(string.format("s_CSM_Barista_BaristaSystem:LoadInstance, PuzzleID=%d loading", self.CurrentPuzzleID))
  else
    _SP.Logger.LogError(string.format("s_CSM_Barista_BaristaSystem:LoadInstance, PuzzleID=%d create failed", self.CurrentPuzzleID))
    if self.LoadWaitingHandle and self.LoadWaitingHandle.ToAch then
      self.LoadWaitingHandle:OnWaitingOver()
    end
    self.LoadWaitingHandle = nil
    self.LoadState = self.ELoadState.None
    self.bInitPhaseLoaded = false
  end
end

function s_CSM_Barista_BaristaSystem:OnPuzzleObjectReady()
  _SP.Logger.Log("s_CSM_Barista_BaristaSystem:OnPuzzleObjectReady")
  if self.LoadState == self.ELoadState.Loading then
    self.LoadState = self.ELoadState.Loaded
    if self.LoadWaitingHandle and self.LoadWaitingHandle.ToAch then
      self.LoadWaitingHandle:OnWaitingOver()
    end
    self.LoadWaitingHandle = nil
  end
  if self.bStartRequested then
    self:ActivateBarista()
  end
end

function s_CSM_Barista_BaristaSystem:EnterBarista()
  if self.LoadState == self.ELoadState.Loaded then
    self.bStartRequested = true
    self:ActivateBarista()
    return
  end
  if self.LoadState == self.ELoadState.Loading then
    self.bStartRequested = true
    return
  end
  if self.LoadState == self.ELoadState.None then
    self:LoadInstance()
    self.bStartRequested = true
  end
end

function s_CSM_Barista_BaristaSystem:LeaveBarista()
  if self.CurrentPuzzleID == nil then
    return
  end
  if self.LoadState == self.ELoadState.Active then
    self:DeactivateBarista()
  end
  if self.bInitPhaseLoaded then
    self.LoadState = self.ELoadState.Loaded
    self.bStartRequested = false
  else
    if nil ~= self.PuzzleModule then
      self.PuzzleModule:DestroyPuzzleInstance(self.CurrentPuzzleID)
    end
    self.CurrentPuzzleID = nil
    self.CurrentPuzzleInstance = nil
    self.LoadState = self.ELoadState.None
    self.bStartRequested = false
    self.bInitPhaseLoaded = false
  end
end

function s_CSM_Barista_BaristaSystem:ActivateBarista()
  _SP.Logger.Log(string.format("s_CSM_Barista_BaristaSystem:ActivateBarista, PuzzleID=%d", self.CurrentPuzzleID))
  self.LoadState = self.ELoadState.Active
  self.PuzzleModule:ActivatePuzzle(self.CurrentPuzzleID)
  self:AddIgnoreDitherForPuzzleObjects()
  self:OnIdle()
end

function s_CSM_Barista_BaristaSystem:DeactivateBarista()
  if self.CurrentPuzzleInstance == nil then
    return
  end
  _SP.Logger.Log(string.format("s_CSM_Barista_BaristaSystem:DeactivateBarista, PuzzleID=%d", self.CurrentPuzzleID))
  self:RemoveIgnoreDitherForPuzzleObjects()
  _SP.CameraSystem:DeactiveGameplayCameraMode()
  self.PuzzleModule:FinishPuzzle(self.CurrentPuzzleID, true)
end

function s_CSM_Barista_BaristaSystem:SwitchCamera(CameraEventName)
  if self.CurrentPuzzleInstance == nil then
    _SP.Logger.LogWarn("s_CSM_Barista_BaristaSystem:SwitchCamera, no active instance")
    return
  end
  self.CurrentPuzzleInstance:ExecuteCommonFuncEvent(CameraEventName)
end

function s_CSM_Barista_BaristaSystem:ExecuteStageCommand(CommandName)
  local Handler = self.CommandHandlers[CommandName]
  if nil == Handler then
    _SP.Logger.LogWarn(string.format("s_CSM_Barista_BaristaSystem:ExecuteStageCommand, unknown command: %s", tostring(CommandName)))
    return
  end
  _SP.Logger.Log(string.format("s_CSM_Barista_BaristaSystem:ExecuteStageCommand, executing: %s", CommandName))
  Handler(self)
end

function s_CSM_Barista_BaristaSystem:OnIdle()
  local EventName = "OnIdle"
  _SP.Logger.Log("s_CSM_Barista_BaristaSystem:OnIdle")
  self:SwitchCamera(EventName)
  if self.CurrentPuzzleInstance == nil then
    return
  end
  local PuzzleObject = self.CurrentPuzzleInstance.PuzzleObjects[1]
  if nil == PuzzleObject then
    _SP.Logger.LogWarn(string.format("s_CSM_Barista_BaristaSystem:OnIdle, PuzzleObjectID=%d not found", 1))
    return
  end
  local Handle = PuzzleObject:GetHandle()
  if nil == Handle then
    return
  end
  Handle:SendLogicEvent(EventName)
  self.CurrentPuzzleInstance:ExecuteLogicEventKeyAction(PuzzleObject, EventName)
end

function s_CSM_Barista_BaristaSystem:OnDistribute()
  local EventName = "OnDistribute"
  _SP.Logger.Log("s_CSM_Barista_BaristaSystem:OnDistribute")
  self:SwitchCamera(EventName)
  if self.CurrentPuzzleInstance == nil then
    return
  end
  local PuzzleObject = self.CurrentPuzzleInstance.PuzzleObjects[1]
  if nil == PuzzleObject then
    _SP.Logger.LogWarn(string.format("s_CSM_Barista_BaristaSystem:OnDistribute, PuzzleObjectID=%d not found", 1))
    return
  end
  local Handle = PuzzleObject:GetHandle()
  if nil == Handle then
    return
  end
  Handle:SendLogicEvent(EventName)
  self.CurrentPuzzleInstance:ExecuteLogicEventKeyAction(PuzzleObject, EventName)
end

function s_CSM_Barista_BaristaSystem:OnExtract()
  local EventName = "OnExtract"
  _SP.Logger.Log("s_CSM_Barista_BaristaSystem:OnExtract")
  self:SwitchCamera(EventName)
  if self.CurrentPuzzleInstance == nil then
    return
  end
  local PuzzleObject = self.CurrentPuzzleInstance.PuzzleObjects[1]
  if nil == PuzzleObject then
    _SP.Logger.LogWarn(string.format("s_CSM_Barista_BaristaSystem:OnExtract, PuzzleObjectID=%d not found", 1))
    return
  end
  local Handle = PuzzleObject:GetHandle()
  if nil == Handle then
    return
  end
  Handle:SendLogicEvent(EventName)
  self.CurrentPuzzleInstance:ExecuteLogicEventKeyAction(PuzzleObject, EventName)
end

function s_CSM_Barista_BaristaSystem:OnFrothMilk()
  local EventName = "OnFrothMilk"
  _SP.Logger.Log("s_CSM_Barista_BaristaSystem:OnFrothMilk")
  self:SwitchCamera(EventName)
  if self.CurrentPuzzleInstance == nil then
    return
  end
  local PuzzleObject = self.CurrentPuzzleInstance.PuzzleObjects[1]
  if nil == PuzzleObject then
    _SP.Logger.LogWarn(string.format("s_CSM_Barista_BaristaSystem:OnFrothMilk, PuzzleObjectID=%d not found", 1))
    return
  end
  local Handle = PuzzleObject:GetHandle()
  if nil == Handle then
    return
  end
  Handle:SendLogicEvent(EventName)
  self.CurrentPuzzleInstance:ExecuteLogicEventKeyAction(PuzzleObject, EventName)
end

function s_CSM_Barista_BaristaSystem:OnSelectBean()
  local EventName = "OnSelectBean"
  _SP.Logger.Log("s_CSM_Barista_BaristaSystem:OnSelectBean")
  self:SwitchCamera(EventName)
  if self.CurrentPuzzleInstance == nil then
    return
  end
  local PuzzleObject = self.CurrentPuzzleInstance.PuzzleObjects[1]
  if nil == PuzzleObject then
    _SP.Logger.LogWarn(string.format("s_CSM_Barista_BaristaSystem:OnSelectBean, PuzzleObjectID=%d not found", 1))
    return
  end
  local Handle = PuzzleObject:GetHandle()
  if nil == Handle then
    return
  end
  Handle:SendLogicEvent(EventName)
  self.CurrentPuzzleInstance:ExecuteLogicEventKeyAction(PuzzleObject, EventName)
end

function s_CSM_Barista_BaristaSystem:AddIgnoreDitherForPuzzleObjects()
  if self.CurrentPuzzleInstance == nil then
    return
  end
  local PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == PlotMgr then
    return
  end
  for PuzzleObjectID, PuzzleObject in pairs(self.CurrentPuzzleInstance.PuzzleObjects) do
    local Handle = PuzzleObject:GetHandle()
    if nil ~= Handle then
      local Actor = Handle:GetInteractingObjectActor()
      if Actor and Actor:IsA(UE.AInteractingPlotActor.StaticClass()) then
        local PlotHandle = Actor.PlotActorInstanceID
        PlotMgr:AddIgnoreDitherActorByHandle(PlotHandle)
        table.insert(self.IgnorePlotHandles, PlotHandle)
      end
    end
  end
end

function s_CSM_Barista_BaristaSystem:RemoveIgnoreDitherForPuzzleObjects()
  if 0 == #self.IgnorePlotHandles then
    return
  end
  local PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if PlotMgr then
    for _, PlotHandle in ipairs(self.IgnorePlotHandles) do
      PlotMgr:RemoveIgnoreDitherActorByHandle(PlotHandle)
    end
  end
  self.IgnorePlotHandles = {}
end

return s_CSM_Barista_BaristaSystem
