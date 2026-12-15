local lt_WP_WPG_BaseMode = {}
local string_format = string.format
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")

function lt_WP_WPG_BaseMode:OnConstruct_Base(InParentSystem, InMsg, InGameMode)
  self.ParentSystem = InParentSystem
  self.ParentSubModule = self.ParentSystem.ParentSubModule
  self.SubModuleConfig = self.ParentSubModule.SubModuleConfig
  self.BaseInfo = InMsg
  self.InstanceID = InMsg.wanted_id
  self.GameMode = InGameMode
  self.OnStateChangedDelegate = self.ParentSystem.OnStateChangedDelegate
  self.OnStepBattleSuccessDelegate = self.ParentSystem.OnStepBattleSuccessDelegate
  self.OnStepBattleFailedDelegate = self.ParentSystem.OnStepBattleFailedDelegate
  self.OnStepRoleBattleStartDelegate = self.ParentSystem.OnStepRoleBattleStartDelegate
  self.OnStepRoleBattleLeaveDelegate = self.ParentSystem.OnStepRoleBattleLeaveDelegate
  self.EState = self.SubModuleConfig.EState
  self.State = self.EState.None
  self.bPendingReconnect = false
  self.bPendingRechallenge = false
  self.CurTransmitNPCID = -1
  self.TransmitEffectHandle = nil
  if _SP.NetWork:IsNetMode() then
    self.ReconnectingHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.Reconnecting)
    self.NetOnEstablish = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnReconnectedNet)
    self.OnRespondSettlementMsgHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_OVER.cmd, self, self.OnRespondSettlement)
    self.OnRespondWantedLeaveMsgHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_LEAVE.cmd, self, self.OnRespondQuitGameplay)
    self.OnRespondNPCInteractMsgHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_NPC_INTERACT_RSP.cmd, self, self.OnRespondNPCInteract)
  end
  _SP.Logger.Log(string_format("[%s]Construct.EntryID[%d], TypeID[%d], MainControl[%s]", self:GetLogPrefix(), self.InstanceID, self:GetWantedTypeID(), tostring(self:GetWPMainControlOrNot())))
  self:OnConstruct()
end

function lt_WP_WPG_BaseMode:GetOtherSubModule(TargetSubModule)
  if self.ParentSubModule ~= nil then
    return self.ParentSubModule:GetOtherSubModule(TargetSubModule)
  end
end

function lt_WP_WPG_BaseMode:OnInitialize_Base()
  local SettlementModule = self:GetOtherSubModule("WantedPosterSettlement")
  SettlementModule:RegisterSettlementUIClose(self, self.OnEndSettlement)
  SettlementModule:RegisterWPSettlementConfirmResult(self, self.OnEndSettlementConfirm)
  local NPCEnterBattleSubModule = self:GetOtherSubModule("NPCEnterBattle")
  self.OnAllPlayerDieHandle = NPCEnterBattleSubModule:RegisterOnAllCharacterDeadInBattle(self, self.OnAllPlayerDie)
  self.OnAllPlayerDieShowEndHandle = NPCEnterBattleSubModule:RegisterOnDefeatInBattle(self, self.OnPlayerDieShowEnd)
  NPCEnterBattleSubModule:RegisterOnLeaveBattleFinish(self, self.OnLeaveBattleFinish)
  local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule then
    self.StartBattleFieldHandle = BattleFieldModule:RegisterOnStartBattleField(self, self.OnStartBattleField_Base)
    self.FinishBattleFieldHandle = BattleFieldModule:RegisterOnFinishBattleField(self, self.OnFinishBattleField_Base)
  else
    _SP.Logger.LogError(string_format("[%s][OnInitialize_Base]BattleFieldModule is nil!", self:GetLogPrefix()))
  end
  self.BattleSystem = self.ParentSubModule:GetSubModuleSystem("WantedPosterBattleSystem")
  self:OnInitialize()
end

function lt_WP_WPG_BaseMode:OnActive_Base(WaitingList)
  self:SetState(self.EState.Normal)
  self:OnActive(WaitingList)
end

