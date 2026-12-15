local DScenarioFrameManager = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayerManager/DScenarioFrameManager")
local DScenarioPlayerManagerNew = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayerManager/ScenarioPlayerManagerBase")

function DScenarioPlayerManagerNew:OnConstruct(ScenarioModule)
  DScenarioPlayerManagerNew.Super.OnConstruct(self, ScenarioModule)
  self.ScenarioIDSpeakerID2WidgetComponentID = {}
  self.WidgetComponentID2ScenarioIDSpeakerID = {}
  self.InRadius = math.floor(tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "InRadius")))
  self.OutRadius = math.floor(tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "OutRadius")))
  self.bTickEnabled = true
  self.PlayNodeQueue = {}
  self.MaxPlayNodeQueueNum = 2
  self.PendingEndPlayers = {}
  self.ScenarioFrameManager = DScenarioFrameManager.New(self.ScenarioSystem, self)
end

function DScenarioPlayerManagerNew:OnInitialize()
  DScenarioPlayerManagerNew.Super.OnInitialize(self)
  local SceneWidgetManager = self.ScenarioSystem:GetOtherSubModule("SceneWidgetManager")
  if nil ~= SceneWidgetManager then
    self.ScenarioNPCWidgetSystem = SceneWidgetManager.SubSystems.ScenarioNPCWidgetSystem
  end
  self.RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  self.VisibilityModule = self.ScenarioSystem:GetOtherSubModule("VisibilityModule")
  self.DPlayerTickDeltaTime = 0
  self.DPlayerTickTargeTime = 0.5
  self.ScenarioFrameManager:OnInitialize(self.VisibilityModule, self.RoleManager)
end

function DScenarioPlayerManagerNew:OnClear()
  self:ClearSceneWidgets()
  self.ScenarioIDSpeakerID2WidgetComponentID = nil
  self.WidgetComponentID2ScenarioIDSpeakerID = nil
  self.ScenarioNPCWidgetSystem = nil
  self.ScenarioPlayerManager = nil
  self.RoleManager = nil
  self.VisibilityModule = nil
  self.ScenarioFrameManager:OnUninitialize()
  DScenarioPlayerManagerNew.Super.OnClear(self)
end

function DScenarioPlayerManagerNew:AddPlayNodeQueue(ScenarioID)
  table.insert(self.PlayNodeQueue, ScenarioID)
end

function DScenarioPlayerManagerNew:HandleTasks(DeltaTime, Players)
  if self.bTickEnabled then
    self.DPlayerTickDeltaTime = self.DPlayerTickDeltaTime + DeltaTime
  end
  if next(self.PendingEndPlayers) then
    local ProcessCount = 0
    for ScenarioID, _ in pairs(self.PendingEndPlayers) do
      if ProcessCount >= 2 then
        break
      end
      rawset(self.PendingEndPlayers, ScenarioID, nil)
      self.ScenarioSystem:OnPlayerEnd(ScenarioID)
      ProcessCount = ProcessCount + 1
    end
    if not self.bIsDisableSplitFrame then
      return
    end
  end
  if self.bTickEnabled and not self.ScenarioFrameManager.bScenarioHiding then
    local bProcessed = false
    for i = 1, self.MaxPlayNodeQueueNum do
      local PlayNodeID = self.PlayNodeQueue[1]
      if PlayNodeID then
        table.remove(self.PlayNodeQueue, 1)
        local Player = Players[PlayNodeID]
        if Player then
          bProcessed = true
          Player:PlayPendingNormalNode()
        end
      else
        break
      end
    end
    if not self.bIsDisableSplitFrame and bProcessed then
      return
    end
  end
end

function DScenarioPlayerManagerNew:OnCoreTick(DeltaTime)
  self.ScenarioFrameManager:OnCoreTick(DeltaTime, self.bTickEnabled)
  local Players = self.ScenarioSystem.DPlayers
  self:HandleTasks(DeltaTime, Players)
end

