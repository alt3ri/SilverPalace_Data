local BaseType = require("Global/Common/BaseType")
local s_CSM_AffinityInvite = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local AffinityInvitePipelineMode = {
  Enter = "Enter",
  SubmitTransmitHandoff = "SubmitTransmitHandoff",
  Handoff = "Handoff",
  Exit = "Exit",
  Stale = "Stale"
}
local AffinityInvitePipelineStep = {
  SubmitTransmit = "SubmitTransmit",
  SwitchRole = "SwitchRole",
  PlayScenario = "PlayScenario"
}
local INVITE_READ_CACHE_VERSION = 1
local INVITE_READ_CACHE_SYSTEM = "AffinityMainUI"
local INVITE_LOCATION_READ_CACHE_KEY_PREFIX = "InviteLocationRead:"
local REDDOT_INVITE_LOCATION_DYNAMIC_ID_OFFSET = 100000000

function s_CSM_AffinityInvite:OnConstruct()
  self.InviteState = self.ParentSubModule.SubModuleConfig.AffinityInviteState.None
  self.InviteSessionID = 0
  self.InviteContext = nil
  self.GameplaySystemDispatcher = nil
  self.GameplaySystemHandle = nil
  self.AffinityInviteSystemType = nil
  self.GameplaySystemDeActiveFinishBindID = nil
  self.InvitePipelineMode = nil
  self.InvitePipelinePhase = nil
  self.TransmitStartBindID = nil
  self.TransmitFinishBindID = nil
  self.bAwaitingTransmitFinish = false
  self.bTransmitStartHandled = false
  self.bSwitchRoleWaitingForTransmit = false
  self.bTransmitPendingSubmit = false
  self.InvitePipelineRequestCount = 0
  self.bInvitePipelineRequestQueued = false
  self.bInvitePipelineActive = false
  self.bInviteExitRequested = false
  self.InviteExitReason = nil
  self.bScenarioEndedDuringStart = false
  self.bStartingScenario = false
  self.ScenarioPreheatSys = nil
  self.ScenarioPreheatBindID = nil
  self.ScenarioPreheatID = nil
  self.ScenarioPreheatSessionID = nil
  self.bInviteScenarioPlaybackSubmitted = false
  self.bServerAcceptedInvite = false
  self.bGMDirectStart = false
  self.ActiveGiftController = nil
  self.ActiveGiftControllerSessionID = nil
  self.ClientTeamSessionID = nil
  self.bClientTeamSwitchRequested = false
  self.bClientTeamSwitchCompleted = false
  self.ClientTeamActiveBindID = nil
  self.ClientTeamSwitchElapsed = nil
  self.ClientTeamRestoreBindID = nil
  self.ClientTeamRestoreElapsed = nil
  self.bClientTeamRestoreRequested = false
  self.bClientTeamRecoveryPending = false
  self.bGiftPending = false
  self.bGiftSent = false
  self.PendingReturnItems = nil
  self.OnInviteGiftResultNotified = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.InviteDailyCount = 0
  self._InviteLocationReadSet = {}
end

function s_CSM_AffinityInvite:OnInitialize()
  self.AffinityModule = self:GetOtherSubModule("Affinity")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.GameplaySystemDispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
  self.AffinityInviteSystemType = _SP.SystemFunctionController.Config.SystemFunctionType.AffinityInvite
  self.InviteDailyCount = 0
  local AffinityCommon = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityCommon)
  if AffinityCommon then
    for _, ConfigRow in pairs(AffinityCommon) do
      if ConfigRow.Key == _SP.DataManager.DataEnumTypeConfig.AffinityCommConfType.InviteDailyCount then
        self.InviteDailyCount = math.max(0, tonumber(ConfigRow.Value) or 0)
        break
      end
    end
  end
  _SP.Logger.LogFormat("[AffinityInvite] s_CSM_AffinityInvite:OnInitialize InviteDailyCount:%d", self.InviteDailyCount)
  if self.GameplaySystemDispatcher and self.AffinityInviteSystemType then
    self.GameplaySystemHandle = self.GameplaySystemDispatcher:RequestSystemPipeline(self.AffinityInviteSystemType)
    if self.GameplaySystemHandle then
      self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
      self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
      self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare)
      self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
      self.GameplaySystemDeActiveFinishBindID = self.GameplaySystemDispatcher:RegisterSystemDeActiveFinishDelegate(self, self.OnGameSystemDeActiveFinished)
    else
      _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnInitialize failed to request invite pipeline")
    end
  else
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnInitialize missing invite pipeline dependency or type")
  end
  if self.AffinityModule then
    self.InviteGiftResultBindID = self.AffinityModule:RegisterOnRecvInviteGiftResult(self, self.OnInviteGiftResult)
  end
  local InviteResponseType = _SP.MsgInfo.MsgType.SC_RES_AFFINITY_INVITE_START
  if InviteResponseType then
    self.NetHandlerInviteStart = _SP.NetWork:RegisterNetHandler(InviteResponseType.cmd, self, self.OnInviteStartResponse)
  else
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnInitialize missing SC_RES_AFFINITY_INVITE_START")
  end
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnNetEstablish)
end

function s_CSM_AffinityInvite:OnUnInitialize()
  if self.bClientTeamSwitchRequested and self.bClientTeamRecoveryPending then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnUnInitialize client team recovery unconfirmed session:%s", tostring(self.ClientTeamSessionID))
  end
  if self.bClientTeamSwitchRequested and not self.bClientTeamRestoreRequested and self.PlayerDetailDataModule then
    self.bClientTeamRestoreRequested = true
    self.PlayerDetailDataModule:DeActiveClientCharacterTeam(false)
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnUnInitialize best effort client team restore session:%s", tostring(self.ClientTeamSessionID))
  end
  if self:IsInInvite() then
    self:_CompleteInviteCleanup("UnInitialize")
  end
  self:_UnregisterClientTeamEvents()
  if self.AffinityModule and self.InviteGiftResultBindID then
    self.AffinityModule:UnRegisterOnRecvInviteGiftResult(self.InviteGiftResultBindID)
    self.InviteGiftResultBindID = nil
  end
  if self.OnInviteGiftResultNotified then
    self.OnInviteGiftResultNotified:RemoveAll()
  end
  if self.NetHandlerInviteStart then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerInviteStart)
    self.NetHandlerInviteStart = nil
  end
  if self.NetOnEstablishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishHandle)
    self.NetOnEstablishHandle = nil
  end
  if self.GameplaySystemDispatcher and self.GameplaySystemDeActiveFinishBindID then
    self.GameplaySystemDispatcher:UnRegisterSystemDeActiveFinishDelegate(self.GameplaySystemDeActiveFinishBindID)
    self.GameplaySystemDeActiveFinishBindID = nil
  end
  if self.GameplaySystemDispatcher and self.AffinityInviteSystemType then
    self.GameplaySystemDispatcher:ReleaseSystemPipeline(self.AffinityInviteSystemType)
  end
  self.GameplaySystemHandle = nil
  self._InviteLocationReadSet = {}
end

function s_CSM_AffinityInvite:OnNetEstablish()
  local State = self.ParentSubModule.SubModuleConfig.AffinityInviteState
  if self.InviteState ~= State.Requesting or self.bServerAcceptedInvite or self.bGMDirectStart then
    return
  end
  local Context = self.InviteContext
  self:ExitInvite("ReconnectWithoutStartResponse")
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnNetEstablish reset pending start request session:%s uid:%s location:%s state:%s", tostring(Context and Context.SessionID), tostring(Context and Context.CharacterUID), tostring(Context and Context.LocationID), tostring(self.InviteState))
end

function s_CSM_AffinityInvite._OnInviteTransitionPreloaded(Owner, StyleRowID, bSuccess, ErrorMessage)
  local Context = Owner.System.InviteContext
  if not Context or Context.SessionID ~= Owner.SessionID then
    return
  end
  if not bSuccess then
    _SP.Logger.LogWarn("[AffinityInvite] dynamic transition preload failed row:%s session:%s error:%s", tostring(StyleRowID), tostring(Owner.SessionID), tostring(ErrorMessage))
  end
end

function s_CSM_AffinityInvite:_PreloadInviteTransition(SessionID)
  local StyleRowID = self.ParentSubModule.SubModuleConfig.AffinityTransitionStyleID
  local RequestID = _SP.UIManager:PreloadDynamicTransition(StyleRowID, {System = self, SessionID = SessionID}, s_CSM_AffinityInvite._OnInviteTransitionPreloaded)
  if nil == RequestID then
    _SP.Logger.LogWarn("[AffinityInvite] dynamic transition preload unavailable row:%s session:%s", tostring(StyleRowID), tostring(SessionID))
  end
end

function s_CSM_AffinityInvite:_PushInvitePipeline(Mode, SessionID, Step, bDeferStart)
  if not (self.GameplaySystemDispatcher and self.GameplaySystemHandle) or not self.AffinityInviteSystemType then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_PushInvitePipeline unavailable mode:%s session:%s", tostring(Mode), tostring(SessionID))
    return false
  end
  if self.bInvitePipelineRequestQueued then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:_PushInvitePipeline already queued mode:%s session:%s", tostring(Mode), tostring(SessionID))
    return true
  end
  self.bInvitePipelineRequestQueued = true
  self.InvitePipelineRequestCount = (self.InvitePipelineRequestCount or 0) + 1
  self.GameplaySystemDispatcher:PushRequest(self.AffinityInviteSystemType, {
    SessionID = SessionID,
    Mode = Mode,
    Step = Step
  }, _SP.SystemFunctionController.Config.GameplayExclusivity.Strong)
  if not bDeferStart then
    self.GameplaySystemDispatcher:Start()
  end
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_PushInvitePipeline queued mode:%s step:%s session:%s deferStart:%s", tostring(Mode), tostring(Step), tostring(SessionID), tostring(true == bDeferStart))
  return true
end

function s_CSM_AffinityInvite:_PushInviteEntryPipeline(SessionID)
  if not (self.GameplaySystemDispatcher and self.GameplaySystemHandle) or not self.AffinityInviteSystemType then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_PushInviteEntryPipeline unavailable session:%s", tostring(SessionID))
    return false
  end
  if self.InvitePipelineRequestCount > 0 or self.bInvitePipelineActive then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:_PushInviteEntryPipeline already queued session:%s count:%s", tostring(SessionID), tostring(self.InvitePipelineRequestCount))
    return false
  end
  local Strong = _SP.SystemFunctionController.Config.GameplayExclusivity.Strong
  self.GameplaySystemDispatcher:PushRequest(self.AffinityInviteSystemType, {
    SessionID = SessionID,
    Mode = AffinityInvitePipelineMode.Enter,
    Step = AffinityInvitePipelineStep.SwitchRole
  }, Strong)
  self.InvitePipelineRequestCount = self.InvitePipelineRequestCount + 1
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_PushInviteEntryPipeline queued step:%s session:%s", AffinityInvitePipelineStep.SwitchRole, tostring(SessionID))
  self.GameplaySystemDispatcher:PushRequest(self.AffinityInviteSystemType, {
    SessionID = SessionID,
    Mode = AffinityInvitePipelineMode.Enter,
    Step = AffinityInvitePipelineStep.PlayScenario
  }, Strong)
  self.InvitePipelineRequestCount = self.InvitePipelineRequestCount + 1
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_PushInviteEntryPipeline queued step:%s session:%s", AffinityInvitePipelineStep.PlayScenario, tostring(SessionID))
  self.bInvitePipelineRequestQueued = self.InvitePipelineRequestCount > 0
  return true
end

function s_CSM_AffinityInvite:OnGameSystemActivePrepare(ExecuteParams, OutActivePrepareParams)
  local PipelineRequest = type(ExecuteParams) == "table" and ExecuteParams[1] or nil
  local bRequestTransition = PipelineRequest and (PipelineRequest.Mode == AffinityInvitePipelineMode.Enter or PipelineRequest.Mode == AffinityInvitePipelineMode.Exit) and self.InviteContext and PipelineRequest.SessionID == self.InviteContext.SessionID and (PipelineRequest.Mode == AffinityInvitePipelineMode.Exit or PipelineRequest.Step == AffinityInvitePipelineStep.SwitchRole or PipelineRequest.Step == AffinityInvitePipelineStep.PlayScenario)
  if bRequestTransition and OutActivePrepareParams then
    OutActivePrepareParams.PlayFadeIn = true
    OutActivePrepareParams.TransitionStyleID = self.ParentSubModule.SubModuleConfig.AffinityTransitionStyleID
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnGameSystemActivePrepare request dispatcher transition session:%s step:%s mode:%s row:%s", tostring(PipelineRequest.SessionID), tostring(PipelineRequest.Step), tostring(PipelineRequest.Mode), tostring(OutActivePrepareParams.TransitionStyleID))
    return
  end
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnGameSystemActivePrepare session:%s step:%s mode:%s", tostring(PipelineRequest and PipelineRequest.SessionID), tostring(PipelineRequest and PipelineRequest.Step), tostring(PipelineRequest and PipelineRequest.Mode))
end