function lt_WP_WPG_BaseMode:OnClear_Base(WaitingList)
  self:OnClear(WaitingList)
end

function lt_WP_WPG_BaseMode:OnUnInitialize_Base()
  self:OnUnInitialize()
  if self.ReconnectingHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ReconnectingHandle)
    self.ReconnectingHandle = nil
  end
  if nil ~= self.NetOnEstablish then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablish)
    self.NetOnEstablish = nil
  end
  if self.OnRespondWantedLeaveMsgHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnRespondWantedLeaveMsgHandle)
    self.OnRespondWantedLeaveMsgHandle = nil
  end
  if nil ~= self.OnRespondSettlementMsgHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnRespondSettlementMsgHandle)
    self.OnRespondSettlementMsgHandle = nil
  end
  if nil ~= self.OnRespondNPCInteractMsgHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnRespondNPCInteractMsgHandle)
    self.OnRespondNPCInteractMsgHandle = nil
  end
  local NPCEnterBattleSubModule = self:GetOtherSubModule("NPCEnterBattle")
  if NPCEnterBattleSubModule then
    if self.OnAllPlayerDieHandle then
      NPCEnterBattleSubModule:UnRegisterOnAllCharacterDeadInBattle(self.OnAllPlayerDieHandle)
      self.OnAllPlayerDieHandle = nil
    end
    if self.OnAllPlayerDieShowEndHandle then
      NPCEnterBattleSubModule:UnRegisterOnDefeatInBattle(self.OnAllPlayerDieShowEndHandle)
      self.OnAllPlayerDieShowEndHandle = nil
    end
    NPCEnterBattleSubModule:UnBindLeaveBattleFinishCallback()
  end
  local SettlementModule = self:GetOtherSubModule("WantedPosterSettlement")
  if SettlementModule then
    SettlementModule:UnregisterWPSettlementConfirmResult()
    SettlementModule:UnregisterWPStaminaRewardResult()
    SettlementModule:UnregisterSettlementUIClose()
  end
  local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule then
    BattleFieldModule:UnregisterOnStartBattleField(self.StartBattleFieldHandle)
    BattleFieldModule:UnregisterOnFinishBattleField(self.FinishBattleFieldHandle)
  end
end

function lt_WP_WPG_BaseMode:Reconnecting()
  self.bPendingReconnect = true
  _SP.Logger.Log(string_format("[%s][Reconnecting]cur state:[%d].", self:GetLogPrefix(), self.State))
end

function lt_WP_WPG_BaseMode:OnReconnectedNet()
  _SP.Logger.Log(string_format("[%s][OnReconnectedNet]ReconnectRecover before,cur state:[%d].", self:GetLogPrefix(), self.State))
  if self:IsInRequestSettlement() then
    self:RequestSettlement()
  elseif self:IsInRequestEnterBattle() then
    self.BattleSystem:RequestResendPakEnterBattle()
  elseif self:IsInRequestQuitBattle() then
    self:RequestQuitBattle()
  elseif self:IsInRequestQuit() then
    self:RequestQuitGameplay()
  elseif self:IsInRequestTransmit() then
    self:RequestTransmit(self.CurTransmitNPCID)
  end
  _SP.Logger.Log(string_format("[%s][OnReconnectedNet]ReconnectRecover after,cur state:[%d].", self:GetLogPrefix(), self.State))
  self.bPendingReconnect = false
end

function lt_WP_WPG_BaseMode:IsInNormal()
  return self.State == self.EState.Normal
end

function lt_WP_WPG_BaseMode:IsInRequestEnterBattle()
  return self.State == self.EState.InRequestEnterBattle
end

function lt_WP_WPG_BaseMode:IsInBattle()
  return self.State == self.EState.InBattle
end

function lt_WP_WPG_BaseMode:IsInQuitting()
  return self.State == self.EState.InQuitting
end

function lt_WP_WPG_BaseMode:IsInRequestQuit()
  return self.State == self.EState.InRequestQuit
end

function lt_WP_WPG_BaseMode:IsInRequestQuitBattle()
  return self.State == self.EState.InRequestQuitBattle
