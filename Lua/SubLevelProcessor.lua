local NodeContentProcessorBase = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/NodeContentProcessors/NodeContentProcessorBase")
local SubLevelProcessor = _SP.LuaClass(NodeContentProcessorBase)
SubLevelProcessor.OperationEnum = {
  Visible = 0,
  Hidden = 1,
  Release = 2
}

function SubLevelProcessor:Init(ScenarioPlayer)
  SubLevelProcessor.Super.Init(self, ScenarioPlayer)
  ScenarioPlayer.RecyclableTables.DelaySubLevelTimers = true
  ScenarioPlayer.DelaySubLevelTimers = {}
  self.DelaySubLevelTimers = ScenarioPlayer.DelaySubLevelTimers
  self.AllLevelActions = {}
  self.NodeActionIndices = {}
end

function SubLevelProcessor:PrepareCPPAssets()
  if not self.ScenarioPlayer.NodeContentTable or not self.ScenarioPlayer.NodeTable then
    return
  end
  for NodeID, NodeData in pairs(self.ScenarioPlayer.NodeTable) do
    local NodeContentID = NodeData.NodeContent
    local NodeContent = NodeContentID and self.ScenarioPlayer.NodeContentTable[NodeContentID]
    if NodeContent then
      local NodeOrder = self:GetNodeOrder(NodeID, NodeData) or 0
      local Indices = {}
      if NodeContent.EnableLevelIDs and NodeContent.EnableLevelDelayTimes and #NodeContent.EnableLevelIDs == #NodeContent.EnableLevelDelayTimes then
        for Index, LevelID in ipairs(NodeContent.EnableLevelIDs) do
          self.AllLevelActions[#self.AllLevelActions + 1] = {
            LevelID = LevelID,
            DelayTime = NodeContent.EnableLevelDelayTimes[Index],
            Status = SubLevelProcessor.OperationEnum.Visible,
            NodeOrder = NodeOrder,
            Processed = false
          }
          Indices[#Indices + 1] = #self.AllLevelActions
        end
      end
      if NodeContent.DisableLevelIDs and NodeContent.DisableLevelDelayTimes and #NodeContent.DisableLevelIDs == #NodeContent.DisableLevelDelayTimes then
        for Index, LevelID in ipairs(NodeContent.DisableLevelIDs) do
          self.AllLevelActions[#self.AllLevelActions + 1] = {
            LevelID = LevelID,
            DelayTime = NodeContent.DisableLevelDelayTimes[Index],
            Status = SubLevelProcessor.OperationEnum.Hidden,
            NodeOrder = NodeOrder,
            Processed = false
          }
          Indices[#Indices + 1] = #self.AllLevelActions
        end
      end
      if NodeContent.ReleaseLevelIDs and NodeContent.ReleaseLevelDelayTimes and #NodeContent.ReleaseLevelIDs == #NodeContent.ReleaseLevelDelayTimes then
        for Index, LevelID in ipairs(NodeContent.ReleaseLevelIDs) do
          self.AllLevelActions[#self.AllLevelActions + 1] = {
            LevelID = LevelID,
            DelayTime = NodeContent.ReleaseLevelDelayTimes[Index],
            Status = SubLevelProcessor.OperationEnum.Release,
            NodeOrder = NodeOrder,
            Processed = false
          }
          Indices[#Indices + 1] = #self.AllLevelActions
        end
      end
      if #Indices > 0 then
        self.NodeActionIndices[NodeID] = Indices
      end
    end
  end
end

function SubLevelProcessor:UnloadAssets()
  self.ScenarioPlayer:LogDetail("SubLevelProcessor:UnloadAssets")
  self:ClearDelaySubLevelTimers()
  local PendingList = {}
  if self.AllLevelActions then
    for _, Action in ipairs(self.AllLevelActions) do
      if not Action.Processed then
        PendingList[#PendingList + 1] = Action
      end
    end
  end
  table.sort(PendingList, function(a, b)
    return self:SortPendingActions(a, b)
  end)
  for _, Action in ipairs(PendingList) do
    self:SetSubLevelCurrentStatus(Action.LevelID, Action.Status)
    Action.Processed = true
  end
  local LastActionPerLevel = {}
  if self.AllLevelActions then
    for _, Action in ipairs(self.AllLevelActions) do
      local LevelID = Action.LevelID
      local Existing = LastActionPerLevel[LevelID]
      if not Existing or self:CompareActionOrder(Existing, Action) then
        LastActionPerLevel[LevelID] = Action
      end
    end
  end
  for LevelID, Action in pairs(LastActionPerLevel) do
    local bAlreadyReleased = Action.Status == SubLevelProcessor.OperationEnum.Release and Action.Processed
    if not bAlreadyReleased then
      self:SetSubLevelExitStatus(LevelID, Action.Status)
    end
  end
end

function SubLevelProcessor:Tick(dt)
  for Timer, _ in pairs(self.DelaySubLevelTimers) do
    Timer:TickEvent(dt)
  end
end

function SubLevelProcessor:ProcessNode(nodeId)
  local Indices = self.NodeActionIndices and self.NodeActionIndices[nodeId]
  if not Indices then
    return
  end
  local PlayOrder = self:MarkNodePlayed(nodeId, self.ScenarioPlayer.NodeTable[nodeId])
  for _, ActionIndex in ipairs(Indices) do
    local Action = self.AllLevelActions[ActionIndex]
    Action.PlayOrder = PlayOrder
    local DelayTime = self.ScenarioPlayer:FormatDelayTime(Action.DelayTime)
    if DelayTime > 0 then
      local DelayTimer = _SP.DeclarationUtil.LuaTimerEvent()
      DelayTimer:Bind(self, self.OnDelaySubLevelTimerEnd, DelayTimer, Action)
      DelayTimer:Start(false, DelayTime)
      self.DelaySubLevelTimers[DelayTimer] = true
    else
      self:SetSubLevelCurrentStatus(Action.LevelID, Action.Status)
      Action.Processed = true
    end
  end
end

function SubLevelProcessor:OnDelaySubLevelTimerEnd(DelayTimer, Action)
  self.DelaySubLevelTimers[DelayTimer] = nil
  self:SetSubLevelCurrentStatus(Action.LevelID, Action.Status)
  Action.Processed = true
end

function SubLevelProcessor:SetSubLevelCurrentStatus(LevelID, Status)
  if not LevelID then
    return
  end
  self.ScenarioPlayer:LogDetail(string.format("SubLevelProcessor:SetSubLevelCurrentStatus LevelID = %d, Status = %s", LevelID, tostring(Status)))
  local SubLevelStreamingModule = _SP.ModuleManager:GetSubModule("SubLevelStreaming")
  if SubLevelStreamingModule then
    if Status == SubLevelProcessor.OperationEnum.Visible then
      SubLevelStreamingModule:RequestActiveSubLevel(LevelID)
    elseif Status == SubLevelProcessor.OperationEnum.Hidden then
      SubLevelStreamingModule:RequestDeActiveSubLevel(LevelID)
    elseif Status == SubLevelProcessor.OperationEnum.Release then
      SubLevelStreamingModule:RequestReleaseSubLevel(LevelID)
    end
  else
    self.ScenarioPlayer:LogDetail(string.format("SubLevelProcessor:SetSubLevelCurrentStatus SubLevelStreaming not found,LevelID = %d", LevelID))
  end
end

function SubLevelProcessor:SetSubLevelExitStatus(LevelID, Status)
  if not LevelID then
    return
  end
  self.ScenarioPlayer:LogDetail(string.format("SubLevelProcessor:SetSubLevelExitStatus LevelID = %d, Status = %s", LevelID, tostring(Status)))
  local SubLevelStreamingModule = _SP.ModuleManager:GetSubModule("SubLevelStreaming")
  if SubLevelStreamingModule then
    if Status == SubLevelProcessor.OperationEnum.Visible then
    elseif Status == SubLevelProcessor.OperationEnum.Hidden then
      SubLevelStreamingModule:RequestUnLoadSubLevel(LevelID)
    elseif Status == SubLevelProcessor.OperationEnum.Release then
      SubLevelStreamingModule:RequestReleaseSubLevel(LevelID)
    end
  else
    self.ScenarioPlayer:LogDetail(string.format("SubLevelProcessor:SetSubLevelExitStatus SubLevelStreaming not found,LevelID = %d", LevelID))
  end
end

function SubLevelProcessor:ClearDelaySubLevelTimers()
  for Timer, _ in pairs(self.DelaySubLevelTimers) do
    self.DelaySubLevelTimers[Timer] = nil
  end
end

function SubLevelProcessor:PostCurrentNodeEnd()
  self:ClearDelaySubLevelTimers()
end

return SubLevelProcessor