function s_CSM_AffinityInvite:OnGameSystemActiveStart(ExecuteParams)
  local PipelineRequest = type(ExecuteParams) == "table" and ExecuteParams[1] or nil
  local Context = self.InviteContext
  if PipelineRequest and Context and PipelineRequest.SessionID == Context.SessionID then
    if self.InvitePipelineRequestCount > 0 then
      self.InvitePipelineRequestCount = self.InvitePipelineRequestCount - 1
    end
    self.bInvitePipelineRequestQueued = self.InvitePipelineRequestCount > 0
  end
  if not (PipelineRequest and Context) or PipelineRequest.SessionID ~= Context.SessionID then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnGameSystemActiveStart invalid request or session")
    self.InvitePipelineMode = AffinityInvitePipelineMode.Stale
    self.InvitePipelinePhase = "ActiveStart"
    if not Context then
      self.bInvitePipelineRequestQueued = false
    end
    self:_CompletePipelineActiveStartAndExit()
    return
  end
  self.InvitePipelineMode = self.bInviteExitRequested and AffinityInvitePipelineMode.Exit or PipelineRequest.Mode or AffinityInvitePipelineMode.Enter
  self.InvitePipelinePhase = "ActiveStart"
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnGameSystemActiveStart mode:%s step:%s session:%s state:%s", tostring(self.InvitePipelineMode), tostring(PipelineRequest.Step), tostring(Context.SessionID), tostring(self.InviteState))
  if self.InvitePipelineMode == AffinityInvitePipelineMode.Exit then
    self.InviteState = self.ParentSubModule.SubModuleConfig.AffinityInviteState.Exiting
    self.bInviteExitRequested = true
    self.InviteExitReason = self.InviteExitReason or "ScenarioPipelineFinished"
    self:_CompletePipelineActiveStartAndExit()
    return
  end
  if self.InvitePipelineMode ~= AffinityInvitePipelineMode.Enter then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnGameSystemActiveStart invalid mode:%s session:%s", tostring(self.InvitePipelineMode), tostring(Context.SessionID))
    self:_FailAfterStart("InvalidPipelineMode")
    return
  end
  if PipelineRequest.Step == AffinityInvitePipelineStep.SubmitTransmit then
    if self.InviteState ~= self.ParentSubModule.SubModuleConfig.AffinityInviteState.Transmitting or not self.bTransmitPendingSubmit then
      _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnGameSystemActiveStart transmit request is not prepared session:%s", tostring(Context.SessionID))
      self:_FailAfterStart("TransmitNotPrepared")
      return
    end
    if not self:_CompletePipelineActiveStartAndHandoff(AffinityInvitePipelineMode.SubmitTransmitHandoff) then
      self:_FailAfterStart("TransmitHandoffFailed")
    end
  elseif PipelineRequest.Step == AffinityInvitePipelineStep.SwitchRole then
    if self.bAwaitingTransmitFinish and self.InviteState == self.ParentSubModule.SubModuleConfig.AffinityInviteState.Transmitting then
      self.bSwitchRoleWaitingForTransmit = true
      _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnGameSystemActiveStart wait in SwitchRole for matching transmit finish session:%s", tostring(Context.SessionID))
      return
    end
    self:_StartInviteSwitchRole(Context)
  elseif PipelineRequest.Step == AffinityInvitePipelineStep.PlayScenario then
    if self.InviteState ~= self.ParentSubModule.SubModuleConfig.AffinityInviteState.ReadyToPlayScenario or self.bAwaitingTransmitFinish or not self.bClientTeamSwitchCompleted then
      local bTransmitNotFinished = self.InviteState ~= self.ParentSubModule.SubModuleConfig.AffinityInviteState.ReadyToPlayScenario or self.bAwaitingTransmitFinish
      local Reason = bTransmitNotFinished and "TransmitNotFinished" or "ClientTeamSwitchNotCompleted"
      _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnGameSystemActiveStart PlayScenario prerequisites failed session:%s state:%s awaiting:%s teamCompleted:%s reason:%s", tostring(Context.SessionID), tostring(self.InviteState), tostring(self.bAwaitingTransmitFinish), tostring(self.bClientTeamSwitchCompleted), tostring(Reason))
      self:_FailAfterStart(Reason)
      return
    end
    self:_StartInviteScenario(Context)
  else
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnGameSystemActiveStart invalid step:%s session:%s", tostring(PipelineRequest.Step), tostring(Context.SessionID))
    self:_FailAfterStart("InvalidPipelineStep")
  end
end

function s_CSM_AffinityInvite:OnGameSystemDeActivePrepare(ExecuteParams, OutDeActivePrepareParams)
  if self.InvitePipelineMode == AffinityInvitePipelineMode.Exit then
    OutDeActivePrepareParams.PlayFadeIn = true
    OutDeActivePrepareParams.TransitionStyleID = self.ParentSubModule.SubModuleConfig.AffinityTransitionStyleID
  end
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnGameSystemDeActivePrepare mode:%s", tostring(self.InvitePipelineMode))
end

function s_CSM_AffinityInvite:_LogInvitePlayerLocation(Phase, Reason)
  local RoleManager = self:GetOtherSubModule("RoleManager")
  local PlayerX, PlayerY, PlayerZ
  if RoleManager then
    PlayerX, PlayerY, PlayerZ = RoleManager:GetCurrentCharacterLocation()
  end
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:%s playerLocation:%s,%s,%s reason:%s session:%s", tostring(Phase), tostring(PlayerX), tostring(PlayerY), tostring(PlayerZ), tostring(Reason), tostring(self.InviteContext and self.InviteContext.SessionID))
end

function s_CSM_AffinityInvite:OnGameSystemDeActiveStart(ExecuteParams)
  local Mode = self.InvitePipelineMode
  self.InvitePipelinePhase = "DeActiveStart"
  if Mode == AffinityInvitePipelineMode.Handoff or Mode == AffinityInvitePipelineMode.SubmitTransmitHandoff then
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnGameSystemDeActiveStart handoff mode:%s session:%s", tostring(Mode), tostring(self.InviteContext and self.InviteContext.SessionID))
  elseif Mode == AffinityInvitePipelineMode.Exit and self.bClientTeamSwitchRequested and not self.bClientTeamRecoveryPending then
    self.ClientTeamRestoreElapsed = self.ClientTeamRestoreElapsed or 0
    if self.bClientTeamSwitchCompleted then
      if not self:_RequestInviteClientTeamRestore() then
        self:_FailInviteClientTeamRestoreRequest()
      end
    else
      _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnGameSystemDeActiveStart wait activation before restore session:%s", tostring(self.ClientTeamSessionID))
    end
    return
  end
  if self.GameplaySystemHandle then
    self.GameplaySystemHandle:OnSystemDeActiveFinished({BlinkBlackOut = true})
  end
end

function s_CSM_AffinityInvite:_FinishInviteExitDeActivation()
  if self.InvitePipelineMode ~= AffinityInvitePipelineMode.Exit or self.InvitePipelinePhase ~= "DeActiveStart" or not self.GameplaySystemHandle then
    return
  end
  self.InvitePipelinePhase = "DeActiveFinishing"
  self.GameplaySystemHandle:OnSystemDeActiveFinished({BlinkBlackOut = true})
end

function s_CSM_AffinityInvite:OnGameSystemDeActiveFinished(SystemFunctionType, ExecuteParams, DeActiveFinishParams)
  if SystemFunctionType ~= self.AffinityInviteSystemType then
    return
  end
  local Mode = self.InvitePipelineMode
  self.InvitePipelineMode = nil
  self.InvitePipelinePhase = nil
  self.bInvitePipelineActive = false
  if Mode == AffinityInvitePipelineMode.SubmitTransmitHandoff then
    self.bInvitePipelineRequestQueued = self.InvitePipelineRequestCount > 0
    local Context = self.InviteContext
    if not Context or self.bInviteExitRequested then
      return
    end
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnGameSystemDeActiveFinished submit transmit after handoff session:%s", tostring(Context.SessionID))
    if not self:_SubmitInviteTransmission(Context) then
      self:_FailAfterStart("TransmitSubmitFailed")
    end
    return
  end
  if Mode == AffinityInvitePipelineMode.Handoff then
    self.bInvitePipelineRequestQueued = self.InvitePipelineRequestCount > 0
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnGameSystemDeActiveFinished handoff mode:%s session:%s", tostring(Mode), tostring(self.InviteContext and self.InviteContext.SessionID))
    return
  end
  if Mode == AffinityInvitePipelineMode.Stale then
    if not self.InviteContext then
      self.bInvitePipelineRequestQueued = false
    end
    return
  end
  self.bInvitePipelineRequestQueued = self.InvitePipelineRequestCount > 0
  if Mode == AffinityInvitePipelineMode.Exit then
    self:_CompleteInviteCleanup(self.InviteExitReason or "PipelineExit")
  end
end

function s_CSM_AffinityInvite:_CompletePipelineActiveStartAndExit()
  if not self.GameplaySystemHandle or self.InvitePipelinePhase ~= "ActiveStart" then
    return false
  end
  if self.InvitePipelineMode ~= AffinityInvitePipelineMode.Stale then
    self.InvitePipelineMode = AffinityInvitePipelineMode.Exit
  end
  local Context = self.InviteContext
  if Context and self.bClientTeamSwitchRequested and self.ClientTeamSessionID == Context.SessionID and not self.bClientTeamRecoveryPending then
    self.ClientTeamRestoreElapsed = self.ClientTeamRestoreElapsed or 0
    if self.bClientTeamSwitchCompleted then
      if not self:_RequestInviteClientTeamRestore() then
        self:_FailInviteClientTeamRestoreRequest()
      end
    else
      _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_CompletePipelineActiveStartAndExit wait activation before restore session:%s", tostring(self.ClientTeamSessionID))
    end
    return true
  end
  self.InvitePipelinePhase = "Active"
  self.GameplaySystemHandle:OnSystemActiveFinished()
  self.bInvitePipelineActive = true
  self.GameplaySystemHandle:TryExit()
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_CompletePipelineActiveStartAndExit exit requested session:%s", tostring(self.InviteContext and self.InviteContext.SessionID))
  return true
end

function s_CSM_AffinityInvite:_CompletePipelineActiveStartAndHandoff(Mode)
  if not self.GameplaySystemHandle or self.InvitePipelinePhase ~= "ActiveStart" then
    return false
  end
  self.InvitePipelineMode = Mode
  self.InvitePipelinePhase = "Active"
  self.GameplaySystemHandle:OnSystemActiveFinished()
  self.bInvitePipelineActive = true
  self.GameplaySystemHandle:TryExit()
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_CompletePipelineActiveStartAndHandoff mode:%s session:%s", tostring(Mode), tostring(self.InviteContext and self.InviteContext.SessionID))
  return true
end

function s_CSM_AffinityInvite:_CompletePipelineActiveStart()
  if not self.GameplaySystemHandle or self.InvitePipelinePhase ~= "ActiveStart" then
    return false
  end
  self.InvitePipelinePhase = "Active"
  self.bInvitePipelineActive = true
  self.GameplaySystemHandle:OnSystemActiveFinished()
  return true
end

function s_CSM_AffinityInvite:_StartInviteTransmission(Context)
  if not Context or not Context.Position then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_StartInviteTransmission location position missing session:%s", tostring(Context and Context.SessionID))
    return false
  end
  local Rotation = Context.Rotation or BaseType.FRotator:new(0, 0, 0)
  Context.TargetTransform = _SP.TypeConversion.NewTransform(Context.Position, Rotation)
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if not TransmitModule then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_StartInviteTransmission TransmitSystem unavailable")
    return false
  end
  local BindID = TransmitModule:RegisterOnTransmitFinishWithData(self, self.OnTransmitFinished)
  if not BindID then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_StartInviteTransmission register callback failed")
    return false
  end
  local StartBindID = TransmitModule:RegisterOnTransmitStart(self, self.OnTransmitStarted)
  if not StartBindID then
    TransmitModule:UnRegisterOnTransmitFinishWithData(BindID)
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_StartInviteTransmission register start callback failed")
    return false
  end
  self.TransmitModule = TransmitModule
  self.TransmitStartBindID = StartBindID
  self.TransmitFinishBindID = BindID
  self.TransmitElapsed = nil
  self.bAwaitingTransmitFinish = false
  self.bTransmitStartHandled = false
  self.bSwitchRoleWaitingForTransmit = false
  self.bTransmitPendingSubmit = true
  self.InviteState = self.ParentSubModule.SubModuleConfig.AffinityInviteState.Transmitting
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_StartInviteTransmission prepared location:%s scenario:%s session:%s", tostring(Context.LocationID), tostring(Context.ScenarioID), tostring(Context.SessionID))
  return true
