local ScenarioPlayerBase = require("Module.CommonSubModule.SubModule_Scenario.ModuleSystem.ScenarioPlayer.ScenarioPlayerBase")
local QTEType = _SP.DataManager.DataEnumTypeConfig.BScenarioQTEType
local AScenarioPlayer = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/ScenarioPlayerBase")
local ScenarioA2DUILayout = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Utility/ScenarioA2DUILayout")
local DefaultQTELoopCount = 1000
local QTEStateDebugMaxLines = 18
local QTEStateDebugDuration = 20.0
local ScenarioEndNodeID = 1000

function AScenarioPlayer:_PrintQTEStateToScreen(Text)
end

function AScenarioPlayer:_CreateNodeData(Node)
  local paramTab = self:GetParamTable()
  paramTab.TriggerTime = (Node.TriggerTime or 0.0) * 1000.0
  paramTab.Node = Node
  return paramTab
end

function AScenarioPlayer:OnConstruct(PlayerParams)
  AScenarioPlayer.Super.OnConstruct(self, PlayerParams)
  self.bEnablePrepareProtect = true
  self.FinishedQTEType = nil
  self.QTERemainProtectTime = nil
  self.QTEStateChangedTime = nil
  self.QTEProtectTimeCallBack = nil
  self:ResetQTEInfo()
end

function AScenarioPlayer:OnInitialize()
  AScenarioPlayer.Super.OnInitialize(self)
  self.bVideoEventCheckEnable = false
  self.bVideoSeeking = false
  self.LastTimeMs = -0.1
  self.EventNodes = self:GetParamTable()
  self:AddWaitRecycleParamTableName("EventNodes")
  self.SkipNodes = self:GetParamTable()
  self:AddWaitRecycleParamTableName("SkipNodes")
  self.QTEStartEnd = self:GetParamTable()
  self:AddWaitRecycleParamTableName("QTEStartEnd")
  self.VideoDuration = 0.0
  local QTEStarts = self:GetParamTable()
  local QTEEnds = self:GetParamTable()
  for _, Node in pairs(self.NodeTable) do
    if Node.NodeDriveType == _SP.DataManager.DataEnumTypeConfig.NodeDriveType.Event then
      table.insert(self.EventNodes, self:_CreateNodeData(Node))
    end
    if 1 == Node.IsJumpNode then
      table.insert(self.SkipNodes, self:_CreateNodeData(Node))
    end
    if Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.QTEStart then
      table.insert(QTEStarts, Node)
    elseif Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.QTEEnd then
      table.insert(QTEEnds, Node)
    end
  end
  if next(QTEStarts) then
    if #QTEStarts ~= #QTEEnds then
      self:LogDetail("AScenarioPlayer:OnInitialize QTEStarts != QTEEnds", self.LogVerbosity.Error, true)
    else
      table.sort(QTEStarts, function(Node1, Node2)
        return (Node1.TriggerTime or 0) < (Node2.TriggerTime or 0)
      end)
      table.sort(QTEEnds, function(Node1, Node2)
        return (Node1.TriggerTime or 0) < (Node2.TriggerTime or 0)
      end)
      for i = 1, #QTEStarts do
        local paramTab = self:GetParamTable()
        paramTab.StartNodeID = QTEStarts[i].ID
        paramTab.StartNode = QTEStarts[i]
        paramTab.EndNode = QTEEnds[i]
        paramTab.StartTime = self:_AdjustNodeTime(QTEStarts[i])
        paramTab.EndTime = self:_AdjustNodeTime(QTEEnds[i])
        paramTab.LoopCount = QTEStarts[i].QTELoopCount or DefaultQTELoopCount
        paramTab.QTEType = QTEStarts[i].QTEType or QTEType.Loop
        paramTab.QTEPlayRate = QTEStarts[i].QTEPlayRate or 1
        paramTab.bJumpToQTEEnd = QTEStarts[i].bJumpToQTEEnd
        self.QTEStartEnd[QTEStarts[i].ID] = paramTab
      end
    end
  end
  self:RecycleParamTable(QTEStarts)
  self:RecycleParamTable(QTEEnds)
end

function AScenarioPlayer:_HandleVideoEvent(CheckTimeMs)
  if CheckTimeMs < self.LastTimeMs then
    if self.CurrentQTEType and self.CurrentQTEStartTime and self.CurrentQTEEndTime and self.CurrentQTEType == QTEType.Loop then
      self:_HandleVideoEventInternal(self.LastTimeMs, self.CurrentQTEEndTime)
      self:_HandleVideoEventInternal(self.CurrentQTEStartTime, CheckTimeMs)
    end
  else
    self:_HandleVideoEventInternal(self.LastTimeMs, CheckTimeMs)
  end
  if self.PrepareLastTimeMs and CheckTimeMs > self.PrepareLastTimeMs then
    self.LastTimeMs = self.PrepareLastTimeMs
    self.PrepareLastTimeMs = nil
  else
    self.LastTimeMs = CheckTimeMs
  end
end

function AScenarioPlayer:_HandleVideoEventInternal(time1, time2)
  local TriggerNodes = self:GetEventNodesInTimeRange(time1, time2)
  if TriggerNodes and #TriggerNodes > 0 then
    for _, NodeData in ipairs(TriggerNodes) do
      self:_ExecuteNode(NodeData)
    end
  end
  self:RecycleParamTable(TriggerNodes)
end

function AScenarioPlayer:PrepareNextJumpNodeTarget(NodeID)
  if self.CurrentQTEType or self.bWaitQTE then
    return
  end
  local CurrentNode = NodeID and self.NodeTable and self.NodeTable[NodeID]
  if not CurrentNode then
    self.PreparedNextJumpTargetNodeID = nil
    return
  end
  if CurrentNode.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.QTEEnd then
    return
  end
  local NextJumpNodeID = self:FindNextContentJumpNode(NodeID)
  if not NextJumpNodeID or NextJumpNodeID < 0 then
    self.PreparedNextJumpTargetNodeID = nil
    return
  end
  local JumpNode = self.NodeTable[NextJumpNodeID]
  if not JumpNode or JumpNode.NodeContentType ~= _SP.DataManager.DataEnumTypeConfig.NodeContentType.Jump then
    self.PreparedNextJumpTargetNodeID = nil
    return
  end
  local TargetNodeID = JumpNode and JumpNode.NextNodes and JumpNode.NextNodes[1]
  local TargetTime = self:GetNodeVideoTime(TargetNodeID)
  if not TargetTime then
    self.PreparedNextJumpTargetNodeID = nil
    return
  end
  if self.PreparedNextJumpTargetNodeID == TargetNodeID then
    return
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  local RequestID = ScenarioPlayerManager:PrepareSeekTarget(self.ScenarioInstanceID, TargetTime)
  if RequestID and RequestID > 0 then
    self:LogDetail(string.format("AScenarioPlayer:PrepareNextJumpNodeTarget InstanceID: %d NodeID: %d JumpNodeID: %d TargetNodeID: %d TargetTime: %f RequestID: %d", self.ScenarioInstanceID, NodeID, NextJumpNodeID, TargetNodeID, TargetTime, RequestID))
    self.PreparedNextJumpTargetNodeID = TargetNodeID
  end
