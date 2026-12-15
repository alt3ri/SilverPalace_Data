local PuzzleConfig = require("Module/CommonSubModule/SubModule_Puzzle/SMC_Common_Puzzle")
local PuzzleInstanceClass = require("Module/CommonSubModule/SubModule_Puzzle/PuzzleInstance/lt_Common_Puzzle_Instance")
local PuzzleObjectBase = require("Module/CommonSubModule/SubModule_Puzzle/PuzzleInstance/lt_PuzzleObjectBase")
local LoadingStage = PuzzleConfig.PuzzleLoadingStage
local LoadResult = PuzzleConfig.PuzzleLoadResult
local ConstructState = PuzzleConfig.PuzzleConstructResult
local ObjectPhase = PuzzleObjectBase.PuzzleObjectPhase
local ObjectOperation = PuzzleObjectBase.PuzzleObjectOperation
local s_Common_PuzzleLoadingSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_PuzzleLoadingSystem:OnConstruct()
  self.Nodes = {}
  self.ReadyNodes = {}
  self.ReadyReadIndex = 1
  self.ReadyWriteIndex = 0
  self.bDispatchingNodes = false
  self.bAcceptingRequests = true
  self.LoadingTickHandle = nil
  self.DyingQueue = {}
end

function s_Common_PuzzleLoadingSystem:OnInitialize()
  self.PuzzleManager = self.ParentSubModule.SubSystems.PuzzleManager
  _SP.Logger.Log("s_Common_PuzzleLoadingSystem:OnInitialize")
end

function s_Common_PuzzleLoadingSystem:OnActive()
  self.bAcceptingRequests = true
end

function s_Common_PuzzleLoadingSystem:LoadPuzzle(PuzzleInstance)
  if not self.bAcceptingRequests then
    _SP.Logger.LogError("[PuzzleLoading] request rejected during clear, InstanceUID=%s", tostring(PuzzleInstance.InstanceUID))
    return
  end
  local RegisteredInstance = self.PuzzleManager:GetPuzzleInstanceInternal(PuzzleInstance.InstanceUID)
  if PuzzleInstance.PuzzleState ~= PuzzleConfig.PuzzleStateType.Init or self.Nodes[PuzzleInstance.InstanceUID] ~= nil or RegisteredInstance ~= PuzzleInstance then
    _SP.Logger.LogError("[PuzzleLoading] duplicate or invalid load request, InstanceUID=%s, SerialNumber=%s, State=%s", tostring(PuzzleInstance.InstanceUID), tostring(PuzzleInstance.SerialNumber), tostring(PuzzleInstance.PuzzleState))
    return
  end
  self:CreateNodeInternal(PuzzleInstance, false)
  _SP.Logger.LogFormat("[PuzzleLoading] request accepted, PuzzleID=%s, InstanceUID=%s, SerialNumber=%s", tostring(PuzzleInstance.PuzzleID), tostring(PuzzleInstance.InstanceUID), tostring(PuzzleInstance.SerialNumber))
end

function s_Common_PuzzleLoadingSystem:RequestImmediateLoad(PuzzleInstance)
  local Node = self.Nodes[PuzzleInstance.InstanceUID]
  if nil == Node or nil ~= Node.Result then
    return
  end
  Node.bImmediate = true
  if Node.Stage == LoadingStage.WaitingVisibility then
    self:QueueNodeInternal(Node)
  end
end

function s_Common_PuzzleLoadingSystem:RequestVisibilityWake(PuzzleInstance)
  local Node = self.Nodes[PuzzleInstance.InstanceUID]
  if nil == Node or nil ~= Node.Result then
    return
  end
  if Node.Stage == LoadingStage.WaitingVisibility then
    self:QueueNodeInternal(Node)
  end
end

function s_Common_PuzzleLoadingSystem:CreateNodeInternal(PuzzleInstance, bRebuild)
  _SP.Logger.LogFormat("s_Common_PuzzleLoadingSystem:CreateNodeInternal, PuzzleInstanceID:%d, bRebuild:%s", PuzzleInstance.InstanceUID, tostring(bRebuild))
  local Node = {
    PuzzleInstance = PuzzleInstance,
    InstanceUID = PuzzleInstance.InstanceUID,
    SerialNumber = PuzzleInstance.SerialNumber,
    NextParseCallback = self.OnInitialized,
    Stage = bRebuild and LoadingStage.LoadingObjects or LoadingStage.PreparingAsset,
    PendingCount = 0,
    bQueued = false,
    bImmediate = bRebuild or PuzzleInstance.bRequestedToActivate
  }
  if bRebuild then
    Node.NextParseCallback = self.OnLoadingObjects
  end
  self.Nodes[Node.InstanceUID] = Node
  self:QueueNodeInternal(Node)
  return Node