function DScenarioPlayerManagerNew:Play(ScenarioInstanceID)
  if self.ScenarioFrameManager.bScenarioHiding then
    self.ScenarioSystem:LogDetail("Scenario is hiding, can't play ScenarioInstanceID: " .. ScenarioInstanceID)
    return
  end
  local DPlayer = self.ScenarioSystem.DPlayers[ScenarioInstanceID] or self.ScenarioSystem.Players[ScenarioInstanceID]
  if DPlayer and not DPlayer.bRecycled then
    DPlayer:Play()
  else
    self.ScenarioSystem:LogDetail("DScenarioPlayerManagerNew:Play: player not ready, ScenarioInstanceID: " .. tostring(ScenarioInstanceID), self.ScenarioSystem.LogVerbosity.Warning, true)
  end
end

function DScenarioPlayerManagerNew:GMShowBubble()
  for ScenarioInstanceID, _ in pairs(self.ScenarioFrameManager.AllScenarioInGridTable) do
    self.ScenarioFrameManager:UpdateScenario(ScenarioInstanceID, 0, 0)
    self:FadeInPlotActorDBubble(ScenarioInstanceID)
  end
end

function DScenarioPlayerManagerNew:FadeInScenarioInstanceDBubble(ScenarioInstanceID)
  local DPlayer = self.ScenarioSystem.DPlayers[ScenarioInstanceID]
  if DPlayer and not DPlayer.bShowBubble then
    local StatusEnum = self.ScenarioSystem.PlayerTemplate.StatusEnum
    if DPlayer.Status == StatusEnum.TransitionOut or DPlayer.Status == StatusEnum.Exit or DPlayer.Status == StatusEnum.UnLoadAssets then
      return true
    end
    if DPlayer.Status ~= StatusEnum.Playing and DPlayer.Status ~= StatusEnum.Pause then
      return false
    end
    return self:FadeInPlotActorDBubble(ScenarioInstanceID)
  end
  return false
end

function DScenarioPlayerManagerNew:FadeInPlotActorDBubble(ScenarioInstance)
  local WidgetComponentIDs = self.ScenarioIDSpeakerID2WidgetComponentID[ScenarioInstance]
  if WidgetComponentIDs and next(WidgetComponentIDs) then
    return false
  end
  if not (self.ScenarioSystem.DPlayers[ScenarioInstance] and self.ScenarioSystem.DPlayers[ScenarioInstance].SpeakerID2UID) or not next(self.ScenarioSystem.DPlayers[ScenarioInstance].SpeakerID2UID) then
    return false
  end
  local HasBubble = self.ScenarioSystem.DPlayers[ScenarioInstance]:HasBubble()
  if not HasBubble then
    return true
  end
  for SpeakerID, SpeakerUID in pairs(self.ScenarioSystem.DPlayers[ScenarioInstance].SpeakerID2UID) do
    local WidgetComponentID = _SP.UIManager:RequestSceneWidgetAssemble(14, UE.ESPActorType.e_at_PlotActor, SpeakerUID)
    if WidgetComponentID and WidgetComponentID > 0 then
      self.ScenarioIDSpeakerID2WidgetComponentID[ScenarioInstance] = self.ScenarioIDSpeakerID2WidgetComponentID[ScenarioInstance] or {}
      self.ScenarioIDSpeakerID2WidgetComponentID[ScenarioInstance][SpeakerID] = WidgetComponentID
      self.WidgetComponentID2ScenarioIDSpeakerID[WidgetComponentID] = {ScenarioInstance = ScenarioInstance, SpeakerID = SpeakerID}
      self.ScenarioNPCWidgetSystem:RequestConstructContent(WidgetComponentID)
    end
  end
  self.ScenarioSystem.DPlayers[ScenarioInstance].bShowBubble = self.ScenarioIDSpeakerID2WidgetComponentID[ScenarioInstance] ~= nil
  return true
end

function DScenarioPlayerManagerNew:FadeOutScenarioInstanceDBubble(ScenarioInstanceID)
  self.ScenarioSystem:LogDetail("s_Common_Scenario:FadeOutScenarioInstanceDBubble: FadeOut Bubble for ScenarioInstanceID: " .. ScenarioInstanceID, nil, nil, ScenarioInstanceID)
  if self.ScenarioSystem.DPlayers[ScenarioInstanceID] and self.ScenarioSystem.DPlayers[ScenarioInstanceID].bShowBubble then
    self:FadeOutPlotActorDBubble(ScenarioInstanceID)
    return true
  end
  return false