end

function AScenarioPlayer:FindNextContentJumpNode(NodeID)
  local CurrentNode = self.NodeTable and self.NodeTable[NodeID]
  if not CurrentNode then
    return -1
  end
  local CurrentTriggerTime = tonumber(CurrentNode.TriggerTime) or 0.0
  local NodeContentType = _SP.DataManager.DataEnumTypeConfig.NodeContentType
  local JumpNodeType = NodeContentType.Jump
  local QTEStartNodeType = NodeContentType.QTEStart
  local QTEEndNodeType = NodeContentType.QTEEnd
  local NextNodeID = -1
  local NextNodeTriggerTime
  local bNextNodeIsQTE = false
  for SearchNodeID, SearchNode in pairs(self.NodeTable or {}) do
    local TriggerTime = tonumber(SearchNode and SearchNode.TriggerTime)
    if SearchNode and TriggerTime and CurrentTriggerTime < TriggerTime then
      local bIsJumpNode = SearchNode.NodeContentType == JumpNodeType
      local bIsQTENode = SearchNode.NodeContentType == QTEStartNodeType or SearchNode.NodeContentType == QTEEndNodeType
      if (bIsJumpNode or bIsQTENode) and (nil == NextNodeTriggerTime or NextNodeTriggerTime > TriggerTime or TriggerTime == NextNodeTriggerTime and SearchNodeID < NextNodeID) then
        NextNodeID = SearchNodeID
        NextNodeTriggerTime = TriggerTime
        bNextNodeIsQTE = bIsQTENode
      end
    end
  end
  if bNextNodeIsQTE then
    return -1
  end
  return NextNodeID
end

function AScenarioPlayer:PlayNode(NodeID)
  AScenarioPlayer.Super.PlayNode(self, NodeID)
  local Node = self.NodeTable[NodeID]
  local NodeContentType = _SP.DataManager.DataEnumTypeConfig.NodeContentType
  if Node and (Node.NodeContentType == NodeContentType.QTEStart or Node.NodeContentType == NodeContentType.QTEEnd) then
    self:PlayAudio(self.NodeContentTable[Node.NodeContent])
  end
  self:PrepareNextJumpNodeTarget(NodeID)
end

function AScenarioPlayer:_ExecuteNode(NodeData)
  local NodeContentType = _SP.DataManager.DataEnumTypeConfig.NodeContentType
  if self.JumpToEventTime and NodeData.TriggerTime >= self.JumpToEventTime then
    self.JumpToEventTime = nil
  end
  if not self:IsPlaying() then
    return
  end
  local Node = NodeData.Node
  if Node.NodeDriveType ~= _SP.DataManager.DataEnumTypeConfig.NodeDriveType.Event then
    self:LogDetail(string.format("AScenarioPlayer:ExecuteNode InstanceID: %d not Event Node: %d", self.ScenarioInstanceID, Node.ID), ScenarioPlayerBase.LogVerbosity.Warning)
    return
  end
  self:LogDetail(string.format("AScenarioPlayer:ExecuteNode InstanceID: %d NodeID: %d trigger time: %f", self.ScenarioInstanceID, Node.ID, NodeData.TriggerTime))
  self:_PrintQTEStateToScreen(string.format("[\230\137\167\232\161\140\232\138\130\231\130\185] Instance=%s NodeID=%s ContentType=%s Trigger=%.1fms Video=%.1fms QTEType=%s", tostring(self.ScenarioInstanceID), tostring(Node.ID), tostring(Node.NodeContentType), NodeData.TriggerTime or -1, self:GetVideoCurrentTime(), tostring(self.CurrentQTEType)))
  if Node.NodeContentType == NodeContentType.QTEStart then
    if not self.CurrentQTEType and not self.FinishedQTEType and not self.JumpToEventTime then
      self:StartQTE(Node)
    else
      return
    end
  elseif Node.NodeContentType == NodeContentType.QTEEnd then
    self.QTERemainProtectTime = nil
    self.QTEStateChangedTime = nil
    self.QTEProtectTimeCallBack = nil
    if not self.FinishedQTEType then
      if self.CurrentQTEType == QTEType.Slow then
        if self.bWaitQTE then
          if self.CurrentQTESelectedNodeID and self.CurrentQTESelectedNodeID == self.CurrentQTETimeOutNodeID then
            self.CurrentQTESelectedNodeID = nil
          end
          if self.CurrentQTESelectedNodeID then
            local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
            if ScenarioUISys then
              ScenarioUISys.APlayerWaitPrefetch = true
            end
            self.PreQTESelectedNodeID = self.CurrentQTESelectedNodeID
            self.PrePendingQTEPrefetchRequestID = self.PendingQTEPrefetchRequestID
            self.CurrentQTESelectedNodeID = self.CurrentQTETimeOutNodeID
            self:LogDetail("AScenarioPlayer:_ExecuteNode: Slow QTEEnd Prefetch TimeOut CurrentQTESelectedNodeID = " .. tostring(self.CurrentQTETimeOutNodeID))
          else
            self.CurrentQTESelectedNodeID = self.CurrentQTETimeOutNodeID
            self:LogDetail("AScenarioPlayer:_ExecuteNode: Slow QTEEnd not Select TimeOut CurrentQTESelectedNodeID = " .. tostring(self.CurrentQTETimeOutNodeID))
          end
        end
        self.PendingQTEPrefetchRequestID = nil
        self.FinishedQTEType = self.CurrentQTEType
        self:SetRate(1)
        self:ResetQTEInfo()
      elseif self.CurrentQTEType == QTEType.Loop then
        return
      end
    end
  end
  local bSkipPlayNode = self.JumpToEventTime and (Node.NodeContentType == NodeContentType.QTEStart or Node.NodeContentType == NodeContentType.QTEEnd or Node.NodeContentType == NodeContentType.Jump)
  if not bSkipPlayNode then
    self:PlayNode(Node.ID)
  end
  if Node.NodeContentType == NodeContentType.QTEEnd then
    if self.FinishedQTEType then
      if self.bSkipQTEEndJumpOnce then
        self.bSkipQTEEndJumpOnce = false
        self.CurrentQTESelectedNodeID = nil
      else
        self:JumpToConnectedNode(Node, true)
      end
    end
    self.FinishedQTEType = nil
  elseif Node.NodeContentType == NodeContentType.Jump and not self.JumpToEventTime then
    self:JumpToConnectedNode(Node, false)
  end
end

function AScenarioPlayer:Is2DFitEnabled()
  local Config = self.InstanceConfigTable and self.InstanceConfigTable[1]
  if self.ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.A or not Config then
    return false
  end
  return Config.b2DFit == true