end

function s_Common_PuzzleLoadingSystem:CreateChildObjectsInternal(ChildInstance)
  local Node = self.Nodes[ChildInstance.InstanceUID]
  if Node.Stage == LoadingStage.WaitingParentCreate then
    Node.Stage = LoadingStage.LoadingObjects
    Node.NextParseCallback = self.OnLoadingObjects
    self:QueueNodeInternal(Node)
  end
end

function s_Common_PuzzleLoadingSystem:RebuildInstanceInternal(PuzzleInstance)
  if self.Nodes[PuzzleInstance.InstanceUID] == nil then
    self:CreateNodeInternal(PuzzleInstance, true)
  else
    self:RequestImmediateLoad(PuzzleInstance)
  end
end

function s_Common_PuzzleLoadingSystem:QueueNodeInternal(Node)
  if nil == Node or Node.bQueued or nil ~= Node.Result then
    return
  end
  Node.bQueued = true
  self.ReadyWriteIndex = self.ReadyWriteIndex + 1
  self.ReadyNodes[self.ReadyWriteIndex] = Node
  self:EnsureLoadingTick()
end

function s_Common_PuzzleLoadingSystem:DispatchQueuedNodesInternal()
  if self.bDispatchingNodes then
    return
  end
  self.bDispatchingNodes = true
  local DispatchBudget = self.ReadyWriteIndex
  while self.ReadyReadIndex <= self.ReadyWriteIndex do
    local Node = self.ReadyNodes[self.ReadyReadIndex]
    self.ReadyNodes[self.ReadyReadIndex] = nil
    self.ReadyReadIndex = self.ReadyReadIndex + 1
    Node.bQueued = false
    if nil == Node.Result then
      if self:IsNodeCurrent(Node) then
        self:DispatchNodeInternal(Node)
      else
        self:CompleteNodeInternal(Node, LoadResult.Cancelled)
      end
    else
      self:DispatchNodeCompletionInternal(Node)
    end
    if DispatchBudget < self.ReadyReadIndex and self.ReadyReadIndex <= self.ReadyWriteIndex then
      DispatchBudget = self.ReadyWriteIndex
    end
  end
  self.ReadyReadIndex = 1
  self.ReadyWriteIndex = 0
  self.bDispatchingNodes = false
end

function s_Common_PuzzleLoadingSystem:IsNodeCurrent(Node)
  local PuzzleInstance = Node.PuzzleInstance
  return Node.Result == nil and self.Nodes[Node.InstanceUID] == Node and not PuzzleInstance.bRealDestroy and PuzzleInstance.SerialNumber == Node.SerialNumber and self.PuzzleManager:GetPuzzleInstanceInternal(Node.InstanceUID) == PuzzleInstance
end

function s_Common_PuzzleLoadingSystem:DispatchNodeInternal(Node)
  local NextParseCallback = Node.NextParseCallback
  if nil == NextParseCallback then
    return
  end
  NextParseCallback(self, Node)
end

function s_Common_PuzzleLoadingSystem:OnInitialized(Node)
  local PuzzleInstance = Node.PuzzleInstance
  if Node.Stage ~= LoadingStage.PreparingAsset then
    Node.NextParseCallback = self.OnLoadingComplete
    self:QueueNodeInternal(Node)
    return
  end
  if Node.AssetResult == nil then
    Node.NextParseCallback = self.OnInitialized
    self:BeginPuzzleAssetLoad(Node)
    return
  end
  if Node.AssetResult ~= LoadResult.Success then
    self:CompleteNodeInternal(Node, LoadResult.Failed)
    return
  end
  local PuzzleAsset = _SP.LoadManager:GetLoadedAsset(Node.AssetLoadID)
  local ConstructResult = PuzzleInstance:FinishPuzzleInstanceConstruct(PuzzleAsset)
  if ConstructResult == ConstructState.Failed then
    self:CompleteNodeInternal(Node, LoadResult.Failed)
    return
  elseif ConstructResult == ConstructState.Skip then
    self:CompleteNodeInternal(Node, LoadResult.Skipped)
    return
  end
  if nil ~= PuzzleInstance.DataReadyDelegate then
    local DataReadyDelegate = PuzzleInstance.DataReadyDelegate
    PuzzleInstance.DataReadyDelegate = nil
    Node.Stage = LoadingStage.WaitingParentCreate
    Node.NextParseCallback = nil
    DataReadyDelegate:ExecuteIfBind(true)
    DataReadyDelegate:UnBind()
    return
  end
  Node.Stage = LoadingStage.WaitingVisibility
  Node.NextParseCallback = self.OnVisibilityComplete
  self:QueueNodeInternal(Node)
