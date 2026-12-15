local BScenarioPlayer = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/ScenarioPlayerBase")
local BScenarioQTEType = _SP.DataManager.DataEnumTypeConfig.BScenarioQTEType
local ScenarioEndNodeID = 2002
local CrowdProcessor = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/NodeContentProcessors/CrowdProcessor")
local SubLevelProcessor = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/NodeContentProcessors/SubLevelProcessor")

function BScenarioPlayer:OnConstruct(PlayerParams)
  self.BSequenceId = nil
  self.CachedScenarioEndTime = nil
  self.CurrentSkipToNodeID = nil
  self.PendingIndex = {}
  self.bOneShotOutInFight = false
  self.EEBModule = _SP.ModuleManager.CurrentModule.SubModules.NPCEnterBattle
  self.SequenceManager = _SP.ModuleManager.CurrentModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager
  if nil == self.SequenceManager then
    self:LogDetail("BScenarioPlayer:OnConstruct: SequenceManager is nil", self.LogVerbosity.Error, true)
    return
  end
  BScenarioPlayer.Super.OnConstruct(self, PlayerParams)
  self.EventID2Node = self:GetParamTable()
  self:AddWaitRecycleParamTableName("EventID2Node")
  self.SkipToNodes = self:GetParamTable()
  self:AddWaitRecycleParamTableName("SkipToNodes")
  self.bEnablePrepareProtect = true
  self.JumpToEventId = nil
  self.WaitingToSkip = false
  self.WaitingToFinishQTE = false
end

function BScenarioPlayer:RegisterNodeContentProcessors()
  BScenarioPlayer.Super.RegisterNodeContentProcessors(self)
  table.insert(self.NodeContentProcessors, CrowdProcessor.New())
  table.insert(self.NodeContentProcessors, SubLevelProcessor.New())
end

function BScenarioPlayer:GetDefaultUIStyleImp()
  return 1
end

function BScenarioPlayer:IsBReduceScenario()
  return 2 == self.CurrentUIStyle
end

function BScenarioPlayer:IsProtectTimeEnable()
  return self:IsBReduceScenario()
end

function BScenarioPlayer:ClearSortedNodeIDs()
  self.SortedNodeIDs = nil
end

function BScenarioPlayer:UnRegisterSectionStreamingSourceEvent()
  if self.SectionStreamingSourceEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.SectionStreamingSourceEventID)
    self.SectionStreamingSourceEventID = nil
  end
end

function BScenarioPlayer:OnInitialize()
  self:ClearSortedNodeIDs()
  BScenarioPlayer.Super.OnInitialize(self)
  self.SectionStreamingSourceState = {}
  self:UnRegisterSectionStreamingSourceEvent()
  self.SectionStreamingSourceEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnScenarioSectionStreamingSourceCompleted, self, self.OnSectionStreamingSourceCompleted)
  local QTEStarts = self:GetParamTable()
  local QTEEnds = self:GetParamTable()
  for NodeId, Node in pairs(self.NodeTable) do
    if Node.NodeDriveType == _SP.DataManager.DataEnumTypeConfig.NodeDriveType.Event then
      local EventId = tonumber(Node.NodeDriveEventKey)
      if EventId then
        EventId = math.floor(EventId)
        self.EventID2Node[EventId] = Node
      end
    end
    if Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.QTEStart then
      table.insert(QTEStarts, Node)
    elseif Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.QTEEnd then
      table.insert(QTEEnds, Node)
    end
  end
  if next(QTEStarts) then
    if #QTEStarts ~= #QTEEnds then
      self:LogDetail("LoadDynamicUIs: QTEStarts != QTEEnds", self.LogVerbosity.Error, true)
      return
    end
    table.sort(QTEStarts, function(Node1, Node2)
      if Node1.FrameNumber and Node2.FrameNumber and Node1.FrameNumber < Node2.FrameNumber then
        return true
      end
      return false
    end)
    table.sort(QTEEnds, function(Node1, Node2)
      if Node1.FrameNumber and Node2.FrameNumber and Node1.FrameNumber < Node2.FrameNumber then
        return true
      end
      return false
    end)
    self.QTEStartEnd = self:GetParamTable()
    self:AddWaitRecycleParamTableName("QTEStartEnd")
    for i = 1, #QTEStarts do
      local paramTab = self:GetParamTable()
      paramTab[1] = math.floor(tonumber(QTEStarts[i].NodeDriveEventKey))
      paramTab[2] = math.floor(tonumber(QTEEnds[i].NodeDriveEventKey))
      paramTab[3] = QTEStarts[i].QTEType or BScenarioQTEType.Loop
      paramTab[4] = QTEStarts[i].QTEPlayRate or 1
      paramTab[5] = QTEStarts[i].bJumpToQTEEnd
      table.insert(self.QTEStartEnd, paramTab)
    end
  end
  if self.InstanceConfigTable and self.InstanceConfigTable[1] then
    if self.InstanceConfigTable[1].BSequenceId then
      self.BSequenceId = self.InstanceConfigTable[1].BSequenceId
    end
    if self.InstanceConfigTable[1].bOneShotOutInFight ~= nil then
      self.bOneShotOutInFight = self.InstanceConfigTable[1].bOneShotOutInFight
    end
  end
  local StartId = self:GetStartNode()
  self:GetNextJumpNode(StartId)
  local SPSequenceManager = self.ScenarioModule:GetOtherSubModule("SPSequenceManager")
  if SPSequenceManager then
    self.SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  end
  self:RecycleParamTable(QTEStarts)
  self:RecycleParamTable(QTEEnds)
end

function BScenarioPlayer:OnCreateBattleMonsterForPerformance(battleMonsters)
  if not self.BattleMonsterBindIDs or not self.SequenceManager then
    return
  end
  if not battleMonsters or battleMonsters:Num() < 1 or battleMonsters:Num() ~= #self.BattleMonsterBindIDs then
    return
  end
  for i = 1, #self.BattleMonsterBindIDs do
    local Monster = battleMonsters:Get(i)
    self.SequenceManager:BScenario_BindCommonActor(self.BSequenceId, Monster, self.BattleMonsterBindIDs[i])
  end
end

function BScenarioPlayer:GetNextJumpNode(fromNode)
  self:RecycleParamTable(self.SkipToNodes)
  self.SkipToNodes = self:GetParamTable()
  for NodeID, Node in pairs(self.NodeTable) do
    if 1 == Node.IsJumpNode then
      table.insert(self.SkipToNodes, Node)
    end
  end
  table.sort(self.SkipToNodes, function(Node1, Node2)
    if Node1.FrameNumber and Node2.FrameNumber and Node1.FrameNumber < Node2.FrameNumber then
      return true
    end
    return false
  end)