end

function AScenarioPlayer:GetScenarioUILayout()
  if not self:Is2DFitEnabled() or self.bPreExitFinish then
    return nil
  end
  if not self.ScenarioUILayout then
    self.ScenarioUILayout = ScenarioA2DUILayout.New(self)
  end
  return self.ScenarioUILayout
end

function AScenarioPlayer:Tick(RawDeltaTime, DeltaTime)
  AScenarioPlayer.Super.Tick(self, RawDeltaTime, DeltaTime)
  if self.bWaitStopExitForNoVideo then
    self.bWaitStopExitForNoVideo = false
    self:_StopVideoEventTimer()
    self:StopExit()
    return
  end
  if self.ScenarioUILayout then
    self.ScenarioUILayout:Tick()
  end
  if self.bVideoEventCheckEnable then
    if self.VideoDuration > 0 then
      if not self.bPlayerPaused and not self.bVideoSeeking then
        self:_HandleVideoEvent(self:GetVideoCurrentTime())
      end
    else
      self:_StopVideoEventTimer()
      self:StopExit()
    end
  end
  if not self.bPlayerPaused and self.CurrentShowLines then
    for id, timeData in pairs(self.CurrentShowLines) do
      local newRemainTime = timeData.Time - RawDeltaTime
      if newRemainTime <= 0 then
        if not self.CurrentShowLinesToRemove then
          self.CurrentShowLinesToRemove = {}
        end
        self.CurrentShowLinesToRemove[#self.CurrentShowLinesToRemove + 1] = id
        local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
        if ScenarioUISys then
          ScenarioUISys:HideCurrentLine(id)
        end
      else
        self.CurrentShowLines[id].Time = newRemainTime
      end
    end
    if self.CurrentShowLinesToRemove and #self.CurrentShowLinesToRemove > 0 then
      local count = #self.CurrentShowLinesToRemove
      for i = 1, count do
        local index = count + 1 - i
        local id = self.CurrentShowLinesToRemove[index]
        self.CurrentShowLines[id] = nil
        self.CurrentShowLinesToRemove[index] = nil
      end
    end
  end
  if not self.bPlayerPaused and self.QTEProtectTimeCallBack and self.QTERemainProtectTime and self.QTEStateChangedTime and os.clock() - self.QTEStateChangedTime >= self.QTERemainProtectTime then
    local func = self.QTEProtectTimeCallBack
    self.QTERemainProtectTime = nil
    self.QTEStateChangedTime = nil
    self.QTEProtectTimeCallBack = nil
    func()
  end
end

function AScenarioPlayer:GetShowOneLineID(NodeContent)
  local InstanceConfig = self.InstanceConfigTable and self.InstanceConfigTable[1]
  if InstanceConfig and InstanceConfig.bMultiLine then
    return NodeContent and NodeContent.ID
  end
  return nil
end

function AScenarioPlayer:TryShowOneLine(NodeContent)
  AScenarioPlayer.Super.TryShowOneLine(self, NodeContent)
  if self.CurrentShowLine and self.ScenarioUISys then
    local NodeContentTime = self:GetNodeContentTime(NodeContent)
    local LineID = self:GetShowOneLineID(NodeContent)
    if not self.CurrentShowLines or not LineID then
      self.CurrentShowLines = {}
    end
    if LineID then
      for ID, TimeData in pairs(self.CurrentShowLines) do
        if TimeData.LineID == LineID then
          self.CurrentShowLines[ID] = nil
        end
      end
    end
    self.CurrentShowLines[NodeContent.ID] = {}
    self.CurrentShowLines[NodeContent.ID].Time = NodeContentTime
    self.CurrentShowLines[NodeContent.ID].LineID = self:GetShowOneLineID(NodeContent)
  end
end

function AScenarioPlayer:TryHideCurrentLine()
end

function AScenarioPlayer:TryHidePlayerLines()
  local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
  if self.CurrentShowLines then
    self.CurrentShowLines = nil
  end
  if ScenarioUISys then
    ScenarioUISys:HideCurrentLine()
  end
end

function AScenarioPlayer:GetDefaultUIStyleImp()
  return 1
end

function AScenarioPlayer:AddAsynLoadingTables()
  if not self.bTextFree then
    self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_TextTable" .. self.MainCharacterGenderShortName]] = "TextTable"
  end
end

function AScenarioPlayer:PreInstantiatePlayer()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:InstantiateAPlayer(self.ScenarioInstanceID, self.TableId)
  end
  AScenarioPlayer.Super.PreInstantiatePlayer(self)
end

function AScenarioPlayer:PostInstantiatePlayer()
  self:SetVideoDataToCPP()
  AScenarioPlayer.Super.PostInstantiatePlayer(self)
end

function AScenarioPlayer:SetVideoDataToCPP()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  if not self.InstanceConfigTable or not self.InstanceConfigTable[1] then
    self:LogDetail("AScenarioPlayer:PostInstantiatePlayer InstanceConfigTable is nil", self.LogVerbosity.Warning)
    return
  end
  ScenarioPlayerManager:SetVideo2DFit(self.ScenarioInstanceID, self:Is2DFitEnabled())
  local ChapterPath = string.format("Chapter%03d/Scenario/Act%03d/Sec%03d/Cut%03d", self.Chapter, self.Act, self.Section, self.Cut)
  local RelativePath = ""
  local VideoName = self.InstanceConfigTable[1].VideoName
  local bExistMaleVideo = self.InstanceConfigTable[1].bExistMaleVideo
  if true == bExistMaleVideo and "" ~= self.MainCharacterGenderFullNameForMedia then
    RelativePath = string.format("%s/%s/%s", ChapterPath, self.MainCharacterGenderFullNameForMedia, VideoName)
    local VideoPath = _SP.PathUtil.GetMoviePath(RelativePath)
    if not VideoPath or "" == VideoPath then
      RelativePath = string.format("%s/%s", ChapterPath, VideoName)
    end
  else
    RelativePath = string.format("%s/%s", ChapterPath, VideoName)
  end
  local VideoPath = _SP.PathUtil.GetMoviePath(RelativePath)
  if not VideoPath or "" == VideoPath then
    _SP.UIManager:ShowErrorPanel(string.format("scenario ID %d: video file not exist\239\188\140%s", self.ScenarioInstanceID, RelativePath), "")
    self.bVideoPathError = true
    return
  end
  ScenarioPlayerManager:SetSpecialVideoPath(self.ScenarioInstanceID, VideoPath)
end

function AScenarioPlayer:OnAssetsPrepared()
  AScenarioPlayer.Super.OnAssetsPrepared(self)
  self:_UpdateVideoDuration()
end

function AScenarioPlayer:_AdjustNodeTime(Node)
  if not Node.TriggerTime then
    return 0.0
  end
  if Node.TriggerTime < 0.0 then
    self:LogDetail(string.format("AScenarioPlayer:_AdjustNodeTime ScenarioID: %d node time < 0: %d", self.ScenarioInstanceID, Node.ID), ScenarioPlayerBase.LogVerbosity.Warning)
    return 0.0
  end
  local TriggerTime = Node.TriggerTime * 1000.0
  if TriggerTime > self.VideoDuration and self.VideoDuration > 0 then
    self:LogDetail(string.format("AScenarioPlayer:_AdjustNodeTime ScenarioID: %d node time > video time: %d video time: %f, node time: %f", self.ScenarioInstanceID, Node.ID, self.VideoDuration, TriggerTime), ScenarioPlayerBase.LogVerbosity.Warning)
    return self.VideoDuration - 150
  end
  return TriggerTime
end

function AScenarioPlayer:_UpdateVideoDuration()
  self:LogDetail(string.format("AScenarioPlayer:_UpdateVideoDuration ScenarioID: %d", self.ScenarioInstanceID))
  self.VideoDuration = self:GetVideoDuration()
  if self.VideoDuration <= 0.0 then
    self:LogDetail("Exit Scenario, Video Duration error: " .. self.ScenarioInstanceID, ScenarioPlayerBase.LogVerbosity.Warning)
    return
  end
  if self.EventNodes and #self.EventNodes > 0 then
    for _, NodeData in ipairs(self.EventNodes) do
      NodeData.TriggerTime = self:_AdjustNodeTime(NodeData.Node)
    end
    table.sort(self.EventNodes, function(a, b)
      if a.TriggerTime == b.TriggerTime then
        return a.Node.ID < b.Node.ID
      end
      return a.TriggerTime < b.TriggerTime
    end)
  end
  if self.SkipNodes and #self.SkipNodes > 0 then
    for _, NodeData in ipairs(self.SkipNodes) do
      NodeData.TriggerTime = self:_AdjustNodeTime(NodeData.Node)
    end
    table.sort(self.SkipNodes, function(a, b)
      if a.TriggerTime == b.TriggerTime then
        return a.Node.ID < b.Node.ID
      end
      return a.TriggerTime < b.TriggerTime
    end)
  end
end

function AScenarioPlayer:TryPlayDefaultAudio()
  local bPlayDefault = false
  for _, Node in pairs(self.NodeTable) do
    if Node.NodeDriveType == _SP.DataManager.DataEnumTypeConfig.NodeDriveType.ScenarioStart then
      local NodeContent = self.NodeContentTable[Node.ID]
      local NodeAudioData = NodeContent and self:GetNodeAudioData(NodeContent)
      local AudioAt2DIDs = NodeAudioData and NodeAudioData.AudioAt2DIDs
      bPlayDefault = not AudioAt2DIDs or 0 == #AudioAt2DIDs
      if not bPlayDefault then
        local bValidID = false
        for i = 1, #AudioAt2DIDs do
          if AudioAt2DIDs[i] > 0 then
            bValidID = true
            break
          end
        end
        if not bValidID then
          bPlayDefault = true
        end
      end
      break
    end
  end
  if not bPlayDefault then
    return
  end
  self:PlayDefaultAudioAt2D()
end

function AScenarioPlayer:TryChangeVideoUILayerType()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if nil == ScenarioPlayerManager then
    return
  end
  local bVideoUIForceTopLayer = false
  if self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].bVideoUIForceTopLayer == true then
    bVideoUIForceTopLayer = true
  end
  ScenarioPlayerManager:SetVideoUILayerType(self.ScenarioInstanceID, bVideoUIForceTopLayer)
