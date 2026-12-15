local StoryConfig = require("Module/MainModule_Story/SM_S_Story/SMC_S_Story")
local TrackableNPCInstanceHandleTemplate = require("Module/MainModule_Story/SM_S_TrackableGameplay/lt_TrackableNPCInstanceHandle")
local s_S_TG_TrackableGameplaySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_S_TG_TrackableGameplaySystem:OnConstruct()
  self.GameplayID = 0
  self.OnStateChangeEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnLostingTargetEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.NPCInstanceHandle = nil
  self.GameplayState = _SP.DataManager.DataEnumTypeConfig.ETrackGameplayState.None
  self.bPendingLastLostTarget = nil
  self.bPendingRechallenge = false
  self.PendingFailState = nil
  self.bFailedScenarioStarted = false
  local Value_LostingTargetMaxKeepTime = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_StoryTrackConfig, "LostingTargetMaxKeepTime")
  self.LostingTargetMaxKeepTime = tonumber(Value_LostingTargetMaxKeepTime) or 10
  local Value_PlayerEndReachDistance = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_StoryTrackConfig, "PlayerEndReachDistance")
  self.PlayerEndReachDistance = tonumber(Value_PlayerEndReachDistance) or -1
  if self.PlayerEndReachDistance <= 0 then
    _SP.Logger.LogError("s_S_TG_TrackableGameplaySystem:OnConstruct, Invalid, PlayerEndReachDistance ")
  end
  self.OnCoreTickHandle = nil
  self.PostActiveTickHandle = nil
  self.bTransmitFinished = nil
  self.RechallengeWaitingList = nil
end

function s_S_TG_TrackableGameplaySystem:OnInitialize(WaitingList)
  self.RoleManager = self.ParentSubModule:GetOtherSubModule("RoleManager")
  if not self.RoleManager then
    _SP.Logger.LogError("s_S_TG_TrackableGameplaySystem:OnInitialize, Invalid RoleManager")
  end
  self.TrackTableData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_StoryTrackTable, self.GameplayID)
  if not self.TrackTableData then
    _SP.Logger.LogError("s_S_TG_TrackableGameplaySystem:OnInitialize, empty TrackTableData")
    return
  end
  self.PlayerEndPosition = self.TrackTableData.PlayerEndPosition
  if not self.PlayerEndPosition then
    _SP.Logger.LogError("s_S_TG_TrackableGameplaySystem:OnInitialize, Invalid PlayerEndPosition")
  end
  self.NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
  if self.NPCMonsterModule then
    self.OnNPCStateChangedHandle = self.NPCMonsterModule:RegisterOnClusterStateChanged(self, self.OnNPCStateChanged)
    self.OnNPCBehaviorFinishedHandle = self.NPCMonsterModule:RegisterOnNPCMonsterBehaviorFinished(self, self.OnNPCBehaviorFinished)
  end
  self.LostingTargetTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.LostingTargetTimer:Bind(self, self.OnLostingTargetTimeout)
  self.LostingTargetTimer:Reset()
  self.SuccessPlayShowTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.SuccessPlayShowTimer:Bind(self, self.OnSuccessPlayShowTimeout)
  self.SuccessPlayShowTimer:Reset()
  local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil ~= TransmitModule then
    self.TransmitFinishHandle = TransmitModule:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnTransmitFinish)
  end
end

function s_S_TG_TrackableGameplaySystem:OnPostActive()
  if not self.TrackTableData then
    return
  end
  self.PostActiveTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnPostActiveTick)
  local CoverAbility = _SP.ModuleManager:GetSubModule("CoverAbility")
  if not CoverAbility then
    _SP.Logger.LogError("s_S_TG_TrackableGameplaySystem:OnPostActive invalid CoverAbility")
  elseif _SP.NetWork:IsNetMode() then
    CoverAbility:RequestPreload("StoryTrack")
  end
  if self.TrackTableData.AutoActive then
    self:CreateNPC()
  end
