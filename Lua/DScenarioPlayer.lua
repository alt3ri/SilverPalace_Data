local DScenarioPlayer = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/CScenarioPlayer")

function DScenarioPlayer:OnConstruct(PlayerParams)
  DScenarioPlayer.Super.OnConstruct(self, PlayerParams)
  self.bEnableTimerFadeOut = false
  self.bEnableOneFrameOneNode = true
  self.bEnableViewLocation = false
  self.bIgnoreInitEmotionState = true
end

function DScenarioPlayer:InitComponent()
end

DScenarioPlayer.RecyclableTables = DScenarioPlayer.Super.Super.RecyclableTables

function DScenarioPlayer:OnInitialize()
  DScenarioPlayer.Super.Super.OnInitialize(self)
  DScenarioPlayer.RecyclableTables.SpeakerSlotID2SpeakerID = true
  self.SpeakerSlotID2SpeakerID = {}
  DScenarioPlayer.RecyclableTables.SpeakerID2InitSlotID = true
  self.SpeakerID2InitSlotID = {}
  DScenarioPlayer.RecyclableTables.SpeakerID2UID = true
  self.SpeakerID2UID = {}
  DScenarioPlayer.RecyclableTables.DelayBodyAnimationTimers = true
  self.DelayBodyAnimationTimers = self.DelayBodyAnimationTimers or {}
  DScenarioPlayer.RecyclableTables.DelayAnimationTimers = true
  self.DelayAnimationTimers = self.DelayAnimationTimers or {}
  DScenarioPlayer.RecyclableTables.DelayAnimStateTimers = true
  self.DelayAnimStateTimers = self.DelayAnimStateTimers or {}
  DScenarioPlayer.RecyclableTables.DelayPlotItemTimers = true
  self.DelayPlotItemTimers = self.DelayPlotItemTimers or {}
  DScenarioPlayer.RecyclableTables.DelayNiagaraTimers = true
  self.DelayNiagaraTimers = self.DelayNiagaraTimers or {}
  DScenarioPlayer.RecyclableTables.DelayTimers = true
  self.DelayTimers = self.DelayTimers or {}
  DScenarioPlayer.RecyclableTables.LoopAudioAt2DTimers = true
  self.LoopAudioAt2DTimers = self.LoopAudioAt2DTimers or {}
  table.insert(self.DelayTimers, self.DelayAnimStateTimers)
  table.insert(self.DelayTimers, self.DelayNiagaraTimers)
  table.insert(self.DelayTimers, self.DelayPlotItemTimers)
  table.insert(self.DelayTimers, self.DelayAnimationTimers)
  DScenarioPlayer.RecyclableTables.ReversePlotActorAction = true
  self.ReversePlotActorAction = self.ReversePlotActorAction or {}
  self:HasBubble()
  self.bDTickEnabled = true
  self.bShowBubble = false
  if self.InstanceConfigTable and self.InstanceConfigTable[1] then
    self.TemplateId = self.InstanceConfigTable[1].TemplateId or 0
  end
end

function DScenarioPlayer:OnLuaAssetsPrepared()
  DScenarioPlayer.Super.Super.OnLuaAssetsPrepared(self)
end

function DScenarioPlayer:PreInstantiatePlayer()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:InstantiateDPlayer(self.ScenarioInstanceID, self.TableId)
  end
  DScenarioPlayer.Super.PreInstantiatePlayer(self)
end

function DScenarioPlayer:Tick(RawDeltaTime, DeltaTime)
  if not self.bDTickEnabled and self.Status == self.StatusEnum.AssetsLoadingLua then
    if self.ScenarioLuaAssetsFlow ~= nil then
      self.ScenarioLuaAssetsFlow:Tick(DeltaTime)
    end
    if nil ~= self.ScenarioPrepareCPPPlayerFlow then
      self.ScenarioPrepareCPPPlayerFlow:Tick(DeltaTime)
    end
  end
  if self.Status == self.StatusEnum.Playing then
    self:TickCollisionFadeCheck()
    self:DrawDebugInfo()
  end
  if not self.bDTickEnabled or self.Status == self.StatusEnum.Pause then
    return
  end
  DScenarioPlayer.Super.Tick(self, RawDeltaTime, DeltaTime)
  if self.Status == self.StatusEnum.Playing and self.LoopAudioAt2DTimers then
    for _, LoopInfo in pairs(self.LoopAudioAt2DTimers) do
      LoopInfo.Timer:TickEvent(DeltaTime)
    end
  end