end

function BScenarioPlayer:PreInstantiatePlayer()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:InstantiateBPlayer(self.ScenarioInstanceID, self.BSequenceId)
  end
  BScenarioPlayer.Super.PreInstantiatePlayer(self)
end

function BScenarioPlayer:PostInstantiatePlayer()
  BScenarioPlayer.Super.PostInstantiatePlayer(self)
end

function BScenarioPlayer:NoticeOneShotOut()
end

function BScenarioPlayer:TryPlayStateAudio()
  local MusicEvent = require("Global/GlobalSystem/MusicManager/MusicDefine").Event
  self:AcquireMusicState(MusicEvent.AKE_Set_State_Process_Story)
  local AllStartTimeNodes = self:GetAllStartTimeNode()
  local bHasStartAudioAt2D = false
  for _, StartTimeNode in pairs(AllStartTimeNodes) do
    local StartTimeNodeAudioData = StartTimeNode and self:GetNodeAudioData(StartTimeNode)
    local AudioAt2DIDs = StartTimeNodeAudioData and StartTimeNodeAudioData.AudioAt2DIDs
    if AudioAt2DIDs and #AudioAt2DIDs > 0 then
      for i = 1, #AudioAt2DIDs do
        if AudioAt2DIDs[i] > 0 then
          bHasStartAudioAt2D = true
          break
        end
      end
      if bHasStartAudioAt2D then
        break
      end
    end
  end
  if not bHasStartAudioAt2D then
    self:PlayDefaultAudioAt2D()
  end
end

function BScenarioPlayer:OnFirstSequenceStartAudio()
  self:TryPlayStateAudio()
end

function BScenarioPlayer:PrePlay()
  if not self.ScenarioUISys then
    return
  end
  self:ClearSortedNodeIDs()
  if self.ScenarioSys and self.ScenarioSys:GetIsCTypeAutoPlay() == true then
    self:SetIsAutoPlay(true)
  end
  self.ScenarioUISys:ShowBPlayerBlackBorder()
  self:CreateCurrentPlayerStreamingSource()
  self.ScenarioUISys:ResetOnlyScenarioState()
  self.ScenarioSys.MultiCastDelegate_OnScenarioWorldStateChanged:Broadcast(true, self.ScenarioType)
  if self.SequenceManager ~= nil then
    self.SPSequenceStoppedEventHandle = self.SequenceManager:RegisterSPSequenceStopedCallback(self, self.OnSPSequenceStopped)
    self.OnSequenceEventHandle = self.SequenceManager:RegisterSequenceEventDelegate(self.BSequenceId, self, self.OnSequenceEvent)
    
    function self.SequenceCameraLocationUpdateLuaCallback(SequenceID, CameraLocation, CameraRotator, Index)
      self:OnSequenceCameraLocationUpdate(SequenceID, CameraLocation, CameraRotator, Index)
    end
    
    local UESPSequenceManager = self.SequenceManager:GetUESPSequenceManager()
    if nil ~= UESPSequenceManager and nil ~= UESPSequenceManager.RegisterSequenceCameraLocationUpdateLuaCallback_CPP then
      self.bUseSequenceCameraLocationUpdateLuaCallback = UESPSequenceManager:RegisterSequenceCameraLocationUpdateLuaCallback_CPP(self.BSequenceId, self.SequenceCameraLocationUpdateLuaCallback)
    end
    self.OnSequenceCameraLocationUpdateFinishHandle = self.SequenceManager:RegisterSequenceCameraLocationUpdateFinishDelegate(self.BSequenceId, self, self.OnSequenceCameraLocationUpdateFinish)
  end
  self.OnQTEStateChanged_Handle = self.ScenarioUISys:RegisterQTEStateChangedEvent(self, self.OnQTEStateChanged)
  self.OnNextLineClickBindId = self.ScenarioUISys:RegisterOnNextLineClickedEvent(self, self.OnNextLineClick)
  self.OnAutoBtnClickBindId = self.ScenarioUISys:RegisterOnAutoBtnClickedEvent(self, self.OnAutoBtnClick)
  self:NoticeOneShotOut()
end

function BScenarioPlayer:PostPlay()
  BScenarioPlayer.Super.PostPlay(self)
  if self.Status == self.StatusEnum.Playing then
    local bSequencePlaying = self.SequenceManager ~= nil and nil ~= self.BSequenceId and self.SequenceManager:IsSequencePlaying(self.BSequenceId)
    if not bSequencePlaying then
      self:LogDetail(string.format("BScenarioPlayer:PostPlay sequence player is invalid, stop scenario. SequenceID: %s", tostring(self.BSequenceId)), self.LogVerbosity.Warning)
      self:StopExit(true)
      return
    end
  end
  if self.Status == self.StatusEnum.Playing then
    self:GetScenarioEndTime()
  end
end

function BScenarioPlayer:CreateCurrentPlayerStreamingSource()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  local bEnablePlayerStreaming = false
  local PlayerStreamingRadius = 0
  if self.InstanceConfigTable and self.InstanceConfigTable[1] then
    if self.InstanceConfigTable[1].bEnablePlayerStreaming then
      bEnablePlayerStreaming = true
    end
    local Radius = self.InstanceConfigTable[1].PlayerStreamingRadius
    if not Radius or Radius <= 0 then
      PlayerStreamingRadius = 2000
    else
      PlayerStreamingRadius = Radius
    end
  end
  local bExistOneShotOutEnd = false
  for _, v in pairs(self.NodeTable) do
    if v.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.OneShotOutEnd then
      bExistOneShotOutEnd = true
      break
    end
  end
  if bExistOneShotOutEnd then
    if bEnablePlayerStreaming then
      self:LogDetail("BScenarioPlayer:CreateCurrentPlayerStreamingSource: Exist OneShotOutEnd,but config Player StreamingSource.")
    end
  elseif not bEnablePlayerStreaming then
    self:LogDetail("BScenarioPlayer:CreateCurrentPlayerStreamingSource: not config Player StreamingSource.")
  end
  if bEnablePlayerStreaming then
    ScenarioPlayerManager:CreateCurrentPlayerStreamingSource(self.ScenarioInstanceID, PlayerStreamingRadius)
  end
end

function BScenarioPlayer:SetPlayerPause(pause, pauseReason, bNotStopBackgroundMusic)
  local bWasPaused = self.bPlayerPaused
  BScenarioPlayer.Super.SetPlayerPause(self, pause, pauseReason, bNotStopBackgroundMusic)
  if bWasPaused == self.bPlayerPaused then
    return
  end
  if self.SequenceManager then
    if self.bPlayerPaused then
      self.SequenceManager:PauseSPSequence(self.BSequenceId)
    else
      self.SequenceManager:ResumeSPSequence(self.BSequenceId)
    end
  end