end

function s_S_TG_TrackableGameplaySystem:OnPostActiveTick()
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PostActiveTickHandle)
  self.PostActiveTickHandle = nil
  self.TrackableWidgetHandle = _SP.SystemFunctionController:SwitchBackgroundGroup("MainHUD_StoryTrackUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "Normal", {
    NPCID = self.TrackTableData.NPCName,
    LuaObject = self,
    ExitCallback = self.OnUIExist,
    RestartCallback = self.OnUIRechallenge
  }, false)
end

function s_S_TG_TrackableGameplaySystem:OnClear(WaitingList)
  self:SetHideoutEnabled(false)
  local CoverAbility = _SP.ModuleManager:GetSubModule("CoverAbility")
  if CoverAbility and _SP.NetWork:IsNetMode() then
    CoverAbility:ReleasePreload("StoryTrack")
  end
  if self.NPCInstanceHandle then
    self.NPCInstanceHandle:Destroy()
    self.NPCInstanceHandle = nil
  end
  self:ClearWaitList()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.PostActiveTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PostActiveTickHandle)
    self.PostActiveTickHandle = nil
  end
  self.LostingTargetTimer = nil
  self.SuccessPlayShowTimer:Reset()
  self:SetGameplayState(_SP.DataManager.DataEnumTypeConfig.ETrackGameplayState.None)
  self.bPendingRechallenge = false
  self.PendingFailState = nil
  self.bFailedScenarioStarted = false
  if nil ~= self.TrackableWidgetHandle then
    self.TrackableWidgetHandle:OnSystemExit()
    self.TrackableWidgetHandle = nil
  end
end

function s_S_TG_TrackableGameplaySystem:OnUnInitialize()
  self:SetHideoutEnabled(false)
  local CoverAbility = _SP.ModuleManager:GetSubModule("CoverAbility")
  if CoverAbility and _SP.NetWork:IsNetMode() then
    CoverAbility:ReleasePreload("StoryTrack")
  end
  if self.NPCMonsterModule then
    if self.OnNPCStateChangedHandle then
      self.NPCMonsterModule:UnRegisterOnClusterStateChanged(self.OnNPCStateChangedHandle)
      self.OnNPCStateChangedHandle = nil
    end
    if self.OnNPCBehaviorFinishedHandle then
      self.NPCMonsterModule:UnRegisterOnNPCMonsterBehaviorFinished(self.OnNPCBehaviorFinishedHandle)
      self.OnNPCBehaviorFinishedHandle = nil
    end
  end
  local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil ~= TransmitModule and self.TransmitFinishHandle then
    TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.TransmitFinishHandle)
    self.TransmitFinishHandle = nil
  end
  self.PendingFailState = nil
  self.bFailedScenarioStarted = false
  if self.RechallengeWaitingList then
    self.RechallengeWaitingList:OnWaitingOver()
    self.RechallengeWaitingList = nil
  end
end

function s_S_TG_TrackableGameplaySystem:GetPlayerToEndDistance()
  local FeetPosX, FeetPosY, FeetPosZ = self.RoleManager:GetCurrentCharacterFeetLocation()
  local PlayerLoc = _SP.BaseType.FVector:new(FeetPosX, FeetPosY, FeetPosZ)
  return (PlayerLoc - self.PlayerEndPosition):length()
end

function s_S_TG_TrackableGameplaySystem:IsPlayerReachedEnd()
  if not (self.PlayerEndPosition and self.PlayerEndReachDistance) or not self.RoleManager then
    return true
  end
  return self:GetPlayerToEndDistance() <= self.PlayerEndReachDistance
end