end

function lt_WP_WPG_BaseMode:IsInRequestSettlement()
  return self.State == self.EState.InRequestSettlement
end

function lt_WP_WPG_BaseMode:IsSettlementDone()
  return self.State >= self.EState.InSettlement and self.State < self.EState.InRequestNetwork or self.State > self.EState.InRequestSettlement
end

function lt_WP_WPG_BaseMode:IsInRequestTransmit()
  return self.State == self.EState.InRequestTransmit
end

function lt_WP_WPG_BaseMode:IsInTransmit()
  return self.State == self.EState.InTransmit
end

function lt_WP_WPG_BaseMode:IsInAllDie()
  return self.State == self.EState.InAllDie
end

function lt_WP_WPG_BaseMode:SetRechallengeFlag(bInRechallenge)
  self.bPendingRechallenge = bInRechallenge
end

function lt_WP_WPG_BaseMode:SetState(NewState)
  if self.State ~= NewState then
    local OldState = self.State
    self.State = NewState
    _SP.Logger.Log(string_format("[%s][SetState]Old state:[%s]new state:[%d].", self:GetLogPrefix(), OldState, NewState))
    self.OnStateChangedDelegate:Broadcast(OldState, self.State)
  end
end

function lt_WP_WPG_BaseMode:RequestEnterBattle(InParams)
  if self:IsInNormal() then
    InParams.Custom = self:GetEnterBattleCustomParams()
    local bEnterBattle = self.BattleSystem:RequestEnterBattle(InParams, self, self.OnEnterBattleResult)
    if bEnterBattle then
      self:SetState(self.EState.InRequestEnterBattle)
    end
  else
    _SP.Logger.LogWarn(string_format("[%s][RequestEnterBattle]CurState:[%d] is not in normal.", self:GetLogPrefix(), self.State))
  end
end

function lt_WP_WPG_BaseMode:OnEnterBattleResult(bSuccess)
  if bSuccess then
    _SP.Logger.Log(string_format("[%s][OnEnterBattleResult]Enter battle success.", self:GetLogPrefix()))
    return
  end
  _SP.Logger.LogError(string_format("[%s][OnEnterBattleResult]Enter battle failed.", self:GetLogPrefix()))
  self:SetState(self.EState.Normal)
end

function lt_WP_WPG_BaseMode:GetEnterBattleCustomParams()
  return {}
end

function lt_WP_WPG_BaseMode:OnStartBattleField_Base()
  self:SetState(self.EState.InBattle)
  self.BattleSystem:NotifyBattleStart()
  self.OnStepRoleBattleStartDelegate:Broadcast()
end

function lt_WP_WPG_BaseMode:OnFinishBattleField_Base()
  if not self:IsInBattle() then
    _SP.Logger.LogError(string_format("[%s][OnFinishBattleField]State is not InBattle! State:[%d]", self:GetLogPrefix(), self.State))
    return
  end
  self.BattleSystem:NotifyFinishBattleField()
  self:RequestQuitBattle()
end

function lt_WP_WPG_BaseMode:OnLeaveBattleFinish()
  _SP.Logger.Log(string_format("[%s][OnLeaveBattleFinish]", self:GetLogPrefix()))
  self.OnStepRoleBattleLeaveDelegate:Broadcast()
end

function lt_WP_WPG_BaseMode:RequestQuitBattle()
  if self:IsInRequestQuitBattle() and not self.bPendingReconnect then
    return
  end
  local bExitBattle = self.BattleSystem:RequestExitNormalBattle(self, self.OnExitNormalBattle)
  if bExitBattle then
    self:SetState(self.EState.InRequestQuitBattle)
  end
end