end

function DScenarioPlayer:TickCollisionFadeCheck()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:TickCollisionFadeCheck(self.ScenarioInstanceID)
  end
end

function DScenarioPlayer:DrawDebugInfo()
end

function DScenarioPlayer:PrePlay()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:Play(self.ScenarioInstanceID)
  end
  self:UpdateSpeakerID2UID()
  self:SetObserveInfoOverride()
  self:SetRainyWetness()
end

function DScenarioPlayer:UpdateSpeakerID2UID()
  local SpeakerID2UID = UE.TMap(0, 0)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:GetSpeakerID2UID(self.ScenarioInstanceID, SpeakerID2UID)
  end
  local SpeakerCPPDataStatus = nil ~= SpeakerID2UID
  self.SpeakerID2UID = SpeakerCPPDataStatus and SpeakerID2UID:ToTable() or {}
  local SpeakerLuaDataStatus = nil == self.SpeakerID2UID
  if SpeakerLuaDataStatus then
    self.SpeakerID2UID = {}
  end
end

function DScenarioPlayer:SetObserveInfoOverride()
  if not self.SpeakerID2UID then
    return
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  if not self.ScenarioSys then
    return
  end
  for SpeakerID, SpeakerUID in pairs(self.SpeakerID2UID) do
    local Info = self.ScenarioSys:GetDScenarioInstanceConfigObserve(self.ScenarioInstanceID, SpeakerID)
    if Info and ScenarioPlayerManager.SetObserveInfoOverride then
      ScenarioPlayerManager:SetObserveInfoOverride(self.ScenarioInstanceID, SpeakerUID, Info.SubRegionID, Info.AvatarGroupID)
    end
  end
end

function DScenarioPlayer:PostPlay()
  DScenarioPlayer.Super.Super.PostPlay(self)
end

function DScenarioPlayer:GetNodeContentTime(NodeContent)
  if not NodeContent then
    return
  end
  local ContentTime = NodeContent.ContentTime
  if nil == ContentTime or 0 == ContentTime then
    return ContentTime
  end
  local AudioTransTypes, AudioTransTimes = self:GetNodeAudioTransData(NodeContent)
  if not AudioTransTypes or not AudioTransTimes then
    return ContentTime
  end
  local CurAudioTransType = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage)
  if CurAudioTransType == _SP.DataManager.DataEnumTypeConfig.VoiceTypeEnum.c_zh then
    return ContentTime
  end
  for Ndx, AudioTransType in ipairs(AudioTransTypes) do
    if AudioTransType == CurAudioTransType then
      return math.max(ContentTime, AudioTransTimes[Ndx])
    end
  end
  return ContentTime
end

function DScenarioPlayer:GetNodeContentSpeedScale(NodeContent)
  return 1.0
end

function DScenarioPlayer:OnSkip()
end

function DScenarioPlayer:CanNodeEndByTimer()
  return true
end

function DScenarioPlayer:OnExit()
  self:ClearLoopAudioAt2DTimers()
  self:StopGlobalAudioAt2D()
  if self.DelayTimers then
    for _, DelayTimers in ipairs(self.DelayTimers) do
      for Timer, _ in pairs(DelayTimers) do
        Timer:Reset()
        DelayTimers[Timer] = nil
      end
    end
  end
  self.PendingNodeContent = nil
  self:ReleaseAllCppObject()
  for _, NodeData in pairs(self.PlayerCachedData) do
    self:RecycleParamTable(NodeData.AnimStateHandles)
    self:RecycleParamTable(NodeData.AnimActionHandles)
    self:RecycleParamTable(NodeData.BodyAnimationHandles)
    self:RecycleParamTable(NodeData.PlotItemHandles)
    self:RecycleParamTable(NodeData.NiagaraHandles)
    self:RecycleParamTable(NodeData)
  end
  for k, _ in pairs(self.PlayerCachedData) do
    self.PlayerCachedData[k] = nil
  end
end

