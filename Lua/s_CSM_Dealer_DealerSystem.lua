local s_CSM_Dealer_DealerSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LogPrefixStr = "[DealerSystem]"
s_CSM_Dealer_DealerSystem.ELoadState = {
  None = 0,
  Loading = 1,
  Loaded = 2,
  Active = 3
}

function s_CSM_Dealer_DealerSystem:OnConstruct(WaitingList)
  self:Log("OnConstruct")
  self.CurrentPuzzleID = nil
  self.CurrentPuzzleInstance = nil
  self.LoadState = self.ELoadState.None
  self.bStartRequested = false
  self.bInitPhaseLoaded = false
  self.LoadWaitingHandle = nil
  self.IgnorePlotHandles = {}
end

function s_CSM_Dealer_DealerSystem:OnInitialize(WaitingList)
  self:Log("OnInitialize")
  self.PuzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  if self.PuzzleModule == nil then
    self:LogWarn("OnInitialize, PuzzleModule not found")
  end
  if nil ~= WaitingList then
    self:LoadInstance(WaitingList)
  end
end

function s_CSM_Dealer_DealerSystem:OnClear(WaitingList)
  self:Log("OnClear")
  self:LeaveDealer()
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

function s_CSM_Dealer_DealerSystem:OnUnInitialize()
  self:Log("OnUnInitialize")
end

function s_CSM_Dealer_DealerSystem:LoadInstance(WaitingList)
  if self.CurrentPuzzleInstance ~= nil then
    self:LogWarn(string.format("LoadInstance, already loaded PuzzleID=%d", self.CurrentPuzzleID))
    return
  end
  if nil == self.PuzzleModule then
    self:LogError("LoadInstance, PuzzleModule is nil")
    return
  end
  local MainModule = self.ParentSubModule.MainModule
  if nil == MainModule or type(MainModule.GetBalatroPlayerID) ~= "function" then
    self:LogError("LoadInstance, GetBalatroPlayerID is unavailable")
    return
  end
  local PlayerID = MainModule:GetBalatroPlayerID()
  local PlayerConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPlayerTable, PlayerID)
  if nil == PlayerConfig then
    self:LogError(string.format("LoadInstance, player config not found, PlayerID=%s", tostring(PlayerID)))
    return
  end
  self.CurrentPuzzleID = tonumber(PlayerConfig.PuzzleID)
  if nil == self.CurrentPuzzleID or self.CurrentPuzzleID <= 0 then
    self:LogError(string.format("LoadInstance, invalid PuzzleID=%s, PlayerID=%s", tostring(PlayerConfig.PuzzleID), tostring(PlayerID)))
    self.CurrentPuzzleID = nil
    return
  end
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
    self:Log(string.format("LoadInstance, PuzzleID=%d loading", self.CurrentPuzzleID))
  else
    self:LogError(string.format("LoadInstance, PuzzleID=%d create failed", self.CurrentPuzzleID))
    if self.LoadWaitingHandle and self.LoadWaitingHandle.ToAch then
      self.LoadWaitingHandle:OnWaitingOver()
    end
    self.LoadWaitingHandle = nil
    self.LoadState = self.ELoadState.None
    self.bInitPhaseLoaded = false
  end
end

function s_CSM_Dealer_DealerSystem:OnPuzzleObjectReady()
  self:Log("OnPuzzleObjectReady")
  if self.LoadState == self.ELoadState.Loading then
    self.LoadState = self.ELoadState.Loaded
    if self.LoadWaitingHandle and self.LoadWaitingHandle.ToAch then
      self.LoadWaitingHandle:OnWaitingOver()
    end
    self.LoadWaitingHandle = nil
  end
  self:SetAnimBodyActionInteractive()
  if self.bStartRequested then
    self:ActivateDealer()
  end
end

function s_CSM_Dealer_DealerSystem:EnterDealer()
  self:Log(string.format("EnterDealer, LoadState=%d", self.LoadState))
  if self.LoadState == self.ELoadState.Loaded then
    self.bStartRequested = true
    self:ActivateDealer()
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

function s_CSM_Dealer_DealerSystem:LeaveDealer()
  self:Log(string.format("LeaveDealer, LoadState=%d, PuzzleID=%s", self.LoadState, tostring(self.CurrentPuzzleID)))
  if self.CurrentPuzzleID == nil then
    return
  end
  if self.LoadState == self.ELoadState.Active then
    self:DeactivateDealer()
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