function s_S_TG_TrackableGameplaySystem:OnCoreTick(DeltaTime)
  if self.LostingTargetTimer then
    self.LostingTargetTimer:TickEvent(DeltaTime)
  end
  self.SuccessPlayShowTimer:TickEvent(DeltaTime)
  if self.GameplayState == _SP.DataManager.DataEnumTypeConfig.ETrackGameplayState.Start and self.NPCInstanceHandle then
    local bLostTarget = self.NPCInstanceHandle:IsLostTarget()
    if self.bPendingLastLostTarget ~= bLostTarget then
      self.bPendingLastLostTarget = bLostTarget
      self.OnLostingTargetEvent:Broadcast(bLostTarget, self.LostingTargetMaxKeepTime)
      if bLostTarget then
        self.LostingTargetTimer:Start(false, self.LostingTargetMaxKeepTime)
      else
        self.LostingTargetTimer:Reset()
      end
    end
    if self.NPCInstanceHandle:IsAlertMax() then
      self:EnterFailedPlayShow(_SP.DataManager.DataEnumTypeConfig.ETrackGameplayState.FailedByFound)
    elseif self.NPCInstanceHandle:IsWaitLess() and self:IsPlayerReachedEnd() then
      self:SetGameplayState(_SP.DataManager.DataEnumTypeConfig.ETrackGameplayState.SucessPlayShow)
    end
  end
  if self.GameplayState == _SP.DataManager.DataEnumTypeConfig.ETrackGameplayState.Start and self.bTransmitFinished then
    _SP.Logger.LogWithGFrameNumber("s_S_TG_TrackableGameplaySystem:OnCoreTick, transmit finished")
    self.bTransmitFinished = nil
    self.bPendingRechallenge = false
    if self.RechallengeWaitingList then
      self.RechallengeWaitingList:OnWaitingOver()
      self.RechallengeWaitingList = nil
    end
  end
end

function s_S_TG_TrackableGameplaySystem:CreateNPC()
  if self.NPCInstanceHandle ~= nil then
    _SP.Logger.LogWarn("s_S_TG_TrackableGameplaySystem:CreateNPC, npc instance has already exist")
    return
  end
  local InstanceID = self.TrackTableData.NPCInstanceID
  local BeginBehaviorDelay = self.TrackTableData.BeginBehaviorDelay or 0
  if InstanceID and InstanceID > 0 then
    self.NPCInstanceHandle = _SP.LuaClass_CustomConstruct(TrackableNPCInstanceHandleTemplate, "OnConstruct_Base").New(self, InstanceID, BeginBehaviorDelay)
  else
    _SP.Logger.LogError("s_S_TG_TrackableGameplaySystem:CreateNPC, invalid instance id")
  end
  if nil == self.OnCoreTickHandle then
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  else
    _SP.Logger.LogError("s_S_TG_TrackableGameplaySystem:CreateNPC, OnCoreTickHandle is already exist")
  end
  _SP.Logger.LogWithGFrameNumber("s_S_TG_TrackableGameplaySystem:CreateNPC")
end

function s_S_TG_TrackableGameplaySystem:DestroyNPC()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.NPCInstanceHandle then
    self.NPCInstanceHandle:Destroy()
    self.NPCInstanceHandle = nil
  end
end

function s_S_TG_TrackableGameplaySystem:OnNPCStateChanged(ClusterID, ClusterType, NewState, Category)
  if self.NPCInstanceHandle and ClusterID == self.NPCInstanceHandle.ClusterID then
    local OldInstanceHandleState = self.NPCInstanceHandle.LoadState
    self.NPCInstanceHandle:SetNewState(NewState)
    local NowInstanceHandleState = self.NPCInstanceHandle.LoadState
    if OldInstanceHandleState ~= NowInstanceHandleState and NowInstanceHandleState == UE.EPatrolClusterState.Loaded then
      self:ClearWaitList()
      self:SetGameplayState(_SP.DataManager.DataEnumTypeConfig.ETrackGameplayState.Start)
    end
  end
  if NewState == UE.EPatrolClusterState.Unload and ClusterID == self.TrackTableData.NPCInstanceID and self.bPendingRechallenge then
    self:CreateNPC()
  end