function lt_WP_WPG_BaseMode:OnExitNormalBattle(BattleResultType)
  local EBattleResultType = _SP.MsgEnum.EBattleResultType
  if BattleResultType == EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    self:SetState(self.EState.Normal)
    if self.BattleSystem:IsCustomBattle() then
      _SP.Logger.Log(string_format("[%s][OnExitNormalBattle]WantedPoster battle success event broadcast!", self:GetLogPrefix()))
      self.OnStepBattleSuccessDelegate:Broadcast()
    end
    if self:IsSettlementWhenSuccess() then
      self:RequestSettlement()
    else
      _SP.Logger.Log(string_format("[%s][OnExitNormalBattle]WantedPoster battle. IsSettlementWhenSuccess:false", self:GetLogPrefix()))
    end
  elseif BattleResultType == EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL or BattleResultType == EBattleResultType.ENM_BATTLE_RESULT_TYPE_TIMEOUT_FAIL then
    _SP.Logger.Log(string_format("[%s][OnExitNormalBattle]WantedPoster battle failed event broadcast!", self:GetLogPrefix()))
    self.OnStepBattleFailedDelegate:Broadcast()
    self:SetState(self.EState.InAllDie)
    local Param = {
      ID = _SP.DataManager.DataEnumTypeConfig.CommonFailType.WantedPoster,
      BtnParams = {
        {
          Enm = _SP.DataManager.DataEnumTypeConfig.FailButton.Exit,
          Luaobject = self,
          Callback = self.ClickExitCallback
        },
        {
          Enm = _SP.DataManager.DataEnumTypeConfig.FailButton.Retry,
          Luaobject = self,
          Callback = self.ClickRebirthCallback
        }
      },
      HideSuggest = true
    }
    self.DeathUIHandle = _SP.SystemFunctionController:SwitchMutexGroup("DeathUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "DeathUI", Param)
    if not self.DeathUIHandle then
      _SP.Logger.LogWarn(string_format("[%s][OnExitNormalBattle]death ui open failed", self:GetLogPrefix()))
      return
    end
  elseif BattleResultType == EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL then
    _SP.Logger.Log(string_format("[%s][OnExitNormalBattle]WantedPoster battle failed(force) event broadcast!", self:GetLogPrefix()))
    self.OnStepBattleFailedDelegate:Broadcast()
    self:RequestSettlement()
  end
end

function lt_WP_WPG_BaseMode:ClickExitCallback()
  local WantedStepInfo, MaxProgress = self:GetWantedStepInfo()
  if 1 == WantedStepInfo.CurrentStepInfo.Step then
    local WantedPosterSettlement_SubModule = self:GetOtherSubModule("WantedPosterSettlement")
    if not WantedPosterSettlement_SubModule then
      _SP.Logger.Log(string_format("[%s][ClickExitCallback]WantedPosterSettlement_SubModule is nil", self:GetLogPrefix()))
      return
    end
    WantedPosterSettlement_SubModule:CloseWPSettlementConfirmPopup(true)
    if self.DeathUIHandle then
      self.DeathUIHandle:OnSystemExit()
      self.DeathUIHandle = nil
    end
  else
    self.ParentSubModule:EndGameplay()
  end
end

function lt_WP_WPG_BaseMode:ClickRebirthCallback()
  self.ParentSubModule:ReChallenge()
  if self.DeathUIHandle then
    self.DeathUIHandle:OnSystemExit()
    self.DeathUIHandle = nil
  end
end

function lt_WP_WPG_BaseMode:RequestSettlement()
  if self:IsInRequestSettlement() and not self.bPendingReconnect then
    return
  end
  if self:IsSettlementDone() then
    _SP.Logger.LogWarn(string_format("[%s][RequestSettlement]is already settlement done!", self:GetLogPrefix()))
    return
  end
  self:SetState(self.EState.InRequestSettlement)
  _SP.Logger.Log(string_format("[%s][RequestSettlement]", self:GetLogPrefix()))
  local Body = {
    wanted_id = self.InstanceID,
    reason = 0
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_OVER, Body, not self.bPendingReconnect)
end

function lt_WP_WPG_BaseMode:OnRespondSettlement(msg)
  if not self:IsInRequestSettlement() then
    _SP.Logger.LogError(string_format("[%s][OnRespondSettlement]cur state is not InRequestSettlement, cur state: %d", self:GetLogPrefix(), self.State))
  end
  if 0 ~= msg.result then
    _SP.Logger.LogError(string_format("[%s][OnRespondSettlement]settlement failed, result:%d", self:GetLogPrefix(), msg.result))
    self:RequestQuitGameplay()
    return
  end
  _SP.Logger.Log(string_format("[%s][OnRespondSettlement]", self:GetLogPrefix()))
  self:SetState(self.EState.InSettlement)
  self:OnSettlement(msg)
end

function lt_WP_WPG_BaseMode:RequestQuitGameplay()
  if self:IsInQuitting() or self:IsInRequestQuit() and not self.bPendingReconnect then
    _SP.Logger.LogWarn(string_format("[%s][RequestQuitGameplay]failed,cur state:%d", self:GetLogPrefix(), self.State))
    return
  end
  _SP.Logger.Log(string_format("[%s]RequestQuitGameplay!", self:GetLogPrefix()))
  self:SetState(self.EState.InRequestQuit)
  if self.bPendingRechallenge then
    self:SetState(self.EState.InQuitting)
    self:RequestTravelToLevel(false)
  else
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_LEAVE, {}, not self.bPendingReconnect)
  end