end

function BScenarioPlayer:OpenDynamicUI(nodeId)
  if self.JumpToEventId then
    return
  end
  BScenarioPlayer.Super.OpenDynamicUI(self, nodeId)
end

function BScenarioPlayer:OnSkip()
  if self.SkipToNodes and next(self.SkipToNodes) then
    local SkipToNode = self.SkipToNodes[1]
    self.CurrentSkipToNodeID = SkipToNode.ID
    self.ScenarioUISys:SetPlayerContentTimerPause(true)
    self.WaitingToSkip = true
    self:SetPlayerPause(true)
    local Args = self.ScenarioSys.GetTmpTable("OnSkipArgs")
    local TextID = SkipToNode.SkipSynopsis
    if TextID and self.TextTable and self.TextTable[TextID] then
      local ScenarioLocalizedText = self.ScenarioUISys:GetScenarioTransFormatText(self.TextTable[TextID].Text)
      Args.content = ScenarioLocalizedText
      Args.title = _SP.MultiLanguageManager:GetLanguageTransData(self.ScenarioUISys.ParentSubModule.SubModuleConfig.Player_SkipTitleId)
    else
      Args.content = "NoConfig"
    end
    
    function Args.confirmCallBack()
      self.WaitingToSkip = false
      if self.WaitingToFinishQTE then
        self.WaitingToFinishQTE = false
        self:OnQTEStateChanged(false, self.QTESelectedNodeID)
      end
      self:TryHideCurrentLine()
      self.TargetSkipToNodeID = SkipToNode.ID
      self:SetPlayerPause(false)
      self:BScenarioJumpToNode(SkipToNode)
      local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
      if ScenarioUISys then
        ScenarioUISys:OnSetClickedChanged()
      end
    end
    
    function Args.cancelCallBack()
      local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
      self.WaitingToSkip = false
      if ScenarioUISys then
        ScenarioUISys:SetPlayerContentTimerPause(false)
      end
      self:SetPlayerPause(false)
      if ScenarioUISys then
        ScenarioUISys:SetSkipUIOpenState(false)
      end
      if self.WaitingToFinishQTE then
        self.WaitingToFinishQTE = false
        self:OnQTEStateChanged(false, self.QTESelectedNodeID)
      end
    end
    
    Args.closeCallBack = Args.cancelCallBack
    Args.luaObject = self
    self:OpenSkipUI(Args)
  else
    for _, Node in pairs(self.NodeTable) do
      if Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.ScenarioEnd then
        self:BScenarioJumpToNode(Node)
        break
      end
    end
  end
end

function BScenarioPlayer:BScenarioJumpToNode(Node)
  self:PostCurrentNodeEnd(true)
  local EventId = tonumber(Node.NodeDriveEventKey)
  if EventId and self.BSequenceId and self.SequenceManager then
    if self.QTEHandle then
      self:SkipQTE()
    end
    self:StopPlayCurrentAudio()
    self.JumpToEventId = math.floor(EventId)
    self.SequenceManager:BScenario_JumpTo(self.BSequenceId, self.JumpToEventId)
  end
  local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
  if ScenarioUISys then
    ScenarioUISys:SetSkipUIOpenState(false)
  end
end

function BScenarioPlayer:SkipQTE()
  self:LogDetail("BScenarioPlayer:SkipQTE")
  local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
  if ScenarioUISys then
    ScenarioUISys:OnQTESkip()
  end
  if self:IsBReduceScenario() then
    self:OnQTEStateChanged(false, self.QTESelectedNodeID)
  end
end

function BScenarioPlayer:OnSequenceCameraLocationUpdate(SequenceID, CameraLocation, CameraRotator, Index)
  if self.Status >= self.StatusEnum.TransitionOut then
    self:UnRegisterSequenceCameraLocationUpdateLuaCallback()
    return
  end
  if SequenceID ~= self.BSequenceId then
    return
  end
  if self.JumpToEventId then
    return
  end
  if nil ~= Index then
    self.PendingIndex[Index] = true
  end
  if nil == CameraLocation then
    local CameraManager = UE.UGameplayStatics.GetPlayerCameraManager(_SP.GetWorld(), 0)
    if nil ~= CameraManager then
      CameraLocation = CameraManager:GetCameraLocation()
    end
  end
  self:LogDetail("BScenarioPlayer:OnSequenceCameraLocationUpdate " .. tostring(SequenceID) .. ", CameraLocation = " .. tostring(CameraLocation))
  if CameraLocation then
    local TransitionID = self.WaitPlayerLITransitionID or self.CurPendingTransitionID
    if TransitionID then
      _SP.UIManager:EndTransition(TransitionID, 0, "Scenario_WaitPlayerLITransition")
      self.WaitPlayerLITransitionID = nil
      self.CurPendingTransitionID = nil
      self.CurPendingTransitionTime = nil
    end
    self.CurPendingIndex = Index
    self:OnWaitPlayerLITransition(CameraLocation)
    local NPCModule = self.ScenarioModule:GetOtherSubModule("NPCFlow")
    if NPCModule then
      local NPCFlowManager = NPCModule:GetSubModuleSystem("NPCFlowManager")
      if NPCFlowManager and CameraRotator then
        local CameraTransform = _SP.TypeConversion.NewTransform(CameraLocation, CameraRotator)
        NPCFlowManager:SetTempCameraTransform(CameraTransform)
      end
    end
  end
end

function BScenarioPlayer:OnSequenceCameraLocationUpdateFinish(SequenceID, CameraLocation, Index)
  if SequenceID ~= self.BSequenceId then
    return
  end
  if not Index then
    return
  end
  self.PendingIndex[Index] = nil
  if self.CurPendingIndex == Index then
    self.CurPendingIndex = nil
    self.CurPendingTransitionTime = nil
    if self.CurPendingTransitionID then
      _SP.UIManager:EndTransition(self.CurPendingTransitionID, 0, "Scenario_WaitPlayerLITransition")
      self.CurPendingTransitionID = nil
    end
  end
end

function BScenarioPlayer:UnRegisterPlayerLITransitionEvent()
  if self.PendingIndex and self.CurPendingIndex and self.CurPendingIndex > 1 and self.PendingIndex[self.CurPendingIndex] then
    self.CurPendingTransitionID = self.WaitPlayerLITransitionID
    self.CurPendingTransitionTime = os.clock()
    self.WaitPlayerLITransitionID = nil
  end
  BScenarioPlayer.Super.UnRegisterPlayerLITransitionEvent(self)