end

function s_S_TG_TrackableGameplaySystem:OnNPCBehaviorFinished(NPCInstanceID)
  local ETrackGameplayState = _SP.DataManager.DataEnumTypeConfig.ETrackGameplayState
  if self.NPCInstanceHandle == nil or self.NPCInstanceHandle.NPCInstanceID ~= NPCInstanceID or self.GameplayState ~= ETrackGameplayState.Start then
    return
  end
  if self.NPCInstanceHandle:IsAlertMax() then
    self:EnterFailedPlayShow(ETrackGameplayState.FailedByFound)
    return
  end
  if not self:IsPlayerReachedEnd() then
    _SP.Logger.LogError("s_S_TG_TrackableGameplaySystem:OnNPCBehaviorFinished, NPC behavior has finished")
    return
  end
  self:SetGameplayState(ETrackGameplayState.SucessPlayShow)
end

function s_S_TG_TrackableGameplaySystem:OnSuccessPlayShowTimeout()
  self:SetGameplayState(_SP.DataManager.DataEnumTypeConfig.ETrackGameplayState.Success)
end

function s_S_TG_TrackableGameplaySystem:FinishSuccessPlayShow()
  if self.GameplayState ~= _SP.DataManager.DataEnumTypeConfig.ETrackGameplayState.SucessPlayShow then
    return
  end
  self.SuccessPlayShowTimer:Reset()
  self:SetGameplayState(_SP.DataManager.DataEnumTypeConfig.ETrackGameplayState.Success)
end

function s_S_TG_TrackableGameplaySystem:OnLostingTargetTimeout()
  self:EnterFailedPlayShow(_SP.DataManager.DataEnumTypeConfig.ETrackGameplayState.FailedByLose)
end

function s_S_TG_TrackableGameplaySystem:EnterFailedPlayShow(FailState)
  local ETrackGameplayState = _SP.DataManager.DataEnumTypeConfig.ETrackGameplayState
  if self.GameplayState ~= ETrackGameplayState.Start then
    return
  end
  self.PendingFailState = FailState
  local ScenarioID
  if FailState == ETrackGameplayState.FailedByLose then
    ScenarioID = self.TrackTableData.FailedByLoseScenarioID
  else
    ScenarioID = self.TrackTableData.FailedByFoundScenarioID
  end
  if not ScenarioID or ScenarioID <= 0 then
    self:SetGameplayState(FailState)
    return
  end
  self:SetGameplayState(ETrackGameplayState.FailedPlayShow)
  self:PlayFailedScenario(ScenarioID)
end

function s_S_TG_TrackableGameplaySystem:PlayFailedScenario(ScenarioID)
  local ScenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  local ScenarioSys = ScenarioModule and ScenarioModule:GetSubModuleSystem("ScenarioSys")
  if not ScenarioSys then
    _SP.Logger.LogError("s_S_TG_TrackableGameplaySystem:PlayFailedScenario, invalid ScenarioSys, ScenarioID:%d", ScenarioID)
    self:FinishFailedPlayShow()
    return
  end
  if ScenarioSys:GetScenarioType(ScenarioID) ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.F then
    _SP.Logger.LogError("s_S_TG_TrackableGameplaySystem:PlayFailedScenario, scenario %d is not F type", ScenarioID)
    self:FinishFailedPlayShow()
    return
  end
  self.bFailedScenarioStarted = false
  local PlayerParams = ScenarioSys.GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {ScenarioID}
  PlayerParams.PlayReason = "TrackGameplayFailedPlayShow"
  PlayerParams.FPendingStartHandler = {
    LuaObj = self,
    LuaFun = self.OnFailedScenarioStarted
  }
  PlayerParams.FPendingEndHandler = {
    LuaObj = self,
    LuaFun = self.OnFailedScenarioEnd
  }
  if ScenarioSys:ControllerPlay(PlayerParams) == nil and not self.bFailedScenarioStarted then
    self:FinishFailedPlayShow()
  end
