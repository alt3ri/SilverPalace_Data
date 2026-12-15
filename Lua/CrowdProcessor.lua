local NodeContentProcessorBase = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/NodeContentProcessors/NodeContentProcessorBase")
local CrowdProcessor = _SP.LuaClass(NodeContentProcessorBase)

function CrowdProcessor:Init(ScenarioPlayer)
  CrowdProcessor.Super.Init(self, ScenarioPlayer)
  self.CrowdGroupID2RuntimeGroupID = {}
  self.bCrowdGroupsPrepared = false
  self.NPCCrowdManager = nil
end

function CrowdProcessor:GetNPCCrowdManager()
  if self.NPCCrowdManager == nil then
    local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
    if nil == GameSystemManager then
      self.ScenarioPlayer:LogDetail("CrowdProcessor:GetNPCCrowdManager GameSystemManager is nil", self.ScenarioPlayer.LogVerbosity.Warning, true)
      return nil
    end
    self.NPCCrowdManager = GameSystemManager:GetGameSystem(UE.UNPCCrowdManager.StaticClass())
    if self.NPCCrowdManager == nil then
      self.ScenarioPlayer:LogDetail("CrowdProcessor:GetNPCCrowdManager NPCCrowdManager is nil", self.ScenarioPlayer.LogVerbosity.Warning, true)
    end
  end
  return self.NPCCrowdManager
end

function CrowdProcessor:PrepareCPPAssets()
  if self.bCrowdGroupsPrepared then
    return
  end
  self.bCrowdGroupsPrepared = true
  local NodeContentTable = self.ScenarioPlayer.NodeContentTable
  if not NodeContentTable then
    self.ScenarioPlayer:LogDetail("CrowdProcessor:PrepareCPPAssets NodeContentTable is nil", self.ScenarioPlayer.LogVerbosity.Warning, true)
    return
  end
  local CrowdGroupIDs = {}
  for _, NodeContent in pairs(NodeContentTable) do
    self:AddCrowdGroupIDsToPrepare(NodeContent and NodeContent.ShowCrowdGroupIDs, CrowdGroupIDs)
    self:AddCrowdGroupIDsToPrepare(NodeContent and NodeContent.HideCrowdGroupIDs, CrowdGroupIDs)
  end
  local PrepareCount = 0
  for _, _ in pairs(CrowdGroupIDs) do
    PrepareCount = PrepareCount + 1
  end
  if PrepareCount <= 0 then
    return
  end
  for CrowdGroupID, _ in pairs(CrowdGroupIDs) do
    self:RequestPersistentCrowdGroup(CrowdGroupID, false)
  end
  self.ScenarioPlayer:LogDetail(string.format("CrowdProcessor:PrepareCPPAssets ScenarioInstanceID=%d, Count=%d", self.ScenarioPlayer.ScenarioInstanceID or -1, PrepareCount))
end

function CrowdProcessor:AddCrowdGroupIDsToPrepare(CrowdGroupIDs, OutCrowdGroupIDs)
  if not CrowdGroupIDs or not OutCrowdGroupIDs then
    return
  end
  for _, CrowdGroupID in ipairs(CrowdGroupIDs) do
    if CrowdGroupID and CrowdGroupID > 0 then
      OutCrowdGroupIDs[CrowdGroupID] = true
    else
      self.ScenarioPlayer:LogDetail(string.format("CrowdProcessor:AddCrowdGroupIDsToPrepare invalid CrowdGroupID=%s", tostring(CrowdGroupID)), self.ScenarioPlayer.LogVerbosity.Warning, true)
    end
  end
end