end

function s_Common_PuzzleLoadingSystem:OnVisibilityComplete(Node)
  local PuzzleInstance = Node.PuzzleInstance
  if not Node.bImmediate and PuzzleInstance.SpawnType ~= PuzzleConfig.ESpawnType.Always and not self.PuzzleManager:IsPuzzleLocationVisible(PuzzleInstance) then
    Node.NextParseCallback = self.OnVisibilityComplete
    return
  end
  _SP.Logger.LogFormat("[PuzzleLoading] root load released, InstanceUID=%s, Immediate=%s", tostring(Node.InstanceUID), tostring(Node.bImmediate))
  Node.Stage = LoadingStage.LoadingObjects
  Node.NextParseCallback = self.OnLoadingObjects
  self:QueueNodeInternal(Node)
end

function s_Common_PuzzleLoadingSystem:OnLoadingObjects(Node)
  local PuzzleInstance = Node.PuzzleInstance
  Node.Stage = LoadingStage.LoadingObjects
  Node.NextParseCallback = self.OnLoadingComplete
  Node.Expected = {}
  Node.Results = {}
  Node.PendingCount = 0
  for _, PuzzleObject in pairs(PuzzleInstance:GetPuzzleObjects()) do
    if PuzzleObject:GetPhase() == ObjectPhase.Initialized then
      Node.Expected[PuzzleObject] = true
      Node.PendingCount = Node.PendingCount + 1
    end
  end
  if 0 == Node.PendingCount then
    self:QueueNodeInternal(Node)
    return
  end
  for PuzzleObject in pairs(Node.Expected) do
    PuzzleObject:Load(Node, self, self.OnPuzzleObjectLoadCompleted)
  end
end

function s_Common_PuzzleLoadingSystem:OnPuzzleObjectLoadCompleted(PuzzleObject, bSuccess, Node)
  if not (self:IsNodeCurrent(Node) and Node.Expected[PuzzleObject]) or Node.Results[PuzzleObject] then
    return
  end
  Node.Results[PuzzleObject] = true
  if not bSuccess then
    self:CompleteNodeInternal(Node, LoadResult.Failed)
    return
  end
  Node.PendingCount = Node.PendingCount - 1
  if 0 == Node.PendingCount then
    self:QueueNodeInternal(Node)
  end
end

function s_Common_PuzzleLoadingSystem:OnLoadingComplete(Node)
  if Node.PendingCount > 0 then
    return
  end
  Node.Stage = LoadingStage.CreatingRuntime
  Node.NextParseCallback = self.OnLoadedComplete
  self:QueueNodeInternal(Node)
end

function s_Common_PuzzleLoadingSystem:OnLoadedComplete(Node)
  local PuzzleInstance = Node.PuzzleInstance
  if PuzzleInstance.PuzzleHandle == nil and not self.PuzzleManager:RealCreatePuzzleInstanceInternal(PuzzleInstance.InstanceUID, _SP.LoadManager:GetLoadedAsset(Node.AssetLoadID)) then
    self:CompleteNodeInternal(Node, LoadResult.Failed)
    return
  end
  self:ReleaseAssetLoadInternal(Node)
  Node.Stage = LoadingStage.CreatingObjects
  Node.NextParseCallback = self.OnCreatedComplete
  self:QueueNodeInternal(Node)
end