end

function s_CSM_AffinityInvite:_SubmitInviteTransmission(Context)
  if not (Context and self.InviteContext and Context.SessionID == self.InviteContext.SessionID and self.bTransmitPendingSubmit and self.TransmitModule) or not Context.TargetTransform then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_SubmitInviteTransmission invalid pending request session:%s", tostring(Context and Context.SessionID))
    return false
  end
  local TransmitModule = self.TransmitModule
  self.bTransmitPendingSubmit = false
  self.TransmitElapsed = 0
  self.bAwaitingTransmitFinish = true
  TransmitModule:TransmitByTransform(Context.TargetTransform, {
    TransitionStyleID = self.ParentSubModule.SubModuleConfig.AffinityTransitionStyleID
  })
  if not self:_PushInviteEntryPipeline(Context.SessionID) then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_SubmitInviteTransmission requested async transmission location:%s scenario:%s session:%s", tostring(Context.LocationID), tostring(Context.ScenarioID), tostring(Context.SessionID))
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_SubmitInviteTransmission waiting for matching transmit finish session:%s", tostring(Context.SessionID))
  return true
end

function s_CSM_AffinityInvite:GetDailyInviteRemainingCount()
  return self.AffinityModule and self.AffinityModule:GetDailyInviteRemainingCount() or 0
end

function s_CSM_AffinityInvite:GetInviteDailyCount()
  return self.InviteDailyCount
end

function s_CSM_AffinityInvite:GetInviteCount(CharacterUID, LocationID)
  return self.AffinityModule and self.AffinityModule:GetInviteCount(CharacterUID, LocationID) or 0
end