end

function lt_WP_WPG_BaseMode:OnRespondQuitGameplay(msg)
  _SP.Logger.Log(string_format("[%s][OnRespondQuitGameplay]", self:GetLogPrefix()))
  if 0 ~= msg.result then
    _SP.Logger.LogError(string_format("[%s][OnRespondQuitGameplay]Quit gameplay failed, result: ", self:GetLogPrefix(), msg.result))
    return
  end
  self:SetState(self.EState.InQuitting)
  self:RequestTravelToLevel(true)
end

function lt_WP_WPG_BaseMode:RequestTransmit(InNpcID)
  if self:IsInTransmit() or self:IsInRequestTransmit() and not self.bPendingReconnect then
    _SP.Logger.LogWarn(string_format("[%s][RequestTransmit]failed,cur state:%d", self:GetLogPrefix(), self.State))
    return
  end
  self.CurTransmitNPCID = InNpcID
  local Body = {
    npc_id = self.CurTransmitNPCID
  }
  _SP.Logger.Log(string_format("[%s][RequestTransmit]NPCID:%d", self:GetLogPrefix(), InNpcID))
  self:SetState(self.EState.InRequestTransmit)
  self:OnTransmitStart()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_NPC_INTERACT_REQ, Body, not self.bPendingReconnect)
end

function lt_WP_WPG_BaseMode:OnRespondNPCInteract(msg)
  local WantedPosterNPCData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterNPC, msg.npc_id)
  if nil == WantedPosterNPCData then
    _SP.Logger.LogError(string_format("[%s][OnRespondNPCInteract]NPCID:%s not found, result:%s", self:GetLogPrefix(), tostring(msg.npc_id), tostring(msg.result)))
    self:OnTransmitFinish(false)
    return
  end
  local WantedNPCType = _SP.DataManager.DataEnumTypeConfig.WantedNPCType
  if WantedPosterNPCData.NPCType == WantedNPCType.Transmit then
    self:OnRespondTransmit(msg)
    return
  end
  _SP.Logger.Log(string_format("[%s][OnRespondNPCInteract]NPCID:%s NPCType:%s result:%s", self:GetLogPrefix(), tostring(msg.npc_id), tostring(WantedPosterNPCData.NPCType), tostring(msg.result)))
end

function lt_WP_WPG_BaseMode:OnRespondTransmit(msg)
  if 0 ~= msg.result then
    self:OnTransmitFinish(false)
    _SP.Logger.LogError(string_format("[%s][OnRespondTransmit]failed, result:%s ", self:GetLogPrefix(), msg.result))
    return
  end
  if msg.npc_id ~= self.CurTransmitNPCID then
    self:OnTransmitFinish(false)
    _SP.Logger.LogWarn(string_format("[%s][OnRespondTransmit]Not same NpcID, Src[%d] Rsp[%d]", self:GetLogPrefix(), self.CurTransmitNPCID, msg.npc_id))
    return
  end
  _SP.Logger.Log(string_format("[%s][OnRespondTransmit]NPCID:%d", self:GetLogPrefix(), msg.npc_id))
  if self:ShouldUsePortalTransmit() then
    if self:OnRespondTransmitSuccess(msg.npc_id) then
      self:SetState(self.EState.InTransmit)
    else
      self:OnTransmitFinish(false)
    end
    return
  end
  self:StartLegacyTransmit(msg.npc_id)
