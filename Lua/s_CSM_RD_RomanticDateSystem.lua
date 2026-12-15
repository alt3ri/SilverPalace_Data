local s_CSM_RD_RomanticDateSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RD_RomanticDateSystem:OnConstruct(waitingList)
  self:InitFlowStateFuncTable()
  self:InitInteractionConfig()
  self.bSystemEnable = true
  self.bInteractionEnable = true
  self.bNPCInitialized = false
  self.CurFollowAssistantID = 311709001
  self.CharacterID = nil
  self.RomanticDateFlowState = self.SubModuleConfig.RomanticDateFlowState.None
  self.RomanticDateInteractionType = self.InteractionEnum.None
  self.WaitingLoadCount = 0
  self.FollowAssistantSpawnInfo = {}
  self.RomanticDateInteractionChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.RomanticDateFlowStateChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.RomanticDateActorChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OccupancyBindID = nil
  self.RelyOnInputKeyBindList = {}
  self.RomanticDateRollbackTaskEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_AFFINITY_ROLLBACK_TASK.cmd, self, self.ResponseRomanticDateRollbackTask)
end

function s_CSM_RD_RomanticDateSystem:OnInitialize(waitingList)
  self.GameplaySystemDispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
  if self.GameplaySystemDispatcher then
    self.GameplaySystemHandle = self.GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.RomanticDate)
    if self.GameplaySystemHandle then
      self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
      self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
      self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare)
      self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
    end
  else
    _SP.Logger.LogWarn("s_CSM_RD_RomanticDateSystem:OnInitialize GameplaySystemDispatcher is nil")
  end
  self.CharacterInfoFacade = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.PuzzleModule = self:GetOtherSubModule("PuzzleModule")
  self.TaskModule = self:GetOtherSubModule("GameTaskSystem")
  self.RomanticDateWaitingList = _SP.DeclarationUtil:WaitingList()
  self.RomanticDateWaitingList:OnInitialize()
  self.RomanticDateWaitingList:BindCallBack(self, self.OnWaitingListOver)
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
  else
    _SP.Logger.LogWarn("s_CSM_RD_RomanticDateSystem:OnInitialize RoleManagerModule is nil")
  end
  self.FollowAssistantModule = self:GetOtherSubModule("FollowAssistantModule")
  self.AffinityModule = self:GetOtherSubModule("Affinity")
  self.SystemHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.RomanticDate)
  if self.SystemHandle ~= nil then
    self.SystemHandle:RegisterOnSystemFunctionEnable(self, self.OnRomanticDateEnable)
    self.SystemHandle:RegisterOnSystemFunctionDisable(self, self.OnRomanticDateDisable)
  end
  self.InteractionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.RomanticDateInteraction)
  local InstanceConflict = self:GetOtherSubModule("InstanceConflict")
  if InstanceConflict then
    self.OccupancyBindID = InstanceConflict:RegisterOnOccupancyChanged(self, self.OnOccupancyChanged)
  end
  self.CheckTolerance = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AffinityConstConfig, "CheckTolerance")) or 0
end

function s_CSM_RD_RomanticDateSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_RD_RomanticDateSystem:OnActive()
  self:InitMobileOperationController()
end

function s_CSM_RD_RomanticDateSystem:OnClear(waitingList)
  self:UnInitMobileOperationController()
end

function s_CSM_RD_RomanticDateSystem:OnUnInitialize()
  self:ClearData()
  if self.GameplaySystemDispatcher and self.GameplaySystemHandle then
    self.GameplaySystemDispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.RomanticDate)
    self.GameplaySystemHandle = nil
    self.GameplaySystemDispatcher = nil
  end
  if self.SystemHandle then
    self.SystemHandle:UnRegisterOnSystemFunctionEnable()
    self.SystemHandle:UnRegisterOnSystemFunctionDisable()
    self.SystemHandle = nil
  end
  if self.InteractionHandle then
    self.InteractionHandle:UnRegisterOnSystemFunctionEnable()
    self.InteractionHandle:UnRegisterOnSystemFunctionDisable()
    self.InteractionHandle = nil
  end
  if self.OccupancyBindID then
    local InstanceConflict = self:GetOtherSubModule("InstanceConflict")
    if InstanceConflict then
      InstanceConflict:UnregisterOnOccupancyChanged(self.OccupancyBindID)
    end
    self.OccupancyBindID = nil
  end
  if self.RomanticDateWaitingList then
    self.RomanticDateWaitingList:UnBindCallBack()
    self.RomanticDateWaitingList = nil
  end
  if self.RomanticDateRollbackTaskEventID then
    _SP.NetWork:UnRegisterNetHandler(self.RomanticDateRollbackTaskEventID)
    self.RomanticDateRollbackTaskEventID = nil
  end
end

function s_CSM_RD_RomanticDateSystem:OnCoreTick(DeltaTime)
  if self.RomanticDateFlowState == self.SubModuleConfig.RomanticDateFlowState.PrepareStart or self.RomanticDateFlowState == self.SubModuleConfig.RomanticDateFlowState.PrepareFinish then
    self.RomanticDateWaitingList:CheckAndExecuteWaitingList()
  end
end

function s_CSM_RD_RomanticDateSystem:ResponseRomanticDateRollbackTask(msg)
  if 0 == msg.result then
    _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:ResponseRomanticDateRollbackTask Succeed")
  else
    _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:ResponseRomanticDateRollbackTask Failed")
  end
end