function s_CSM_AffinityInvite:GetInviteRedDotScenarioIDs(CharacterID, LocationID)
  local Result = {}
  if type(CharacterID) ~= "number" or CharacterID <= 0 or 0 ~= CharacterID % 1 or type(LocationID) ~= "number" or LocationID <= 0 or 0 ~= LocationID % 1 then
    return _SP.SPUtil.MakeDeepConst(Result)
  end
  local TableType = _SP.DataManager.DBConfig.TableType.C_AffinityInviteLocation
  local Location = TableType and _SP.DataManager:GetTableRowByID(TableType, LocationID)
  if not Location then
    return _SP.SPUtil.MakeDeepConst(Result)
  end
  local Seen = {}
  local ScenarioPools = {
    self:_GetScenarioIDs(Location.FirstTimeScenarioIDs, CharacterID) or {},
    self:_GetScenarioIDs(Location.ScenarioIDs, CharacterID) or {}
  }
  for _, ScenarioPool in ipairs(ScenarioPools) do
    for _, RawScenarioID in ipairs(ScenarioPool) do
      local ScenarioID = tonumber(RawScenarioID) or 0
      if ScenarioID > 0 and 0 == ScenarioID % 1 and not Seen[ScenarioID] then
        Seen[ScenarioID] = true
        Result[#Result + 1] = ScenarioID
      end
    end
  end
  return _SP.SPUtil.MakeDeepConst(Result)
end

function s_CSM_AffinityInvite:_GetInviteLocationReadSet(CharacterID)
  local Cached = self._InviteLocationReadSet[CharacterID]
  if Cached then
    return Cached
  end
  local LocalCacheManager = _SP.LocalCacheManager
  if not LocalCacheManager or type(LocalCacheManager.GetLCUserSetting) ~= "function" then
    return {}
  end
  local CacheKey = INVITE_LOCATION_READ_CACHE_KEY_PREFIX .. tostring(CharacterID)
  local CacheValue = LocalCacheManager:GetLCUserSetting(INVITE_READ_CACHE_VERSION, INVITE_READ_CACHE_SYSTEM, CacheKey)
  local ReadSet = {}
  if type(CacheValue) == "string" then
    for RawLocationID in string.gmatch(CacheValue, "[^,]+") do
      local LocationID = tonumber(RawLocationID) or 0
      if LocationID > 0 and 0 == LocationID % 1 then
        ReadSet[LocationID] = true
      end
    end
  end
  self._InviteLocationReadSet[CharacterID] = ReadSet
  return ReadSet
end

function s_CSM_AffinityInvite:IsInviteLocationRead(CharacterID, LocationID)
  if type(CharacterID) ~= "number" or CharacterID <= 0 or 0 ~= CharacterID % 1 or type(LocationID) ~= "number" or LocationID <= 0 or 0 ~= LocationID % 1 then
    return false
  end
  return self:_GetInviteLocationReadSet(CharacterID)[LocationID] == true
end

function s_CSM_AffinityInvite:MarkInviteLocationRead(CharacterID, LocationID)
  if type(CharacterID) ~= "number" or CharacterID <= 0 or 0 ~= CharacterID % 1 or type(LocationID) ~= "number" or LocationID <= 0 or 0 ~= LocationID % 1 or self:IsInviteLocationRead(CharacterID, LocationID) then
    return false
  end
  local LocalCacheManager = _SP.LocalCacheManager
  if not LocalCacheManager or type(LocalCacheManager.SaveUserSetting) ~= "function" then
    _SP.Logger.LogWarn("[AffinityInvite] MarkInviteLocationRead LocalCacheManager unavailable CharacterID:%d LocationID:%d", CharacterID, LocationID)
    return false
  end
  local ReadSet = self:_GetInviteLocationReadSet(CharacterID)
  ReadSet[LocationID] = true
  local LocationIDs = {}
  for ReadLocationID in pairs(ReadSet) do
    LocationIDs[#LocationIDs + 1] = ReadLocationID
  end
  table.sort(LocationIDs)
  local SerializedIDs = {}
  for _, ReadLocationID in ipairs(LocationIDs) do
    SerializedIDs[#SerializedIDs + 1] = tostring(ReadLocationID)
  end
  local CacheKey = INVITE_LOCATION_READ_CACHE_KEY_PREFIX .. tostring(CharacterID)
  local bSaved = LocalCacheManager:SaveUserSetting(INVITE_READ_CACHE_VERSION, INVITE_READ_CACHE_SYSTEM, CacheKey, table.concat(SerializedIDs, ","))
  if not bSaved then
    ReadSet[LocationID] = nil
    _SP.Logger.LogWarn("[AffinityInvite] MarkInviteLocationRead SaveUserSetting failed CharacterID:%d LocationID:%d", CharacterID, LocationID)
    return false
  end
  local AffinityData = self.AffinityModule and self.AffinityModule:GetAffinityDataByCharacterID(CharacterID)
  local AffinityRedDotSystem = self.AffinityModule and self.AffinityModule:GetAffinityRedDotSystem()
  if AffinityRedDotSystem and AffinityData and AffinityData.UniqueID then
    AffinityRedDotSystem:RefreshCharacterRedDot(AffinityData.UniqueID)
  end
  return true
end

function s_CSM_AffinityInvite:ClearAllInviteLocationRead()
  local LocalCacheManager = _SP.LocalCacheManager
  if not LocalCacheManager or type(LocalCacheManager.GetLCUserSysSetting) ~= "function" or "function" ~= type(LocalCacheManager.SaveUserSysSetting) then
    _SP.Logger.LogError("[AffinityInvite] ClearAllInviteLocationRead LocalCacheManager unavailable")
    return false
  end
  local AffinityRedDotSystem = self.AffinityModule and self.AffinityModule:GetAffinityRedDotSystem()
  if not AffinityRedDotSystem or "function" ~= type(AffinityRedDotSystem.RefreshAllCharacterRedDots) then
    _SP.Logger.LogError("[AffinityInvite] ClearAllInviteLocationRead AffinityRedDotSystem unavailable")
    return false
  end
  local CacheSystem = LocalCacheManager:GetLCUserSysSetting(INVITE_READ_CACHE_VERSION, INVITE_READ_CACHE_SYSTEM)
  local ChangedParams = {}
  local ClearedCount = 0
  for _, Param in pairs(CacheSystem and CacheSystem.params or {}) do
    local ParamName = Param and Param.param
    if type(ParamName) == "string" and string.sub(ParamName, 1, #INVITE_LOCATION_READ_CACHE_KEY_PREFIX) == INVITE_LOCATION_READ_CACHE_KEY_PREFIX then
      ChangedParams[#ChangedParams + 1] = {
        Param = Param,
        OldValue = Param.paramValue
      }
      Param.paramValue = ""
      ClearedCount = ClearedCount + 1
    end
  end
  if ClearedCount > 0 then
    local bSaved = LocalCacheManager:SaveUserSysSetting(INVITE_READ_CACHE_SYSTEM, CacheSystem)
    if not bSaved then
      for _, ChangedParam in ipairs(ChangedParams) do
        ChangedParam.Param.paramValue = ChangedParam.OldValue
      end
      _SP.Logger.LogError("[AffinityInvite] ClearAllInviteLocationRead SaveUserSysSetting failed")
      return false
    end
  end
  self._InviteLocationReadSet = {}
  AffinityRedDotSystem:RefreshAllCharacterRedDots()
  _SP.Logger.LogFormat("[AffinityInvite] ClearAllInviteLocationRead completed clearedCharacterCount:%d", ClearedCount)
  return true
end

function s_CSM_AffinityInvite:GetInviteLocationRedDotDynamicID(CharacterID, LocationID)
  if type(CharacterID) ~= "number" or CharacterID <= 0 or 0 ~= CharacterID % 1 or type(LocationID) ~= "number" or LocationID <= 0 or 0 ~= LocationID % 1 or LocationID >= REDDOT_INVITE_LOCATION_DYNAMIC_ID_OFFSET then
    _SP.Logger.LogCfgError("C_AffinityInviteLocation", LocationID, "ID", "[AffinityInvite] GetInviteLocationRedDotDynamicID invalid CharacterID:%s LocationID:%s", tostring(CharacterID), tostring(LocationID))
    return 0
  end
  return CharacterID * REDDOT_INVITE_LOCATION_DYNAMIC_ID_OFFSET + LocationID
end

function s_CSM_AffinityInvite:GetInviteLocationList(CharacterID)
  local LocationList = {}
  if not self.AffinityModule then
    return _SP.SPUtil.MakeDeepConst(LocationList)
  end
  local AffinityData = self.AffinityModule:GetAffinityDataByCharacterID(CharacterID)
  local TableType = _SP.DataManager.DBConfig.TableType.C_AffinityInviteLocation
  local LocationTable = TableType and _SP.DataManager:GetTable(TableType)
  if not AffinityData or not LocationTable then
    return _SP.SPUtil.MakeDeepConst(LocationList)
  end
  local CharacterUID = AffinityData.UniqueID
  for _, Location in pairs(LocationTable) do
    local FirstTimeScenarioIDs = self:_GetScenarioIDs(Location.FirstTimeScenarioIDs, CharacterID)
    local NormalScenarioIDs = self:_GetScenarioIDs(Location.ScenarioIDs, CharacterID)
    local bHasScenarioConfig = FirstTimeScenarioIDs and #FirstTimeScenarioIDs > 0 or NormalScenarioIDs and #NormalScenarioIDs > 0
    if Location.ID and Location.Position and bHasScenarioConfig then
      local bIsUnlocked, UnlockLevel = self:_GetLocationUnlockInfo(CharacterID, AffinityData.Level, Location.ID)
      LocationList[#LocationList + 1] = {
        LocationID = Location.ID,
        Name = Location.Name or 0,
        Disctrict = Location.Disctrict or 0,
        IconPath = Location.IconPath or "",
        BGPath = Location.BGPath or "",
        Recommend = Location.Recommend or 0,
        Priority = Location.Priority or 0,
        InviteCount = self:GetInviteCount(CharacterUID, Location.ID),
        IsUnlocked = bIsUnlocked,
        UnlockLevel = UnlockLevel
      }
    end
  end
  table.sort(LocationList, function(A, B)
    if A.UnlockLevel ~= B.UnlockLevel then
      return A.UnlockLevel < B.UnlockLevel
    end
    return A.LocationID < B.LocationID
  end)
  return _SP.SPUtil.MakeDeepConst(LocationList)
end

function s_CSM_AffinityInvite:RegisterOnInviteInfoChanged(LuaObject, Callback, ...)
  return self.AffinityModule and self.AffinityModule:RegisterOnAllAffinityChanged(LuaObject, Callback, ...)
end

function s_CSM_AffinityInvite:UnRegisterOnInviteInfoChanged(BindID)
  if self.AffinityModule and BindID then
    self.AffinityModule:UnRegisterOnAllAffinityChanged(BindID)
  end
end

function s_CSM_AffinityInvite:RegisterOnInviteGiftResultNotified(LuaObject, Callback, ...)
  return self.OnInviteGiftResultNotified:Register(LuaObject, Callback, ...)
end

function s_CSM_AffinityInvite:UnRegisterOnInviteGiftResultNotified(BindID)
  if BindID then
    self.OnInviteGiftResultNotified:UnRegister(BindID)
  end
end

function s_CSM_AffinityInvite:IsInInvite()
  return self.InviteState ~= self.ParentSubModule.SubModuleConfig.AffinityInviteState.None or self.bClientTeamRecoveryPending
end

function s_CSM_AffinityInvite:GetCurrentInviteContext()
  if not self.InviteContext then
    return nil
  end
  local Context = {
    CharacterUID = self.InviteContext.CharacterUID,
    CharacterID = self.InviteContext.CharacterID,
    LocationID = self.InviteContext.LocationID,
    ScenarioID = self.InviteContext.ScenarioID,
    SessionID = self.InviteContext.SessionID,
    InviteState = self.InviteState
  }
  return _SP.SPUtil.MakeDeepConst(Context)
end

function s_CSM_AffinityInvite:RegisterGiftController(Controller, SessionID)
  if not (Controller and self.InviteContext) or self.InviteState ~= self.ParentSubModule.SubModuleConfig.AffinityInviteState.PlayingScenario or self.InviteContext.SessionID ~= SessionID then
    return false
  end
  self.ActiveGiftController = Controller
  self.ActiveGiftControllerSessionID = SessionID
  return true
end

function s_CSM_AffinityInvite:UnregisterGiftController(Controller, SessionID)
  if self.ActiveGiftController == Controller and self.ActiveGiftControllerSessionID == SessionID then
    self.ActiveGiftController = nil
    self.ActiveGiftControllerSessionID = nil
  end
end

function s_CSM_AffinityInvite:OnInviteSendGiftUIOpen(Controller, SessionID)
  if not (Controller and SessionID) or not self.InviteContext then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:OnInviteSendGiftUIOpen invalid params session:%s", tostring(SessionID))
    return false
  end
  if self.InviteState ~= self.ParentSubModule.SubModuleConfig.AffinityInviteState.PlayingScenario or self.InviteContext.SessionID ~= SessionID then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:OnInviteSendGiftUIOpen stale session:%s current:%s state:%s", tostring(SessionID), tostring(self.InviteContext.SessionID), tostring(self.InviteState))
    return false
  end
  if self.ActiveGiftController and self.ActiveGiftController ~= Controller then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:OnInviteSendGiftUIOpen replace active controller session:%s", tostring(SessionID))
  end
  local bRegistered = self:RegisterGiftController(Controller, SessionID)
  _SP.Logger.LogFormat("[AffinityInvite] s_CSM_AffinityInvite:OnInviteSendGiftUIOpen session:%s uid:%s pending:%s sent:%s registered:%s", tostring(SessionID), tostring(self.InviteContext.CharacterUID), tostring(self.bGiftPending), tostring(self.bGiftSent), tostring(bRegistered))
  return bRegistered
end

function s_CSM_AffinityInvite:OnInviteSendGiftUIClose(Controller, SessionID)
  if not Controller or not SessionID then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:OnInviteSendGiftUIClose invalid params session:%s", tostring(SessionID))
    return false
  end
  if self.ActiveGiftController ~= Controller or self.ActiveGiftControllerSessionID ~= SessionID then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:OnInviteSendGiftUIClose ignored session:%s activeSession:%s", tostring(SessionID), tostring(self.ActiveGiftControllerSessionID))
    return false
  end
  _SP.Logger.LogFormat("[AffinityInvite] s_CSM_AffinityInvite:OnInviteSendGiftUIClose session:%s pending:%s sent:%s", tostring(SessionID), tostring(self.bGiftPending), tostring(self.bGiftSent))
  if self.bGiftPending then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:OnInviteSendGiftUIClose gift pending, result will continue without UI session:%s", tostring(SessionID))
  end
  self:UnregisterGiftController(Controller, SessionID)
  return true
end

function s_CSM_AffinityInvite:GM_AdvanceGiftBranch(BranchName)
  if not (self.InviteContext and self.InviteState == self.ParentSubModule.SubModuleConfig.AffinityInviteState.PlayingScenario and self.ActiveGiftController) or self.ActiveGiftControllerSessionID ~= self.InviteContext.SessionID then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:GM_AdvanceGiftBranch no active invite gift UI")
    return false
  end
  if "Skip" ~= BranchName and "NormalGift" ~= BranchName and "ReturnGift" ~= BranchName then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:GM_AdvanceGiftBranch invalid branch:%s", tostring(BranchName))
    return false
  end
  return self.ActiveGiftController:GM_AdvanceGiftBranch(BranchName) == true
end

function s_CSM_AffinityInvite:_GetLocationUnlockInfo(CharacterID, Level, LocationID)
  local TableType = _SP.DataManager.DBConfig.TableType.P_AffinityLevel
  local LevelTable = TableType and _SP.DataManager:GetTable(TableType)
  if not LevelTable then
    return false, 0
  end
  local bIsUnlocked = false
  local UnlockLevel
  for _, LevelRow in pairs(LevelTable) do
    if LevelRow.CharacterID == CharacterID then
      local UnlockLocations = LevelRow.UnlockLocationID
      local bContainsLocation = false
      if type(UnlockLocations) == "number" then
        bContainsLocation = UnlockLocations == LocationID
      elseif type(UnlockLocations) == "string" then
        for ConfigLocationID in string.gmatch(UnlockLocations, "%d+") do
          if tonumber(ConfigLocationID) == LocationID then
            bContainsLocation = true
            break
          end
        end
      elseif type(UnlockLocations) == "table" then
        for _, ConfigLocationID in ipairs(UnlockLocations) do
          if tonumber(ConfigLocationID) == LocationID then
            bContainsLocation = true
            break
          end
        end
      end
      if bContainsLocation then
        if nil == UnlockLevel or UnlockLevel > LevelRow.Level then
          UnlockLevel = LevelRow.Level
        end
        if Level >= LevelRow.Level then
          bIsUnlocked = true
        end
      end
    end
  end
  return bIsUnlocked, UnlockLevel or 0
end

function s_CSM_AffinityInvite:_IsLocationUnlocked(CharacterID, Level, LocationID)
  local bIsUnlocked = self:_GetLocationUnlockInfo(CharacterID, Level, LocationID)
  return bIsUnlocked
end

function s_CSM_AffinityInvite:_GetScenarioIDs(ScenarioMapping, CharacterID)
  if type(ScenarioMapping) ~= "string" then
    return nil
  end
  for Entry in string.gmatch(ScenarioMapping, "[^#]+") do
    local ConfigCharacterID, ScenarioList = string.match(Entry, "^(%d+)=(.+)$")
    if tonumber(ConfigCharacterID) == CharacterID then
      if ScenarioList:find("[^%d%-]") or ScenarioList:sub(1, 1) == "-" or ScenarioList:sub(-1) == "-" or ScenarioList:find("--", 1, true) then
        return nil
      end
      local ScenarioIDs = {}
      for ScenarioID in string.gmatch(ScenarioList, "[^-]+") do
        ScenarioIDs[#ScenarioIDs + 1] = tonumber(ScenarioID)
      end
      return ScenarioIDs
    end
  end
  return nil
end

function s_CSM_AffinityInvite:_SelectScenarioID(Location, CharacterID, PlayedScenarioIDs, bRandom)
  local FirstTimeIDs = self:_GetScenarioIDs(Location.FirstTimeScenarioIDs, CharacterID) or {}
  local NormalIDs = self:_GetScenarioIDs(Location.ScenarioIDs, CharacterID) or {}
  local PlayedMap = {}
  for _, ScenarioID in ipairs(PlayedScenarioIDs or {}) do
    PlayedMap[ScenarioID] = true
  end
  for _, ScenarioID in ipairs(FirstTimeIDs) do
    if not PlayedMap[ScenarioID] then
      return ScenarioID
    end
  end
  for _, ScenarioID in ipairs(NormalIDs) do
    if not PlayedMap[ScenarioID] then
      return ScenarioID
    end
  end
  if #NormalIDs > 0 then
    return NormalIDs[bRandom and math.random(#NormalIDs) or 1]
  end
  return nil
end

function s_CSM_AffinityInvite:CanStartInvite(CharacterUID, LocationID)
  return self:_CanStartInvite(CharacterUID, LocationID, false)
end

function s_CSM_AffinityInvite:_CanStartInvite(CharacterUID, LocationID, bIgnoreDailyInviteCount, SpecifiedScenarioID)
  local Result = self.ParentSubModule.SubModuleConfig.AffinityInviteCheckResult
  if not LocationID then
    _SP.Logger.LogCfgError("C_AffinityInviteLocation", LocationID, nil, "[AffinityInvite] s_CSM_AffinityInvite:CanStartInvite location ID is invalid")
    return false, Result.LocationCfgError
  end
  if not self.AffinityModule or not CharacterUID then
    return false, Result.CharacterAffinityNotSupport
  end
  local AffinityData = self.AffinityModule:GetAffinityData(CharacterUID)
  if not AffinityData then
    return false, Result.CharacterAffinityNotSupport
  end
  if not self.AffinityModule:IsCharacterAffinityUnlocked(AffinityData.CharacterID) then
    return false, Result.AffinityLocked
  end
  if not self:_IsLocationUnlocked(AffinityData.CharacterID, AffinityData.Level, LocationID) then
    return false, Result.LocationLocked
  end
  if self:IsInInvite() then
    local Context = self.InviteContext
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] CanStartInvite blocked reason:InviteInProgress uid:%s location:%s state:%s session:%s activeUid:%s activeLocation:%s serverAccepted:%s recoveryPending:%s", tostring(CharacterUID), tostring(LocationID), tostring(self.InviteState), tostring(Context and Context.SessionID), tostring(Context and Context.CharacterUID), tostring(Context and Context.LocationID), tostring(self.bServerAcceptedInvite), tostring(self.bClientTeamRecoveryPending))
    return false, Result.InviteInProgress
  end
  if not bIgnoreDailyInviteCount and self:GetDailyInviteRemainingCount() <= 0 then
    return false, Result.InviteCountExhausted
  end
  local RomanticDate = self:GetOtherSubModule("RomanticDate")
  if RomanticDate and RomanticDate:IsInRomanticDateState() then
    return false, Result.RomanticDateInProgress
  end
  local TableType = _SP.DataManager.DBConfig.TableType.C_AffinityInviteLocation
  local Location = _SP.DataManager:GetTableRowByID(TableType, LocationID)
  if not Location or not Location.Position then
    local ConfigField = Location and "Position" or nil
    _SP.Logger.LogCfgError("C_AffinityInviteLocation", LocationID, ConfigField, "[AffinityInvite] s_CSM_AffinityInvite:CanStartInvite location config invalid, locationID:%s", tostring(LocationID))
    return false, Result.LocationCfgError
  end
  local ScenarioID = SpecifiedScenarioID
  if nil == ScenarioID then
    local PlayedScenarioIDs = self.AffinityModule:GetInviteScenarioIDs(CharacterUID, LocationID)
    ScenarioID = self:_SelectScenarioID(Location, AffinityData.CharacterID, PlayedScenarioIDs, false)
    if not ScenarioID then
      _SP.Logger.LogCfgError("C_AffinityInviteLocation", LocationID, "ScenarioIDs", "[AffinityInvite] s_CSM_AffinityInvite:CanStartInvite scenario config missing, characterID:%s locationID:%s", tostring(AffinityData.CharacterID), tostring(LocationID))
      return false, Result.ScenarioCfgError
    end
  elseif type(ScenarioID) ~= "number" or ScenarioID <= 0 or ScenarioID ~= math.floor(ScenarioID) then
    _SP.Logger.LogCfgError("C_AffinityInviteLocation", LocationID, "ScenarioIDs", "[AffinityInvite] s_CSM_AffinityInvite:CanStartInvite specified scenario ID invalid, characterID:%s locationID:%s scenarioID:%s", tostring(AffinityData.CharacterID), tostring(LocationID), tostring(ScenarioID))
    return false, Result.ScenarioCfgError
  end
  local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  local ScenarioSys = ScenarioModule and ScenarioModule:GetSubModuleSystem("ScenarioSys")
  local ScenarioType = ScenarioSys and ScenarioSys:GetScenarioType(ScenarioID)
  if ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.G then
    _SP.Logger.LogCfgError("C_AffinityInviteLocation", LocationID, "ScenarioIDs", "[AffinityInvite] s_CSM_AffinityInvite:CanStartInvite main scenario must be G type, scenarioID:%s characterID:%s locationID:%s type:%s", tostring(ScenarioID), tostring(AffinityData.CharacterID), tostring(LocationID), tostring(ScenarioType))
    return false, Result.ScenarioCfgError
  end
  return true, Result.Success
end

function s_CSM_AffinityInvite:ReqStartInvite(CharacterUID, LocationID)
  local bCanStart, Reason = self:CanStartInvite(CharacterUID, LocationID)
  if not bCanStart then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:ReqStartInvite blocked uid:%s location:%s reason:%s", tostring(CharacterUID), tostring(LocationID), tostring(Reason))
    return false
  end
  local AffinityData = self.AffinityModule:GetAffinityData(CharacterUID)
  local Location = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityInviteLocation, LocationID)
  local PlayedScenarioIDs = self.AffinityModule:GetInviteScenarioIDs(CharacterUID, LocationID)
  local ScenarioID = self:_SelectScenarioID(Location, AffinityData.CharacterID, PlayedScenarioIDs, true)
  local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  local ScenarioSys = ScenarioModule and ScenarioModule:GetSubModuleSystem("ScenarioSys")
  local ScenarioType = ScenarioSys and ScenarioSys:GetScenarioType(ScenarioID)
  if not ScenarioID or ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.G then
    _SP.Logger.LogCfgError("C_AffinityInviteLocation", LocationID, "ScenarioIDs", "[AffinityInvite] s_CSM_AffinityInvite:ReqStartInvite main scenario must be G type, scenarioID:%s characterID:%s locationID:%s type:%s", tostring(ScenarioID), tostring(AffinityData.CharacterID), tostring(LocationID), tostring(ScenarioType))
    return false
  end
  return self:_SendInviteStartRequest(CharacterUID, LocationID, ScenarioID, AffinityData, Location, "ReqStartInvite")
end

function s_CSM_AffinityInvite:GM_ReqStartInvite(CharacterUID, LocationID, ScenarioID)
  CharacterUID = tonumber(CharacterUID)
  LocationID = tonumber(LocationID)
  ScenarioID = tonumber(ScenarioID)
  if not (CharacterUID and not (CharacterUID <= 0) and LocationID and not (LocationID <= 0) and ScenarioID) or ScenarioID <= 0 or ScenarioID ~= math.floor(ScenarioID) then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:GM_ReqStartInvite invalid params uid:%s location:%s scenario:%s", tostring(CharacterUID), tostring(LocationID), tostring(ScenarioID))
    return false
  end
  local bCanStart, Reason = self:_CanStartInvite(CharacterUID, LocationID, false, ScenarioID)
  if not bCanStart then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:GM_ReqStartInvite blocked uid:%s location:%s reason:%s", tostring(CharacterUID), tostring(LocationID), tostring(Reason))
    return false
  end
  local AffinityData = self.AffinityModule and self.AffinityModule:GetAffinityData(CharacterUID)
  local LocationTableType = _SP.DataManager.DBConfig.TableType.C_AffinityInviteLocation
  local Location = _SP.DataManager:GetTableRowByID(LocationTableType, LocationID)
  if not (AffinityData and Location) or not Location.Position then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:GM_ReqStartInvite character/location config unavailable uid:%s location:%s", tostring(CharacterUID), tostring(LocationID))
    return false
  end
  return self:_SendInviteStartRequest(CharacterUID, LocationID, ScenarioID, AffinityData, Location, "GM_ReqStartInvite")
end

function s_CSM_AffinityInvite:GM_StartInviteTransmission(CharacterUID, LocationID, ScenarioID)
  CharacterUID = tonumber(CharacterUID)
  LocationID = tonumber(LocationID)
  ScenarioID = tonumber(ScenarioID)
  if not (CharacterUID and not (CharacterUID <= 0) and LocationID and not (LocationID <= 0) and ScenarioID) or ScenarioID <= 0 or ScenarioID ~= math.floor(ScenarioID) then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:GM_StartInviteTransmission invalid params uid:%s location:%s scenario:%s", tostring(CharacterUID), tostring(LocationID), tostring(ScenarioID))
    return false
  end
  local bCanStart, Reason = self:_CanStartInvite(CharacterUID, LocationID, true, ScenarioID)
  if not bCanStart then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:GM_StartInviteTransmission blocked uid:%s location:%s reason:%s", tostring(CharacterUID), tostring(LocationID), tostring(Reason))
    return false
  end
  local AffinityData = self.AffinityModule and self.AffinityModule:GetAffinityData(CharacterUID)
  local LocationTableType = _SP.DataManager.DBConfig.TableType.C_AffinityInviteLocation
  local Location = _SP.DataManager:GetTableRowByID(LocationTableType, LocationID)
  if not (AffinityData and Location) or not Location.Position then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:GM_StartInviteTransmission character/location config unavailable uid:%s location:%s", tostring(CharacterUID), tostring(LocationID))
    return false
  end
  if not (self.GameplaySystemDispatcher and self.GameplaySystemHandle) or not self.AffinityInviteSystemType then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:GM_StartInviteTransmission invite pipeline unavailable")
    return false
  end
  self.InviteSessionID = self.InviteSessionID + 1
  local SessionID = self.InviteSessionID
  self.InviteContext = {
    CharacterUID = CharacterUID,
    CharacterID = AffinityData.CharacterID,
    LocationID = LocationID,
    ScenarioID = ScenarioID,
    Position = Location.Position,
    Rotation = Location.Rotation,
    SessionID = SessionID
  }
  self:_PreloadInviteTransition(SessionID)
  self.InviteState = self.ParentSubModule.SubModuleConfig.AffinityInviteState.Requesting
  self.bServerAcceptedInvite = false
  self.bGMDirectStart = true
  self.bGiftPending = false
  self.bGiftSent = false
  if not self:_StartInviteTransmission(self.InviteContext) then
    self:_FailAfterStart("GMDirectTransmitPrepareFailed")
    return false
  end
  if not self:_PushInvitePipeline(AffinityInvitePipelineMode.Enter, SessionID, AffinityInvitePipelineStep.SubmitTransmit) then
    self:_FailAfterStart("GMDirectPipelineUnavailable")
    return false
  end
  _SP.Logger.LogFormat("[AffinityInvite] s_CSM_AffinityInvite:GM_StartInviteTransmission queued local test session uid:%s location:%s scenario:%s session:%s", tostring(CharacterUID), tostring(LocationID), tostring(ScenarioID), tostring(SessionID))
  return true
end

function s_CSM_AffinityInvite:_SendInviteStartRequest(CharacterUID, LocationID, ScenarioID, AffinityData, Location, RequestSource)
  if not (self.GameplaySystemDispatcher and self.GameplaySystemHandle) or not self.AffinityInviteSystemType then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_SendInviteStartRequest invite pipeline unavailable")
    self:_ShowInviteErrorToast()
    return false
  end
  self.InviteSessionID = self.InviteSessionID + 1
  self.InviteContext = {
    CharacterUID = CharacterUID,
    CharacterID = AffinityData.CharacterID,
    FavorabilityLevel = AffinityData.Level,
    LocationID = LocationID,
    ScenarioID = ScenarioID,
    Position = Location.Position,
    Rotation = Location.Rotation,
    SessionID = self.InviteSessionID
  }
  self:_PreloadInviteTransition(self.InviteSessionID)
  self.InviteState = self.ParentSubModule.SubModuleConfig.AffinityInviteState.Requesting
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:%s sent uid:%s location:%s scenario:%s session:%s", RequestSource, tostring(CharacterUID), tostring(LocationID), tostring(ScenarioID), tostring(self.InviteSessionID))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_INVITE_START, {
    char_uid = CharacterUID,
    location_id = LocationID,
    scenario_id = ScenarioID
  }, true, false, nil)
  return true
end

function s_CSM_AffinityInvite:OnInviteStartResponse(Msg)
  local State = self.ParentSubModule.SubModuleConfig.AffinityInviteState
  local Context = self.InviteContext
  if self.InviteState ~= State.Requesting or not Context then
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] OnInviteStartResponse ignored state:%s session:%s result:%s", tostring(self.InviteState), tostring(Context and Context.SessionID), tostring(Msg and Msg.result))
    return
  end
  if 0 ~= Msg.result then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnInviteStartResponse rejected uid:%s location:%s result:%s", tostring(Context.CharacterUID), tostring(Context.LocationID), tostring(Msg.result))
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowErrorCodeToast(Msg.result)
    end
    self:_CompleteInviteCleanup("ServerRejected")
    return
  end
  if Msg.char_uid ~= Context.CharacterUID or Msg.location_id ~= Context.LocationID then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnInviteStartResponse mismatched response uid:%s location:%s session:%s", tostring(Context.CharacterUID), tostring(Context.LocationID), tostring(Context.SessionID))
    self.bServerAcceptedInvite = true
    self:_FailAfterStart("ResponseMismatch")
    return
  end
  self.bServerAcceptedInvite = true
  self.AffinityModule:UpdateInviteCount(Context.CharacterUID, Context.LocationID, Msg.invite_cnt, Msg.daily_invite_remaining_cnt, Context.ScenarioID)
  local AffinityData = self.AffinityModule:GetAffinityData(Context.CharacterUID)
  Context.TrackActionID = self.AffinityModule:UpdateTrackActionID()
  Context.bInviteStartTracked = true
  self:TrackDataReport_Affinity_FavorabilityInviteStart({
    fav_character_id = Context.CharacterID,
    action_id = Context.TrackActionID,
    location_id = Context.LocationID,
    favorability_level = AffinityData and AffinityData.Level or Context.FavorabilityLevel,
    scenario_id = Context.ScenarioID,
    left_num = Msg.daily_invite_remaining_cnt
  })
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnInviteStartResponse confirmed uid:%s location:%s scenario:%s session:%s inviteCount:%s dailyRemaining:%s", tostring(Context.CharacterUID), tostring(Context.LocationID), tostring(Context.ScenarioID), tostring(Context.SessionID), tostring(Msg.invite_cnt), tostring(Msg.daily_invite_remaining_cnt))
  if not self:_StartInviteTransmission(Context) then
    self:_FailAfterStart("TransmitPrepareFailed")
    return
  end
  if not self:_PushInvitePipeline(AffinityInvitePipelineMode.Enter, Context.SessionID, AffinityInvitePipelineStep.SubmitTransmit) then
    self:_FailAfterStart("InvitePipelineUnavailable")
  end
end

function s_CSM_AffinityInvite:OnCoreTick(DeltaTime)
  if self.bAwaitingTransmitFinish and self.InviteState == self.ParentSubModule.SubModuleConfig.AffinityInviteState.Transmitting then
    self.TransmitElapsed = (self.TransmitElapsed or 0) + DeltaTime
    if self.TransmitElapsed >= 180 then
      self:_FailAfterStart("TransmitTimeout")
    end
  end
  local EnterTimeout = self.ParentSubModule.SubModuleConfig.ClientTeamEnterTimeout
  if self.bClientTeamSwitchRequested and not self.bClientTeamSwitchCompleted and not self.bInviteExitRequested and self.ClientTeamSwitchElapsed then
    self.ClientTeamSwitchElapsed = self.ClientTeamSwitchElapsed + DeltaTime
    if EnterTimeout <= self.ClientTeamSwitchElapsed then
      _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnCoreTick client team activation timeout session:%s", tostring(self.ClientTeamSessionID))
      self:_FailAfterStart("ClientTeamActivationTimeout")
    end
  end
  if self.ClientTeamRestoreElapsed then
    self.ClientTeamRestoreElapsed = self.ClientTeamRestoreElapsed + DeltaTime
    if self.ClientTeamRestoreElapsed >= self.ParentSubModule.SubModuleConfig.ClientTeamExitTimeout then
      self.ClientTeamRestoreElapsed = nil
      self.bClientTeamRecoveryPending = true
      _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnCoreTick client team restoration unconfirmed session:%s active:%s", tostring(self.ClientTeamSessionID), tostring(self.PlayerDetailDataModule and self.PlayerDetailDataModule:IsClientCharacterTeam()))
      self:_ShowInviteErrorToast()
      if self.bClientTeamSwitchCompleted and not self.bClientTeamRestoreRequested then
        self:_RequestInviteClientTeamRestore()
      end
      if self.InvitePipelinePhase == "ActiveStart" then
        self:_CompletePipelineActiveStartAndExit()
      elseif self.InvitePipelinePhase == "DeActiveStart" then
        self:_FinishInviteExitDeActivation()
      elseif self.InvitePipelinePhase ~= "DeActiveFinishing" then
        self:_CompleteInviteCleanup("ClientTeamRestoreTimeout")
      end
    end
  end
end

function s_CSM_AffinityInvite:OnTransmitStarted()
  local State = self.ParentSubModule.SubModuleConfig.AffinityInviteState
  local Context = self.InviteContext
  if not (Context and self.InviteState == State.Transmitting and not self.bInviteExitRequested and (self.bServerAcceptedInvite or self.bGMDirectStart) and self.TransmitModule and self.TransmitStartBindID and self.bAwaitingTransmitFinish) or self.bTransmitPendingSubmit or self.bTransmitStartHandled then
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] OnTransmitStarted ignored state:%s session:%s exit:%s awaiting:%s pendingSubmit:%s startHandled:%s", tostring(self.InviteState), tostring(Context and Context.SessionID), tostring(self.bInviteExitRequested), tostring(self.bAwaitingTransmitFinish), tostring(self.bTransmitPendingSubmit), tostring(self.bTransmitStartHandled))
    return
  end
  self.bTransmitStartHandled = true
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnTransmitStarted preheat scenario location:%s session:%s", tostring(Context.LocationID), tostring(Context.SessionID))
  self:_StartInviteScenarioPreheat(Context)
end

function s_CSM_AffinityInvite:_StartInviteScenarioPreheat(Context)
  if self.ScenarioPreheatID then
    return
  end
  local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  local ScenarioSys = ScenarioModule and ScenarioModule:GetSubModuleSystem("ScenarioSys")
  if not ScenarioSys or ScenarioSys:GetScenarioType(Context.ScenarioID) ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.G or not ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:_StartInviteScenarioPreheat unavailable scenario:%s session:%s", tostring(Context.ScenarioID), tostring(Context.SessionID))
    return
  end
  self.ScenarioPreheatSys = ScenarioSys
  self.ScenarioPreheatID = Context.ScenarioID
  self.ScenarioPreheatSessionID = Context.SessionID
  self.ScenarioPreheatBindID = ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnInviteScenarioAssetsPrepared)
  local Params = ScenarioSys:GetPlayerParams()
  Params.ScenarioInstanceID = Context.ScenarioID
  Params.IsAutoPlay = false
  Params.bPrepareCPPAssets = true
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_StartInviteScenarioPreheat begin scenario:%s session:%s", tostring(Context.ScenarioID), tostring(Context.SessionID))
  local bPrepareCalled, Error = pcall(ScenarioSys.PrepareAssets, ScenarioSys, Params)
  if not bPrepareCalled then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_StartInviteScenarioPreheat failed scenario:%s session:%s error:%s", tostring(Context.ScenarioID), tostring(Context.SessionID), tostring(Error))
    self:_StopInviteScenarioPreheat()
  end