end

function BScenarioPlayer:OnSequenceEvent(EventID)
  if self.Status ~= self.StatusEnum.Playing then
    return
  end
  self.CurrentEventID = EventID
  if self.JumpToEventId == EventID then
    if self.DelayOpenUITimers then
      for timer, _ in pairs(self.DelayOpenUITimers) do
        timer:Reset()
      end
      self:RecycleParamTable(self.DelayOpenUITimers)
      self.DelayOpenUITimers = self:GetParamTable()
    end
    self.JumpToEventId = nil
  end
  self:LogDetail(tostring(UE.USPGameLuaFunctionLibrary.FrameNumber()) .. " ScenarioPlayerBase:OnSequenceEvent " .. tostring(EventID))
  local Node = self.EventID2Node[EventID]
  if Node and self.NodeContentTable[Node.NodeContent] then
    local NodeId = Node.ID
    local NodeContent = self.NodeContentTable[Node.NodeContent]
    if Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.FadeOut then
      if self.FadeOutCallback then
        self.FadeOutCallback:Broadcast()
      end
    elseif Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.ShowBlackBorder then
      if self.ScenarioUISys then
        self.ScenarioUISys:PrepareBlackBorderFadeOut()
        self.ShowBlackBorder = true
      end
    elseif Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.HideBlackBorder then
      if self.ScenarioUISys then
        self.ScenarioUISys:ShowBlackBorderFadeOut()
        self.ShowBlackBorder = false
      end
    elseif Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.OneShotOutPrepare then
      if self.SequenceManager.BScenario_TriggerOneShotOutPrepareEvent then
        self.SequenceManager:BScenario_TriggerOneShotOutPrepareEvent(self.BSequenceId, NodeContent.CharacterPosition, NodeContent.CharacterRotation)
        self:RoleInScenarioStatusChange(self.ScenarioSys.RoleInScenarioStatus.OneShotOutPrepare, NodeContent)
      end
    elseif Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.OneShotOutStartBattle then
      _SP.Logger.LogWithGFrameNumber("ScenarioPlayerBase:OnSequenceEvent OneShotOutStartBattle " .. tostring(EventID))
      local ProcessByGameplayFight = false
      local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
      local BattleFieldSystem = BattleFieldModule and BattleFieldModule:GetSubModuleSystem("BattleFieldSystem")
      if nil ~= BattleFieldSystem and BattleFieldSystem.bIsPlayingGameplayStageScenario then
        BattleFieldSystem:OnSequenceEnd()
        ProcessByGameplayFight = true
        _SP.Logger.LogWithGFrameNumber("ScenarioPlayerBase:OnSequenceEvent OneShotOutStartBattle is processed by BattleFieldSystem:OnSequenceEnd")
      end
      if not ProcessByGameplayFight then
        local NPCEBModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
        if NPCEBModule then
          _SP.Logger.LogWithGFrameNumber("ScenarioPlayerBase:OnSequenceEvent OneShotOutStartBattle call NPCEnterBattleModule to start battle")
          local BattleMonsterOneShotOutStartNodeContentID
          local BattleMonsterOneShotOutStartFrameNumber = 0
          for _, v in pairs(self.NodeTable) do
            if v.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.BattleMonsterOneShotOutStart and (not BattleMonsterOneShotOutStartNodeContentID or BattleMonsterOneShotOutStartFrameNumber > v.FrameNumber) then
              BattleMonsterOneShotOutStartNodeContentID = v.NodeContent
              BattleMonsterOneShotOutStartFrameNumber = v.FrameNumber
            end
          end
          local BattleMonsterOneShotOutStartNodeContent = BattleMonsterOneShotOutStartNodeContentID and self.NodeContentTable[BattleMonsterOneShotOutStartNodeContentID]
          NPCEBModule:ReleaseManualWaiting_StartBattle(not BattleMonsterOneShotOutStartNodeContent or not BattleMonsterOneShotOutStartNodeContent.BattleMonsterBindIDs or 0 == #BattleMonsterOneShotOutStartNodeContent.BattleMonsterBindIDs)
        else
          _SP.Logger.LogError("ScenarioPlayerBase:OnSequenceEvent OneShotOutStartBattle failed to get NPCEnterBattleModule")
        end
      end
    elseif Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.OneShotOutPreStart then
      if self.SequenceManager.BScenario_TriggerOneShotOutPreStartEvent then
        self.SequenceManager:BScenario_TriggerOneShotOutPreStartEvent(self.BSequenceId, NodeContent.CharacterPosition, NodeContent.CharacterRotation)
        self:RoleInScenarioStatusChange(self.ScenarioSys.RoleInScenarioStatus.OneShotOutPreStart, NodeContent)
      end
    elseif Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.OneShotOutStart then
      self:SwitchDisableStateBOneShotOut()
      self.SequenceManager:BScenario_TriggerOneShotOutStartEvent(self.BSequenceId, NodeContent.CharacterPosition, NodeContent.CharacterRotation)
      self:RoleInScenarioStatusChange(self.ScenarioSys.RoleInScenarioStatus.OneShotOutStart, NodeContent)
    elseif Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.OneShotOutEnd then
      self.SequenceManager:BScenario_TriggerOneShotOutEndEvent(self.BSequenceId, NodeContent.CharacterPosition, NodeContent.CharacterRotation)
      self:RoleInScenarioStatusChange(self.ScenarioSys.RoleInScenarioStatus.OneShotOutEnd, NodeContent)
    elseif Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.BattleMonsterOneShotOutStart then
      self.BattleMonsterBindIDs = NodeContent.BattleMonsterBindIDs
      if nil == self.BattleMonsterBindIDs then
        self:LogDetail("BScenarioPlayer:OnSequenceEvent BattleMonsterOneShotOutStart BattleMonsterBindIDs is nil", self.LogVerbosity.Warning)
      end
      local BattleMonsterIDs = NodeContent.BattleMonsterIDs
      local BattleMonsterLocations = NodeContent.BattleMonsterLocations
      local BattleMonsterRotation = NodeContent.BattleMonsterRotation
      local ScenarioPlayerManager = self:GetScenarioPlayerManager()
      if not self.BattleFieldModule then
        self.BattleFieldModule = self.ScenarioModule:GetOtherSubModule("BattleFieldModule")
      end
      if self.BattleMonsterBindIDs and #self.BattleMonsterBindIDs > 0 and BattleMonsterIDs and #BattleMonsterIDs > 0 and #self.BattleMonsterBindIDs == #BattleMonsterIDs and self.BattleFieldModule and ScenarioPlayerManager then
        self.CreateBattleMonsterForPerformanceHandle = self.BattleFieldModule:RegisterCreateBattleMonsterForPerformanceDelegate(self, self.OnCreateBattleMonsterForPerformance)
        local ids = self:GetParamTable()
        local trans = self:GetParamTable()
        local ClapperTransform = ScenarioPlayerManager:GetClapperTransform(self.ScenarioInstanceID)
        local ZeroVector = UE.FVector(0, 0, 0)
        local ZeroRotator = UE.FRotator(0, 0, 0)
        for i = 1, #BattleMonsterIDs do
          local Position = BattleMonsterLocations and BattleMonsterLocations[i]
          local Rotator = BattleMonsterRotation and BattleMonsterRotation[i]
          local FTransform = _SP.TypeConversion.NewTransform(Position and _SP.TypeConversion.toUEVector(Position) or ZeroVector, Rotator and _SP.TypeConversion.toUERotator(Rotator) or ZeroRotator)
          table.insert(trans, FTransform * ClapperTransform)
          table.insert(ids, BattleMonsterIDs[i])
        end
        self.BattleFieldModule:RequireBattleMonsterForPerformance(ids, trans)
        self:RecycleParamTable(ids)
        self:RecycleParamTable(trans)
      end
    elseif Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.BattleMonsterOneShotOutEnd then
      if self.BattleMonsterBindIDs and #self.BattleMonsterBindIDs > 0 then
        for i = 1, #self.BattleMonsterBindIDs do
          self.SequenceManager:BScenario_UnbindCommonActor(self.BSequenceId, self.BattleMonsterBindIDs[i])
        end
      end
      self:UnRegisterCreateBattleMonsterForPerformanceDelegate()
      if self.BattleFieldModule then
        self.BattleFieldModule:FinishPerformanceInBattle()
      end
      local bExistOneShotOutEnd = false
      for _, v in pairs(self.NodeTable) do
        if v.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.OneShotOutEnd then
          bExistOneShotOutEnd = true
          break
        end
      end
      if not bExistOneShotOutEnd then
        self:RoleInScenarioStatusChange(self.ScenarioSys.RoleInScenarioStatus.OneShotOutEnd, NodeContent)
      end
    elseif Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.QTEStart then
      if self.QTEHandle then
        if self:IsBReduceScenario() and self.CurrentQTEType and self.CurrentQTEType == BScenarioQTEType.Loop and self.IsAutoPlay then
          self:TryJumpToCurrentQTEEnd()
        end
        return
      end
      local QTEStartEnd = self.QTEStartEnd[1]
      if not QTEStartEnd then
        return
      end
      table.remove(self.QTEStartEnd, 1)
      if not self.JumpToEventId then
        self.CurrentQTEType = QTEStartEnd[3]
        if self.CurrentQTEType == BScenarioQTEType.Loop then
          if self:IsBReduceScenario() and self.IsAutoPlay and self.EventID2Node and QTEStartEnd[2] and self.EventID2Node[QTEStartEnd[2]] then
            self:BScenarioJumpToNode(self.EventID2Node[QTEStartEnd[2]])
          else
            self.QTEHandle = self.SequenceManager:BScenario_StartQTE(self.BSequenceId, QTEStartEnd[1], QTEStartEnd[2])
          end
        elseif self.CurrentQTEType == BScenarioQTEType.Slow then
          self.SequenceManager:SetSPSequencePlayRate(self.BSequenceId, QTEStartEnd[4])
          self.QTEHandle = 1
        end
        self.bJumpToQTEEnd = QTEStartEnd[5]
        self.curQTEEndID = QTEStartEnd[2]
      end
      self:RecycleParamTable(QTEStartEnd)
    elseif Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.QTEEnd then
      self.bJumpToQTEEnd = false
      self.curQTEEndID = nil
      if not self.QTEHandle then
        self:SkipQTE()
      elseif self.CurrentQTEType == BScenarioQTEType.Slow then
        self:SkipQTE()
      else
        return
      end
    end
    local IsTargetSkipToNodeID = self.TargetSkipToNodeID and self.TargetSkipToNodeID == NodeId
    if IsTargetSkipToNodeID then
      self.IsPlayAudioAt2D = true
      self.SeekAudioAt2DFromPos = true
    else
      self.IsPlayAudioAt2D = 1 ~= self.NodeTable[NodeId].IsJumpNode
    end
    local TODModule = _SP.ModuleManager.CurrentModule.SubModules.TODModule
    local bTODChange = TODModule and NodeContent.TODPresetID and NodeContent.TODPresetID > 0
    if bTODChange then
      TODModule:SetTODByPreset(NodeContent.TODPresetID)
      self:OnSetTODByPreset(TODModule.SubSystems.TODSystem.TODPresetID)
    end
    self:PlayNode(NodeId)
    if IsTargetSkipToNodeID then
      self.TargetSkipToNodeID = nil
    end
    if not self.JumpToEventId then
      if Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.QTEEnd then
        if Node.NextNodes and #Node.NextNodes > 0 then
          local targetIndex = 1
          if self.curQTEEndSelectedNodeID then
            for k, v in pairs(Node.NextNodes) do
              if v == self.curQTEEndSelectedNodeID then
                targetIndex = k
                break
              end
            end
          end
          self.curQTEEndSelectedNodeID = nil
          local nodeID = Node.NextNodes[targetIndex]
          if nodeID and self.NodeTable[nodeID] then
            self:BScenarioJumpToNode(self.NodeTable[nodeID])
          end
        end
      elseif Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.Jump and Node.NextNodes and #Node.NextNodes > 0 then
        local nodeID = Node.NextNodes[1]
        if nodeID and self.NodeTable[nodeID] then
          self:BScenarioJumpToNode(self.NodeTable[nodeID])
        end
      end
    end
    if bTODChange then
      self:OnWaitProbeGIUpdate()
    end
  end
end

function BScenarioPlayer:TryJumpToCurrentQTEEnd()
  if not self.QTEHandle or not self.curQTEEndID then
    return false
  end
  if not self.EventID2Node or not self.EventID2Node[self.curQTEEndID] then
    return false
  end
  self.bJumpToQTEEnd = true
  self:SkipQTE()
  return true
end

function BScenarioPlayer:OnNextLineClick()
  if self.Status ~= self.StatusEnum.Playing then
    return
  end
  if not self:TryJumpToCurrentQTEEnd() then
    local NextNodeId = self:GetNextNode()
    local NextNode = NextNodeId and self.NodeTable and self.NodeTable[NextNodeId]
    if NextNode then
      self:BScenarioJumpToNode(NextNode)
    else
      for _, Node in pairs(self.NodeTable) do
        if Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.ScenarioEnd then
          self:BScenarioJumpToNode(Node)
          break
        end
      end
    end
  end
end

function BScenarioPlayer:OnAutoBtnClick(bAutoPlay)
  self:SetIsAutoPlay(bAutoPlay)
end

function BScenarioPlayer:SetIsAutoPlay(bAutoPlay)
  if not self.ScenarioModule then
    return
  end
  self.IsAutoPlay = true == bAutoPlay
  self.ScenarioModule.SubSystems.ScenarioSys:SetIsCTypeAutoPlay(self.IsAutoPlay)
  self.ScenarioModule.SubSystems.ScenarioSys:SetIsCTypeAutoChoose(self.IsAutoPlay)
end

function BScenarioPlayer:RoleInScenarioStatusChange(RoleInScenarioStatus, NodeContent)
  self.ScenarioSys:RoleInScenarioStatusChange(RoleInScenarioStatus, false, false, NodeContent.CharacterPosition, NodeContent.CharacterRotation)
end

function BScenarioPlayer:OnQTEStateChanged(bState, selectedNodeID)
  if bState then
  elseif self.QTEHandle then
    if self.CurrentQTEType == BScenarioQTEType.Loop then
      if self.WaitingToSkip then
        self.WaitingToFinishQTE = true
        self.QTESelectedNodeID = selectedNodeID
        return
      end
      self.SequenceManager:BScenario_FinishQTE(self.BSequenceId, self.QTEHandle)
      self.QTEHandle = nil
      self.CurrentQTEType = nil
    elseif self.CurrentQTEType == BScenarioQTEType.Slow then
      self.SequenceManager:SetSPSequencePlayRate(self.BSequenceId, 1)
      self.QTEHandle = nil
      self.CurrentQTEType = nil
    end
    self.QTESelectedNodeID = nil
    self.curQTEEndSelectedNodeID = selectedNodeID
    local eventID = self.curQTEEndID
    self.curQTEEndID = nil
    if self.bJumpToQTEEnd then
      self.bJumpToQTEEnd = false
      local QTEEndNode = eventID and self.EventID2Node and self.EventID2Node[eventID]
      if QTEEndNode then
        self:BScenarioJumpToNode(QTEEndNode)
      end
    end
  end
end

function BScenarioPlayer:PlayAudio(NodeContent)
  if not NodeContent then
    return
  end
  if self.IsPlayAudioAt2D then
    local bJumpToJumpNode = not self.JumpToEventId and self.SeekAudioAt2DFromPos
    local NodeAudioData = NodeContent and self:GetNodeAudioData(NodeContent)
    local AudioAt2DIDs = NodeAudioData and NodeAudioData.AudioAt2DIDs
    if AudioAt2DIDs and #AudioAt2DIDs > 0 and AudioAt2DIDs[1] > 0 then
      self.PlayAudioAt2DTimeID = AudioAt2DIDs[1]
      self.PlayAudioAt2DTime = self.SequenceManager:GetSequenceEventExecuteTime(self.BSequenceId, self.CurrentEventID)
    elseif bJumpToJumpNode and self.PlayAudioAt2DTimeID then
      local curTime = self.SequenceManager:GetSequenceEventExecuteTime(self.BSequenceId, self.CurrentEventID)
      local passTime = curTime - self.PlayAudioAt2DTime
      _SP.AudioUtil.SeekToPosition(self.PlayAudioAt2DTimeID, self.CurrentAudioAt2DPlayID, passTime * 1000)
      self:LogDetail(string.format("BScenarioPlayer--Audio:SeekToPosition: AudioId: %s, PlayId: %s, passTime: %s", self.PlayAudioAt2DTimeID, self.CurrentAudioAt2DPlayID, passTime))
    end
    if bJumpToJumpNode and self.bSeekMusic then
      local curTime = self.SequenceManager:GetSequenceEventExecuteTime(self.BSequenceId, self.CurrentEventID)
      _SP.AudioUtil.SeekBGMToPosition(curTime * 1000)
      self:LogDetail(string.format("BScenarioPlayer--Audio:SeekBGMToPosition: passTime: %s", curTime))
    end
  end
  self.SeekAudioAt2DFromPos = false
  BScenarioPlayer.Super.PlayAudio(self, NodeContent)
end

function BScenarioPlayer:StopGlobalAudioAt2D()
end

function BScenarioPlayer:PlayESAudioAt2D(AudioType, AudioID)
  if self.JumpToEventId then
    return
  end
  return BScenarioPlayer.Super.PlayESAudioAt2D(self, AudioType, AudioID)
end

function BScenarioPlayer:CheckCloseSkipUI(NodeId)
  if self.Status ~= self.StatusEnum.Playing then
    return
  end
  local NodeIDToRemove
  for i, Node in ipairs(self.SkipToNodes) do
    if Node.ID == NodeId then
      NodeIDToRemove = i
      break
    end
  end
  if NodeIDToRemove then
    table.remove(self.SkipToNodes, NodeIDToRemove)
    local NextSkip, _ = next(self.SkipToNodes)
    if not NextSkip then
      self.ScenarioUISys:SetSkipState(false, self.DefaultUIStyle)
    end
  end
  if self.CurrentSkipToNodeID == NodeId and self:IsSkipUIOpened() then
    self:CloseSkipUI()
  end
end

function BScenarioPlayer:PlayNode(nodeId)
  self:CheckSectionStreamingSource(nodeId)
  BScenarioPlayer.Super.PlayNode(self, nodeId)
  local Node = self.NodeTable[nodeId]
  local NodeContentType = _SP.DataManager.DataEnumTypeConfig.NodeContentType
  if Node and (Node.NodeContentType == NodeContentType.QTEStart or Node.NodeContentType == NodeContentType.QTEEnd) then
    self:PlayAudio(self.NodeContentTable[Node.NodeContent])
  end
  self:CheckCloseSkipUI(nodeId)
end

function BScenarioPlayer:GetNextNodeByTime(NodeID)
  if not self.NodeTable or not NodeID then
    return nil
  end
  local CurrentNode = self.NodeTable[NodeID]
  if not CurrentNode then
    return nil
  end
  if not self.SortedNodeIDs then
    self.SortedNodeIDs = {}
    for ID, Node in pairs(self.NodeTable) do
      if Node then
        table.insert(self.SortedNodeIDs, ID)
      end
    end
    table.sort(self.SortedNodeIDs, function(NodeID1, NodeID2)
      local Node1 = self.NodeTable[NodeID1]
      local Node2 = self.NodeTable[NodeID2]
      local Frame1 = Node1 and Node1.FrameNumber or 0
      local Frame2 = Node2 and Node2.FrameNumber or 0
      if Frame1 == Frame2 then
        return NodeID1 < NodeID2
      end
      return Frame1 < Frame2
    end)
  end
  for i, SortedNodeID in ipairs(self.SortedNodeIDs) do
    if SortedNodeID == NodeID then
      local nextIndex = 1
      while true do
        local targetNodeID = self.SortedNodeIDs[i + nextIndex]
        if not targetNodeID or not self.NodeTable[targetNodeID] then
          return nil
        end
        local targetNodeTable = self.NodeTable[targetNodeID]
        if not CurrentNode.FrameNumber and targetNodeTable.FrameNumber then
          return targetNodeID
        end
        if targetNodeTable.FrameNumber and CurrentNode.FrameNumber and targetNodeTable.FrameNumber > CurrentNode.FrameNumber then
          return targetNodeID
        end
        nextIndex = nextIndex + 1
      end
    end
  end
  return nil
end

function BScenarioPlayer:GetNextNode()
  if not self.NodeTable then
    return nil
  end
  local CurrentNode = self.CurrentNode and self.NodeTable[self.CurrentNode]
  if CurrentNode and CurrentNode.NextNodes and #CurrentNode.NextNodes > 0 then
    local NextNodeID = CurrentNode.NextNodes[1]
    if NextNodeID and self.NodeTable[NextNodeID] then
      return NextNodeID
    end
  end
  if not self.SortedNodeIDs then
    self.SortedNodeIDs = {}
    for NodeID, Node in pairs(self.NodeTable) do
      if Node then
        table.insert(self.SortedNodeIDs, NodeID)
      end
    end
    table.sort(self.SortedNodeIDs, function(NodeID1, NodeID2)
      local Node1 = self.NodeTable[NodeID1]
      local Node2 = self.NodeTable[NodeID2]
      local Frame1 = Node1 and Node1.FrameNumber or 0
      local Frame2 = Node2 and Node2.FrameNumber or 0
      if Frame1 == Frame2 then
        return NodeID1 < NodeID2
      end
      return Frame1 < Frame2
    end)
  end
  if not self.CurrentNode then
    return nil
  end
  for i, NodeID in ipairs(self.SortedNodeIDs) do
    if NodeID == self.CurrentNode then
      local nextIndex = 1
      while true do
        local targetNodeID = self.SortedNodeIDs[i + nextIndex]
        if not targetNodeID or not self.NodeTable[targetNodeID] then
          return nil
        end
        local targetNodeTable = self.NodeTable[targetNodeID]
        if not CurrentNode.FrameNumber and targetNodeTable.FrameNumber then
          return targetNodeID
        end
        if targetNodeTable.FrameNumber and CurrentNode.FrameNumber and targetNodeTable.FrameNumber > CurrentNode.FrameNumber then
          return targetNodeID
        end
        nextIndex = nextIndex + 1
      end
      return nil
    end
  end
  return nil
end

function BScenarioPlayer:GetSectionStreamingSourceNextNodes(NodeID, NodeTable)
  if NodeTable and NodeTable.NextNodes and #NodeTable.NextNodes > 0 then
    return NodeTable.NextNodes
  end
  local NextNodeID = self:GetNextNodeByTime(NodeID)
  if NextNodeID then
    return {NextNodeID}
  end
  return nil
end

function BScenarioPlayer:Stop()
  self:ClearSortedNodeIDs()
  BScenarioPlayer.Super.Stop(self)
  if self.FadeOutCallback then
    self.FadeOutCallback:Broadcast()
  end
end

function BScenarioPlayer:GetScenarioEndTime()
  if self.CachedScenarioEndTime then
    return self.CachedScenarioEndTime
  end
  local Node = self.NodeTable and self.NodeTable[ScenarioEndNodeID]
  local EventId = Node and tonumber(Node.NodeDriveEventKey)
  if not (EventId and self.BSequenceId) or not self.SequenceManager then
    return nil
  end
  if not self.SequenceManager:IsSequencePlaying(self.BSequenceId) then
    return nil
  end
  local EndTime = self.SequenceManager:GetSequenceEventExecuteTime(self.BSequenceId, math.floor(EventId))
  if not EndTime or EndTime < 0 then
    self:LogDetail(string.format("BScenarioPlayer:GetScenarioEndTime failed, EventID: %s", tostring(EventId)), self.LogVerbosity.Warning)
    return nil
  end
  self.CachedScenarioEndTime = EndTime
  return EndTime
end

function BScenarioPlayer:OnExit()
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
      local endtime = self:GetScenarioEndTime()
      if endtime then
        local startTime = math.max(0, self.PlayAudioAt2DTime or 0)
        local passTime = math.max(0, endtime - startTime) * 1000
        _SP.AudioUtil.SeekToPosition(self.PlayAudioAt2DTimeID, self.CurrentAudioAt2DPlayID, passTime)
        self:LogDetail(string.format("BScenarioPlayer--OnExit Audio:SeekToPosition: AudioId: %s, PlayId: %s, passTime: %s", self.PlayAudioAt2DTimeID, self.CurrentAudioAt2DPlayID, passTime))
      end
    end
  end
  self:UnRegisterSectionStreamingSourceEvent()
  self.SectionStreamingSourceState = nil
  self:ClearSortedNodeIDs()
  self:TryHideCurrentLine()
  if self.ScenarioUISys then
    self.ScenarioUISys:HideBPlayerBlackBorder()
    if self.UpAndDownFadeOut then
      local TransitionTime = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "BlackBorderFadeOutTime")) or 3
      self.ScenarioUISys:ShowBlackBorderFadeOut(TransitionTime)
    elseif self.ShowBlackBorder then
      self.ScenarioUISys:ShowBlackBorderFadeOut()
    end
  end
  self:UnRegisterCreateBattleMonsterForPerformanceDelegate()
  self:UnRegisterSequenceCameraLocationUpdateLuaCallback()
  if nil ~= self.SequenceManager then
    self.SequenceManager:UnRegisterSequenceEventDelegate(self.BSequenceId, self.OnSequenceEventHandle)
    self.SequenceManager:UnRegisterSequenceCameraLocationUpdateFinishDelegate(self.BSequenceId, self.OnSequenceCameraLocationUpdateFinishHandle)
    self.SequenceManager:UnRegisterSPSequenceStopedCallback(self.SPSequenceStoppedEventHandle)
    self.SequenceManager = nil
  end
  if self.OnQTEStateChanged_Handle then
    self.ScenarioUISys:UnRegisterQTEStateChangedEvent(self.OnQTEStateChanged_Handle)
    self.OnQTEStateChanged_Handle = nil
  end
  if self.OnNextLineClickBindId then
    self.ScenarioUISys:UnRegisterOnNextLineClickedEvent(self.OnNextLineClickBindId)
    self.OnNextLineClickBindId = nil
  end
  if self.OnAutoBtnClickBindId then
    self.ScenarioUISys:UnRegisterOnAutoBtnClickedEvent(self.OnAutoBtnClickBindId)
    self.OnAutoBtnClickBindId = nil
  end
  self.ScenarioSys.MultiCastDelegate_OnScenarioWorldStateChanged:Broadcast(false, self.ScenarioType)