end

function AScenarioPlayer:TryPlayStateAudio()
  local MusicEvent = require("Global/GlobalSystem/MusicManager/MusicDefine").Event
  self:AcquireMusicState(MusicEvent.AKE_Set_State_Process_PlotA)
end

function AScenarioPlayer:PrePlay()
  self.ScenarioUISys:ResetOnlyScenarioState()
  self.ScenarioSys.MultiCastDelegate_OnScenarioWorldStateChanged:Broadcast(true, self.ScenarioType)
  if self.ScenarioUISys then
    self.OnQTEStateChanged_Handle = self.ScenarioUISys:RegisterQTEStateChangedEvent(self, self.OnQTEStateChanged)
    self.OnQTETimeOutNodeOpened_Handle = self.ScenarioUISys:RegisterQTETimeOutNodeOpenedEvent(self, self.OnQTETimeOutNodeOpened)
    self.OnQTEPrepareSeekNodeOpened_Handle = self.ScenarioUISys:RegisterQTEPrepareSeekNodeOpenedEvent(self, self.OnQTEPrepareSeekNodeOpened)
  end
  if _SP.ThirdPartyCppEventCenter and UE and UE.EThirdPartyLuaEvent and UE.EThirdPartyLuaEvent.OnMediaPrefetchTargetReady then
    self.OnMediaPrefetchTargetReadyEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnMediaPrefetchTargetReady, self, self.OnMediaPrefetchTargetReady)
  end
  if _SP.CppEventCenter and UE and UE.ESPGameLuaEvent and UE.ESPGameLuaEvent.OnScenarioVideoSeekCompleted then
    self.OnScenarioVideoSeekCompletedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnScenarioVideoSeekCompleted, self, self.OnScenarioVideoSeekCompleted)
  end
  self:TryChangeVideoUILayerType()
  self:ShowVideo()
  self:TryPlayStateAudio()
  self:TryPlayDefaultAudio()
  if _SP.OwningGameInstance ~= nil then
    _SP.OwningGameInstance:DisableWorldRendering()
  end
end

function AScenarioPlayer:PostPlay()
  AScenarioPlayer.Super.PostPlay(self)
  if self.bVideoPathError then
    self:LogDetail("AScenarioPlayer:PostPlay: Stop Scenario, No Video!" .. self.ScenarioInstanceID)
    self.bWaitStopExitForNoVideo = true
  end
end

function AScenarioPlayer:GetNextJumpNode(FromNode)
  local CurrentTime = self:GetVideoCurrentTime()
  local NextSkipNode = self:GetNextSkipNode(CurrentTime)
  if NextSkipNode and NextSkipNode.Node then
    return NextSkipNode.Node.ID
  end
  return -1
end

function AScenarioPlayer:SetPlayerPause(pause, pauseReason, bNotStopBackgroundMusic)
  local bWasPaused = self.bPlayerPaused
  AScenarioPlayer.Super.SetPlayerPause(self, pause, pauseReason, bNotStopBackgroundMusic)
  if bWasPaused == self.bPlayerPaused then
    return
  end
  if self.bPlayerPaused then
    self:PauseVideo()
  else
    self:ResumeVideo()
  end
end

function AScenarioPlayer:SkipQTE()
  self:LogDetail("AScenarioPlayer:SkipQTE")
  local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
  if ScenarioUISys then
    ScenarioUISys:OnQTESkip()
  end
end