function DScenarioPlayer:TryRegisterAudioAt2DLoop(AudioID, bNotInterrupt, SpeakerID, SpeakerSocket, LoopTime, LoopKey)
  if not bNotInterrupt or type(LoopTime) ~= "number" or LoopTime <= 0 then
    return true
  end
  if not LoopKey then
    return true
  end
  if self.LoopAudioAt2DTimers[LoopKey] then
    return false
  end
  local Timer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
  Timer:Bind(self, self.OnLoopAudioAt2DTimer, LoopKey)
  Timer:Start(true, LoopTime)
  self.LoopAudioAt2DTimers[LoopKey] = {
    Timer = Timer,
    PlayingIDs = {},
    AudioID = AudioID,
    bNotInterrupt = bNotInterrupt,
    SpeakerID = SpeakerID,
    SpeakerSocket = SpeakerSocket,
    LoopTime = LoopTime
  }
  return true
end

function DScenarioPlayer:OnLoopAudioAt2DTimer(LoopKey)
  local AudioInfo = self.LoopAudioAt2DTimers and self.LoopAudioAt2DTimers[LoopKey]
  if not AudioInfo or self.bRecycled or self.Status == self.StatusEnum.UnLoadAssets then
    return
  end
  self:StopLoopAudioPlayIDs(AudioInfo)
  DScenarioPlayer.Super.Super.PlayAudioAt2DOnce(self, AudioInfo.AudioID, AudioInfo.bNotInterrupt, AudioInfo.SpeakerID, AudioInfo.SpeakerSocket, AudioInfo.LoopTime, LoopKey)
end

function DScenarioPlayer:OnAudioAt2DLoopPlayStarted(LoopKey, PlayID, SpeakerID)
  local AudioInfo = self.LoopAudioAt2DTimers and self.LoopAudioAt2DTimers[LoopKey]
  if not AudioInfo or type(PlayID) ~= "number" or PlayID <= 0 then
    return
  end
  for ActivePlayID in pairs(AudioInfo.PlayingIDs) do
    if not _SP.AudioUtil.IsPlayingIDActive(ActivePlayID) then
      AudioInfo.PlayingIDs[ActivePlayID] = nil
    end
  end
  AudioInfo.PlayingIDs[PlayID] = SpeakerID or 0
end

function DScenarioPlayer:StopLoopAudioPlayIDs(AudioInfo)
  for PlayID, SpeakerID in pairs(AudioInfo.PlayingIDs or {}) do
    self:StopAudioPlayID(PlayID, SpeakerID)
  end
  AudioInfo.PlayingIDs = {}
end

function DScenarioPlayer:ClearLoopAudioAt2DTimers()
  if not self.LoopAudioAt2DTimers then
    return
  end
  for LoopKey, LoopInfo in pairs(self.LoopAudioAt2DTimers) do
    local Timer = LoopInfo.Timer
    Timer:Reset()
    Timer:UnBind()
    self:StopLoopAudioPlayIDs(LoopInfo)
    self.LoopAudioAt2DTimers[LoopKey] = nil
  end
end

function DScenarioPlayer:PlayAudio_Plot(NodeContent)
  if not NodeContent then
    return
  end
  local NodeAudioData = self:GetNodeAudioData(NodeContent)
  local AudioPlotID = self:ResolveAudioPlotIDForPlay(NodeContent, NodeAudioData)
  local SpeakerID = NodeContent.SpeakerID or 0
  local SpeakerUID = self.SpeakerID2UID and self.SpeakerID2UID[SpeakerID] or 0
  if AudioPlotID > 0 and SpeakerUID > 0 then
    self:StopGlobalAudioAt2D()
    local PlayingID = _SP.AudioUtil.PlayAudioByActorIDSync(AudioPlotID, UE.ESPActorType.e_at_PlotActor, SpeakerUID, true)
    if type(PlayingID) == "number" and PlayingID > 0 then
      self.GlobalAudioAt2DPlayID = PlayingID
    end
  end
end

function DScenarioPlayer:StopGlobalAudioAt2D()
  local PlayingID = self.GlobalAudioAt2DPlayID
  self.GlobalAudioAt2DPlayID = nil
  if type(PlayingID) == "number" and PlayingID > 0 then
    _SP.AudioUtil.StopPlayAudio(PlayingID)
  end
end

function DScenarioPlayer:NeedCacheAudioIDList(bNotInterrupt, LoopTime)
  if not bNotInterrupt then
    return true
  elseif nil ~= LoopTime and 0 == LoopTime then
    return true
  end
  return false
end

function DScenarioPlayer:Stop()
  self:ClearLoopAudioAt2DTimers()
  DScenarioPlayer.Super.Super.Stop(self)