end

function BScenarioPlayer:UnRegisterSequenceCameraLocationUpdateLuaCallback()
  if not self.SequenceManager then
    return
  end
  if self.bUseSequenceCameraLocationUpdateLuaCallback then
    local UESPSequenceManager = self.SequenceManager:GetUESPSequenceManager()
    if nil ~= UESPSequenceManager and nil ~= UESPSequenceManager.UnRegisterSequenceCameraLocationUpdateLuaCallback_CPP then
      UESPSequenceManager:UnRegisterSequenceCameraLocationUpdateLuaCallback_CPP(self.BSequenceId)
    end
    self.bUseSequenceCameraLocationUpdateLuaCallback = nil
  end
  self.SequenceCameraLocationUpdateLuaCallback = nil
  local TransitionID = self.WaitPlayerLITransitionID or self.CurPendingTransitionID
  if TransitionID then
    _SP.UIManager:EndTransition(TransitionID, 0, "Scenario_WaitPlayerLITransition")
    self.WaitPlayerLITransitionID = nil
    self.CurPendingTransitionID = nil
    self.CurPendingTransitionTime = nil
  end
end

function BScenarioPlayer:UnRegisterCreateBattleMonsterForPerformanceDelegate()
  if self.BattleFieldModule and self.CreateBattleMonsterForPerformanceHandle then
    self.BattleFieldModule:UnRegisterCreateBattleMonsterForPerformanceDelegate(self.CreateBattleMonsterForPerformanceHandle)
  end
  self.CreateBattleMonsterForPerformanceHandle = nil