end

function s_S_TG_TrackableGameplaySystem:OnFailedScenarioStarted()
  self.bFailedScenarioStarted = true
end

function s_S_TG_TrackableGameplaySystem:OnFailedScenarioEnd()
  self:FinishFailedPlayShow()
end

function s_S_TG_TrackableGameplaySystem:PlayGameStartScenario(ScenarioID)
  if 0 == ScenarioID or nil == ScenarioID then
    return
  end
  local ScenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  local ScenarioSys = ScenarioModule and ScenarioModule:GetSubModuleSystem("ScenarioSys")
  if not ScenarioSys then
    _SP.Logger.LogError("s_S_TG_TrackableGameplaySystem:PlayGameStartScenario, invalid ScenarioSys")
    return
  end
  if ScenarioSys:GetScenarioType(ScenarioID) ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.F then
    _SP.Logger.LogError("s_S_TG_TrackableGameplaySystem:PlayGameStartScenario, scenario %d is not F type", ScenarioID)
    return
  end
  local PlayerParams = ScenarioSys.GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {ScenarioID}
  PlayerParams.PlayReason = "TrackGameplayStartPlayShow"
  ScenarioSys:ControllerPlay(PlayerParams)
end

function s_S_TG_TrackableGameplaySystem:FinishFailedPlayShow()
  if self.GameplayState ~= _SP.DataManager.DataEnumTypeConfig.ETrackGameplayState.FailedPlayShow then
    return
  end
  self:SetGameplayState(self.PendingFailState)
end

function s_S_TG_TrackableGameplaySystem:SetHideoutEnabled(bEnabled)
  local ClaimModule = self.ParentSubModule:GetOtherSubModule("ClaimModule")
  if ClaimModule then
    ClaimModule:SetClaimTypeEnabled(_SP.DataManager.DataEnumTypeConfig.EClaimType.Hideout, bEnabled)
  end
end

function s_S_TG_TrackableGameplaySystem:SetGameplayState(NewState)
  if self.GameplayState == NewState then
    return
  end
  local ETrackGameplayState = _SP.DataManager.DataEnumTypeConfig.ETrackGameplayState
  if NewState ~= ETrackGameplayState.None then
    if self.GameplayState == ETrackGameplayState.SucessPlayShow and NewState ~= ETrackGameplayState.Success then
      _SP.Logger.LogWarn("s_S_TG_TrackableGameplaySystem:SetGameplayState, ignore state %s during SucessPlayShow", tostring(NewState))
      return
    end
    if self.GameplayState == ETrackGameplayState.FailedPlayShow and NewState ~= self.PendingFailState and NewState ~= ETrackGameplayState.End then
      _SP.Logger.LogWarn("s_S_TG_TrackableGameplaySystem:SetGameplayState, ignore state %s during FailedPlayShow", tostring(NewState))
      return
    end
  end
  _SP.Logger.LogFormat("s_S_TG_TrackableGameplaySystem:SetGameplayState, PrevState:%d, CurrentState:%d", self.GameplayState or -1, NewState or -1)
  self.GameplayState = NewState
  self:SetHideoutEnabled(NewState == ETrackGameplayState.Start)
  if NewState == ETrackGameplayState.Start then
    self:PlayGameStartScenario(self.TrackTableData.GameStartScenarioID)
  elseif NewState == ETrackGameplayState.SucessPlayShow then
    self.LostingTargetTimer:Reset()
    self.SuccessPlayShowTimer:Start(false, self.ParentSubModule.SubModuleConfig.SuccessShowDuration)
  elseif NewState == ETrackGameplayState.FailedPlayShow then
    self.LostingTargetTimer:Reset()
    self.SuccessPlayShowTimer:Reset()
  end
  self.OnStateChangeEvent:Broadcast(NewState)