function AScenarioPlayer:OnSkip()
  if self.CurrentNode then
    local FoundSkipNodeId = self:GetNextJumpNode(self.CurrentNode)
    self:LogDetail(string.format("AScenarioPlayer:OnSkip CurrentNodeID: %d NextJumpNodeID: %s", self.CurrentNode, FoundSkipNodeId))
    if FoundSkipNodeId and FoundSkipNodeId > -1 then
      self:SetPlayerPause(true)
      local Args = self.ScenarioSys.GetTmpTable("OnSkipArgs")
      local Node = self.NodeTable[FoundSkipNodeId]
      local TextID = Node.SkipSynopsis
      if TextID and self.TextTable and self.TextTable[TextID] then
        local ScenarioLocalizedText = self.ScenarioUISys:GetScenarioTransFormatText(self.TextTable[TextID].Text)
        Args.content = ScenarioLocalizedText
        Args.title = _SP.MultiLanguageManager:GetLanguageTransData(self.ScenarioUISys.ParentSubModule.SubModuleConfig.Player_SkipTitleId)
      else
        Args.content = "NoConfig"
      end
      
      function Args.confirmCallBack()
        self:LogDetail("AScenarioPlayer:OnSkip: confirmCallBack")
        self:SkipQTE()
        if self.PendingQTEPrefetchRequestID then
          local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
          if ScenarioUISys then
            ScenarioUISys.APlayerWaitPrefetch = false
          end
          self.PendingQTEPrefetchRequestID = nil
          self.PreQTESelectedNodeID = nil
          self.PrePendingQTEPrefetchRequestID = nil
        end
        if self.CurrentQTEType then
          if self.CurrentQTEType == QTEType.Slow then
            self:SetRate(1)
          elseif self.CurrentQTEType == QTEType.Loop then
            local ScenarioPlayerManager = self:GetScenarioPlayerManager()
            if ScenarioPlayerManager then
              ScenarioPlayerManager:AbortVideoLoopSegment(self.ScenarioInstanceID)
            end
          end
          self:ResetQTEInfo()
        end
        if Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.ScenarioEnd then
          self:_StopVideoEventTimer()
          self:_HandleVideoEvent(self.VideoDuration)
          self:StopPlayCurrentAudio()
        else
          self:JumpVideoTime(math.max(0.0, math.min(Node.TriggerTime * 1000.0, self.VideoDuration)), true)
        end
        self:TryHidePlayerLines()
        self:SetPlayerPause(false)
        local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
        if ScenarioUISys then
          ScenarioUISys:SetSkipUIOpenState(false)
        end
      end
      
      function Args.cancelCallBack()
        self:LogDetail("AScenarioPlayer:OnSkip: cancelCallBack")
        self:SetPlayerPause(false)
        local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
        if ScenarioUISys then
          ScenarioUISys:SetSkipUIOpenState(false)
        end
      end
      
      Args.closeCallBack = Args.cancelCallBack
      Args.luaObject = self
      self:OpenSkipUI(Args)
      return
    end
  end
  self:StopExit()
end

function AScenarioPlayer:SwitchDisableStateBigWorldNormal()
  self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.BigWorldNormal)
end

function AScenarioPlayer:OnExit()
  local AudioIDList = self:GetAudioIDs("AudioAt2DID")
  if self.PlayAudioAt2DTimeID and self.PlayAudioAt2DTime and self.CurrentAudioAt2DPlayID and AudioIDList then
    local find = false
    for _, v in pairs(AudioIDList) do
      if v.PlayId == self.CurrentAudioAt2DPlayID then
        find = true
        break
      end
    end
    if not find then
      local endtime = self:GetNodeVideoTime(ScenarioEndNodeID)
      if endtime then
        local passTime = math.max(0, endtime - self.PlayAudioAt2DTime)
        _SP.AudioUtil.SeekToPosition(self.PlayAudioAt2DTimeID, self.CurrentAudioAt2DPlayID, passTime)
        self:LogDetail(string.format("AScenarioPlayer--OnExit Audio:SeekToPosition: AudioId: %s, PlayId: %s, passTime: %s", self.PlayAudioAt2DTimeID, self.CurrentAudioAt2DPlayID, passTime))
      end
    end
  end
  local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
  if ScenarioUISys then
    ScenarioUISys.APlayerWaitPrefetch = false
  end
  self:CloseVideo()
  if _SP.OwningGameInstance ~= nil then
    _SP.OwningGameInstance:EnableWorldRendering()
  end
  self:_StopVideoEventTimer()
  self:TryHidePlayerLines()
  _SP.UIManager:StopBottomMovieTexture()
  self.ScenarioSys.MultiCastDelegate_OnScenarioWorldStateChanged:Broadcast(false, self.ScenarioType)
  if self.OnQTEStateChanged_Handle and self.ScenarioUISys then
    self.ScenarioUISys:UnRegisterQTEStateChangedEvent(self.OnQTEStateChanged_Handle)
    self.OnQTEStateChanged_Handle = nil
  end
  if self.OnQTETimeOutNodeOpened_Handle and self.ScenarioUISys then
    self.ScenarioUISys:UnRegisterQTETimeOutNodeOpenedEvent(self.OnQTETimeOutNodeOpened_Handle)
    self.OnQTETimeOutNodeOpened_Handle = nil
  end
  if self.OnQTEPrepareSeekNodeOpened_Handle and self.ScenarioUISys then
    self.ScenarioUISys:UnRegisterQTEPrepareSeekNodeOpenedEvent(self.OnQTEPrepareSeekNodeOpened_Handle)
    self.OnQTEPrepareSeekNodeOpened_Handle = nil
  end
  if self.OnMediaPrefetchTargetReadyEventID and _SP.ThirdPartyCppEventCenter then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnMediaPrefetchTargetReadyEventID)
    self.OnMediaPrefetchTargetReadyEventID = nil
  end
  if self.OnScenarioVideoSeekCompletedEventID and _SP.CppEventCenter then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnScenarioVideoSeekCompletedEventID)
    self.OnScenarioVideoSeekCompletedEventID = nil
  end
  self.bVideoSeeking = false
  self.PendingQTEPrefetchRequestID = nil
  self.PendingQTEPrefetchHandleID = nil
  self.PendingQTEPrefetchTargetTime = nil
  self.PendingQTESelectedNodeID = nil
  self.QTERemainProtectTime = nil
  self.QTEStateChangedTime = nil
  self.QTEProtectTimeCallBack = nil
  self.QTEStateDebugLines = nil
  self.QTEStateDebugSeq = nil
  self.QTEStateDebugStartTime = nil
  self.PreQTESelectedNodeID = nil
  self.PrePendingQTEPrefetchRequestID = nil
  if self.EventNodes then
    for _, v in pairs(self.EventNodes) do
      self:RecycleParamTable(v)
    end
  end
  if self.SkipNodes then
    for _, v in pairs(self.SkipNodes) do
      self:RecycleParamTable(v)
    end
  end
  if self.QTEStartEnd then
    for _, v in pairs(self.QTEStartEnd) do
      self:RecycleParamTable(v)
    end
  end