function CrowdProcessor:RequestPersistentCrowdGroup(CrowdGroupID, bInitialVisible)
  if not CrowdGroupID or CrowdGroupID <= 0 then
    self.ScenarioPlayer:LogDetail(string.format("CrowdProcessor:RequestPersistentCrowdGroup invalid CrowdGroupID=%s", tostring(CrowdGroupID)), self.ScenarioPlayer.LogVerbosity.Warning, true)
    return nil
  end
  if self.CrowdGroupID2RuntimeGroupID and self.CrowdGroupID2RuntimeGroupID[CrowdGroupID] then
    return self.CrowdGroupID2RuntimeGroupID[CrowdGroupID]
  end
  local NPCCrowdManager = self:GetNPCCrowdManager()
  if not NPCCrowdManager then
    return nil
  end
  local ScenarioInstanceID = self.ScenarioPlayer.ScenarioInstanceID or -1
  
  local function OnReady(RuntimeGroupID, bAllSuccess)
    _SP.Logger.LogFormat("CrowdProcessor:RequestPersistentCrowdGroup Ready ScenarioInstanceID=%d, CrowdGroupID=%d, RuntimeGroupID=%s, bAllSuccess=%s", ScenarioInstanceID, CrowdGroupID, tostring(RuntimeGroupID), tostring(bAllSuccess))
  end
  
  local RuntimeGroupID = NPCCrowdManager:RequestPersistentGroup(CrowdGroupID, true == bInitialVisible, OnReady, true, false)
  if nil ~= RuntimeGroupID and RuntimeGroupID > 0 then
    self.CrowdGroupID2RuntimeGroupID[CrowdGroupID] = RuntimeGroupID
    self.ScenarioPlayer:LogDetail(string.format("CrowdProcessor:RequestPersistentCrowdGroup CrowdGroupID=%d, RuntimeGroupID=%d, bInitialVisible=%s, bUseDynamic=true", CrowdGroupID, RuntimeGroupID, tostring(true == bInitialVisible)))
    return RuntimeGroupID
  end
  self.ScenarioPlayer:LogDetail(string.format("CrowdProcessor:RequestPersistentCrowdGroup failed CrowdGroupID=%d, RuntimeGroupID=%s, bUseDynamic=true", CrowdGroupID, tostring(RuntimeGroupID)), self.ScenarioPlayer.LogVerbosity.Warning, true)
  return nil
end

function CrowdProcessor:ProcessNode(nodeId)
  local NodeTable = self.ScenarioPlayer.NodeTable
  local NodeContentTable = self.ScenarioPlayer.NodeContentTable
  if not (nodeId and NodeTable) or not NodeContentTable then
    return
  end
  local NodeData = NodeTable[nodeId]
  if not NodeData then
    self.ScenarioPlayer:LogDetail(string.format("CrowdProcessor:ProcessNode NodeData is nil, nodeId=%s", tostring(nodeId)), self.ScenarioPlayer.LogVerbosity.Warning, true)
    return
  end
  if NodeData.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.ScenarioEnd then
    return
  end
  local NodeContentID = NodeData.NodeContent
  if not NodeContentID then
    return
  end
  local NodeContent = NodeContentTable[NodeContentID]
  if not NodeContent then
    self.ScenarioPlayer:LogDetail(string.format("CrowdProcessor:ProcessNode NodeContent is nil, nodeId=%s, NodeContentID=%s", tostring(nodeId), tostring(NodeContentID)), self.ScenarioPlayer.LogVerbosity.Warning, true)
    return
  end
  self:SetScenarioCrowdGroupsVisible(NodeContent.HideCrowdGroupIDs, false)
  self:SetScenarioCrowdGroupsVisible(NodeContent.ShowCrowdGroupIDs, true)
  self:DeleteScenarioCrowdGroups(NodeContent, nodeId)
end

function CrowdProcessor:SetScenarioCrowdGroupsVisible(CrowdGroupIDs, bVisible)
  if not CrowdGroupIDs then
    return
  end
  for _, CrowdGroupID in ipairs(CrowdGroupIDs) do
    self:SetScenarioCrowdGroupVisible(CrowdGroupID, bVisible)
  end
end

function CrowdProcessor:SetScenarioCrowdGroupVisible(CrowdGroupID, bVisible)
  if not CrowdGroupID or CrowdGroupID <= 0 then
    self.ScenarioPlayer:LogDetail(string.format("CrowdProcessor:SetScenarioCrowdGroupVisible invalid CrowdGroupID=%s, bVisible=%s", tostring(CrowdGroupID), tostring(bVisible)), self.ScenarioPlayer.LogVerbosity.Warning, true)
    return
  end
  local RuntimeGroupID = self.CrowdGroupID2RuntimeGroupID and self.CrowdGroupID2RuntimeGroupID[CrowdGroupID]
  if not RuntimeGroupID or RuntimeGroupID <= 0 then
    self.ScenarioPlayer:LogDetail(string.format("CrowdProcessor:SetScenarioCrowdGroupVisible missing RuntimeGroupID, CrowdGroupID=%d, bVisible=%s, try request persistent group", CrowdGroupID, tostring(bVisible)), self.ScenarioPlayer.LogVerbosity.Warning, true)
    RuntimeGroupID = self:RequestPersistentCrowdGroup(CrowdGroupID, bVisible)
  end
  if not RuntimeGroupID or RuntimeGroupID <= 0 then
    self.ScenarioPlayer:LogDetail(string.format("CrowdProcessor:SetScenarioCrowdGroupVisible failed CrowdGroupID=%d, bVisible=%s", CrowdGroupID, tostring(bVisible)), self.ScenarioPlayer.LogVerbosity.Warning, true)
    return
  end
  local NPCCrowdManager = self:GetNPCCrowdManager()
  if not NPCCrowdManager then
    return
  end
  NPCCrowdManager:SetGroupVisible(RuntimeGroupID, true == bVisible)
  self.ScenarioPlayer:LogDetail(string.format("CrowdProcessor:SetScenarioCrowdGroupVisible CrowdGroupID=%d, RuntimeGroupID=%d, bVisible=%s", CrowdGroupID, RuntimeGroupID, tostring(true == bVisible)))