function s_CSM_RD_RomanticDateSystem:InitFlowStateFuncTable()
  self.FlowStateFuncTable = {
    [self.SubModuleConfig.RomanticDateFlowState.ReqEnter] = function()
      self:RequestGameplayDispatcher()
    end,
    [self.SubModuleConfig.RomanticDateFlowState.PrepareStart] = function()
      self:SpawnRomanticDateActor()
      self:SwitchMainCharacter()
      self:ShowOrHideNPC(true)
      self:StopOrRestartTask(true)
      self:StopOrRestartPuzzle(true)
    end,
    [self.SubModuleConfig.RomanticDateFlowState.Start] = function()
      self:InitRomanticDateAction()
    end,
    [self.SubModuleConfig.RomanticDateFlowState.Processing] = function()
      self:RomanticDateIsProcessing()
    end,
    [self.SubModuleConfig.RomanticDateFlowState.ReqExit] = function()
      self:RequestGameplayDispatcher()
    end,
    [self.SubModuleConfig.RomanticDateFlowState.PrepareFinish] = function()
      self:StopRomanticDateAction()
      self:DestroyRomanticDateActor()
      self:RestoreMainCharacter()
      self:ShowOrHideNPC(false)
      self:StopOrRestartTask(false)
      self:StopOrRestartPuzzle(false)
    end,
    [self.SubModuleConfig.RomanticDateFlowState.Finish] = function()
      self:ClearData()
    end
  }
end

function s_CSM_RD_RomanticDateSystem:InitInteractionConfig()
  self.InteractionEnum = _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType
  self.InteractionFuncTable = {
    [self.InteractionEnum.Follow] = self.HandleFollow,
    [self.InteractionEnum.HoldHand] = self.HandleHoldHands,
    [self.InteractionEnum.RelyOn] = self.HandleRelyOn,
    [self.InteractionEnum.SeqPerform] = self.HandleSeqPerform
  }
  self.InteractionConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityAnimation)
end

function s_CSM_RD_RomanticDateSystem:RegisterRomanticDateInteractionChanged(luaObject, callback, ...)
  return self.RomanticDateInteractionChangedDelegate:Register(luaObject, callback, ...)
end

function s_CSM_RD_RomanticDateSystem:UnRegisterRomanticDateInteractionChanged(bindID)
  self.RomanticDateInteractionChangedDelegate:UnRegister(bindID)
end

function s_CSM_RD_RomanticDateSystem:RegisterRomanticDateFlowStateChanged(luaObject, callback, ...)
  return self.RomanticDateFlowStateChangedDelegate:Register(luaObject, callback, ...)
end

function s_CSM_RD_RomanticDateSystem:UnRegisterRomanticDateFlowStateChanged(bindID)
  self.RomanticDateFlowStateChangedDelegate:UnRegister(bindID)
end

function s_CSM_RD_RomanticDateSystem:RegisterRomanticDateActorChanged(luaObject, callback, ...)
  return self.RomanticDateActorChangedDelegate:Register(luaObject, callback, ...)
end

function s_CSM_RD_RomanticDateSystem:UnRegisterRomanticDateActorChanged(bindID)
  self.RomanticDateActorChangedDelegate:UnRegister(bindID)
end

function s_CSM_RD_RomanticDateSystem:_ShowToastByID(ToastID, ...)
  if not ToastID or ToastID <= 0 then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if PopupSystem then
    PopupSystem:ShowToastWidgetByID(ToastID, nil, ...)
  end
end

function s_CSM_RD_RomanticDateSystem:EnterRomanticDate(CharacterID, SpawnSource, SpawnLocation, SpawnRotation, InitActionID)
  if not self.bSystemEnable then
    self:_ShowRomanticDateSystemDisableToast()
    return
  end
  if self.GameplaySystemDispatcher and self.GameplaySystemDispatcher:CheckIsExclusivityStartedAndQueue("EnterRomanticDate") then
    return
  end
  local bSpawnActorSucceeded = self:ChangeRomanticDateActor(CharacterID, SpawnSource, SpawnLocation, SpawnRotation, InitActionID)
  if not bSpawnActorSucceeded then
    return
  end
  if self.RomanticDateFlowState ~= self.SubModuleConfig.RomanticDateFlowState.None then
    return
  end
  if self.InteractionHandle ~= nil then
    self.InteractionHandle:RegisterOnSystemFunctionEnable(self, self.OnRomanticDateInteractionEnable)
    self.InteractionHandle:RegisterOnSystemFunctionDisable(self, self.OnRomanticDateInteractionDisable)
  end
  self.bNPCInitialized = false
  self:ChangeRomanticDateFlowState()
end

function s_CSM_RD_RomanticDateSystem:ExitRomanticDate(Reason)
  if self.RomanticDateFlowState ~= self.SubModuleConfig.RomanticDateFlowState.Processing then
    _SP.Logger.LogWarn("s_CSM_RD_RomanticDateSystem:ExitRomanticDate RomanticDate doesn't start.")
    return false
  end
  if not self:CheckOperationValid() then
    self:_ShowToastByID(self.SubModuleConfig.ExitFailedToastID)
    return false
  end
  if self.AffinityModule then
    self.AffinityModule:TrackDataReport_Affinity_TogetherExit({
      fav_character_id = self.CharacterID,
      button_name = tostring(Reason or "")
    })
  end
  if self.InteractionHandle then
    self.InteractionHandle:UnRegisterOnSystemFunctionEnable()
    self.InteractionHandle:UnRegisterOnSystemFunctionDisable()
  end
  self:ChangeRomanticDateFlowState()
  return true
end

function s_CSM_RD_RomanticDateSystem:RequestGameplayDispatcher()
  if not self.SwitchFinishHandle then
    self.SwitchFinishHandle = _SP.SystemFunctionController:RegisterSwitchFinishDelegate(self, self.OnGroupSwitchFinish)
  end
  if self.GameplaySystemDispatcher then
    self.GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.RomanticDate, {})
    _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:RequestGameplayDispatcher")
  end
end