end

function BScenarioPlayer:OnCurrentNodeEnd(isOptionNode)
  self:PostCurrentNodeEnd()
end

function BScenarioPlayer:AddAsynLoadingTables()
  if not self.bTextFree then
    self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_TextTable" .. self.MainCharacterGenderShortName]] = "TextTable"
  end
end

function BScenarioPlayer:TryShowOneLine(NodeContent)
  if self.JumpToEventId then
    self:TryHideCurrentLine()
    return
  end
  BScenarioPlayer.Super.TryShowOneLine(self, NodeContent)
  if self.CurrentShowLine and self.ScenarioUISys and not self:IsBReduceScenario() then
    local NodeContentTime = self:GetNodeContentTime(NodeContent)
    self.ScenarioUISys:SetPlayerContentTimer(NodeContentTime or 0)
  end
end

function BScenarioPlayer:TryHideCurrentLine()
  local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
  if ScenarioUISys then
    if ScenarioUISys.PlayerContentTimer and ScenarioUISys.PlayerContentTimer:IsStart() then
      ScenarioUISys:ResetPlayerContentTimer()
    end
    ScenarioUISys:HideCurrentLine()
  end
end

function BScenarioPlayer:SendAudioInfo(EventID)
  if not self.PlayAudioAt2DTimeID and EventID and EventID > 0 then
    self.PlayAudioAt2DTimeID = EventID
    self.PlayAudioAt2DTime = self.SequenceManager:GetSequencePlayingTime(self.BSequenceId)
  end