end

function AScenarioPlayer:OnQTETimeOutNodeOpened(TimeOutNodeID)
  if not self.bWaitQTE or not self.CurrentQTEType then
    return
  end
  self:LogDetail("AScenarioPlayer:OnQTETimeOutNodeOpened: TimeOutNodeID = " .. tostring(TimeOutNodeID))
  self.CurrentQTETimeOutNodeID = TimeOutNodeID
  local TargetTime = self:GetNodeVideoTime(tonumber(TimeOutNodeID))
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not TargetTime or not ScenarioPlayerManager then
    return
  end
  ScenarioPlayerManager:PrepareSeekTarget(self.ScenarioInstanceID, TargetTime)
end

function AScenarioPlayer:OnQTEPrepareSeekNodeOpened(NodeIDTable)
  if not self.bWaitQTE or not self.CurrentQTEType then
    return
  end
  if type(NodeIDTable) ~= "table" then
    return
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  for _, NodeIDValue in ipairs(NodeIDTable) do
    local NodeID = tonumber(NodeIDValue)
    local TargetTime = NodeID and self:GetNodeVideoTime(NodeID)
    if TargetTime then
      self:LogDetail(string.format("AScenarioPlayer:OnQTEPrepareSeekNodeOpened: NodeID = %d TargetTime = %f", NodeID, TargetTime))
      ScenarioPlayerManager:PrepareSeekTarget(self.ScenarioInstanceID, TargetTime)
    end
  end
end

function AScenarioPlayer:OnScenarioVideoSeekCompleted(ScenarioInstanceID)
  if ScenarioInstanceID == self.ScenarioInstanceID then
    self.bVideoSeeking = false
    self:LogDetail("AScenarioPlayer:OnScenarioVideoSeekCompleted: self.bVideoSeeking = false")
  end
end

function AScenarioPlayer:_StartVideoEventTimer()
  self.bVideoEventCheckEnable = true
end

function AScenarioPlayer:_StopVideoEventTimer()
  self.bVideoEventCheckEnable = false
end

function AScenarioPlayer:ShowVideo()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if nil == ScenarioPlayerManager then
    return
  end
  ScenarioPlayerManager:ShowVideo(self.ScenarioInstanceID)
  self:_StartVideoEventTimer()
end

function AScenarioPlayer:CloseVideo()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if nil == ScenarioPlayerManager then
    return
  end
  ScenarioPlayerManager:CloseVideo(self.ScenarioInstanceID)
  self:_StopVideoEventTimer()
end

function AScenarioPlayer:IsVideoPlaying()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if nil == ScenarioPlayerManager then
    return false
  end
  return ScenarioPlayerManager:IsVideoPlaying(self.ScenarioInstanceID)
end

function AScenarioPlayer:PauseVideo()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if nil == ScenarioPlayerManager then
    return
  end
  self:PauseNodeTimer()
  self:_StopVideoEventTimer()
  ScenarioPlayerManager:PauseVideo(self.ScenarioInstanceID)
end

function AScenarioPlayer:ResumeVideo()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if nil == ScenarioPlayerManager then
    return
  end
  self:ResumeNodeTimer()
  self:_StartVideoEventTimer()
  ScenarioPlayerManager:ResumeVideo(self.ScenarioInstanceID)
end

function AScenarioPlayer:PlayAudio(NodeContent)
  if not NodeContent then
    return
  end
  if self.SeekAudioAt2DFromPos and self.bSeekMusic then
    _SP.AudioUtil.SeekBGMToPosition(self.SeekAudioAt2DTime)
    self:LogDetail(string.format("AScenarioPlayer--Audio:SeekBGMToPosition: passTime: %s", self.SeekAudioAt2DTime))
  end
  local NodeAudioData = NodeContent and self:GetNodeAudioData(NodeContent)
  local AudioAt2DIDs = NodeAudioData and NodeAudioData.AudioAt2DIDs
  if AudioAt2DIDs and #AudioAt2DIDs > 0 and AudioAt2DIDs[1] > 0 then
    self.PlayAudioAt2DTimeID = AudioAt2DIDs[1]
    self.PlayAudioAt2DTime = self:GetNodeVideoTime(NodeContent.ID) or 0
    self.SeekAudioAt2DFromPos = false
  end
  if self.PlayAudioAt2DTimeID and self.SeekAudioAt2DFromPos then
    local passTime = self.SeekAudioAt2DTime - self.PlayAudioAt2DTime
    _SP.AudioUtil.SeekToPosition(self.PlayAudioAt2DTimeID, self.CurrentAudioAt2DPlayID, passTime)
    self:LogDetail(string.format("AScenarioPlayer--Audio:SeekToPosition: AudioId: %s, PlayId: %s, passTime: %s", self.PlayAudioAt2DTimeID, self.CurrentAudioAt2DPlayID, passTime))
  end
  self.SeekAudioAt2DFromPos = false
  AScenarioPlayer.Super.PlayAudio(self, NodeContent)
end

function AScenarioPlayer:StopGlobalAudioAt2D()
end

function AScenarioPlayer:PlayESAudioAt2D(AudioType, AudioID)
  if self.JumpToEventTime then
    return 0
  end
  return AScenarioPlayer.Super.PlayESAudioAt2D(self, AudioType, AudioID)
end

function AScenarioPlayer:PlayESAudioAtLocation(AudioType, AudioID, Location)
  if self.JumpToEventTime then
    return 0
  end
  return AScenarioPlayer.Super.PlayESAudioAtLocation(self, AudioType, AudioID, Location)
end

function AScenarioPlayer:JumpVideoTime(Time, forceUpdateLastTimeMs)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if nil == ScenarioPlayerManager then
    return
  end
  self:LogDetail(string.format("AScenarioPlayer:JumpVideoTime InstanceID: %d Time: %f", self.ScenarioInstanceID, Time))
  self.JumpToEventTime = Time
  self.bVideoSeeking = true
  ScenarioPlayerManager:JumpVideoTime(self.ScenarioInstanceID, Time)
  self:StopPlayCurrentAudio()
  self.SeekAudioAt2DFromPos = true
  self.SeekAudioAt2DTime = Time
  if Time < self.LastTimeMs then
    if forceUpdateLastTimeMs then
      self.LastTimeMs = Time
    else
      self.PrepareLastTimeMs = Time
    end
  end
end