function s_CSM_RD_RomanticDateSystem:OnGroupSwitchFinish(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
  if "GameplaySystemDispatcher" ~= SystemFunctionGroup_From then
    return
  end
  if self.RomanticDateFlowState == self.SubModuleConfig.RomanticDateFlowState.Start then
    if self.SwitchFinishHandle then
      _SP.SystemFunctionController:UnRegisterSwitchFinishDelegate(self.SwitchFinishHandle)
      self.SwitchFinishHandle = nil
    end
    self:ChangeRomanticDateFlowState()
  elseif self.RomanticDateFlowState == self.SubModuleConfig.RomanticDateFlowState.PrepareFinish and "GameplaySystemDispatcher" == SystemFunctionGroup_From then
    if self.SwitchHandle then
      self.SwitchHandle:OnSystemExit()
      self.SwitchHandle = nil
    end
    if self.SwitchFinishHandle then
      _SP.SystemFunctionController:UnRegisterSwitchFinishDelegate(self.SwitchFinishHandle)
      self.SwitchFinishHandle = nil
    end
    self:ChangeRomanticDateFlowState()
  end
end

function s_CSM_RD_RomanticDateSystem:ClearData()
  self.RomanticDateFlowState = self.SubModuleConfig.RomanticDateFlowState.None
  self.RomanticDateInteractionType = self.InteractionEnum.None
  self.CurFollowAssistantID = 311709001
  self.CharacterID = nil
  self.PreCharacterID = nil
  self.WaitingLoadCount = 0
  self.FollowAssistantSpawnInfo = {}
  self.CurActionID = nil
  self.RomanticDateTransitionID = nil
  if self.FollowAssistantModule then
    if self.FollowAssistantCreatedHandle and -1 ~= self.FollowAssistantCreatedHandle then
      self.FollowAssistantModule:UnRegisterOnAssistantCreated(self.FollowAssistantCreatedHandle)
      self.FollowAssistantCreatedHandle = nil
    end
    if self.RelyOnBind and -1 ~= self.RelyOnBind then
      self.FollowAssistantModule:UnRegisterOnScenarioPlayOver(self.RelyOnBind)
      self.RelyOnBind = nil
    end
    if self.PlaySequenceBindID and -1 ~= self.PlaySequenceBindID then
      self.FollowAssistantModule:UnRegisterOnScenarioPlayOver(self.PlaySequenceBindID)
      self.PlaySequenceBindID = nil
    end
  end
  if self.PlayerDetailModule then
    if self.ActiveClientCharacterTeamBindID then
      self.PlayerDetailModule:UnRegisterOnActiveClientCharacterTeam(self.ActiveClientCharacterTeamBindID)
      self.ActiveClientCharacterTeamBindID = nil
    end
    if self.DeActiveClientCharacterTeamBindID then
      self.PlayerDetailModule:UnRegisterOnDeActiveClientCharacterTeam(self.DeActiveClientCharacterTeamBindID)
      self.DeActiveClientCharacterTeamBindID = nil
    end
  end
  self:UnBindRelyOnKeyEvent()
  if self.SwitchFinishHandle then
    _SP.SystemFunctionController:UnRegisterSwitchFinishDelegate(self.SwitchFinishHandle)
    self.SwitchFinishHandle = nil
  end
end

function s_CSM_RD_RomanticDateSystem:AddWaitingElement(waitingElement)
  if 0 == self.WaitingLoadCount & waitingElement then
    self.WaitingLoadCount = self.WaitingLoadCount + waitingElement
    _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:AddWaitingElement waitingElement : %d", waitingElement)
  end
end

function s_CSM_RD_RomanticDateSystem:RemoveWaitingElement(waitingElement)
  if 0 ~= self.WaitingLoadCount & waitingElement then
    self.WaitingLoadCount = self.WaitingLoadCount - waitingElement
    _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:RemoveWaitingElement waitingElement : %d", waitingElement)
  end
  self:CheckReadyToNextState()
end

function s_CSM_RD_RomanticDateSystem:CheckReadyToNextState()
  if self.WaitingLoadCount > 0 then
    return
  end
  if self.GameplaySystemHandle then
    if self.RomanticDateFlowState == self.SubModuleConfig.RomanticDateFlowState.PrepareStart or self.RomanticDateFlowState == self.SubModuleConfig.RomanticDateFlowState.PrepareFinish then
      self.GameplaySystemHandle:OnSystemActiveFinished()
    else
      local default_active_finish_params = {BlinkBlackOut = true}
      self.GameplaySystemHandle:OnSystemActiveFinished(default_active_finish_params)
    end
    self.GameplaySystemHandle:TryExit()
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:CheckReadyToNextState Done")
end

function s_CSM_RD_RomanticDateSystem:ChangeRomanticDateFlowState()
  if self.RomanticDateFlowState >= self.SubModuleConfig.RomanticDateFlowState.Max then
    return
  end
  local curCharacterID = self.CharacterID
  self.RomanticDateFlowState = self.RomanticDateFlowState + 1
  local curRomanticDateFlowState = self.RomanticDateFlowState
  self:OnRomanticDateFlowStateChanged()
  self.RomanticDateFlowStateChangedDelegate:Broadcast(curRomanticDateFlowState, curCharacterID)
end

function s_CSM_RD_RomanticDateSystem:OnRomanticDateFlowStateChanged()
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:OnRomanticDateFlowStateChanged CurFlowState = %d", self.RomanticDateFlowState)
  local func = self.FlowStateFuncTable[self.RomanticDateFlowState]
  if type(func) == "function" then
    func(self)
  end
end

function s_CSM_RD_RomanticDateSystem:GetRomanticDateFlowState()
  return self.RomanticDateFlowState
end

function s_CSM_RD_RomanticDateSystem:IsInRomanticDateState()
  return self.RomanticDateFlowState ~= self.SubModuleConfig.RomanticDateFlowState.None
end

function s_CSM_RD_RomanticDateSystem:IsInRomanticDateGameplay()
  return self.RomanticDateFlowState > self.SubModuleConfig.RomanticDateFlowState.None and self.RomanticDateFlowState < self.SubModuleConfig.RomanticDateFlowState.PrepareFinish
end

function s_CSM_RD_RomanticDateSystem:OnOccupancyChanged()
  if not self:IsInRomanticDateState() or not self.CharacterID then
    return
  end
  if self.RomanticDateFlowState > self.SubModuleConfig.RomanticDateFlowState.ReqExit then
    return
  end
  local InstanceConflict = self:GetOtherSubModule("InstanceConflict")
  if not InstanceConflict then
    return
  end
  if not self.AffinityModule then
    return
  end
  local FollowAssistantID = self.AffinityModule:GetCharacterFollowAssistantID(self.CharacterID)
  if FollowAssistantID <= 0 then
    return
  end
  local result = InstanceConflict:QueryOccupancyWithPriority(FollowAssistantID, "FollowAssistant")
  _SP.Logger.LogFormat("[RomanticDate] s_CSM_RD_RomanticDateSystem:OnOccupancyChanged result: %s", _SP.TableToString(result, 1))
  if not result.occupied then
    return
  end
  if result.selfOccupied or result.canPreempt then
    return
  end
  self:ExitRomanticDate(self.SubModuleConfig.ExitRomanticDateReason.NPCOccupancy)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    local CharacterName
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if PlayerDetailDataModule then
      CharacterName = PlayerDetailDataModule:GetCharacterName(self.CharacterID)
    end
    local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
    if PopupSystem then
      PopupSystem:ShowToastWidgetByID(self.SubModuleConfig.NpcOccupiedToastID, nil, CharacterName)
    end
  end
end

function s_CSM_RD_RomanticDateSystem:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:OnGameSystemActivePrepare")
  OutActivePrepareParams.PlayFadeIn = true
  OutActivePrepareParams.FadeInDuration = 0.1
  OutActivePrepareParams.TransitionStyleID = self.SubModuleConfig.RomanticDateTransitionStyleID
  OutActivePrepareParams.EnterWorldState = UE.EWorldState.EWS_UISystem
  OutActivePrepareParams.RequestGamePause = _SP.CommonDefine.PauseGameReason.UISystem
end

function s_CSM_RD_RomanticDateSystem:OnGameSystemActiveStart(Params)
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:OnGameSystemActiveStart")
  self:ChangeRomanticDateFlowState()
end

function s_CSM_RD_RomanticDateSystem:OnGameSystemDeActivePrepare(Params, OutDeActivePrepareParams)
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:OnGameSystemDeActivePrepare")
  OutDeActivePrepareParams.PlayFadeIn = true
  OutDeActivePrepareParams.FadeInDuration = 0.1
  OutDeActivePrepareParams.TransitionStyleID = self.SubModuleConfig.RomanticDateTransitionStyleID
  OutDeActivePrepareParams.LeaveWorldState = UE.EWorldState.EWS_UISystem
  OutDeActivePrepareParams.CancelGamePause = _SP.CommonDefine.PauseGameReason.UISystem
  if self.RomanticDateFlowState == self.SubModuleConfig.RomanticDateFlowState.PrepareStart then
    self:ChangeRomanticDateFlowState()
  end
end

function s_CSM_RD_RomanticDateSystem:OnGameSystemDeActiveStart(Params)
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:OnGameSystemDeActiveStart")
  local default_deactive_finish_params = {BlinkBlackOut = true}
  self.GameplaySystemHandle:OnSystemDeActiveFinished(default_deactive_finish_params)
end

function s_CSM_RD_RomanticDateSystem:OnRomanticDateEnable()
  self.bSystemEnable = true
end

function s_CSM_RD_RomanticDateSystem:OnRomanticDateDisable()
  self.bSystemEnable = false
end

function s_CSM_RD_RomanticDateSystem:OnRomanticDateInteractionEnable()
  self.bInteractionEnable = true
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:OnRomanticDateInteractionEnable")
end

function s_CSM_RD_RomanticDateSystem:OnRomanticDateInteractionDisable()
  self.bInteractionEnable = false
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:OnRomanticDateInteractionDisable")
end

function s_CSM_RD_RomanticDateSystem:SwitchMainCharacter()
  if not self.PlayerDetailModule then
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:SwitchMainCharacter PlayerDetailModule is nil")
    return
  end
  self.ActiveClientCharacterTeamBindID = self.PlayerDetailModule:RegisterOnActiveClientCharacterTeam(self, self.OnClientCharacterTeamChanged)
  self.PlayerDetailModule:ActiveClientCharacterTeam(false)
  self:AddWaitingElement(self.SubModuleConfig.WaitingElements.SwitchCharacter)
end

function s_CSM_RD_RomanticDateSystem:RestoreMainCharacter()
  if not self.PlayerDetailModule then
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:RestoreMainCharacter PlayerDetailModule is nil")
    return
  end
  self.DeActiveClientCharacterTeamBindID = self.PlayerDetailModule:RegisterOnDeActiveClientCharacterTeam(self, self.OnClientCharacterTeamChanged)
  self.PlayerDetailModule:DeActiveClientCharacterTeam(false)
  self:AddWaitingElement(self.SubModuleConfig.WaitingElements.SwitchCharacter)
end

function s_CSM_RD_RomanticDateSystem:OnClientCharacterTeamChanged()
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:OnClientCharacterTeamChanged")
  self:RemoveWaitingElement(self.SubModuleConfig.WaitingElements.SwitchCharacter)
  if not self.PlayerDetailModule then
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:OnClientCharacterTeamChanged PlayerDetailModule is nil")
    return
  end
  if self.ActiveClientCharacterTeamBindID then
    self.PlayerDetailModule:UnRegisterOnActiveClientCharacterTeam(self.ActiveClientCharacterTeamBindID)
    self.ActiveClientCharacterTeamBindID = nil
  end
  if self.DeActiveClientCharacterTeamBindID then
    self.PlayerDetailModule:UnRegisterOnDeActiveClientCharacterTeam(self.DeActiveClientCharacterTeamBindID)
    self.DeActiveClientCharacterTeamBindID = nil
  end
end

function s_CSM_RD_RomanticDateSystem:SpawnRomanticDateActor()
  if not self.FollowAssistantModule then
    return
  end
  self:AddWaitingElement(self.SubModuleConfig.WaitingElements.LoadNPC)
  self.FollowAssistantCreatedHandle = self.FollowAssistantModule:RegisterOnAssistantCreated(self, self.OnFollowAssistantCreated)
  self.FollowAssistantModule:SpawnAssistant(self.CurFollowAssistantID, self.FollowAssistantSpawnInfo.SpawnSource, self.FollowAssistantSpawnInfo.SpawnLocation, self.FollowAssistantSpawnInfo.SpawnRotation)
end

function s_CSM_RD_RomanticDateSystem:DestroyRomanticDateActor()
  if not self.FollowAssistantModule then
    return
  end
  if self.FollowAssistantCreatedHandle and -1 ~= self.FollowAssistantCreatedHandle then
    self.FollowAssistantModule:UnRegisterOnAssistantCreated(self.FollowAssistantCreatedHandle)
    self.FollowAssistantCreatedHandle = nil
  end
  self.FollowAssistantModule:DestroyAssistant()
end

function s_CSM_RD_RomanticDateSystem:OnFollowAssistantCreated()
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:OnFollowAssistantCreated")
  self.bNPCInitialized = true
  if self.PreCharacterID then
    if self.RomanticDateTransitionID then
      _SP.UIManager:EndTransition(self.RomanticDateTransitionID, self.SubModuleConfig.RomanticDateTransitionBlackBoardDuration, "s_CSM_RD_RomanticDateSystem:ChangeRomanticDateActorFinished")
      _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:EndTransition")
      self.RomanticDateTransitionID = nil
    end
    if self.FollowAssistantModule and self.FollowAssistantSpawnInfo.SpawnSource == "UI" then
      self.FollowAssistantModule:ShowFollowAssistantCreatedBubble()
    end
  else
    self:RemoveWaitingElement(self.SubModuleConfig.WaitingElements.LoadNPC)
  end
end

function s_CSM_RD_RomanticDateSystem:ChangeRomanticDateActor(CharacterID, SpawnSource, SpawnLocation, SpawnRotation, InitActionID)
  local affinityConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, CharacterID)
  if not affinityConfig then
    _SP.Logger.LogCfgError("C_AffinityCharacterBaseInfo", CharacterID, nil, "s_CSM_RD_RomanticDateSystem:EnterRomanticDate affinityConfig is nil. CharacterID : %d", CharacterID)
    return false
  end
  if self.FollowAssistantModule and self.AffinityModule and self.AffinityModule.SubModuleConfig.RomanticDateSpawnSource.UI == SpawnSource and not self.FollowAssistantModule:CheckCanSpawnAssistant() then
    self:_ShowToastByID(self.SubModuleConfig.SpawnNpcFailedToastID)
    return false
  end
  if self.CharacterID == CharacterID then
    return false
  end
  self.CurActionID = InitActionID
  self.PreCharacterID = self.CharacterID
  self.CharacterID = CharacterID or 1004
  self.FollowAssistantSpawnInfo = {
    SpawnSource = SpawnSource,
    SpawnLocation = nil ~= SpawnLocation and UE.FVector(SpawnLocation.X, SpawnLocation.Y, SpawnLocation.Z) or nil,
    SpawnRotation = nil ~= SpawnRotation and UE.FRotator(SpawnRotation.Pitch, SpawnRotation.Yaw, SpawnRotation.Roll) or nil
  }
  self.CurFollowAssistantID = affinityConfig.FollowAssistantID or self.CurFollowAssistantID
  if self.PreCharacterID and self.FollowAssistantModule then
    self:StopRomanticDateAction()
    self.FollowAssistantModule:DestroyAssistant()
    self.RomanticDateTransitionID = _SP.UIManager:StartTransition(self.SubModuleConfig.RomanticDateTransitionStyleID, self.SubModuleConfig.RomanticDateTransitionBlackBoardDuration, "s_CSM_RD_RomanticDateSystem:ChangeRomanticDateActor")
    if self.RomanticDateTransitionID then
      _SP.UIManager:SetTransitionDelegate(self.RomanticDateTransitionID, self, self.OnNPCLoadBlackBoardFadeInEnd, self.OnNPCLoadBlackBoardFadeOutEnd)
    end
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:ChangeRomanticDateActor PreCharacterID : %d, CharacterID : %d", self.PreCharacterID or 0, self.CharacterID)
  return true