end

function DScenarioPlayer:UnloadAssets()
  self:ClearLoopAudioAt2DTimers()
  DScenarioPlayer.Super.Super.UnloadAssets(self)
end

function DScenarioPlayer:GetNodeContentData(NodeContent)
  local NodeData = self.PlayerCachedData[NodeContent.ID]
  if not NodeData then
    NodeData = self:GetParamTable()
    self:GetNodeAnimationData(NodeContent, NodeData)
    self:GetNodePlotItemDataData(NodeContent, NodeData)
    self:GetNodeNiagaraData(NodeContent, NodeData)
    self.PlayerCachedData[NodeContent.ID] = NodeData
  end
  return NodeData
end

function DScenarioPlayer:PlayPendingNormalNode()
  if self.PendingNodeContent then
    local NodeContent = self.PendingNodeContent
    self.PendingNodeContent = nil
    if NodeContent.TextID and NodeContent.TextID > 0 and self.TextTable and self.TextTable[NodeContent.TextID] then
      local NodeConfig = self.TextTable[NodeContent.TextID]
      if NodeConfig then
        local SpeakerID = NodeContent.SpeakerID or 0
        self.ScenarioModule.SubSystems.ScenarioSys:OnDContentNodeStart(self.ScenarioInstanceID, SpeakerID, NodeConfig.Text)
      end
    end
    self:PlayAudio(NodeContent)
    local NodeData = self:GetNodeContentData(NodeContent)
    self:OnPlayNormalNodeAnimation(NodeData)
    self:OnPlayPlotItem(NodeData)
    self:OnPlayNiagara(NodeContent, NodeData)
    local bHasDelayTimer = nil ~= next(self.DelayAnimStateTimers) or nil ~= next(self.DelayAnimationTimers) or nil ~= next(self.DelayPlotItemTimers) or nil ~= next(self.DelayNiagaraTimers) or nil ~= next(self.LoopAudioAt2DTimers)
    self.bDTickEnabled = self.bHasBubble or nil ~= self:GetNextNode() or bHasDelayTimer
  end
end

function DScenarioPlayer:OnPlayNormalNode(NodeContent, DisableTimer)
  local Pending = self.PendingNodeContent
  if nil ~= Pending and Pending == self.StartNodeContent then
    self:PlayPendingNormalNode()
  end
  self.PendingNodeContent = NodeContent
  self.ScenarioSys.DPlayerManager:AddPlayNodeQueue(self.ScenarioInstanceID)
end

function DScenarioPlayer:PlayStartNode()
  DScenarioPlayer.Super.Super.PlayStartNode(self)
  local NodeId = self.CurrentNode
  local Node = nil ~= NodeId and self.NodeTable and self.NodeTable[NodeId]
  self.StartNodeContent = Node and self.NodeContentTable and self.NodeContentTable[Node.NodeContent] or nil
end

function DScenarioPlayer:IsShowOneLineEnable()
  return false
end

function DScenarioPlayer:PlayNode(nodeId)
  DScenarioPlayer.Super.Super.PlayNode(self, nodeId)
end

function DScenarioPlayer:PostCurrentNodeEnd(bIsJump)
  DScenarioPlayer.Super.Super.PostCurrentNodeEnd(self, bIsJump)
  local NodeTable = self.NodeTable and self.NodeTable[self.CurrentNode]
  local NodeContent = NodeTable and self.NodeContentTable[NodeTable.NodeContent]
  local NodeContentTime = NodeContent and self:GetNodeContentTime(NodeContent) or 0
  if self.DelayTimers then
    for _, DelayTimers in ipairs(self.DelayTimers) do
      for Timer, _ in pairs(DelayTimers) do
        if Timer:IsStart() and NodeContentTime > Timer.Time then
          self:ExecuteDelayTimerOnNodeEnd(Timer)
        end
        DelayTimers[Timer] = nil
      end
    end
  end
  local bHasLoopAudio = nil ~= self.LoopAudioAt2DTimers and nil ~= next(self.LoopAudioAt2DTimers)
  if bIsJump or nil ~= self:GetNextNode() or not bHasLoopAudio then
    self:StopAudio()
  end
  local SpeakerID = self:GetCurrentNodeSpeakerID()
  self.ScenarioModule.SubSystems.ScenarioSys:OnDContentNodeEnd(self.ScenarioInstanceID, SpeakerID)