end

function DScenarioPlayerManagerNew:FadeOutPlotActorDBubble(ScenarioInstance)
  self.ScenarioSystem.DPlayers[ScenarioInstance].bShowBubble = false
  local WidgetComponentIDs = self.ScenarioIDSpeakerID2WidgetComponentID[ScenarioInstance]
  if not WidgetComponentIDs or not next(WidgetComponentIDs) then
    return
  end
  self.ScenarioIDSpeakerID2WidgetComponentID[ScenarioInstance] = nil
  if not (self.ScenarioSystem.DPlayers[ScenarioInstance] and self.ScenarioSystem.DPlayers[ScenarioInstance].SpeakerID2UID) or not next(self.ScenarioSystem.DPlayers[ScenarioInstance].SpeakerID2UID) then
    return
  end
  for SpeakerID, SpeakerUID in pairs(self.ScenarioSystem.DPlayers[ScenarioInstance].SpeakerID2UID) do
    local WidgetComponentID = WidgetComponentIDs[SpeakerID]
    if WidgetComponentID and self.WidgetComponentID2ScenarioIDSpeakerID[WidgetComponentID] then
      self.ScenarioNPCWidgetSystem:RequestDestroyContent(WidgetComponentID)
      self.WidgetComponentID2ScenarioIDSpeakerID[WidgetComponentID] = nil
    end
  end
end

function DScenarioPlayerManagerNew:PullDWidgetComponentContent(WidgetComponentID)
  local ScenarioIDSpeakerID = self.WidgetComponentID2ScenarioIDSpeakerID[WidgetComponentID]
  if not ScenarioIDSpeakerID then
    return nil
  end
  local ScenarioInstanceID = ScenarioIDSpeakerID.ScenarioInstance
  local TargetSpeakerID = ScenarioIDSpeakerID.SpeakerID
  local CurrentSpeakerID = self.ScenarioSystem.DPlayers[ScenarioInstanceID]:GetCurrentNodeSpeakerID()
  if TargetSpeakerID ~= CurrentSpeakerID then
    return nil
  end
  local NodeContent = self.ScenarioSystem.DPlayers[ScenarioInstanceID]:GetCurrentNodeContentText()
  return NodeContent
end

function DScenarioPlayerManagerNew:OnDContentNodeStart(ScenarioInstanceID, SpeakerID, Content)
  if not self.ScenarioNPCWidgetSystem or not Content then
    return
  end
  if not (ScenarioInstanceID and SpeakerID) or not self.ScenarioIDSpeakerID2WidgetComponentID[ScenarioInstanceID] then
    return
  end
  local WidgetComponentID = self.ScenarioIDSpeakerID2WidgetComponentID[ScenarioInstanceID][SpeakerID]
  if not WidgetComponentID then
    return
  end
  self.ScenarioNPCWidgetSystem:OnDContentNodeStart(WidgetComponentID, Content)
end

function DScenarioPlayerManagerNew:OnDContentNodeEnd(ScenarioInstanceID, SpeakerID)
  if not self.ScenarioNPCWidgetSystem then
    return
  end
  if not (ScenarioInstanceID and SpeakerID) or not self.ScenarioIDSpeakerID2WidgetComponentID[ScenarioInstanceID] then
    return
  end
  local WidgetComponentID = self.ScenarioIDSpeakerID2WidgetComponentID[ScenarioInstanceID][SpeakerID]
  if not WidgetComponentID then
    return
  end
  self.ScenarioNPCWidgetSystem:OnDContentNodeEnd(WidgetComponentID)
end

function DScenarioPlayerManagerNew:StartToEscape()
  self.ScenarioSystem:LogDetail("DScenarioPlayerManagerNew:DTypeStartToEscape")
  self.ScenarioFrameManager:StartEscape()
  for Index, _ in pairs(self.PlayNodeQueue) do
    self.PlayNodeQueue[Index] = nil
  end
end

function DScenarioPlayerManagerNew:RestartOutFight()
  self.ScenarioSystem:LogDetail("DScenarioPlayerManagerNew:DTypeRestartOutFight")
  self.ScenarioFrameManager:RestartOutFight()