end

function s_CSM_RD_RomanticDateSystem:OnNPCLoadBlackBoardFadeInEnd()
  self.FollowAssistantModule:SpawnAssistant(self.CurFollowAssistantID, self.FollowAssistantSpawnInfo.SpawnSource, self.FollowAssistantSpawnInfo.SpawnLocation, self.FollowAssistantSpawnInfo.SpawnRotation)
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:OnNPCLoadBlackBoardFadeInEnd")
end

function s_CSM_RD_RomanticDateSystem:OnNPCLoadBlackBoardFadeOutEnd()
  self.RomanticDateActorChangedDelegate:Broadcast(self.CharacterID)
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:OnNPCLoadBlackBoardFadeOutEnd")
end

function s_CSM_RD_RomanticDateSystem:ShowOrHideNPC(bHide)
  local SystemStateObserverModule = self:GetOtherSubModule("SystemStateObserver")
  if nil ~= SystemStateObserverModule then
    SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCMonster, bHide, "s_CSM_RD_RomanticDateSystem")
    local NPCFlow = self:GetOtherSubModule("NPCFlow")
    if not NPCFlow then
      _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:ShowOrHideNPC NPCFlow is nil")
      return
    end
    local NPCFlowManager = NPCFlow:GetSubModuleSystem("NPCFlowManager")
    if not NPCFlowManager then
      _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:ShowOrHideNPC NPCFlowManager is nil")
      return
    end
    if bHide then
      NPCFlowManager:ForcePauseNPCFlow()
    else
      NPCFlowManager:ResetContinueNPCFlow()
    end
  end