end

function s_CSM_AffinityInvite:OnInviteScenarioAssetsPrepared(ScenarioID)
  local Context = self.InviteContext
  if not Context or self.bInviteExitRequested or Context.SessionID ~= self.ScenarioPreheatSessionID or ScenarioID ~= self.ScenarioPreheatID then
    return
  end
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnInviteScenarioAssetsPrepared completed scenario:%s session:%s", tostring(ScenarioID), tostring(Context.SessionID))
  if self.ScenarioPreheatSys and self.ScenarioPreheatBindID then
    self.ScenarioPreheatSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.ScenarioPreheatBindID)
    self.ScenarioPreheatBindID = nil
  end
end

function s_CSM_AffinityInvite:_StopInviteScenarioPreheat()
  local ScenarioSys = self.ScenarioPreheatSys
  if ScenarioSys and self.ScenarioPreheatBindID then
    ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.ScenarioPreheatBindID)
  end
  if ScenarioSys and self.ScenarioPreheatID and not self.bInviteScenarioPlaybackSubmitted then
    ScenarioSys:TryUnloadAssets(self.ScenarioPreheatID)
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_StopInviteScenarioPreheat unload scenario:%s session:%s", tostring(self.ScenarioPreheatID), tostring(self.ScenarioPreheatSessionID))
  end
  self.ScenarioPreheatSys = nil
  self.ScenarioPreheatBindID = nil
  self.ScenarioPreheatID = nil
  self.ScenarioPreheatSessionID = nil