end

function BScenarioPlayer:SwitchDisableStateNormal()
  if self.ScenarioSys then
    self.ScenarioSys:ResetPOIVisibility()
  end
  if self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].bOverrideNormalPOIVisible == true then
    self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.BNormal, self.InstanceConfigTable[1].NormalVisiblePOIs or {})
  else
    self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.BNormal)
  end
end

function BScenarioPlayer:SwitchDisableStateBigWorldNormal()
  self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.BigWorldNormal)
end

function BScenarioPlayer:SwitchDisableStateBOneShotOut()
  if self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].bOverrideOneShotOutPOIVisible == true then
    self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.BOneShotOut, self.InstanceConfigTable[1].OneShotOutVisiblePOIs or {})
  else
    self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.BOneShotOut)
  end
end

function BScenarioPlayer:GetAllStartTimeNode()
  if not self.AllStartTimeNode then
    self.AllStartTimeNode = self:GetParamTable()
    self:AddWaitRecycleParamTableName("AllStartTimeNode")
    for k, v in pairs(self.NodeTable) do
      if 0 == v.FrameNumber or v.NodeDriveType == _SP.DataManager.DataEnumTypeConfig.NodeDriveType.ScenarioStart then
        self.AllStartTimeNode[#self.AllStartTimeNode + 1] = v.NodeContent and self.NodeContentTable[v.NodeContent] or nil
      end
    end
  end
  return self.AllStartTimeNode
end

function BScenarioPlayer:Tick(RawDeltaTime, DeltaTime)
  BScenarioPlayer.Super.Tick(self, RawDeltaTime, DeltaTime)
  if self.CurPendingTransitionTime and os.clock() - self.CurPendingTransitionTime > 0.5 then
    self.CurPendingTransitionTime = nil
    if self.CurPendingTransitionID then
      _SP.UIManager:EndTransition(self.CurPendingTransitionID, 0, "Scenario_WaitPlayerLITransition")
      self.CurPendingTransitionID = nil
    end
  end
end

function BScenarioPlayer:PlayNodeScenarioEnd(nodeId)
  BScenarioPlayer.Super.PlayNodeScenarioEnd(self, nodeId)
  self.bPlayScenarioEnd = true
end

function BScenarioPlayer:OnSPSequenceStopped(InSequenceID)
  self:LogDetail(string.format("BScenarioPlayer:OnSPSequenceStopped: InSequenceID = %s, self.BSequenceId = %s", InSequenceID, self.BSequenceId))
  if InSequenceID ~= self.BSequenceId or self.bPlayScenarioEnd or self.bStopExit then
    return
  end
  self:LogDetail(string.format("BScenarioPlayer:OnSPSequenceStopped: not call PlayNodeScenarioEnd before, manually Stop Scenario. ScenarioID: %s", self.BSequenceId), self.LogVerbosity.Warning)
  if self.ScenarioSys and self.ScenarioSys:TryStartBlackFadeOut(self) then
    return
  end
  self:Exit()
end

function BScenarioPlayer:IsNodeCanParallel()
  return true
end

return BScenarioPlayer