end

function s_CSM_RD_RomanticDateSystem:StopOrRestartTask(bStop)
  local popupQueue = self:GetOtherSubModule("PopupQueue")
  if popupQueue then
    if bStop then
      popupQueue:BlockEnqueueOrderKey("POI", "RomanticDate")
      popupQueue:BlockEnqueueOrderKey("TaskNormal", "RomanticDate")
    else
      popupQueue:UnblockEnqueueOrderKey("POI", "RomanticDate")
      popupQueue:UnblockEnqueueOrderKey("TaskNormal", "RomanticDate")
    end
  end
  if self:CheckIsSimpleFlow() then
    return
  end
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if not self.TaskModule then
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:StopTask TaskModule is nil")
    return
  end
  if bStop then
    self.TaskModule:PauseTaskInfoSystem(self.RomanticDateWaitingList)
  else
    self.TaskModule:ResumeTaskInfoSystem(self.RomanticDateWaitingList)
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:StopOrRestartTask bStop : %s", tostring(bStop))
  self:AddWaitingElement(self.SubModuleConfig.WaitingElements.HandleTask)
  self.RomanticDateWaitingList:StartCheck()
end

function s_CSM_RD_RomanticDateSystem:OnWaitingListOver()
  if self.RomanticDateFlowState == self.SubModuleConfig.RomanticDateFlowState.PrepareStart then
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_ROLLBACK_TASK, {}, false)
  end
  self:RemoveWaitingElement(self.SubModuleConfig.WaitingElements.HandleTask)