function AScenarioPlayer:StartQTE(Node)
  if not self.QTEStartEnd or not Node then
    return
  end
  local QTEStartEnd = self.QTEStartEnd[Node.ID]
  if not QTEStartEnd or not QTEStartEnd.EndNode then
    self:LogDetail(string.format("AScenarioPlayer:StartQTE missing QTEEnd. InstanceID: %d NodeID: %d", self.ScenarioInstanceID, Node.ID), ScenarioPlayerBase.LogVerbosity.Warning)
    return
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if nil == ScenarioPlayerManager then
    return
  end
  local StartTime = math.max(0.0, self:_AdjustNodeTime(QTEStartEnd.StartNode or Node))
  local EndTime = math.max(0.0, self:_AdjustNodeTime(QTEStartEnd.EndNode))
  if StartTime >= EndTime then
    self:LogDetail(string.format("AScenarioPlayer:StartQTE invalid range. InstanceID: %d StartNodeID: %d StartTime: %f EndTime: %f", self.ScenarioInstanceID, Node.ID, StartTime, EndTime), ScenarioPlayerBase.LogVerbosity.Warning)
    return
  end
  local LoopCount = math.max(1, math.floor(tonumber(QTEStartEnd.LoopCount) or DefaultQTELoopCount))
  self.bWaitQTE = true
  self.bJumpToQTEEnd = true == QTEStartEnd.bJumpToQTEEnd or 1 == QTEStartEnd.bJumpToQTEEnd
  self.CurrentQTEType = QTEStartEnd.QTEType or QTEType.Loop
  self.CurrentQTEPlayRate = tonumber(QTEStartEnd.QTEPlayRate) or 1
  self.CurrentQTEStartTime = StartTime
  self.CurrentQTEEndTime = EndTime
  self.PreparedNextJumpTargetNodeID = nil
  self.CurrentQTESelectedNodeID = nil
  self.bSkipQTEEndJumpOnce = false
  self.QTERemainProtectTime = nil
  self.QTEStateChangedTime = nil
  self.QTEProtectTimeCallBack = nil
  self.PendingQTEPrefetchRequestID = nil
  self.PendingQTEPrefetchHandleID = nil
  self.PendingQTEPrefetchTargetTime = nil
  self.PendingQTESelectedNodeID = nil
  self:_PrintQTEStateToScreen(string.format("[QTE\229\188\128\229\167\139] Instance=%s NodeID=%s Type=%s LoopCount=%s Start=%.1fms End=%.1fms", tostring(self.ScenarioInstanceID), tostring(Node.ID), tostring(self.CurrentQTEType), tostring(LoopCount), StartTime, EndTime))
  if self.CurrentQTEType == QTEType.Slow then
    self:SetRate(self.CurrentQTEPlayRate)
  elseif self.CurrentQTEType == QTEType.Loop and not ScenarioPlayerManager:StartVideoLoopSegment(self.ScenarioInstanceID, StartTime, EndTime, LoopCount) then
    self:LogDetail(string.format("AScenarioPlayer:StartQTE failure. InstanceID: %d NodeID: %d", self.ScenarioInstanceID, Node.ID), ScenarioPlayerBase.LogVerbosity.Warning)
    self:ResetQTEInfo()
  end
  self:JumpToPreQTESelectedNodeID()
end

function AScenarioPlayer:ResetQTEInfo()
  self.bWaitQTE = false
  self.bJumpToQTEEnd = false
  self.CurrentQTEType = nil
  self.CurrentQTEPlayRate = 1
  self.CurrentQTEStartTime = nil
  self.CurrentQTEEndTime = nil
  self.CurrentQTETimeOutNodeID = nil
end

function AScenarioPlayer:GetNodeVideoTime(NodeID)
  local Node = NodeID and self.NodeTable and self.NodeTable[NodeID]
  if not Node then
    return nil
  end
  return math.max(0.0, self:_AdjustNodeTime(Node))
end

function AScenarioPlayer:TryPrepareQTESeekTarget(selectedNodeID)
  local TargetTime = self:GetNodeVideoTime(selectedNodeID)
  if nil == TargetTime then
    return false
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if nil == ScenarioPlayerManager then
    return false
  end
  local HandleID = ScenarioPlayerManager:GetMediaPlayerHandleId(self.ScenarioInstanceID)
  local RequestID = ScenarioPlayerManager:PrepareSeekTarget(self.ScenarioInstanceID, TargetTime)
  if not RequestID or RequestID <= 0 then
    return false
  end
  self.PendingQTEPrefetchRequestID = RequestID
  self.PendingQTEPrefetchHandleID = HandleID
  self.PendingQTEPrefetchTargetTime = TargetTime
  self.PendingQTESelectedNodeID = selectedNodeID
  self:_PrintQTEStateToScreen(string.format("[\233\162\132\231\131\173\229\188\128\229\167\139] Instance=%s TargetNodeID=%s TargetTime=%.1fms RequestID=%d", tostring(self.ScenarioInstanceID), tostring(selectedNodeID), TargetTime, RequestID))
  return true
end

function AScenarioPlayer:OnQTEStateChanged(bState, selectedNodeID, Param)
  local RemainProtectTime = 0
  if Param then
    RemainProtectTime = math.max(0, tonumber(Param.RemainProtectTime) or 0)
  end
  self:LogDetail(string.format("AScenarioPlayer:OnQTEStateChanged InstanceID: %d bState: %s selectedNodeID: %s CurrentQTEType: %s bWaitQTE: %s RemainProtectTime: %s", self.ScenarioInstanceID, tostring(bState), tostring(selectedNodeID), tostring(self.CurrentQTEType), tostring(self.bWaitQTE), tostring(RemainProtectTime)))
  if bState then
    return
  end
  if not self.bWaitQTE then
    return
  end
  self:_PrintQTEStateToScreen(string.format("[QTE\231\187\147\230\157\159] Instance=%s SelectedNodeID=%s Type=%s RemainProtectTime=%s", tostring(self.ScenarioInstanceID), tostring(selectedNodeID), tostring(self.CurrentQTEType), tostring(RemainProtectTime)))
  self.QTERemainProtectTime = RemainProtectTime
  self.QTEStateChangedTime = os.clock()
  self.QTEProtectTimeCallBack = nil
  self.CurrentQTESelectedNodeID = selectedNodeID
  if self:TryPrepareQTESeekTarget(selectedNodeID) then
    return
  end
  self:HandleQTEStateChangedAfterPrefetch(selectedNodeID)
end

function AScenarioPlayer:OnMediaPrefetchTargetReady(HandleID, RequestID, bReady)
  if not self.PendingQTEPrefetchRequestID then
    if self.PrePendingQTEPrefetchRequestID and self.PrePendingQTEPrefetchRequestID == RequestID then
      self.PrePendingQTEPrefetchRequestID = nil
      if self.bWaitQTE then
        self:JumpToPreQTESelectedNodeID()
      end
    end
    return
  end
  if RequestID ~= self.PendingQTEPrefetchRequestID or HandleID ~= self.PendingQTEPrefetchHandleID then
    return
  end
  local selectedNodeID = self.PendingQTESelectedNodeID
  self:_PrintQTEStateToScreen(string.format("[\233\162\132\231\131\173\231\187\147\230\157\159] Instance=%s Ready=%s TargetTime=%s RequestID=%s", tostring(self.ScenarioInstanceID), tostring(bReady), tostring(self.PendingQTEPrefetchTargetTime), tostring(RequestID)))
  self.PendingQTEPrefetchRequestID = nil
  self.PendingQTEPrefetchHandleID = nil
  self.PendingQTEPrefetchTargetTime = nil
  self.PendingQTESelectedNodeID = nil
  self:HandleQTEStateChangedAfterPrefetch(selectedNodeID)