end

function s_S_TG_TrackableGameplaySystem:RegisterStateChanged(luaObject, Callback, ...)
  return self.OnStateChangeEvent:Register(luaObject, Callback, ...)
end

function s_S_TG_TrackableGameplaySystem:UnregisterStateChanged(BindID)
  self.OnStateChangeEvent:UnRegister(BindID)
end

function s_S_TG_TrackableGameplaySystem:RegisterLostingtarget(luaObject, Callback, ...)
  return self.OnLostingTargetEvent:Register(luaObject, Callback, ...)
end

function s_S_TG_TrackableGameplaySystem:UnregisterLostingtarget(BindID)
  return self.OnLostingTargetEvent:UnRegister(BindID)
end

function s_S_TG_TrackableGameplaySystem:GetAlertValue()
  return self.NPCInstanceHandle and self.NPCInstanceHandle:GetAlertValue() or 0
end

function s_S_TG_TrackableGameplaySystem:CheckLostTarget(InstanceID)
  return true
end

function s_S_TG_TrackableGameplaySystem:ClearWaitList()
  if self.LoadNPCWaitingHandle then
    self.LoadNPCWaitingHandle:OnWaitingOver()
    self.LoadNPCWaitingHandle = nil
  end
end

function s_S_TG_TrackableGameplaySystem:QuitGameplay()
end

function s_S_TG_TrackableGameplaySystem:OnUIExist()
  self.ParentSubModule.OwnerSystem:QuitGameplay()
end

function s_S_TG_TrackableGameplaySystem:OnUIRechallenge()
  self.ParentSubModule.OwnerSystem:Rechallenge()
end

function s_S_TG_TrackableGameplaySystem:StartTrack()
  if self.TrackTableData then
    self:CreateNPC()
  else
    _SP.Logger.LogError("C_StoryTrackTable", self.GameplayID, nil, "s_S_TG_TrackableGameplaySystem:OnActive invalid track table data, gameplay id:%d", self.GameplayID or -1)
  end
end

function s_S_TG_TrackableGameplaySystem:Rechallenge()
  self.bPendingLastLostTarget = nil
  self.PendingFailState = nil
  self.bFailedScenarioStarted = false
  self.bPendingRechallenge = true
  self.bTransmitFinished = false
  local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if TransmitModule then
    local TransmitPosition = _SP.TypeConversion.NewTransform(self.TrackTableData.RechallengePosition, self.TrackTableData.RechallengeRotator)
    local TransmitOpts = {}
    TransmitOpts.bPlayFadeIn = true
    TransmitOpts.bUseBirdEffect = false
    TransmitOpts.FadeInDuration = 0
    TransmitModule:TransmitByTransform(TransmitPosition, TransmitOpts)
  else
    self.bTransmitFinished = true
    _SP.Logger.LogError("s_S_TG_TrackableGameplaySystem:Rechallenge, invalid Transmit module")
  end
end

function s_S_TG_TrackableGameplaySystem:OnTransmitFinish(ArriveState, WaitingList)
  if ArriveState ~= UE.ESPTransmitState.BeforeFadeOut or not self.bPendingRechallenge then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_S_TG_TrackableGameplaySystem:OnTransmitFinish")
  self.bTransmitFinished = true
  self.RechallengeWaitingList = WaitingList:RegisterWaitingList("RechallengeWaitingList")
  self:FinishSuccessPlayShow()
  self:SetGameplayState(_SP.DataManager.DataEnumTypeConfig.ETrackGameplayState.End)
  self:DestroyNPC()
end

function s_S_TG_TrackableGameplaySystem:IsGameStarted()
  return self.GameplayState == _SP.DataManager.DataEnumTypeConfig.ETrackGameplayState.Start
end

function s_S_TG_TrackableGameplaySystem:DrawDebugPlayerEndRange()
end

return s_S_TG_TrackableGameplaySystem