end

function s_CSM_AffinityInvite:OnTransmitFinished(Data)
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnTransmitFinished callback raw data:%s reqType:%s targetTransform:%s", tostring(Data), tostring(Data and Data.reqType), tostring(Data and Data.targetTransform))
  local State = self.ParentSubModule.SubModuleConfig.AffinityInviteState
  local Context = self.InviteContext
  if not (self.InviteState == State.Transmitting and self.bAwaitingTransmitFinish and Context and Data) or 2 ~= Data.reqType or not Data.targetTransform then
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] OnTransmitFinished ignored state:%s session:%s awaiting:%s reqType:%s hasTarget:%s", tostring(self.InviteState), tostring(Context and Context.SessionID), tostring(self.bAwaitingTransmitFinish), tostring(Data and Data.reqType), tostring(Data and Data.targetTransform ~= nil))
    return
  end
  if not UE.UKismetMathLibrary.NearlyEqual_TransformTransform(Context.TargetTransform, Data.targetTransform, 1.0, 0.1, 0.01) then
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnTransmitFinished transform mismatch session:%s expected:%s actual:%s", tostring(Context.SessionID), tostring(Context.TargetTransform), tostring(Data.targetTransform))
    return
  end
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnTransmitFinished matched location:%s scenario:%s session:%s", tostring(Context.LocationID), tostring(Context.ScenarioID), tostring(Context.SessionID))
  if not self.bTransmitStartHandled then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnTransmitFinished matching transmit has no start notification session:%s", tostring(Context.SessionID))
    self:_FailAfterStart("TransmitStartMissing")
    return
  end
  self.bAwaitingTransmitFinish = false
  self.bTransmitPendingSubmit = false
  self.TransmitElapsed = nil
  if self.TransmitModule and self.TransmitStartBindID then
    self.TransmitModule:UnRegisterOnTransmitStart(self.TransmitStartBindID)
    self.TransmitStartBindID = nil
  end
  if self.TransmitModule and self.TransmitFinishBindID then
    self.TransmitModule:UnRegisterOnTransmitFinishWithData(self.TransmitFinishBindID)
    self.TransmitFinishBindID = nil
  end
  self.TransmitModule = nil
  self.InviteState = State.ReadyToPlayScenario
  if self.bSwitchRoleWaitingForTransmit then
    self.bSwitchRoleWaitingForTransmit = false
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnTransmitFinished resume active SwitchRole session:%s", tostring(Context.SessionID))
    self:_StartInviteSwitchRole(Context)
    return
  end
end

function s_CSM_AffinityInvite:_StartInviteSwitchRole(Context)
  local State = self.ParentSubModule.SubModuleConfig.AffinityInviteState
  if not (Context and self.InviteContext) or Context.SessionID ~= self.InviteContext.SessionID or self.InviteState ~= State.ReadyToPlayScenario or self.bAwaitingTransmitFinish or self.bInviteExitRequested then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_StartInviteSwitchRole transmit not finished session:%s", tostring(Context and Context.SessionID))
    self:_FailAfterStart("TransmitNotFinished")
    return
  end
  local PlayerDetailDataModule = self.PlayerDetailDataModule
  if not PlayerDetailDataModule then
    self:_FailAfterStart("ClientTeamModuleUnavailable")
    return
  end
  if PlayerDetailDataModule:IsClientCharacterTeam() then
    self:_FailAfterStart("ClientTeamOccupied")
    return
  end
  local BindID = PlayerDetailDataModule:RegisterOnActiveClientCharacterTeam(self, self.OnInviteClientTeamActivated)
  if not BindID then
    self:_FailAfterStart("ClientTeamActivationRegisterFailed")
    return
  end
  self.ClientTeamSessionID = Context.SessionID
  self.ClientTeamActiveBindID = BindID
  self.bClientTeamSwitchRequested = true
  self.bClientTeamSwitchCompleted = false
  self.ClientTeamSwitchElapsed = 0
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_StartInviteSwitchRole activate client team session:%s", tostring(Context.SessionID))
  PlayerDetailDataModule:ActiveClientCharacterTeam(false)
end

function s_CSM_AffinityInvite:_StartInviteScenario(Context)
  if not (Context and self.InviteContext) or Context.SessionID ~= self.InviteContext.SessionID then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_StartInviteScenario invalid context")
    self:_FailAfterStart("ScenarioContextUnavailable")
    return
  end
  local InviteState = self.ParentSubModule.SubModuleConfig.AffinityInviteState
  local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  local ScenarioSys = ScenarioModule and ScenarioModule:GetSubModuleSystem("ScenarioSys")
  local ScenarioType = ScenarioSys and ScenarioSys:GetScenarioType(Context.ScenarioID)
  if not ScenarioSys or ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.G then
    _SP.Logger.LogCfgError("C_AffinityInviteLocation", Context.LocationID, "ScenarioIDs", "[AffinityInvite] s_CSM_AffinityInvite:_StartInviteScenario main scenario must remain G type, scenarioID:%s type:%s session:%s", tostring(Context.ScenarioID), tostring(ScenarioType), tostring(Context.SessionID))
    self:_FailAfterStart("ScenarioUnavailable")
    return
  end
  local Params = ScenarioSys:GetPlayerParams()
  Params.ScenarioInstanceIDs = {
    Context.ScenarioID
  }
  Params.PlayReason = "AffinityInvite"
  Params.LuaObj = self
  local SessionID = Context.SessionID
  
  function Params.LuaCallBack()
    self:OnScenarioEnded(SessionID)
  end
  
  self.InviteState = InviteState.PlayingScenario
  self.bStartingScenario = true
  self.bScenarioEndedDuringStart = false
  local RoleManager = self:GetOtherSubModule("RoleManager")
  local PlayerX, PlayerY, PlayerZ
  if RoleManager then
    PlayerX, PlayerY, PlayerZ = RoleManager:GetCurrentCharacterLocation()
  end
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_StartInviteScenario main scenario starting scenario:%s uid:%s playerLocation:%s,%s,%s session:%s", tostring(Context.ScenarioID), tostring(Context.CharacterUID), tostring(PlayerX), tostring(PlayerY), tostring(PlayerZ), tostring(Context.SessionID))
  self.bInviteScenarioPlaybackSubmitted = true
  ScenarioSys:ControllerPlay(Params)
  self.bStartingScenario = false
  if self.bScenarioEndedDuringStart then
    self.bScenarioEndedDuringStart = false
    self.bInviteScenarioPlaybackSubmitted = false
    self:_FailAfterStart("ScenarioStartRejected")
    return
  end
  local NextBatch = {}
  if self.GameplaySystemDispatcher then
    self.GameplaySystemDispatcher:PeekNextBatch(NextBatch)
  end
  if not NextBatch[1] or NextBatch[1].SystemType ~= _SP.SystemFunctionController.Config.SystemFunctionType.ScenarioMutex then
    self.bInviteScenarioPlaybackSubmitted = false
    self:_FailAfterStart("ScenarioNotQueued")
    return
  end
  self.InvitePipelineMode = AffinityInvitePipelineMode.Handoff
  if not self:_CompletePipelineActiveStart() then
    self:_FailAfterStart("InvitePipelineHandoffFailed")
    return
  end
  if not self:_PushInvitePipeline(AffinityInvitePipelineMode.Exit, SessionID, nil, true) then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_StartInviteScenario failed to prequeue exit session:%s", tostring(SessionID))
  end
  self.GameplaySystemHandle:TryExit()
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_StartInviteScenario handed off to ScenarioMutex scenario:%s session:%s", tostring(Context.ScenarioID), tostring(Context.SessionID))
end

function s_CSM_AffinityInvite:_UnregisterClientTeamEvents()
  local PlayerDetailDataModule = self.PlayerDetailDataModule
  if PlayerDetailDataModule and self.ClientTeamActiveBindID then
    PlayerDetailDataModule:UnRegisterOnActiveClientCharacterTeam(self.ClientTeamActiveBindID)
  end
  if PlayerDetailDataModule and self.ClientTeamRestoreBindID then
    PlayerDetailDataModule:UnRegisterOnDeActiveClientCharacterTeam(self.ClientTeamRestoreBindID)
  end
  self.ClientTeamActiveBindID = nil
  self.ClientTeamRestoreBindID = nil
end