end

function AScenarioPlayer:JumpToPreQTESelectedNodeID()
  if self.PreQTESelectedNodeID and not self.PrePendingQTEPrefetchRequestID then
    local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
    if ScenarioUISys then
      ScenarioUISys.APlayerWaitPrefetch = false
    end
    local targetID = self.PreQTESelectedNodeID
    self.PreQTESelectedNodeID = nil
    self:HandleQTEStateChangedAfterPrefetch(targetID, true)
  end
end

function AScenarioPlayer:HandleQTEStateChangedAfterPrefetch(selectedNodeID, forceJump)
  if not self.bWaitQTE then
    return
  end
  self.bWaitQTE = false
  if self.CurrentQTEType == QTEType.Slow then
    self:SetRate(1)
  elseif self.CurrentQTEType == QTEType.Loop then
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      ScenarioPlayerManager:AbortVideoLoopSegment(self.ScenarioInstanceID)
    end
  end
  local bJumpToQTEEnd = self.bJumpToQTEEnd
  local QTEEndTime = self.CurrentQTEEndTime
  self.FinishedQTEType = self.CurrentQTEType
  self:ResetQTEInfo()
  if bJumpToQTEEnd or forceJump then
    local TargetTime = self:GetNodeVideoTime(selectedNodeID)
    
    local function func()
      if TargetTime then
        self.bSkipQTEEndJumpOnce = true
        if QTEEndTime and QTEEndTime > TargetTime then
          self:_HandleVideoEvent(QTEEndTime + 0.01)
        end
        self:JumpVideoTime(TargetTime, true)
      elseif QTEEndTime then
        self:JumpVideoTime(QTEEndTime)
        self:_HandleVideoEvent(QTEEndTime + 0.01)
      end
    end
    
    if not (not forceJump and self.QTERemainProtectTime and self.QTEStateChangedTime) or os.clock() - self.QTEStateChangedTime >= self.QTERemainProtectTime then
      func()
      self.QTEProtectTimeCallBack = nil
    else
      self.QTEProtectTimeCallBack = func
    end
  else
    self.QTERemainProtectTime = nil
    self.QTEStateChangedTime = nil
    self.QTEProtectTimeCallBack = nil
  end
end

function AScenarioPlayer:SetRate(Rate)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if nil == ScenarioPlayerManager then
    return false
  end
  return ScenarioPlayerManager:SetRate(self.ScenarioInstanceID, Rate)
end

function AScenarioPlayer:JumpToConnectedNode(Node, bUseSelectedNodeID)
  if not (Node and Node.NextNodes) or #Node.NextNodes <= 0 then
    return false
  end
  local TargetNodeID
  if bUseSelectedNodeID and self.CurrentQTESelectedNodeID then
    for _, NextNodeID in ipairs(Node.NextNodes) do
      if NextNodeID == self.CurrentQTESelectedNodeID then
        TargetNodeID = NextNodeID
        break
      end
    end
  end
  TargetNodeID = TargetNodeID or Node.NextNodes[1]
  if bUseSelectedNodeID then
    self.CurrentQTESelectedNodeID = nil
  end
  local TargetNode = TargetNodeID and self.NodeTable and self.NodeTable[TargetNodeID]
  if not TargetNode then
    return false
  end
  local TargetTime = self:_AdjustNodeTime(TargetNode)
  if nil == TargetTime then
    return false
  end
  self:JumpVideoTime(TargetTime)
  return true
end

function AScenarioPlayer:GetVideoCurrentTime()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if nil == ScenarioPlayerManager then
    return 0
  end
  return ScenarioPlayerManager:GetVideoMilliseconds(self.ScenarioInstanceID)
end

function AScenarioPlayer:GetVideoDuration()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if nil == ScenarioPlayerManager then
    return 0
  end
  return ScenarioPlayerManager:GetVideoDuration(self.ScenarioInstanceID)
end

function AScenarioPlayer:GetEventNodesInTimeRange(MinTime, MaxTime)
  if not self.EventNodes or 0 == #self.EventNodes then
    return self:GetParamTable()
  end
  local Result = self:GetParamTable()
  local Left = 1
  local Right = #self.EventNodes
  local StartIndex = Right + 1
  while Left <= Right do
    local Mid = Left + Right >> 1
    if MinTime <= self.EventNodes[Mid].TriggerTime then
      StartIndex = Mid
      Right = Mid - 1
    else
      Left = Mid + 1
    end
  end
  if StartIndex > #self.EventNodes or MaxTime <= self.EventNodes[StartIndex].TriggerTime then
    return Result
  end
  Left = StartIndex
  Right = #self.EventNodes
  local EndIndex = StartIndex - 1
  while Left <= Right do
    local Mid = Left + Right >> 1
    if MaxTime > self.EventNodes[Mid].TriggerTime then
      EndIndex = Mid
      Left = Mid + 1
    else
      Right = Mid - 1
    end
  end
  for i = StartIndex, EndIndex do
    table.insert(Result, self.EventNodes[i])
  end
  return Result
end

function AScenarioPlayer:FindTimeRangeInSkipNodes(Time)
  if not self.SkipNodes or 0 == #self.SkipNodes then
    return 0
  end
  if Time < self.SkipNodes[1].TriggerTime then
    return 0
  end
  if Time > self.SkipNodes[#self.SkipNodes].TriggerTime then
    return #self.SkipNodes
  end
  local Left = 1
  local Right = #self.SkipNodes
  local Result = #self.SkipNodes + 1
  while Left <= Right do
    local Mid = Left + Right >> 1
    if Time < self.SkipNodes[Mid].TriggerTime then
      Result = Mid
      Right = Mid - 1
    else
      Left = Mid + 1
    end
  end
  return Result - 1
end

function AScenarioPlayer:GetPreviousSkipNode(Time)
  local PrevIndex = self:FindTimeRangeInSkipNodes(Time)
  if PrevIndex > 0 and PrevIndex <= #self.SkipNodes then
    return self.SkipNodes[PrevIndex]
  end
  return nil
end

function AScenarioPlayer:GetNextSkipNode(Time)
  local Index = self:FindTimeRangeInSkipNodes(Time)
  if Index >= 0 and Index < #self.SkipNodes then
    return self.SkipNodes[Index + 1]
  end
  return nil
end

function AScenarioPlayer:IsNodeCanParallel()
  return true
end

return AScenarioPlayer