function s_Common_PuzzleLoadingSystem:OnCreatedComplete(Node)
  local PuzzleInstance = Node.PuzzleInstance
  Node.NextParseCallback = self.OnCreatedComplete
  Node.Expected = {}
  Node.Results = {}
  Node.PendingCount = 0
  for _, PuzzleObject in pairs(PuzzleInstance:GetPuzzleObjects()) do
    if PuzzleObject:GetPhase() == ObjectPhase.Loaded then
      Node.Expected[PuzzleObject] = true
      Node.PendingCount = Node.PendingCount + 1
    end
  end
  if 0 == Node.PendingCount then
    self:FinalizeObjectCreateInternal(Node)
    return
  end
  for PuzzleObject in pairs(Node.Expected) do
    PuzzleObject:Create(Node, self, self.OnPuzzleObjectCreateCompleted)
  end
end

function s_Common_PuzzleLoadingSystem:ReleaseAssetLoadInternal(Node)
  local AssetLoadID = Node.AssetLoadID
  Node.AssetLoadID = nil
  if nil ~= AssetLoadID then
    _SP.LoadManager:ReleaseLoadHandle(AssetLoadID)
  end
end

function s_Common_PuzzleLoadingSystem:BeginPuzzleAssetLoad(Node)
  local PuzzleInstance = Node.PuzzleInstance
  local AssetPath = string.format(PuzzleInstanceClass.AssetPath, PuzzleInstance.PuzzleID, PuzzleInstance.PuzzleID)
  local AssetLoadID = _SP.LoadManager:AsyncLoadAsset(AssetPath, self, self.OnContainerLoaded, {Node}, self.ParentSubModule.SubModuleConfig.AssetLoadTag)
  if AssetLoadID <= 0 then
    Node.AssetResult = LoadResult.Failed
    self:QueueNodeInternal(Node)
    _SP.Logger.LogError("[PuzzleLoading] Container load rejected, InstanceUID=%s", tostring(Node.InstanceUID))
    return
  end
  Node.AssetLoadID = AssetLoadID
end

function s_Common_PuzzleLoadingSystem:OnContainerLoaded(LoadID, LoadedObject, Node, Result)
  if Node.Result ~= nil or nil ~= Node.AssetResult or nil ~= Node.AssetLoadID and Node.AssetLoadID ~= LoadID then
    return
  end
  local bSuccess = nil ~= LoadedObject and (nil == Result or Result == _SP.LoadManager.LoadError.Success)
  Node.AssetResult = bSuccess and LoadResult.Success or LoadResult.Failed
  if not bSuccess then
    _SP.Logger.LogError("[PuzzleLoading] Container load failed, InstanceUID=%s, LoadID=%s, Error=%s", tostring(Node.InstanceUID), tostring(LoadID), tostring(Result))
  end
  self:QueueNodeInternal(Node)
end

function s_Common_PuzzleLoadingSystem:OnPuzzleObjectCreateCompleted(PuzzleObject, bSuccess, Node)
  if not (self:IsNodeCurrent(Node) and Node.Expected[PuzzleObject]) or Node.Results[PuzzleObject] then
    return
  end
  Node.Results[PuzzleObject] = true
  if not bSuccess then
    self:CompleteNodeInternal(Node, LoadResult.Failed)
    return
  end
  Node.PendingCount = Node.PendingCount - 1
  if 0 == Node.PendingCount then
    self:FinalizeObjectCreateInternal(Node)
  end
end

function s_Common_PuzzleLoadingSystem:FinalizeObjectCreateInternal(Node)
  local PuzzleInstance = Node.PuzzleInstance
  PuzzleInstance:SetAllPuzzleObjects()
  Node.Stage = LoadingStage.Ready
  if PuzzleInstance:IsPuzzleObjectsReady() then
    self:CompleteNodeInternal(Node, LoadResult.Success)
  end
end

function s_Common_PuzzleLoadingSystem:CancelNodeOperationsInternal(Node)
  local PuzzleInstance = Node.PuzzleInstance
  if PuzzleInstance.PuzzleObjects ~= nil then
    for _, PuzzleObject in pairs(PuzzleInstance:GetPuzzleObjects()) do
      PuzzleObject:Cancel(ObjectOperation.Load)
      PuzzleObject:Cancel(ObjectOperation.Create)
    end
  end
  self:ReleaseAssetLoadInternal(Node)
end