function s_CSM_AffinityInvite:OnInviteClientTeamActivated()
  if not self.bClientTeamSwitchRequested or self.bClientTeamSwitchCompleted then
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] OnInviteClientTeamActivated ignored session:%s requested:%s completed:%s", tostring(self.ClientTeamSessionID), tostring(self.bClientTeamSwitchRequested), tostring(self.bClientTeamSwitchCompleted))
    return
  end
  local Context = self.InviteContext
  if Context and Context.SessionID ~= self.ClientTeamSessionID then
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] OnInviteClientTeamActivated ignored session mismatch current:%s received:%s", tostring(Context.SessionID), tostring(self.ClientTeamSessionID))
    return
  end
  self.bClientTeamSwitchCompleted = true
  self.ClientTeamSwitchElapsed = nil
  if self.ClientTeamActiveBindID and self.PlayerDetailDataModule then
    self.PlayerDetailDataModule:UnRegisterOnActiveClientCharacterTeam(self.ClientTeamActiveBindID)
    self.ClientTeamActiveBindID = nil
  end
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnInviteClientTeamActivated session:%s main:%s clientTeam:%s exit:%s", tostring(self.ClientTeamSessionID), tostring(self.PlayerDetailDataModule and self.PlayerDetailDataModule:IsActiveCharacterMain()), tostring(self.PlayerDetailDataModule and self.PlayerDetailDataModule:IsClientCharacterTeam()), tostring(self.bInviteExitRequested))
  if self.bInviteExitRequested or self.bClientTeamRecoveryPending or not Context then
    if (self.InvitePipelinePhase == "ActiveStart" or self.InvitePipelinePhase == "DeActiveStart" or not Context) and not self:_RequestInviteClientTeamRestore() then
      self:_FailInviteClientTeamRestoreRequest()
    end
    return
  end
  if self.InvitePipelineMode ~= AffinityInvitePipelineMode.Enter or self.InvitePipelinePhase ~= "ActiveStart" then
    return
  end
  if not self.PlayerDetailDataModule:IsActiveCharacterMain() then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:OnInviteClientTeamActivated protagonist not active; continue scenario session:%s", tostring(Context.SessionID))
    self:_ShowInviteErrorToast()
  end
  if not self:_CompletePipelineActiveStartAndHandoff(AffinityInvitePipelineMode.Handoff) then
    self:_FailAfterStart("SwitchRoleHandoffFailed")
  end
end

function s_CSM_AffinityInvite:_RequestInviteClientTeamRestore()
  if self.bClientTeamRestoreRequested then
    return true
  end
  if not self.bClientTeamSwitchRequested or not self.bClientTeamSwitchCompleted then
    return false
  end
  local PlayerDetailDataModule = self.PlayerDetailDataModule
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_RequestInviteClientTeamRestore module unavailable session:%s", tostring(self.ClientTeamSessionID))
    return false
  end
  local BindID = PlayerDetailDataModule:RegisterOnDeActiveClientCharacterTeam(self, self.OnInviteClientTeamRestored)
  if not BindID then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_RequestInviteClientTeamRestore register failed session:%s", tostring(self.ClientTeamSessionID))
    return false
  end
  self.ClientTeamRestoreBindID = BindID
  self.bClientTeamRestoreRequested = true
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_RequestInviteClientTeamRestore deactivate client team session:%s", tostring(self.ClientTeamSessionID))
  PlayerDetailDataModule:DeActiveClientCharacterTeam(false)
  return true
end

function s_CSM_AffinityInvite:_FailInviteClientTeamRestoreRequest()
  local bRecoveryPending = self.bClientTeamRecoveryPending
  self.ClientTeamRestoreElapsed = nil
  self.bClientTeamRecoveryPending = true
  _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_FailInviteClientTeamRestoreRequest restoration request failed session:%s phase:%s", tostring(self.ClientTeamSessionID), tostring(self.InvitePipelinePhase))
  if not bRecoveryPending then
    self:_ShowInviteErrorToast()
  end
  if self.InvitePipelinePhase == "ActiveStart" then
    self:_CompletePipelineActiveStartAndExit()
  elseif self.InvitePipelinePhase == "DeActiveStart" then
    self:_FinishInviteExitDeActivation()
  elseif self.InvitePipelinePhase ~= "DeActiveFinishing" then
    self:_CompleteInviteCleanup("ClientTeamRestoreRequestFailed")
  end
end

function s_CSM_AffinityInvite:OnInviteClientTeamRestored()
  if not (self.bClientTeamRestoreRequested and self.PlayerDetailDataModule) or self.PlayerDetailDataModule:IsClientCharacterTeam() then
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] OnInviteClientTeamRestored ignored session:%s requested:%s moduleAvailable:%s", tostring(self.ClientTeamSessionID), tostring(self.bClientTeamRestoreRequested), tostring(self.PlayerDetailDataModule ~= nil))
    return
  end
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnInviteClientTeamRestored session:%s recovery:%s main:%s clientTeam:%s", tostring(self.ClientTeamSessionID), tostring(self.bClientTeamRecoveryPending), tostring(self.PlayerDetailDataModule:IsActiveCharacterMain()), tostring(self.PlayerDetailDataModule:IsClientCharacterTeam()))
  local Context = self.InviteContext
  if Context and self.ClientTeamSessionID == Context.SessionID and self.InviteExitReason == "ScenarioEnded" and not self.bClientTeamRecoveryPending and self.InvitePipelineMode == AffinityInvitePipelineMode.Exit and (self.InvitePipelinePhase == "ActiveStart" or self.InvitePipelinePhase == "DeActiveStart") then
    local RoleManager = self:GetOtherSubModule("RoleManager")
    if RoleManager and Context.TargetTransform then
      self:_LogInvitePlayerLocation("BeforeExitReposition", self.InviteExitReason)
      RoleManager:TeleportCurrentCharacter(Context.TargetTransform, true)
      self:_LogInvitePlayerLocation("AfterExitReposition", self.InviteExitReason)
    else
      _SP.Logger.LogError("[AffinityInvite] OnInviteClientTeamRestored reposition unavailable session:%s roleManager:%s targetTransform:%s", tostring(Context.SessionID), tostring(nil ~= RoleManager), tostring(nil ~= Context.TargetTransform))
    end
  end
  self:_UnregisterClientTeamEvents()
  self.bClientTeamSwitchRequested = false
  self.bClientTeamSwitchCompleted = false
  self.bClientTeamRestoreRequested = false
  self.bClientTeamRecoveryPending = false
  self.ClientTeamSessionID = nil
  self.ClientTeamRestoreElapsed = nil
  if self.InvitePipelineMode == AffinityInvitePipelineMode.Exit and self.InvitePipelinePhase == "ActiveStart" and self.GameplaySystemHandle then
    self:_CompletePipelineActiveStartAndExit()
  elseif self.InvitePipelineMode == AffinityInvitePipelineMode.Exit and self.InvitePipelinePhase == "DeActiveStart" and self.GameplaySystemHandle then
    self:_FinishInviteExitDeActivation()
  elseif self.InviteContext then
    self:_CompleteInviteCleanup(self.InviteExitReason or "ClientTeamRestored")
  end
end

function s_CSM_AffinityInvite:OnScenarioEnded(SessionID)
  if not self.InviteContext or self.InviteContext.SessionID ~= SessionID then
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] OnScenarioEnded ignored currentSession:%s receivedSession:%s", tostring(self.InviteContext and self.InviteContext.SessionID), tostring(SessionID))
    return
  end
  if self.bStartingScenario then
    self.bScenarioEndedDuringStart = true
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:OnScenarioEnded callback fired during ControllerPlay session:%s", tostring(SessionID))
  elseif self.InviteState == self.ParentSubModule.SubModuleConfig.AffinityInviteState.PlayingScenario then
    local Context = self.InviteContext
    if Context.bInviteStartTracked and not Context.bInviteEndTracked then
      Context.bInviteEndTracked = true
      self:TrackDataReport_Affinity_FavorabilityInviteEnd({
        fav_character_id = Context.CharacterID,
        action_id = Context.TrackActionID,
        location_id = Context.LocationID,
        scenario_id = Context.ScenarioID
      })
    end
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:OnScenarioEnded scenario finished session:%s", tostring(SessionID))
    self:ExitInvite("ScenarioEnded")
  end
end

function s_CSM_AffinityInvite:_FailAfterStart(Reason)
  _SP.Logger.LogWithGFrameNumber("ERROR [AffinityInvite] s_CSM_AffinityInvite failed after server start session:%s reason:%s", tostring(self.InviteContext and self.InviteContext.SessionID), tostring(Reason))
  _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite failed after server start session:%s reason:%s", tostring(self.InviteContext and self.InviteContext.SessionID), tostring(Reason))
  self:_ShowInviteErrorToast()
  self:ExitInvite(Reason)
end

function s_CSM_AffinityInvite:_ShowInviteErrorToast()
  local Popup = self:GetOtherSubModule("Popup")
  local ToastID = self.ParentSubModule.SubModuleConfig.InviteFailedToastID
  if Popup and ToastID then
    Popup:ShowToastWidgetByID(ToastID)
  end
end

function s_CSM_AffinityInvite:GetInviteGiftState()
  if not self.InviteContext or not self.AffinityModule then
    return nil
  end
  local AffinityData = self.AffinityModule:GetAffinityData(self.InviteContext.CharacterUID)
  if not AffinityData then
    return nil
  end
  local PlayerRemaining = self.AffinityModule:GetRemainingSendGiftTimes() or 0
  local CharacterRemaining = (AffinityData.RemainingGiftTimes or 0) + (AffinityData.RemainingExtraGiftTimes or 0)
  local GiftLimit = math.max(0, math.min(PlayerRemaining, CharacterRemaining))
  local Reason
  if self.bGMDirectStart then
    Reason = "NoGift"
  elseif PlayerRemaining <= 0 then
    Reason = "PlayerLimit"
  elseif CharacterRemaining <= 0 then
    Reason = "CharacterLimit"
  elseif self.bGiftPending or self.bGiftSent or not self:_HasSendableGift(AffinityData.CharacterID) then
    Reason = "NoGift"
  end
  return {
    MaxGiftCount = GiftLimit,
    bCanSendGift = nil == Reason,
    Reason = Reason,
    bGiftPending = self.bGiftPending,
    bGiftSent = self.bGiftSent
  }
end

function s_CSM_AffinityInvite:_HasSendableGift(CharacterID)
  local PlayerDetailDataModule = self.PlayerDetailDataModule
  local ItemTypeList = self.ParentSubModule.SubModuleConfig.AffinityItemTypeList
  if not (PlayerDetailDataModule and ItemTypeList) or not self.AffinityModule then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_HasSendableGift required module/config unavailable")
    return false
  end
  local BagGiftItemList = PlayerDetailDataModule:GetItemListByShowType(ItemTypeList) or {}
  for _, ItemData in ipairs(BagGiftItemList) do
    if ItemData.ItemID and self.AffinityModule:CanSendGiftToCharacter(CharacterID, ItemData.ItemID) then
      return true
    end
  end
  return false
end