end

function lt_WP_WPG_BaseMode:StartLegacyTransmit(InNPCID)
  local TransmitSystem = self:GetOtherSubModule("TransmitSystem")
  if nil == TransmitSystem then
    self:OnTransmitFinish(false)
    _SP.Logger.LogError(string_format("[%s][StartLegacyTransmit]TransmitSystem's SubModule is nil", self:GetLogPrefix()))
    return
  end
  local TransmitTrans = self:GetTransmitTrans(InNPCID)
  if nil == TransmitTrans then
    self:OnTransmitFinish(false)
    _SP.Logger.LogError(string_format("[%s][StartLegacyTransmit]GetTransmitTrans returned nil. NPCID:%d", self:GetLogPrefix(), InNPCID))
    return
  end
  self:SetState(self.EState.InTransmit)
  self.OnTransmitSwitchStateChangeHandle = TransmitSystem:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnTransmitSwitchStateChange)
  local transmitOpts = {bPlayFadeIn = true}
  TransmitSystem:TransmitByTransform(TransmitTrans, transmitOpts)
end

function lt_WP_WPG_BaseMode:DoRechallengeTransmit()
  local NPCEnterBattleModule = self:GetOtherSubModule("NPCEnterBattle")
  if not NPCEnterBattleModule then
    _SP.Logger.LogError(string_format("[%s][DoRechallengeTransmit]NPCEnterBattleModule is nil", self:GetLogPrefix()))
    return
  end
  local WorldStateManager = _SP.GetSPGameSystem(UE.USPWorldStateManager.StaticClass())
  if not WorldStateManager then
    _SP.Logger.LogError(string_format("[%s][DoRechallengeTransmit]WorldStateManager is nil", self:GetLogPrefix()))
    return
  end
  WorldStateManager:OnDieEnd()
  NPCEnterBattleModule:ForceExitBattleImmediate("Rogue-Defeat")
  local RechallengeTrans = self:GetCurRoomRebornTransform()
  if not RechallengeTrans then
    _SP.Logger.LogError(string_format("[%s][DoRechallengeTransmit]GetCurRoomRebornTransform returned nil.", self:GetLogPrefix()))
    return
  end
  local TransmitSystem = self:GetOtherSubModule("TransmitSystem")
  if not TransmitSystem then
    _SP.Logger.LogError(string_format("[%s][DoRechallengeTransmit]TransmitSystem nil.", self:GetLogPrefix()))
    return
  end
  self:SetState(self.EState.InTransmit)
  self.OnTransmitSwitchStateChangeHandle = TransmitSystem:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnTransmitSwitchStateChange)
  local transmitOpts = {bPlayFadeIn = true, bCombatFailure = true}
  TransmitSystem:TransmitByTransform(RechallengeTrans, transmitOpts)
end

function lt_WP_WPG_BaseMode:OnTransmitSwitchStateChange(ArriveState, WaitState)
  _SP.Logger.Log(string_format("[%s][OnTransmitSwitchStateChange]ArriveState:%d", self:GetLogPrefix(), ArriveState))
  if ArriveState == UE.ESPTransmitState.AfterTransmitEnd then
    self:OnTransmitFinish(true)
    local TransmitSystem = self:GetOtherSubModule("TransmitSystem")
    if TransmitSystem and self.OnTransmitSwitchStateChangeHandle then
      TransmitSystem:UnRegisterOnTransmitSwitchStateChangeEvent(self.OnTransmitSwitchStateChangeHandle)
      self.OnTransmitSwitchStateChangeHandle = nil
    end
  end
end