end

function s_CSM_RD_RomanticDateSystem:StopOrRestartPuzzle(bPause)
  if not self.PuzzleModule then
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:StopOrRestartPuzzle PuzzleModule is nil")
    return
  end
  if bPause then
    self.PuzzleModule:PauseAllPuzzle()
  else
    self.PuzzleModule:ResumeAllPuzzle()
  end
end

function s_CSM_RD_RomanticDateSystem:SetEnableSpecialMove(targetInteractionType, bEnable)
  if not self.CharacterOperatorSystem then
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:SetEnableSpecialMove CharacterOperatorSystem is nil")
    return
  end
  local specialMoveBlockList = {}
  if targetInteractionType == self.InteractionEnum.HoldHand then
    specialMoveBlockList = self.SubModuleConfig.BlockSpecialMoveInHoldHand
  end
  for key, specialMoveState in pairs(specialMoveBlockList) do
    self.CharacterOperatorSystem:SetSpecialMoveEnable(specialMoveState, bEnable, "s_CSM_RD_RomanticDateSystem")
  end
end

function s_CSM_RD_RomanticDateSystem:RomanticDateIsProcessing()
  if self:CheckIsSimpleFlow() then
    if self.CurActionID == nil then
      self:ExitRomanticDate(self.SubModuleConfig.ExitRomanticDateReason.AssistantSeqPerformOver)
    end
    return
  end
  self.SwitchHandle = _SP.SystemFunctionController:SwitchBackgroundGroup("MainHUD_RomanticDate", _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupSwitchReason.SystemLogic)
  if self.FollowAssistantModule and self.FollowAssistantSpawnInfo.SpawnSource == "UI" then
    self.FollowAssistantModule:ShowFollowAssistantCreatedBubble()
  end
end

function s_CSM_RD_RomanticDateSystem:InitRomanticDateAction()
  if self.CurActionID and self.FollowAssistantModule then
    self.FollowAssistantModule:EnterControl()
    if not self:StartRomanticDateAction(self.CurActionID) then
      self.CurActionID = nil
    end
  end
end

function s_CSM_RD_RomanticDateSystem:StartRomanticDateAction(actionID, bIgnoreCheckNPC)
  if not self:CheckOperationValid() then
    self:_ShowToastByID(self.SubModuleConfig.SystemDisabledToastID)
    return false
  end
  if not bIgnoreCheckNPC and not self.bNPCInitialized then
    self.CurActionID = actionID
    _SP.Logger.LogWarn("s_CSM_RD_RomanticDateSystem:StartRomanticDateAction NPC is not spawned.")
    return false
  end
  local configRow = self:GetActionConfigRow(actionID)
  if not configRow then
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:StartRomanticDateAction actionID : %d is not valid", actionID)
    return false
  end
  if not self:CheckCanExecuteAction(configRow) then
    self:_ShowToastByID(self.SubModuleConfig.ActionFailedToastID)
    return false
  end
  self.CurActionID = actionID
  return self:ChangeRomanticDateInteraction(configRow.InteractionType, true, configRow)
end