function s_CSM_Dealer_DealerSystem:ActivateDealer()
  self:Log(string.format("ActivateDealer, PuzzleID=%d", self.CurrentPuzzleID))
  self.LoadState = self.ELoadState.Active
  self.PuzzleModule:ActivatePuzzle(self.CurrentPuzzleID)
  self:AddIgnoreDitherForPuzzleObjects()
  self:ResetCamera()
end

function s_CSM_Dealer_DealerSystem:DeactivateDealer()
  if self.CurrentPuzzleInstance == nil then
    return
  end
  self:Log(string.format("DeactivateDealer, PuzzleID=%d", self.CurrentPuzzleID))
  self:RemoveIgnoreDitherForPuzzleObjects()
  self.PuzzleModule:FinishPuzzle(self.CurrentPuzzleID, true)
end

function s_CSM_Dealer_DealerSystem:ResetCamera()
  if self.CurrentPuzzleInstance == nil then
    self:LogWarn("ResetCamera, no active instance")
    return
  end
  self.CurrentPuzzleInstance:ExecuteCommonFuncEvent(self.SubModuleConfig.InitCameraEventName)
end

function s_CSM_Dealer_DealerSystem:AddIgnoreDitherForPuzzleObjects()
  if self.CurrentPuzzleInstance == nil then
    return
  end
  local PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == PlotMgr then
    self:LogWarn("AddIgnoreDitherForPuzzleObjects, PlotActorManagerSystem not found")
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

function s_CSM_Dealer_DealerSystem:RemoveIgnoreDitherForPuzzleObjects()
  if 0 == #self.IgnorePlotHandles then
    return
  end
  local PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == PlotMgr then
    self:LogWarn("RemoveIgnoreDitherForPuzzleObjects, PlotActorManagerSystem not found")
    return
  end
  for _, PlotHandle in ipairs(self.IgnorePlotHandles) do
    PlotMgr:RemoveIgnoreDitherActorByHandle(PlotHandle)
  end
  self.IgnorePlotHandles = {}
end

function s_CSM_Dealer_DealerSystem:SetAnimBodyActionInteractive()
  if self.CurrentPuzzleInstance == nil then
    return
  end
  local PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == PlotMgr then
    self:LogWarn("SetAnimBodyActionInteractive, PlotActorManagerSystem not found")
    return
  end
  for _, PuzzleObject in pairs(self.CurrentPuzzleInstance.PuzzleObjects) do
    if PuzzleObject and PuzzleObject.ObjectHandle then
      PuzzleObject.ObjectHandle:SetAnimBodyActionInteractive(true)
    end
  end
end

function s_CSM_Dealer_DealerSystem:ExecuteStageCommand(CommandName)
  local EventName = self.SubModuleConfig.CommandEvents[CommandName]
  if nil == EventName then
    self:LogWarn(string.format("ExecuteStageCommand, unknown command: %s", tostring(CommandName)))
    return
  end
  self:Log(string.format("ExecuteStageCommand, executing: %s", CommandName))
  self:ExecuteCommand(EventName)
end

function s_CSM_Dealer_DealerSystem:ExecuteCommand(EventName)
  self:Log(string.format("ExecuteCommand, EventName=%s", tostring(EventName)))
  if self.CurrentPuzzleInstance == nil then
    return
  end
  local PuzzleObjectID = self.SubModuleConfig.PuzzleObjectID
  local PuzzleObject = self.CurrentPuzzleInstance.PuzzleObjects[PuzzleObjectID]
  if nil == PuzzleObject then
    self:LogWarn(string.format("ExecuteCommand, EventName=%s, PuzzleObjectID=%d not found", tostring(EventName), PuzzleObjectID))
    return
  end
  local Handle = PuzzleObject:GetHandle()
  if nil == Handle then
    return
  end
  Handle:SendLogicEvent(EventName)
end

function s_CSM_Dealer_DealerSystem:Log(LogString)
  _SP.Logger.LogWithGFrameNumber(LogPrefixStr .. " " .. LogString)
end

function s_CSM_Dealer_DealerSystem:LogWarn(LogString)
  _SP.Logger.LogWarn(LogPrefixStr .. " " .. LogString)
end

function s_CSM_Dealer_DealerSystem:LogError(LogString)
  _SP.Logger.LogError(LogPrefixStr .. " " .. LogString)
end

return s_CSM_Dealer_DealerSystem