function lt_WP_WPG_BaseMode:OnTransmitStart()
  _SP.Logger.Log(string_format("[%s][OnTransmitStart]", self:GetLogPrefix()))
end

function lt_WP_WPG_BaseMode:OnTransmitFinish(bSuccess)
  self:SetState(self.EState.Normal)
  local LogStr = "."
  if not bSuccess then
    LogStr = ", check error in log."
  end
  _SP.Logger.Log(string_format("[%s][OnTransmitFinish]Result:%s%s", self:GetLogPrefix(), tostring(bSuccess), LogStr))
  if self.bPendingRechallenge then
    self:SetRechallengeFlag(false)
    if bSuccess then
      self:OnRechallengeTransmitFinish()
    end
  end
end

function lt_WP_WPG_BaseMode:OnSwitchTransmitEffectUIRealClose()
  self:SetState(self.EState.Normal)
  _SP.Logger.Log(string_format("[%s][OnSwitchTransmitEffectUIRealClose]", self:GetLogPrefix()))
end

function lt_WP_WPG_BaseMode:RequestTravelToLevel(bTravelToMainLevel)
  if bTravelToMainLevel then
    _SP.SystemFunctionController:SetSystemParam("WantedPosterAutoOpen_ExitWantedPoster", self.InstanceID)
    local EntryData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, self.InstanceID)
    local WantedPosterData = EntryData and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, EntryData.WantedPosterID)
    local TeleportID = WantedPosterData and WantedPosterData.TeleportID or 0
    if TeleportID > 0 then
      local TransmitSystem = self:GetOtherSubModule("TransmitSystem")
      TransmitSystem:TransmitByID(TeleportID)
    else
      _SP.Logger.LogError(string_format("[%s][RequestTravelToLevel]Invalid teleport id, instance id:%d", self:GetLogPrefix(), self.InstanceID))
    end
  else
    local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    local MapID = WorldRegionModule:GetCurrentMapID()
    _SP.Logger.Log(string_format("[%s][RequestTravelToLevel]Map id: %d", self:GetLogPrefix(), MapID))
    WorldRegionModule:TravelToMapFormal(MapID, true, true, self, function()
      self:OnTravelToLevel(MapID)
    end)
  end
end

function lt_WP_WPG_BaseMode:OnTravelToLevel(TravelMapID)
  _SP.Logger.Log(string_format("[%s][OnTravelToLevel]Map id: %d", self:GetLogPrefix(), TravelMapID))
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  WorldRegionModule:ReleaseHoldForTravelToMap(TravelMapID)
end

function lt_WP_WPG_BaseMode:ShouldUsePortalTransmit()
  return false
end

function lt_WP_WPG_BaseMode:IsSettlementWhenSuccess()
  return false
end

function lt_WP_WPG_BaseMode:OnSettlement(msg)
end

function lt_WP_WPG_BaseMode:OnRespondTransmitSuccess(InNPCID)
  return false
end

function lt_WP_WPG_BaseMode:GetTransmitTrans(InNPCID)
  return nil
end

function lt_WP_WPG_BaseMode:GetCurRoomRebornTransform()
end

function lt_WP_WPG_BaseMode:OnRechallengeTransmitFinish()
end

function lt_WP_WPG_BaseMode:OnEndSettlementConfirm(bConfirmSettlement)
  _SP.Logger.Log(string_format("[%s][OnEndSettlementConfirm]%s,state:%d", self:GetLogPrefix(), tostring(bConfirmSettlement), self.State))
  if bConfirmSettlement then
    if self:IsInBattle() then
      self.BattleSystem:ForceExitBattle(_SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL)
    else
      if self.DeathUIHandle then
        self.DeathUIHandle:OnSystemExit()
        self.DeathUIHandle = nil
      end
      self:RequestSettlement()
    end
  end
end

function lt_WP_WPG_BaseMode:OnEndSettlement()
  _SP.Logger.Log(string_format("[%s][OnEndSettlement]", self:GetLogPrefix()))
  self:RequestQuitGameplay()
end