end

function DScenarioPlayer:PlayNodeScenarioEnd(nodeId)
  DScenarioPlayer.Super.Super.PlayNodeScenarioEnd(self, nodeId)
  self.ScenarioSys:LogDetail(string.format("DScenarioPlayer:PlayNodeScenarioEnd D Type Scenario Should not Play Node ScenarioEnd. ScenarioInstanceID %s", self.ScenarioInstanceID), self.ScenarioSys.LogVerbosity.Error, true, self.ScenarioInstanceID)
end

function DScenarioPlayer:StartToEscape()
  local InstanceConfig = self.ScenarioSys:GetScenarioInstanceConfig(self.ScenarioInstanceID)
  if not InstanceConfig then
    return false
  end
  local EscapePoints = InstanceConfig.EscapePoints
  if EscapePoints and #EscapePoints > 0 then
    local EscapeTime = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "EscapeTime")
    EscapeTime = tonumber(EscapeTime)
    self.ScenarioSys:LogDetail("DScenarioPlayer:StartToEscape " .. self.ScenarioInstanceID .. " " .. EscapeTime, self.ScenarioSys.LogVerbosity.Log, true, self.ScenarioInstanceID)
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      for i = 1, #EscapePoints do
        local SlotID = i - 1
        if self.SpeakerSlotID2SpeakerID[SlotID] then
          for SpeakerID, _ in pairs(self.SpeakerSlotID2SpeakerID[SlotID]) do
            ScenarioPlayerManager:SetEscapeTarget(self.ScenarioInstanceID, SpeakerID, _SP.TypeConversion.toUEVector(EscapePoints[i]))
          end
        end
      end
      ScenarioPlayerManager:StartEscape(self.ScenarioInstanceID, EscapeTime)
    end
    self.bNeedResetOnResume = true
    self:OnEscapeOver()
  else
    self.ScenarioSys:LogDetail("DScenarioPlayer:Escape no EscapePoints,exit " .. self.ScenarioInstanceID, self.ScenarioSys.LogVerbosity.Log, true, self.ScenarioInstanceID)
    self.bNeedResetOnResume = true
    self:OnEscapeOver()
  end
end

function DScenarioPlayer:OnEscapeOver()
  self:Pause(false)
end

function DScenarioPlayer:GetDefaultUIStyleImp()
  return nil
end

function DScenarioPlayer:HasBubble()
  if self.bHasBubble == nil then
    self.bHasBubble = false
    if nil ~= self.bTextFree and self.bTextFree ~= true then
      self.bHasBubble = true
    end
  end
  return self.bHasBubble
end

function DScenarioPlayer:GetBubbleDistance()
  local Config = self.InstanceConfigTable and self.InstanceConfigTable[1]
  if not Config then
    return 0
  end
  return tonumber(Config.BubbleDistance) or 0
end

function DScenarioPlayer:GetBubbleExitDistance()
  local Config = self.InstanceConfigTable and self.InstanceConfigTable[1]
  if not Config then
    return 0
  end
  return tonumber(Config.BubbleExitDistance) or 0
end

function DScenarioPlayer:AddAsynLoadingTables()
  if not self.bTextFree then
    self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_TextTable" .. self.MainCharacterGenderShortName]] = "TextTable"
  end
  local SpeakerConfig = _SP.DataManager.DBConfig.TableType[self.GraphName .. "_SpeakerConfig" .. self.MainCharacterGenderShortName]
  if SpeakerConfig then
    self.AsynLoadingTables[SpeakerConfig] = "SpeakerConfigTable"
  end
end

function DScenarioPlayer:GetSpeakerCount()
  local SpeakerCount = 0
  if self.SpeakerConfigTable == nil then
    return SpeakerCount
  end
  for _, SpeakerConfig in pairs(self.SpeakerConfigTable) do
    SpeakerCount = SpeakerCount + 1
  end
  return SpeakerCount
end

function DScenarioPlayer:ShouldOpenPanel()
  return false
end

function DScenarioPlayer:Pause(bInstantly)
  DScenarioPlayer.Super.Super.Pause(self, bInstantly)
  self:StopAudio()
  self.ScenarioModule.SubSystems.ScenarioSys:OnDPlayerPause(self.ScenarioInstanceID, self.SpeakerID2UID, bInstantly)
end