function s_Common_PuzzleLoadingSystem:CompleteNodeInternal(Node, Result)
  if Node.Result == nil then
    Node.Result = Result
  elseif Node.Result == LoadResult.Success and Result ~= LoadResult.Success then
    Node.Result = Result
  end
  if Node.Result ~= LoadResult.Success then
    self:CancelNodeOperationsInternal(Node)
  end
  if Node.Result == LoadResult.Failed then
    Node.PuzzleInstance:NotifyLoadFailed()
  end
  if not Node.bQueued then
    Node.bQueued = true
    self.ReadyWriteIndex = self.ReadyWriteIndex + 1
    self.ReadyNodes[self.ReadyWriteIndex] = Node
    self:EnsureLoadingTick()
  end
end

function s_Common_PuzzleLoadingSystem:RequestDestroy(InstanceUID)
  local Node = self.Nodes[InstanceUID]
  if nil ~= Node then
    self:CompleteNodeInternal(Node, LoadResult.Cancelled)
    self:RequestManagerDestroy(Node)
    return true
  end
  return self.PuzzleManager:DestroyPuzzleInstanceInternal(InstanceUID)
end

function s_Common_PuzzleLoadingSystem:RequestManagerDestroy(Node)
  if nil == Node or Node.bDestroyRequested then
    return
  end
  Node.bDestroyRequested = true
  if self.Nodes[Node.InstanceUID] == Node then
    _SP.Logger.LogFormat("s_Common_PuzzleLoadingSystem:RequestManagerDestroy, InstanceUID:%d", Node.InstanceUID)
    self.Nodes[Node.InstanceUID] = nil
  end
  self.PuzzleManager:DestroyPuzzleInstanceInternal(Node.InstanceUID, Node.SerialNumber)
end

function s_Common_PuzzleLoadingSystem:DispatchNodeCompletionInternal(Node)
  local PuzzleInstance = Node.PuzzleInstance
  local bCurrentInstance = self.PuzzleManager:GetPuzzleInstanceInternal(Node.InstanceUID) == PuzzleInstance and PuzzleInstance.SerialNumber == Node.SerialNumber
  if Node.Result == LoadResult.Success and not bCurrentInstance then
    Node.Result = LoadResult.Cancelled
  end
  if Node.Result ~= LoadResult.Success and bCurrentInstance then
    self:RequestManagerDestroy(Node)
  end
  if self.Nodes[Node.InstanceUID] == Node then
    _SP.Logger.LogFormat("s_Common_PuzzleLoadingSystem:DispatchNodeCompletionInternal, InstanceUID:%d", Node.InstanceUID)
    self.Nodes[Node.InstanceUID] = nil
  end
  if Node.Result == LoadResult.Success then
    PuzzleInstance:SetAllPuzzleObjects()
    bCurrentInstance = self.PuzzleManager:GetPuzzleInstanceInternal(Node.InstanceUID) == PuzzleInstance and PuzzleInstance.SerialNumber == Node.SerialNumber and PuzzleInstance:IsPuzzleObjectsReady()
    if not bCurrentInstance then
      Node.Result = LoadResult.Cancelled
      if self.PuzzleManager:GetPuzzleInstanceInternal(Node.InstanceUID) == PuzzleInstance then
        self:RequestManagerDestroy(Node)
      end
    end
  end
  if Node.Result == LoadResult.Failed then
    _SP.Logger.LogError("[PuzzleLoading] request failed, InstanceUID=%s, SerialNumber=%s", tostring(Node.InstanceUID), tostring(Node.SerialNumber))
  else
    _SP.Logger.LogFormat("[PuzzleLoading] request completed, InstanceUID=%s, SerialNumber=%s, Result=%s", tostring(Node.InstanceUID), tostring(Node.SerialNumber), tostring(Node.Result))
  end
  Node.PuzzleInstance = nil
end

function s_Common_PuzzleLoadingSystem:EnsureLoadingTick()
  if self.LoadingTickHandle == nil then
    self.LoadingTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnLoadingTick)
  end
end

function s_Common_PuzzleLoadingSystem:StopLoadingTick()
  if self.LoadingTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.LoadingTickHandle)
    self.LoadingTickHandle = nil
  end
end

function s_Common_PuzzleLoadingSystem:SetGlobalPause(bIsPause)
  self.bGlobalPaused = bIsPause
end

function s_Common_PuzzleLoadingSystem:OnLoadingTick()
  if self.bGlobalPaused then
    return
  end
  self:DispatchQueuedNodesInternal()
  self:DrainDyingObjects()
  if 0 == self.ReadyWriteIndex and 0 == #self.DyingQueue then
    self:StopLoadingTick()
  end