end

function CrowdProcessor:DeleteScenarioCrowdGroups(NodeContent, nodeId)
  if not NodeContent or not NodeContent.DeleteCrowdGroupIDs then
    return
  end
  local NPCCrowdManager = self:GetNPCCrowdManager()
  if not NPCCrowdManager then
    return
  end
  local DestroyedCrowdGroupIDs = {}
  local NotHeldCrowdGroupIDs = {}
  local InvalidCrowdGroupIDs = {}
  for _, CrowdGroupID in ipairs(NodeContent.DeleteCrowdGroupIDs) do
    if not CrowdGroupID or CrowdGroupID <= 0 then
      table.insert(InvalidCrowdGroupIDs, tostring(CrowdGroupID))
    else
      local RuntimeGroupID = self.CrowdGroupID2RuntimeGroupID and self.CrowdGroupID2RuntimeGroupID[CrowdGroupID]
      if not RuntimeGroupID or RuntimeGroupID <= 0 then
        table.insert(NotHeldCrowdGroupIDs, tostring(CrowdGroupID))
      else
        NPCCrowdManager:DestroyGroup(RuntimeGroupID)
        self.CrowdGroupID2RuntimeGroupID[CrowdGroupID] = nil
        table.insert(DestroyedCrowdGroupIDs, tostring(CrowdGroupID))
      end
    end
  end
  if #DestroyedCrowdGroupIDs <= 0 and #NotHeldCrowdGroupIDs <= 0 and #InvalidCrowdGroupIDs <= 0 then
    return
  end
  local bHasIssue = #NotHeldCrowdGroupIDs > 0 or #InvalidCrowdGroupIDs > 0
  local LogVerbosity = bHasIssue and self.ScenarioPlayer.LogVerbosity.Warning or self.ScenarioPlayer.LogVerbosity.Log
  self.ScenarioPlayer:LogDetail(string.format("CrowdProcessor:DeleteScenarioCrowdGroups nodeId=%s, Destroyed=%d[%s], NotHeld=%d[%s], Invalid=%d[%s]", tostring(nodeId), #DestroyedCrowdGroupIDs, table.concat(DestroyedCrowdGroupIDs, ","), #NotHeldCrowdGroupIDs, table.concat(NotHeldCrowdGroupIDs, ","), #InvalidCrowdGroupIDs, table.concat(InvalidCrowdGroupIDs, ",")), LogVerbosity, bHasIssue)
end

function CrowdProcessor:UnloadAssets()
  if not self.CrowdGroupID2RuntimeGroupID then
    self.bCrowdGroupsPrepared = false
    return
  end
  local bHasPreparedCrowdGroup = false
  for _, RuntimeGroupID in pairs(self.CrowdGroupID2RuntimeGroupID) do
    if RuntimeGroupID and RuntimeGroupID > 0 then
      bHasPreparedCrowdGroup = true
      break
    end
  end
  if not bHasPreparedCrowdGroup then
    self.bCrowdGroupsPrepared = false
    return
  end
  local NPCCrowdManager = self:GetNPCCrowdManager()
  local DestroyCount = 0
  if NPCCrowdManager then
    for CrowdGroupID, RuntimeGroupID in pairs(self.CrowdGroupID2RuntimeGroupID) do
      if RuntimeGroupID and RuntimeGroupID > 0 then
        NPCCrowdManager:DestroyGroup(RuntimeGroupID)
        DestroyCount = DestroyCount + 1
        self.ScenarioPlayer:LogDetail(string.format("CrowdProcessor:UnloadAssets CrowdGroupID=%d, RuntimeGroupID=%d", CrowdGroupID, RuntimeGroupID))
      else
        self.ScenarioPlayer:LogDetail(string.format("CrowdProcessor:UnloadAssets invalid RuntimeGroupID CrowdGroupID=%s, RuntimeGroupID=%s", tostring(CrowdGroupID), tostring(RuntimeGroupID)), self.ScenarioPlayer.LogVerbosity.Warning, true)
      end
    end
  end
  for CrowdGroupID, _ in pairs(self.CrowdGroupID2RuntimeGroupID) do
    self.CrowdGroupID2RuntimeGroupID[CrowdGroupID] = nil
  end
  self.bCrowdGroupsPrepared = false
  self.ScenarioPlayer:LogDetail(string.format("CrowdProcessor:UnloadAssets Count=%d", DestroyCount))
end

return CrowdProcessor