end

function DScenarioPlayerManagerNew:HideInScenarioState(bInstantly)
  self.bTickEnabled = false
  if not self.ScenarioSystem then
    return
  end
  for _, Player in pairs(self.ScenarioSystem.DPlayers) do
    if Player.Status == self.ScenarioSystem.PlayerTemplate.StatusEnum.Playing then
      Player:Pause(bInstantly)
    end
  end
end

function DScenarioPlayerManagerNew:ShowOutScenarioState(bInstantly)
  self.bTickEnabled = true
  if not self.ScenarioSystem then
    return
  end
  for _, Player in pairs(self.ScenarioSystem.DPlayers) do
    if Player.Status == self.ScenarioSystem.PlayerTemplate.StatusEnum.Pause then
      Player:Resume(bInstantly)
    end
  end
end

local function OnDPlayerPause(WidgetSystem, WidgetComponentID, bInstantly)
  WidgetSystem:OnDPlayerPause(WidgetComponentID, bInstantly)
end

local function OnDPlayerResume(WidgetSystem, WidgetComponentID, bInstantly)
  WidgetSystem:OnDPlayerResume(WidgetComponentID, bInstantly)
end

function DScenarioPlayerManagerNew:HandleWidgetComponent(ScenarioInstanceID, SpeakerID2UID, Func, ...)
  if not self.ScenarioNPCWidgetSystem then
    return
  end
  if not ScenarioInstanceID or not SpeakerID2UID then
    return
  end
  local SpeakerID2WidgetComponentID = self.ScenarioIDSpeakerID2WidgetComponentID[ScenarioInstanceID]
  if not SpeakerID2WidgetComponentID then
    return
  end
  for SpeakerID, _ in pairs(SpeakerID2UID) do
    local WidgetComponentID = SpeakerID2WidgetComponentID[SpeakerID]
    if nil ~= WidgetComponentID then
      Func(self.ScenarioNPCWidgetSystem, WidgetComponentID, ...)
    end
  end
end

function DScenarioPlayerManagerNew:OnDPlayerPause(ScenarioInstanceID, SpeakerID2UID, bInstantly)
  self:HandleWidgetComponent(ScenarioInstanceID, SpeakerID2UID, OnDPlayerPause, bInstantly)
end

function DScenarioPlayerManagerNew:OnDPlayerResume(ScenarioInstanceID, SpeakerID2UID, bInstantly)
  self:HandleWidgetComponent(ScenarioInstanceID, SpeakerID2UID, OnDPlayerResume, bInstantly)
end

function DScenarioPlayerManagerNew:ClearSceneWidgets()
  for WidgetComponentID, _ in pairs(self.WidgetComponentID2ScenarioIDSpeakerID) do
    _SP.UIManager:DestroySceneWidget(WidgetComponentID)
  end
end

function DScenarioPlayerManagerNew:AddPendingLoadAllTables(ScenarioInstanceID)
  self.ScenarioFrameManager:AddOnLoadAllTableTask(ScenarioInstanceID)
end

function DScenarioPlayerManagerNew:AddPendingEndPlayer(ScenarioID)
  self.PendingEndPlayers[ScenarioID] = true
end

function DScenarioPlayerManagerNew:OnWorldStateEnterDialogue()
  if self.ScenarioNPCWidgetSystem ~= nil then
    self.ScenarioNPCWidgetSystem:OnWorldStateEnterDialogue()
  end
end

function DScenarioPlayerManagerNew:OnWorldStateLeaveDialogue()
  if self.ScenarioNPCWidgetSystem ~= nil then
    self.ScenarioNPCWidgetSystem:OnWorldStateLeaveDialogue()
  end
end

function DScenarioPlayerManagerNew:DisableSplitFrame(bDisable)
  if self.bIsDisableSplitFrame == bDisable then
    return
  end
  self.ScenarioSystem:LogDetail("DScenarioPlayerManagerNew:DisableSplitFrame bDisable = %s", bDisable or false)
  self.bIsDisableSplitFrame = bDisable
end

return DScenarioPlayerManagerNew