end

function s_Common_PuzzleLoadingSystem:EnqueueDyingInstance(PuzzleInstance)
  if nil == PuzzleInstance then
    return
  end
  if nil == self.DyingQueue then
    self.DyingQueue = {}
  end
  local CurrentFrame = 0
  if nil ~= _SP.GEnv and nil ~= _SP.GEnv.GameFrameNumber then
    CurrentFrame = _SP.GEnv.GameFrameNumber
  end
  local Entry = {
    Instance = PuzzleInstance,
    InstanceUID = PuzzleInstance.InstanceUID,
    PuzzleID = PuzzleInstance.PuzzleID,
    SerialNumber = PuzzleInstance.SerialNumber,
    QueuedFrame = CurrentFrame,
    ObjectCount = PuzzleInstance:GetPendingUninitializeObjectCount()
  }
  self.DyingQueue[#self.DyingQueue + 1] = Entry
  self:EnsureLoadingTick()
end

function s_Common_PuzzleLoadingSystem:FindDyingEntryByInstanceUID(InstanceUID)
  if self.DyingQueue == nil or nil == InstanceUID then
    return nil
  end
  for i = 1, #self.DyingQueue do
    local Entry = self.DyingQueue[i]
    if nil ~= Entry and Entry.InstanceUID == InstanceUID then
      return Entry
    end
  end
  return nil
end

function s_Common_PuzzleLoadingSystem:DrainDyingObjects()
  local Queue = self.DyingQueue
  if nil == Queue or 0 == #Queue then
    return
  end
  if self.bGlobalPaused then
    return
  end
  local Budget = self.PuzzleManager:GetMaxDestroyInteractingObjectPerFrame()
  if Budget <= 0 then
    self:ForceFlushDyingQueue()
    return
  end
  local Destroyed = 0
  while Budget > Destroyed and #Queue > 0 do
    local Entry = Queue[1]
    if nil == Entry or nil == Entry.Instance then
      table.remove(Queue, 1)
    else
      local CanDestroy = Entry.Instance:GetPendingUninitializeObjectCount()
      if CanDestroy > Budget - Destroyed then
        CanDestroy = Budget - Destroyed
      end
      local bHasMore = false
      for _ = 1, CanDestroy do
        bHasMore = Entry.Instance:UninitializeNextObject()
        Destroyed = Destroyed + 1
      end
      if bHasMore then
        break
      end
      table.remove(Queue, 1)
      self:FinishDyingEntry(Entry)
    end
  end
  if Destroyed > 0 then
  end
end

function s_Common_PuzzleLoadingSystem:FinishDyingEntry(Entry)
  local PuzzleInstance = Entry.Instance
  Entry.Instance = nil
  if nil == PuzzleInstance then
    return
  end
  local CurrentFrame = 0
  if nil ~= _SP.GEnv and nil ~= _SP.GEnv.GameFrameNumber then
    CurrentFrame = _SP.GEnv.GameFrameNumber
  end
  self.PuzzleManager:FinishDyingInstance(PuzzleInstance)
end

function s_Common_PuzzleLoadingSystem:ForceFlushDyingQueue()
  local Queue = self.DyingQueue
  if nil == Queue or 0 == #Queue then
    self.DyingQueue = {}
    return
  end
  local InstanceCount = #Queue
  local ObjectCount = 0
  for i = 1, InstanceCount do
    local Entry = Queue[i]
    Queue[i] = nil
    if nil ~= Entry and nil ~= Entry.Instance then
      ObjectCount = ObjectCount + Entry.Instance:GetPendingUninitializeObjectCount()
      while Entry.Instance:UninitializeNextObject() do
      end
      self:FinishDyingEntry(Entry)
    end
  end
  self.DyingQueue = {}
end

function s_Common_PuzzleLoadingSystem:OnUnInitialize()
  self:ForceFlushDyingQueue()
end

function s_Common_PuzzleLoadingSystem:OnClear()
  self.bAcceptingRequests = false
  for _, Node in pairs(self.Nodes) do
    self:CompleteNodeInternal(Node, LoadResult.Cancelled)
  end
  self.PuzzleManager:DestroyAllPuzzleInstancesInternal()
  if not self.bDispatchingNodes then
    self:DispatchQueuedNodesInternal()
  end
  self:StopLoadingTick()
end

return s_Common_PuzzleLoadingSystem