function s_CSM_AffinityInvite:ReqSendInviteGift(GiftItemList)
  if self.bGMDirectStart then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:ReqSendInviteGift blocked for GM direct session:%s", tostring(self.InviteContext and self.InviteContext.SessionID))
    return false
  end
  if not self.InviteContext or self.InviteState ~= self.ParentSubModule.SubModuleConfig.AffinityInviteState.PlayingScenario or self.bGiftPending or self.bGiftSent or not GiftItemList then
    return false
  end
  local NormalizedGiftItemList = {}
  for _, GiftItem in pairs(GiftItemList) do
    NormalizedGiftItemList[#NormalizedGiftItemList + 1] = {
      ItemID = GiftItem.ItemID,
      ItemCount = GiftItem.ItemCount
    }
  end
  if 0 == #NormalizedGiftItemList then
    return false
  end
  local bSent = self.AffinityModule and self.AffinityModule:ReqSendGift(self.InviteContext.CharacterUID, NormalizedGiftItemList, true, self.InviteContext.SessionID)
  if bSent then
    self.bGiftPending = true
    _SP.Logger.LogFormat("[AffinityInvite] s_CSM_AffinityInvite:ReqSendInviteGift sent uid:%s session:%s itemKinds:%d", tostring(self.InviteContext.CharacterUID), tostring(self.InviteContext.SessionID), #NormalizedGiftItemList)
  else
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:ReqSendInviteGift rejected uid:%s session:%s", tostring(self.InviteContext.CharacterUID), tostring(self.InviteContext.SessionID))
  end
  return true == bSent
end

function s_CSM_AffinityInvite:OnInviteGiftResult(bSuccess, CharacterUID, Msg, SessionID, bHasPreferGift)
  if not (self.InviteContext and self.bGiftPending) or CharacterUID ~= self.InviteContext.CharacterUID or SessionID ~= self.InviteContext.SessionID then
    return
  end
  self.bGiftPending = false
  local ReturnItems = {}
  for _, Item in ipairs(Msg and Msg.items or {}) do
    if Item.item_id and Item.count and Item.count > 0 then
      ReturnItems[#ReturnItems + 1] = {
        id = Item.item_id,
        num = Item.count
      }
    end
  end
  local bHasReturnGift = #ReturnItems > 0
  local ErrorCode = Msg and Msg.result or 0
  _SP.Logger.LogFormat("[AffinityInvite] s_CSM_AffinityInvite:OnInviteGiftResult completed success:%s uid:%s session:%s returnItemKinds:%d preferGift:%s result:%s", tostring(bSuccess), tostring(CharacterUID), tostring(SessionID), #ReturnItems, tostring(bHasPreferGift), tostring(ErrorCode))
  if self.ActiveGiftController and self.ActiveGiftControllerSessionID == SessionID then
    self.OnInviteGiftResultNotified:Broadcast(bSuccess, bHasPreferGift, bHasReturnGift, ReturnItems, ErrorCode)
  end
  if bSuccess then
    self.bGiftSent = true
    self.PendingReturnItems = ReturnItems
    self:_PlayInviteGiftScenario(bHasPreferGift, bHasReturnGift)
  end
end

function s_CSM_AffinityInvite:_GetInviteReturnGiftScenarioID(Raw, CharacterID, Stage)
  if type(Raw) ~= "string" or "" == Raw or not Stage then
    return 0
  end
  local LevelTableType = _SP.DataManager.DBConfig.TableType.P_AffinityLevel
  local LevelTable = LevelTableType and _SP.DataManager:GetTable(LevelTableType)
  if not LevelTable then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_GetInviteReturnGiftScenarioID missing P_AffinityLevel")
    return 0
  end
  local MinStage
  for _, LevelRow in pairs(LevelTable) do
    if LevelRow.CharacterID == CharacterID and LevelRow.Stage and LevelRow.Stage > 0 then
      MinStage = MinStage and math.min(MinStage, LevelRow.Stage) or LevelRow.Stage
    end
  end
  if not MinStage then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_GetInviteReturnGiftScenarioID missing stage range CharacterID:%d", CharacterID)
    return 0
  end
  local ScenarioIDs = {}
  for Segment in (Raw .. "#"):gmatch("(.-)#") do
    local ScenarioID = Segment:match("^%d+$") and tonumber(Segment) or nil
    if not ScenarioID or ScenarioID <= 0 then
      _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_GetInviteReturnGiftScenarioID invalid config CharacterID:%d Raw:%s", CharacterID, Raw)
      return 0
    end
    ScenarioIDs[#ScenarioIDs + 1] = ScenarioID
  end
  if 1 == #ScenarioIDs then
    return ScenarioIDs[1]
  end
  local StageIndex = Stage - MinStage + 1
  return ScenarioIDs[StageIndex] or 0
end

function s_CSM_AffinityInvite:_PlayInviteGiftScenario(bHasPreferGift, bHasReturnGift)
  if not self.InviteContext then
    return
  end
  local ConfigType = _SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo
  local ConfigRow = ConfigType and _SP.DataManager:GetTableRowByID(ConfigType, self.InviteContext.CharacterID)
  if not ConfigRow then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_PlayInviteGiftScenario missing character config CharacterID:%d", self.InviteContext.CharacterID)
    return
  end
  local ScenarioField = bHasReturnGift and "InviteReturnGiftScenarioID" or bHasPreferGift and "InvitePreferGiftScenarioID" or "InviteNormalGiftScenarioID"
  local ScenarioID = 0
  if bHasReturnGift then
    local AffinityData = self.AffinityModule:GetAffinityData(self.InviteContext.CharacterUID)
    ScenarioID = AffinityData and self:_GetInviteReturnGiftScenarioID(ConfigRow.InviteReturnGiftScenarioID, self.InviteContext.CharacterID, AffinityData.Stage) or 0
  else
    ScenarioID = tonumber(ConfigRow[ScenarioField]) or 0
  end
  if ScenarioID <= 0 then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInvite:_PlayInviteGiftScenario missing ScenarioID CharacterID:%d field:%s", self.InviteContext.CharacterID, ScenarioField)
    return
  end
  local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  local ScenarioSys = ScenarioModule and ScenarioModule:GetSubModuleSystem("ScenarioSys")
  if not ScenarioSys then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_PlayInviteGiftScenario ScenarioSys unavailable ScenarioID:%d", ScenarioID)
    return
  end
  local ScenarioType = ScenarioSys:GetScenarioType(ScenarioID)
  if ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.F then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_PlayInviteGiftScenario scenario must be F type ScenarioID:%d type:%s", ScenarioID, tostring(ScenarioType))
    return
  end
  _SP.Logger.LogFormat("[AffinityInvite] s_CSM_AffinityInvite:_PlayInviteGiftScenario selected scenario:%s category:%s uid:%s session:%s", tostring(ScenarioID), ScenarioField, tostring(self.InviteContext.CharacterUID), tostring(self.InviteContext.SessionID))
  local Params = ScenarioSys:GetPlayerParams()
  Params.ScenarioInstanceIDs = {ScenarioID}
  Params.PlayReason = "AffinityInviteGiftResult"
  ScenarioSys:LightWeightPlay(Params)
end

function s_CSM_AffinityInvite:_EnqueueReturnItems(ReturnItems)
  if not ReturnItems or 0 == #ReturnItems then
    return
  end
  local AwardModule = self:GetOtherSubModule("PreciousAwardShow")
  local AwardDispatcher = AwardModule and AwardModule:GetSubModuleSystem("DefaultAwardDispatcher")
  if not AwardDispatcher then
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_EnqueueReturnItems award dispatcher unavailable")
    return
  end
  AwardDispatcher:EnqueueFromSFC({
    SystemFunctionGroup = "ObtainItemsPopup",
    AwardList = ReturnItems
  })
end

function s_CSM_AffinityInvite:ExitInvite(Reason)
  if not self:IsInInvite() then
    return false
  end
  if self.bInviteExitRequested then
    return true
  end
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:ExitInvite begin session:%s reason:%s", tostring(self.InviteContext and self.InviteContext.SessionID), tostring(Reason))
  self.bInviteExitRequested = true
  self.InviteExitReason = Reason or "ExitInvite"
  self.InviteState = self.ParentSubModule.SubModuleConfig.AffinityInviteState.Exiting
  if self.TransmitModule and self.TransmitStartBindID then
    self.TransmitModule:UnRegisterOnTransmitStart(self.TransmitStartBindID)
    self.TransmitStartBindID = nil
  end
  if self.TransmitModule and self.TransmitFinishBindID then
    self.TransmitModule:UnRegisterOnTransmitFinishWithData(self.TransmitFinishBindID)
    self.TransmitFinishBindID = nil
  end
  self.bAwaitingTransmitFinish = false
  self.bTransmitStartHandled = false
  self.bSwitchRoleWaitingForTransmit = false
  self.bTransmitPendingSubmit = false
  self.TransmitModule = nil
  self.TransmitElapsed = nil
  self.ActiveGiftController = nil
  self.ActiveGiftControllerSessionID = nil
  if not self.bServerAcceptedInvite and not self.bGMDirectStart then
    return self:_CompleteInviteCleanup(self.InviteExitReason)
  end
  if "TransmitTimeout" == Reason and self.bInvitePipelineRequestQueued and not self.bInvitePipelineActive and not self.InvitePipelinePhase then
    _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:ExitInvite transmit timed out while queued; cleanup without dispatcher session:%s", tostring(self.InviteContext and self.InviteContext.SessionID))
    return self:_CompleteInviteCleanup(self.InviteExitReason)
  end
  if self.InvitePipelinePhase == "ActiveStart" then
    self.InvitePipelineMode = AffinityInvitePipelineMode.Exit
    return self:_CompletePipelineActiveStartAndExit()
  end
  if self.bInvitePipelineActive then
    self.InvitePipelineMode = AffinityInvitePipelineMode.Exit
    self.InvitePipelinePhase = "Active"
    if self.GameplaySystemHandle then
      self.GameplaySystemHandle:TryExit()
      _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:ExitInvite requested active pipeline exit session:%s", tostring(self.InviteContext and self.InviteContext.SessionID))
      return true
    end
  end
  if self.bInvitePipelineRequestQueued then
    return true
  end
  if self:_PushInvitePipeline(AffinityInvitePipelineMode.Exit, self.InviteContext.SessionID) then
    return true
  end
  _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:ExitInvite launcher unavailable; recovery unconfirmed session:%s", tostring(self.InviteContext and self.InviteContext.SessionID))
  if self.bClientTeamSwitchRequested then
    self.bClientTeamRecoveryPending = true
    if self.bClientTeamSwitchCompleted then
      self:_RequestInviteClientTeamRestore()
    end
  end
  return self:_CompleteInviteCleanup(self.InviteExitReason)
end

function s_CSM_AffinityInvite:_CompleteInviteCleanup(Reason)
  if not self.InviteContext and not self.PendingReturnItems then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_CompleteInviteCleanup begin session:%s reason:%s", tostring(self.InviteContext and self.InviteContext.SessionID), tostring(Reason))
  self:_StopInviteScenarioPreheat()
  self.bInviteScenarioPlaybackSubmitted = false
  if self.TransmitModule and self.TransmitStartBindID then
    self.TransmitModule:UnRegisterOnTransmitStart(self.TransmitStartBindID)
  end
  if self.TransmitModule and self.TransmitFinishBindID then
    self.TransmitModule:UnRegisterOnTransmitFinishWithData(self.TransmitFinishBindID)
  end
  self.TransmitModule = nil
  self.TransmitStartBindID = nil
  self.TransmitFinishBindID = nil
  self.TransmitElapsed = nil
  self.bAwaitingTransmitFinish = false
  self.bTransmitStartHandled = false
  self.bSwitchRoleWaitingForTransmit = false
  self.bTransmitPendingSubmit = false
  self.ActiveGiftController = nil
  self.ActiveGiftControllerSessionID = nil
  if self.bClientTeamSwitchRequested then
    self.bClientTeamRecoveryPending = true
    _SP.Logger.LogError("[AffinityInvite] s_CSM_AffinityInvite:_CompleteInviteCleanup client team restoration unconfirmed session:%s reason:%s", tostring(self.ClientTeamSessionID), tostring(Reason))
  else
    self:_UnregisterClientTeamEvents()
    self.ClientTeamSessionID = nil
    self.bClientTeamSwitchCompleted = false
    self.bClientTeamRestoreRequested = false
    self.bClientTeamRecoveryPending = false
  end
  self.ClientTeamSwitchElapsed = nil
  self.ClientTeamRestoreElapsed = nil
  local ReturnItems = self.PendingReturnItems
  self.PendingReturnItems = nil
  self.InviteContext = nil
  self.bGiftPending = false
  self.bGiftSent = false
  self.bServerAcceptedInvite = false
  self.bGMDirectStart = false
  self.InvitePipelineRequestCount = 0
  self.bInvitePipelineRequestQueued = false
  self.bInvitePipelineActive = false
  self.bInviteExitRequested = false
  self.InviteExitReason = nil
  self.InvitePipelineMode = nil
  self.InvitePipelinePhase = nil
  self.bStartingScenario = false
  self.bScenarioEndedDuringStart = false
  self.InviteState = self.ParentSubModule.SubModuleConfig.AffinityInviteState.None
  self:_EnqueueReturnItems(ReturnItems)
  _SP.Logger.LogWithGFrameNumber("[AffinityInvite] s_CSM_AffinityInvite:_CompleteInviteCleanup completed reason:%s returnItemKinds:%d", tostring(Reason), #(ReturnItems or {}))
  return true
end

function s_CSM_AffinityInvite:TrackDataReport_Affinity_FavorabilityInviteStart(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.fav_character_id = tonumber(Params.fav_character_id)
  event_data.action_id = tonumber(Params.action_id)
  event_data.location_id = tostring(Params.location_id)
  event_data.favorability_level = tonumber(Params.favorability_level)
  event_data.scenario_id = tostring(Params.scenario_id)
  event_data.left_num = tonumber(Params.left_num)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Invite_Start, event_data)
end

function s_CSM_AffinityInvite:TrackDataReport_Affinity_FavorabilityInviteEnd(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.fav_character_id = tonumber(Params.fav_character_id)
  event_data.action_id = tonumber(Params.action_id)
  event_data.location_id = tostring(Params.location_id)
  event_data.scenario_id = tostring(Params.scenario_id)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Invite_End, event_data)
end

return s_CSM_AffinityInvite