function DScenarioPlayer:Resume(bInstantly)
  DScenarioPlayer.Super.Super.Resume(self, bInstantly)
  self.ScenarioModule.SubSystems.ScenarioSys:OnDPlayerResume(self.ScenarioInstanceID, self.SpeakerID2UID, bInstantly)
end

function DScenarioPlayer:Reset()
  DScenarioPlayer.Super.Super.Reset(self)
  self:PlayStartNode()
end

function DScenarioPlayer:RecycleSelf()
  self:ClearLoopAudioAt2DTimers()
  self.AsynLoadingTables = {}
  local recyclable = DScenarioPlayer.RecyclableTables
  local selfRef = self
  for k, v in pairs(selfRef) do
    if recyclable[k] then
      rawset(selfRef, k, {})
    else
      rawset(selfRef, k, nil)
    end
  end
  selfRef.bRecycled = true
end

function DScenarioPlayer:SwitchDisableStateNormal()
end

function DScenarioPlayer:SwitchDisableStateBigWorldNormal()
end

function DScenarioPlayer:UnloadTables()
  self:CancelLoadTables()
end

function DScenarioPlayer:IsRunLuaAssetsFlowImmediately()
  return false
end

function DScenarioPlayer:IsRunCPPPlayerFlowImmediately()
  return false
end

function DScenarioPlayer:SetRainyWetness()
  if not self.ScenarioSys then
    return
  end
  local InstanceConfig = self.ScenarioSys:GetScenarioInstanceConfig(self.ScenarioInstanceID)
  if not InstanceConfig then
    return
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  ScenarioPlayerManager:SetRainyWetness(self.ScenarioInstanceID, not InstanceConfig.bHaveBarrierAtTop)
end

function DScenarioPlayer:OnStartBreath()
end

function DScenarioPlayer:OnEndBreath()
end

function DScenarioPlayer:PreSpeakerData()
  DScenarioPlayer.Super.PreSpeakerData(self)
  self:SetBodyAnimationGroupIDsDataToCPP()
end

function DScenarioPlayer:GetNodeAnimationData(NodeContent, NodeData)
  DScenarioPlayer.Super.GetNodeAnimationData(self, NodeContent, NodeData)
  if NodeContent.BodyAnimationGroupIDs and #NodeContent.BodyAnimationGroupIDs > 0 then
    NodeData.BodyAnimationGroupData = {}
    for index, _ in ipairs(NodeContent.BodyAnimationGroupIDs) do
      NodeData.BodyAnimationGroupData[index] = {
        BodyAnimationGroupID = NodeContent.BodyAnimationGroupIDs[index],
        BodyAnimationSpeakerID = NodeContent.BodyAnimationSpeakerIDs[index]
      }
    end
  end
end

function DScenarioPlayer:OnPlayNormalNodeAnimation(NodeData)
  DScenarioPlayer.Super.OnPlayNormalNodeAnimation(self, NodeData)
  local BodyAnimationGroupData = NodeData.BodyAnimationGroupData
  if nil ~= BodyAnimationGroupData then
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if not ScenarioPlayerManager then
      return
    end
    for _, Data in ipairs(BodyAnimationGroupData) do
      ScenarioPlayerManager:PlayBodyAnimationGroups(self.ScenarioInstanceID, Data.BodyAnimationSpeakerID, Data.BodyAnimationGroupID)
    end
  end
end

function DScenarioPlayer:SetBodyAnimationGroupIDsDataToCPP()
  if self.NodeContentTable == nil then
    return
  end
  local BodyAnimationGroups = {}
  local bHasBodyAnimationGroup = false
  for _, NodeContent in pairs(self.NodeContentTable) do
    if NodeContent.BodyAnimationGroupIDs then
      for _, v in pairs(NodeContent.BodyAnimationGroupIDs) do
        BodyAnimationGroups[v] = true
        bHasBodyAnimationGroup = true
      end
    end
  end
  if bHasBodyAnimationGroup then
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if not ScenarioPlayerManager then
      return
    end
    local GroupIDSet = UE.TSet(0)
    for k, _ in pairs(BodyAnimationGroups) do
      GroupIDSet:Add(k)
    end
    ScenarioPlayerManager:SetBodyAnimsGroupToPrepare(self.ScenarioInstanceID, GroupIDSet)
  end
end

function DScenarioPlayer:SetForbidInputOrbitalCameraPlayRate(bNodeStart)
end

return DScenarioPlayer
