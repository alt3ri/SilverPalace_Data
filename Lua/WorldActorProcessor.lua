local NodeContentProcessorBase = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/NodeContentProcessors/NodeContentProcessorBase")
local WorldActorProcessor = _SP.LuaClass(NodeContentProcessorBase)

function WorldActorProcessor:Init(ScenarioPlayer)
  WorldActorProcessor.Super.Init(self, ScenarioPlayer)
  ScenarioPlayer.RecyclableTables.DelayWorldActorTimers = true
  ScenarioPlayer.DelayWorldActorTimers = {}
  self.DelayWorldActorTimers = ScenarioPlayer.DelayWorldActorTimers
  self.AllWorldActorActions = {}
  self.NodeContentActionIndices = {}
  self.OriginalWorldActorHidden = {}
end

function WorldActorProcessor:PrepareCPPAssets()
  if not self.ScenarioPlayer.NodeContentTable then
    return
  end
  for NodeContentID, NodeContent in pairs(self.ScenarioPlayer.NodeContentTable) do
    local Indices = {}
    if NodeContent.EnableWorldActorUOLPaths and NodeContent.EnableWorldActorDelayTimes and #NodeContent.EnableWorldActorUOLPaths == #NodeContent.EnableWorldActorDelayTimes then
      local EnableCityHashes = NodeContent.EnableWorldActorCityHashes
      for Index, ActorUOLPath in ipairs(NodeContent.EnableWorldActorUOLPaths) do
        self.AllWorldActorActions[#self.AllWorldActorActions + 1] = {
          ActorUOLPath = ActorUOLPath,
          CityHash = EnableCityHashes and EnableCityHashes[Index] or "",
          DelayTime = NodeContent.EnableWorldActorDelayTimes[Index],
          Status = true
        }
        Indices[#Indices + 1] = #self.AllWorldActorActions
      end
    end
    if NodeContent.DisableWorldActorUOLPaths and NodeContent.DisableWorldActorDelayTimes and #NodeContent.DisableWorldActorUOLPaths == #NodeContent.DisableWorldActorDelayTimes then
      local DisableCityHashes = NodeContent.DisableWorldActorCityHashes
      for Index, ActorUOLPath in ipairs(NodeContent.DisableWorldActorUOLPaths) do
        self.AllWorldActorActions[#self.AllWorldActorActions + 1] = {
          ActorUOLPath = ActorUOLPath,
          CityHash = DisableCityHashes and DisableCityHashes[Index] or "",
          DelayTime = NodeContent.DisableWorldActorDelayTimes[Index],
          Status = false
        }
        Indices[#Indices + 1] = #self.AllWorldActorActions
      end
    end
    if #Indices > 0 then
      self.NodeContentActionIndices[NodeContentID] = Indices
    end
  end
end

function WorldActorProcessor:UnloadAssets()
  self.ScenarioPlayer:LogDetail("WorldActorProcessor:UnloadAssets")
  self:ClearDelayWorldActorTimers()
  self:RestoreAllWorldActors()
end

function WorldActorProcessor:Tick(dt)
  for Timer, _ in pairs(self.DelayWorldActorTimers) do
    Timer:TickEvent(dt)
  end
end

function WorldActorProcessor:FindWorldActor(ActorUOLPath, bFindActorByName, CityHash)
  if not ActorUOLPath or "" == ActorUOLPath then
    return nil
  end
  local World = _SP.GetWorld()
  if not World then
    return nil
  end
  local Manager = self.ScenarioPlayer and self.ScenarioPlayer:GetScenarioPlayerManager()
  local ActorName = string.match(ActorUOLPath, "PersistentLevel%.([^/]+)$")
  local bCanFindByName = bFindActorByName and Manager and ActorName and "" ~= ActorName
  if bCanFindByName and CityHash and "" ~= CityHash then
    local ActorWithCityHash = Manager:GetWorldActor(ActorName .. "_" .. CityHash)
    if ActorWithCityHash then
      return ActorWithCityHash
    end
  end
  local bIsLevelInstanceTempPath = string.find(ActorUOLPath, "payload0=/Temp/", 1, true) ~= nil
  if not bCanFindByName or not bIsLevelInstanceTempPath then
    local UOLExtensions = UE.UUniversalObjectLocatorScriptingExtensions
    local ObjectLocator = UOLExtensions.UniversalObjectLocatorFromString(ActorUOLPath)
    if not UOLExtensions.IsEmpty(ObjectLocator) then
      local ResolvedActor = UOLExtensions.SyncFind(ObjectLocator, World)
      if ResolvedActor then
        return ResolvedActor
      end
    end
  end
  if not bCanFindByName then
    return nil
  end
  if Manager.GetWorldActorByUOLPath then
    local ActorByUOLPath = Manager:GetWorldActorByUOLPath(ActorUOLPath, CityHash or "")
    if ActorByUOLPath then
      return ActorByUOLPath
    end
  end
  if CityHash and "" ~= CityHash then
    return nil
  end
  return Manager:GetWorldActor(ActorName)
end

function WorldActorProcessor:SetWorldActorVisibleStatus(ActorUOLPath, Status, CityHash)
  if not ActorUOLPath or "" == ActorUOLPath then
    return
  end
  self.ScenarioPlayer:LogDetail(string.format("WorldActorProcessor:SetWorldActorVisibleStatus ActorUOLPath = %s, Status = %s, CityHash = %s", tostring(ActorUOLPath), tostring(Status), tostring(CityHash)))
  local WorldActor = self:FindWorldActor(ActorUOLPath, true, CityHash)
  if not WorldActor then
    local Manager = self.ScenarioPlayer and self.ScenarioPlayer:GetScenarioPlayerManager()
    if Manager and Manager.SetWorldActorPendingVisible then
      Manager:SetWorldActorPendingVisible(self.ScenarioPlayer.ScenarioInstanceID, ActorUOLPath, Status, CityHash or "")
    else
      self.ScenarioPlayer:LogDetail("WorldActorProcessor:SetWorldActorPendingVisible not exist (C++ not built?)", self.ScenarioPlayer.LogVerbosity.Warning, true)
    end
    self.ScenarioPlayer:LogDetail(string.format("WorldActorProcessor:WorldActor not found, hand to C++! ActorUOLPath = %s, Status = %s", tostring(ActorUOLPath), tostring(Status)), self.ScenarioPlayer.LogVerbosity.Warning, true)
    return
  end
  self:CacheOriginalHiddenState(ActorUOLPath, WorldActor, CityHash)
  self:SetActorHiddenInGame(WorldActor, not Status)
end

function WorldActorProcessor:SetActorHiddenInGame(WorldActor, Status)
  WorldActor:SetActorHiddenInGame(Status)
end

function WorldActorProcessor:CacheOriginalHiddenState(ActorUOLPath, WorldActor, CityHash)
  if self.OriginalWorldActorHidden[ActorUOLPath] == nil then
    local Manager = self.ScenarioPlayer and self.ScenarioPlayer:GetScenarioPlayerManager()
    local CppOriginalHidden = -1
    if Manager and Manager.GetWorldActorOriginalHidden then
      CppOriginalHidden = Manager:GetWorldActorOriginalHidden(self.ScenarioPlayer.ScenarioInstanceID, WorldActor:GetName())
    end
    local OriginalHidden
    if 0 == CppOriginalHidden or 1 == CppOriginalHidden then
      OriginalHidden = 1 == CppOriginalHidden
    else
      local Hidden = WorldActor.bHidden
      OriginalHidden = true == Hidden or 1 == Hidden
    end
    self.OriginalWorldActorHidden[ActorUOLPath] = {
      Hidden = OriginalHidden,
      CityHash = CityHash or ""
    }
  end
end

function WorldActorProcessor:RestoreAllWorldActors()
  for ActorUOLPath, Cache in pairs(self.OriginalWorldActorHidden) do
    local WorldActor = self:FindWorldActor(ActorUOLPath, true, Cache.CityHash)
    if WorldActor then
      self:SetActorHiddenInGame(WorldActor, Cache.Hidden == true)
    end
    self.OriginalWorldActorHidden[ActorUOLPath] = nil
  end
end

function WorldActorProcessor:ProcessNode(nodeId)
  local NodeTable = self.ScenarioPlayer.NodeTable
  if not NodeTable or not NodeTable[nodeId] then
    return
  end
  local NodeContentID = NodeTable[nodeId].NodeContent
  if not NodeContentID then
    return
  end
  local Indices = self.NodeContentActionIndices and self.NodeContentActionIndices[NodeContentID]
  if not Indices then
    return
  end
  for _, ActionIndex in ipairs(Indices) do
    local Action = self.AllWorldActorActions[ActionIndex]
    local DelayTime = self.ScenarioPlayer:FormatDelayTime(Action.DelayTime)
    if DelayTime > 0 then
      local DelayTimer = _SP.DeclarationUtil.LuaTimerEvent()
      DelayTimer:Bind(self, self.OnDelayWorldActorTimerEnd, DelayTimer, Action)
      DelayTimer:Start(false, DelayTime)
      self.DelayWorldActorTimers[DelayTimer] = true
    else
      self:SetWorldActorVisibleStatus(Action.ActorUOLPath, Action.Status, Action.CityHash)
    end
  end
end

function WorldActorProcessor:OnDelayWorldActorTimerEnd(DelayTimer, Action)
  self.DelayWorldActorTimers[DelayTimer] = nil
  self:SetWorldActorVisibleStatus(Action.ActorUOLPath, Action.Status, Action.CityHash)
end

function WorldActorProcessor:ClearDelayWorldActorTimers()
  for Timer, _ in pairs(self.DelayWorldActorTimers) do
    self.DelayWorldActorTimers[Timer] = nil
  end
end

function WorldActorProcessor:PostCurrentNodeEnd()
  self:ClearDelayWorldActorTimers()
end

return WorldActorProcessor