function s_CSM_RD_RomanticDateSystem:StopRomanticDateAction()
  if not self:CheckOperationValid() then
    self:_ShowToastByID(self.SubModuleConfig.SystemDisabledToastID)
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:StopRomanticDateAction")
  self.CurActionID = nil
  if self:ChangeRomanticDateInteraction(self.RomanticDateInteractionType, false, nil) then
    self:UnlockFollowAssistantInteraction()
  end
end

function s_CSM_RD_RomanticDateSystem:ChangeRomanticDateInteraction(InteractionType, bEnter, config)
  if self.RomanticDateFlowState <= 0 then
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:ChangeRomanticDateInteraction RomanticDate is not started")
    return false
  end
  if not InteractionType then
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:ChangeRomanticDateInteraction InteractionType is nil")
    return false
  end
  if self.RomanticDateInteractionType == InteractionType and bEnter then
    return false
  end
  local func = self.InteractionFuncTable[InteractionType]
  if type(func) == "function" then
    local targetInteractionType = func(self, InteractionType, bEnter, config)
    return self:UpdateRomanticDateInteractionType(targetInteractionType)
  end
  return true
end

function s_CSM_RD_RomanticDateSystem:HandleFollow(InteractionType, bFollow)
  local targetInteractionType = InteractionType
  if not self.FollowAssistantModule then
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:HandleFollow FollowAssistantModule is nil")
    return self.RomanticDateInteractionType
  end
  if bFollow then
    self.FollowAssistantModule:StartFollow()
  else
    self.FollowAssistantModule:StopFollow()
    targetInteractionType = self.InteractionEnum.Waiting
  end
  return targetInteractionType
end

function s_CSM_RD_RomanticDateSystem:HandleHoldHands(InteractionType, bHold)
  local targetInteractionType = InteractionType
  if not self.FollowAssistantModule then
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:HandleHoldHands FollowAssistantModule is nil")
    return self.RomanticDateInteractionType
  end
  if bHold then
    self.FollowAssistantModule:StartHandHold()
  else
    self.FollowAssistantModule:StopHandHold()
    targetInteractionType = self.InteractionEnum.Waiting
  end
  return targetInteractionType
end

function s_CSM_RD_RomanticDateSystem:StartRelyOn()
  local actionID
  if self.AffinityModule then
    local actionList = self.AffinityModule:GetAnimationListByCharacterID(self.CharacterID) or {}
    for key, actionInfo in pairs(actionList) do
      if actionInfo.InteractionType == self.InteractionEnum.RelyOn then
        actionID = actionInfo.ID
      end
    end
  end
  self:StartRomanticDateAction(actionID, true)
end

function s_CSM_RD_RomanticDateSystem:FinishRelyOn()
  local photoModule = self:GetOtherSubModule("PhotoModule")
  if photoModule and photoModule:GetIsPhotoStart() then
    return
  end
  if self.FollowAssistantModule then
    _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:Request FinishRelyOn")
    self.FollowAssistantModule:ResumeNextNode()
  end
end

function s_CSM_RD_RomanticDateSystem:HandleRelyOn(InteractionType, bExecute)
  local targetInteractionType = InteractionType
  if not self.FollowAssistantModule then
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:HandleRelyOn FollowAssistantModule is nil")
    return self.RomanticDateInteractionType
  end
  if bExecute then
    self:UnBindRelyOnKeyEvent()
    self:BindRelyOnKeyEvent()
    self.RelyOnBind = self.FollowAssistantModule:RegisterOnScenarioPlayOver(self, self.OnScenarioPlayOver)
  else
    if self.RelyOnBind and -1 ~= self.RelyOnBind then
      self.FollowAssistantModule:UnRegisterOnScenarioPlayOver(self.RelyOnBind)
      self.RelyOnBind = nil
    end
    self:UnBindRelyOnKeyEvent()
    targetInteractionType = self.InteractionEnum.Waiting
  end
  return targetInteractionType
end