function lt_WP_WPG_BaseMode:OnAllPlayerDie()
  if self:IsInBattle() then
    self.BattleSystem:TeamAllDie()
    self.BattleSystem:NotifyFinishBattleField()
  else
    _SP.Logger.LogError(string_format("[%s][OnAllPlayerDie]State is not InBattle, cur state: %d", self:GetLogPrefix(), self.State))
  end
end

function lt_WP_WPG_BaseMode:OnPlayerDieShowEnd()
  if self:IsInBattle() then
    _SP.Logger.Log(string_format("%s[OnPlayerDieShowEnd]", self:GetLogPrefix()))
    self:RequestQuitBattle()
  else
    _SP.Logger.LogError(string_format("[%s][OnPlayerDieShowEnd]State is not InBattle, cur state: %d", self:GetLogPrefix(), self.State))
  end
end

function lt_WP_WPG_BaseMode:GetLogPrefix()
  return string_format("Mode:%s", self.GameMode == _SP.DataManager.DataEnumTypeConfig.WantedModeType.BionicPilot and "BionicPilot" or "HilbertHotel")
end

function lt_WP_WPG_BaseMode:OnConstruct()
end

function lt_WP_WPG_BaseMode:OnInitialize()
end

function lt_WP_WPG_BaseMode:OnActive(WaitingList)
end

function lt_WP_WPG_BaseMode:OnClear(WaitingList)
end

function lt_WP_WPG_BaseMode:OnUnInitialize()
end

function lt_WP_WPG_BaseMode:HasStartedWantedStep()
  return true
end

function lt_WP_WPG_BaseMode:Rechallenge()
  if not self:IsInAllDie() then
    _SP.Logger.Log(string_format("[%s][Rechallenge]cur state: %d", self:GetLogPrefix(), self.State))
    return
  end
  _SP.Logger.Log(string_format("[%s][Rechallenge]bPendingRechallenge:%s", self:GetLogPrefix(), tostring(self.bPendingRechallenge)))
  if not self.bPendingRechallenge then
    self:SetRechallengeFlag(true)
    self:DoRechallengeTransmit()
  end
end

function lt_WP_WPG_BaseMode:ForceRechallenge()
  _SP.Logger.Log(string_format("[%s][ForceRechallenge]", self:GetLogPrefix()))
  self:SetRechallengeFlag(true)
  self:RequestQuitGameplay()
end

function lt_WP_WPG_BaseMode:TryEndPlay(bRequestSettlement)
  _SP.Logger.Log(string_format("[%s][TryEndPlay]bRequestSettlement:%s", self:GetLogPrefix(), tostring(bRequestSettlement)))
  if bRequestSettlement then
    self:RequestSettlement()
  else
    self:RequestQuitGameplay()
  end
end

function lt_WP_WPG_BaseMode:TryRequestSettlementWithConfirm()
end

function lt_WP_WPG_BaseMode:GetWantedStepInfo()
  return {}
end

function lt_WP_WPG_BaseMode:GetStepType()
  return self.SubModuleConfig.EWPStepType.Common
end

function lt_WP_WPG_BaseMode:GetBattleFiledInfo()
  return self.BattleSystem.PendingBattleFieldID
end

function lt_WP_WPG_BaseMode:GetWantedUID()
  return self.InstanceID ~= nil and self.InstanceID or -1
end

function lt_WP_WPG_BaseMode:GetWantedTypeID()
  if not self.InstanceID or self.InstanceID <= 0 then
    return -1
  end
  local EntryData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, self.InstanceID)
  return EntryData and EntryData.WantedPosterID or -1
end

function lt_WP_WPG_BaseMode:GetWPMainControlOrNot()
  local TypeID = self:GetWantedTypeID()
  local WPData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, TypeID)
  return WPData and WPData.MainControlOrNot
end

function lt_WP_WPG_BaseMode:HasSettlementFinished()
  return self.State >= self.EState.InSettlement and self.State < self.EState.InRequestNetwork or self.State >= self.EState.InRequestSettlement
end

function lt_WP_WPG_BaseMode:GetWPNPCTableID(InteractingObjectInstanceID)
  return -1
end

return lt_WP_WPG_BaseMode