function s_CSM_RD_RomanticDateSystem:BindRelyOnKeyEvent()
  local inputSystem = self:GetOtherSubModule("InputSystem")
  if inputSystem then
    _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:BindRelyOnKeyEvent")
    local bindKeyList = self.ParentSubModule.SubModuleConfig.RelyOnBindKeys
    if bindKeyList then
      for i = 1, #bindKeyList do
        self.RelyOnInputKeyBindList[#self.RelyOnInputKeyBindList + 1] = inputSystem:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.DramaState, bindKeyList[i], UE.ESPInputTriggerType.Released, self, self.FinishRelyOn)
      end
    end
  else
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:BindRelyOnKeyEvent inputSystem is nil")
  end
end

function s_CSM_RD_RomanticDateSystem:UnBindRelyOnKeyEvent()
  local inputSystem = self:GetOtherSubModule("InputSystem")
  if inputSystem then
    for i = 1, #self.RelyOnInputKeyBindList do
      inputSystem:UnBindLogicKeyEvent(self.RelyOnInputKeyBindList[i])
    end
    self.RelyOnInputKeyBindList = {}
    _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:UnBindRelyOnKeyEvent")
  else
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:UnBindRelyOnKeyEvent inputSystem is nil")
  end
end

function s_CSM_RD_RomanticDateSystem:OnScenarioPlayOver()
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:OnScenarioPlayOver, Cur RomanticDateFlowState : %d", self.RomanticDateFlowState)
  self:StopRomanticDateAction()
  if self:CheckIsSimpleFlow() and self.RomanticDateFlowState == self.SubModuleConfig.RomanticDateFlowState.Processing then
    self:ExitRomanticDate(self.SubModuleConfig.ExitRomanticDateReason.AssistantSeqPerformOver)
  end
end

function s_CSM_RD_RomanticDateSystem:HandleSeqPerform(InteractionType, bPlay, config)
  local targetInteractionType = InteractionType
  if not self.FollowAssistantModule then
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:HandleSeqPerform FollowAssistantModule is nil")
    return self.RomanticDateInteractionType
  end
  if bPlay then
    self.PlaySequenceBindID = self.FollowAssistantModule:RegisterOnScenarioPlayOver(self, self.OnScenarioPlayOver)
    self.FollowAssistantModule:PlaySequence()
  else
    if self.PlaySequenceBindID and -1 ~= self.PlaySequenceBindID then
      self.FollowAssistantModule:UnRegisterOnScenarioPlayOver(self.PlaySequenceBindID)
      self.PlaySequenceBindID = nil
    end
    targetInteractionType = self.InteractionEnum.Waiting
  end
  return targetInteractionType
end

function s_CSM_RD_RomanticDateSystem:UpdateRomanticDateInteractionType(InteractionType)
  if self.RomanticDateInteractionType == InteractionType then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:UpdateRomanticDateInteractionType CurInteractionType = %d", InteractionType)
  self.RomanticDateInteractionType = InteractionType
  self.RomanticDateInteractionChangedDelegate:Broadcast(InteractionType, self.CharacterID, self.CurActionID)
  if self.MobileOperationController then
    if InteractionType == _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType.HoldHand then
      self.MobileOperationController:SetMobileOperationType(_SP.DataManager.DataEnumTypeConfig.EMobileOperationType.NormalWithHandAssistant)
      self.MobileOperationController:Activate()
    elseif InteractionType == _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType.Follow then
      self.MobileOperationController:SetMobileOperationType(_SP.DataManager.DataEnumTypeConfig.EMobileOperationType.NormalWithFollowAssistant)
      self.MobileOperationController:Activate()
    else
      self.MobileOperationController:DeActivate()
    end
  end
  return true
end

function s_CSM_RD_RomanticDateSystem:GetRomanticDateInteractionType()
  return self.RomanticDateInteractionType
end

function s_CSM_RD_RomanticDateSystem:UnlockFollowAssistantInteraction()
  if not self.FollowAssistantModule then
    _SP.Logger.LogError("s_CSM_RD_RomanticDateSystem:UnlockFollowAssistantInteraction FollowAssistantModule is nil")
    return
  end
  self.FollowAssistantModule:LeaveControl()
end

function s_CSM_RD_RomanticDateSystem:TryUnlockFollowAssistantInteraction()
  if self.RomanticDateInteractionType < self.InteractionEnum.Follow then
    self:UnlockFollowAssistantInteraction()
  end
end

function s_CSM_RD_RomanticDateSystem:GetCharacterID()
  return self.CharacterID
end

function s_CSM_RD_RomanticDateSystem:CheckOperationValid()
  if self.bInteractionEnable then
    return true
  end
  if self.bSystemEnable then
    return true
  end
  if self.CharacterInfoFacade then
    local curSpecialMoveState = self.CharacterInfoFacade:GetCharacterSpecialMoveState()
    _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RomanticDateSystem:CheckOperationValid curSpecialMoveState : %d", curSpecialMoveState)
    if curSpecialMoveState == UE.ESPSpecialMoveFunction.SM_EnterFall then
      return true
    end
  end
  return false
end

function s_CSM_RD_RomanticDateSystem:GetActionConfigRow(actionID)
  if not actionID then
    return
  end
  if not self.InteractionConfig then
    return
  end
  return self.InteractionConfig[actionID]
end

function s_CSM_RD_RomanticDateSystem:CheckCanExecuteAction(configRow)
  if not self.FollowAssistantModule then
    return false
  end
  if configRow.InteractionType == self.InteractionEnum.SeqPerform then
    if not configRow.ScenarioID or 0 == configRow.ScenarioID then
      return false
    end
    local CheckParams = {
      Radius = configRow.CheckRadius or 0,
      Height = configRow.CheckHeight or 0,
      Tolerance = self.CheckTolerance,
      OffsetDistance = configRow.OffsetDistance or 0,
      OffsetYaw = configRow.OffsetYaw or 0
    }
    return self.FollowAssistantModule:CheckCanPlaySequence(CheckParams)
  elseif configRow.InteractionType == self.InteractionEnum.HoldHand then
    return self.FollowAssistantModule:CanHandHold()
  end
  return true
end

function s_CSM_RD_RomanticDateSystem:CheckIsSimpleFlow()
  return self.AffinityModule and self.FollowAssistantSpawnInfo.SpawnSource == self.AffinityModule.SubModuleConfig.RomanticDateSpawnSource.AssistantSequenceOnly
end

function s_CSM_RD_RomanticDateSystem:InitMobileOperationController()
  local MobileOperationModule = self:GetOtherSubModule("MobileOperation")
  if not MobileOperationModule then
    return
  end
  self.MobileOperationController = MobileOperationModule:GetMobileOperationController("RomanticDate", {
    _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.NormalWithHandAssistant,
    _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.NormalWithFollowAssistant
  })
end

function s_CSM_RD_RomanticDateSystem:UnInitMobileOperationController()
  if self.MobileOperationController then
    self.MobileOperationController:Release()
    self.MobileOperationController = nil
  end
end

function s_CSM_RD_RomanticDateSystem:_ShowRomanticDateSystemDisableToast()
  local RomanticDateType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
  RomanticDateType = RomanticDateType and RomanticDateType.RomanticDate
  local SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if RomanticDateType and SystemStateObserver and type(SystemStateObserver.TryShowSystemFunctionDisableToast) == "function" then
    SystemStateObserver:TryShowSystemFunctionDisableToast(RomanticDateType)
    return
  end
  _SP.Logger.LogWarn("s_CSM_RD_RomanticDateSystem:_ShowRomanticDateSystemDisableToast SystemStateObserver unavailable")
end

return s_CSM_RD_RomanticDateSystem
