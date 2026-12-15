local s_BW_NPCEB_Manager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local EEBEventModule = require("Module/MainModule_BigWorld/SM_BW_NPCEnterBattle/ModuleSystem/s_BW_NPCEB_EEBEvent")
local EEBEventState = EEBEventModule.EEBEventState
local EEBEvent = EEBEventModule.EEBEvent
local EventPool = EEBEventModule.EventPool
local PositionSelector = require("Module/MainModule_BigWorld/SM_BW_NPCEnterBattle/ModuleSystem/s_BW_NPCEB_PositionSelector")
local ExposeReactionGEField = {
  Start = "StartGEID",
  Finish = "FinishGEID",
  Hit = "HitGEID"
}
local ASHLEY_CHARACTER_ID = 1501
local ASHLEY_FOCUS_EXIT_MAX_WAIT_SECONDS = 1.2

function s_BW_NPCEB_Manager:GetCurrentEnterBattleType()
  return self.CurrentEnterBattleType
end

function s_BW_NPCEB_Manager:OnConstruct(WaitingList)
  _SP.Logger.LogFormat("[NPCEB] OnConstruct")
  self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTickFast)
  self.bForceBigPassive = false
  self.bForceLittlePassive = false
  self.bExposeEnterBattleConfigInitialized = false
  self.bDebug = false
  self.bUseNewEnterBattleConfig = true
  self.CurrentBattleInfo = {}
  
  function self.CurrentBattleInfo.Reset(t)
    t.bIsInBattle = false
    t.bHasBroadcastDeadEvent = false
    t.ClusterID = nil
    t.ClusterType = nil
    t.bIsLeavingBattle = nil
    t.bIsEnteringBattle = nil
    t.CurrentBattleFieldID = nil
    t.CurrentBattleFieldAssetLoadHandle = nil
    t.bNeedNotifyNPCMonsterBattleResult = nil
    t.bNeedNotifyNPCFlowBattleResult = nil
  end
  
  self.OnAllCharacterDeadInBattleDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDefeatInBattleDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnLeaveBattleFinishDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SystemCache = {}
  self.CharacterInfoFacade = self:GetSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.bPendingPlayerOperable = false
  self.bCommitArmed = false
  self.bBattleStartCommitted = false
  self.bPendingStartAfterExitFocus = false
  self.PendingStartFocusExitFrame = nil
  self.PendingStartFocusExitElapsed = 0
  self.PendingManualReleases = nil
  self.OverrideContext = self:_NewEmptyOverrideContext()
end

function s_BW_NPCEB_Manager:OnInitialize(WaitingList)
  _SP.Logger.LogFormat("[NPCEB] OnInitialize")
  local NPCFlowModule = self.ParentSubModule:GetOtherSubModule("NPCFlow")
  if nil == NPCFlowModule then
    _SP.Logger.LogWarn("[NPCEB] OnInitialize, NPCFlowModule is nil, Please ensure you really don't need NPC Flow. Otherwise this is an error.")
  else
    self.NPCFlowManager = NPCFlowModule.SubSystems.NPCFlowManager
  end
  self.NPCMonsterManager = self.ParentSubModule:GetOtherSubModule("NPCMonster")
  self.RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
  if not self.RoleManagerSubModule then
    _SP.Logger.LogWarn("[NPCEB] OnInitialize, RoleManagerSubModule is nil")
  end
  self.NativeBridgeSystem = self:GetSubModuleOtherSystem("NativeBridgeSystem")
  if not self.NativeBridgeSystem then
    _SP.Logger.LogError("[NPCEB] OnInitialize, NativeBridgeSystem is nil")
    return
  end
  self.NativeBridgeExitHandle = self.NativeBridgeSystem.OnExitBattleRoleCompletedDelegate:Register(self, self.OnExitBattleRoleCompleted)
  self.WorldStateDelegateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  self:LoadAudioAssets()
end

function s_BW_NPCEB_Manager:OnUnInitialize()
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
  local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule then
    local BattleFieldSystem = BattleFieldModule:GetSubModuleSystem("BattleFieldSystem")
    if nil ~= BattleFieldSystem then
      BattleFieldSystem:ReleaseBattleStateAudio("NPCEB_UnInitialize")
    end
  end
  if nil ~= self.audioIDHaveRequested then
    for k, v in pairs(self.audioIDHaveRequested) do
      _SP.AudioUtil.ReleaseAudioEventAsset(k)
    end
    self.audioIDHaveRequested = nil
  end
  if self.WorldStateDelegateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.WorldStateDelegateHandle)
    self.WorldStateDelegateHandle = nil
  end
  if self.NativeBridgeExitHandle and self.NativeBridgeSystem then
    self.NativeBridgeSystem.OnExitBattleRoleCompletedDelegate:UnRegister(self.NativeBridgeExitHandle)
    self.NativeBridgeExitHandle = nil
  end
  self.NativeBridgeSystem = nil
  self.bPendingPlayerOperable = false
  self.bCommitArmed = false
  self.bBattleStartCommitted = false
  self:_ClearPendingAshleyFocusExitState(true, "NPCEB_UnInitialize")
end

function s_BW_NPCEB_Manager:Reset(bAbortEnterEvents)
  if self.bPendingStartAfterExitFocus then
    _SP.Logger.LogWithGFrameNumber("[NPCEB] Reset while pending Ashley focus-exit start, discard unstarted EventQueue (bAbort=%s)", tostring(bAbortEnterEvents))
    self:CancelEnterBattleEvents()
  end
  self:_ClearPendingAshleyFocusExitState(true, "NPCEB_Reset")
  self.bAbortingEnterEvents = true == bAbortEnterEvents
  if self:IsAnyEventsRunning() then
    self:ForceCompleteAllEvents()
  end
  self.bAbortingEnterEvents = false
  self.OverrideContext = self:_NewEmptyOverrideContext()
  self._battleUniqueID = 0
  self.BattleMonsterID = nil
  self.EnterBattleConfigID = nil
  self.CurrentEnterBattleType = nil
  self.NPCType = nil
  self.NPCInstanceID = nil
  self.NPCDataCache = nil
  self.EnterBattleContext = {}
  self.NPCManager = nil
  self.EventQueue = nil
  self.bIsExitEventQueue = nil
  self.bNativeExitAccepted = nil
  self.ExitEventQueuePriority = nil
  self.CurrentBattleAreaID = nil
  self.IgnoreBattleAreaCheck = false
  self.ExitBattleType = nil
  self.CurrentExposeReaction = nil
  self.CurrentExposeSubReaction = nil
  self.bCameraShowHidCharacter = self:_RestoreHiddenCharacter(self.bCameraShowHidCharacter, "Reset")
  self.bPendingPlayerOperable = false
  self.bCommitArmed = false
  self.bBattleStartCommitted = false
  self.bEnterRollback = false
end

function s_BW_NPCEB_Manager:OnActive()
  _SP.Logger.LogFormat("[NPCEB] OnActive")
  self:InitializeExposeEnterBattleConfig()
end

function s_BW_NPCEB_Manager:OnClear(WaitingList)
  _SP.Logger.LogFormat("[NPCEB] OnClear, call Reset")
  self:Reset()
end

function s_BW_NPCEB_Manager:IsAnyEventsRunning()
  if self.EventQueue and #self.EventQueue > 0 then
    return true
  end
  return false
end

function s_BW_NPCEB_Manager:ForceCompleteAllEvents()
  _SP.Logger.LogWithGFrameNumber("[NPCEB] ForceCompleteAllEvents called")
  if self.EventQueue then
    for _, event in ipairs(self.EventQueue) do
      self:ForceCompleteEvent(event.eventName)
      _SP.Logger.LogWithGFrameNumber("[NPCEB] ForceCompleteAllEvents, event %s forced completed", event.eventName)
    end
    self:OnAllEventsCompleted()
  end
end

function s_BW_NPCEB_Manager:CancelEnterBattleEvents()
  if self.bIsExitEventQueue then
    return false
  end
  if self.bPendingStartAfterExitFocus then
    _SP.Logger.LogWithGFrameNumber("[NPCEB] CancelEnterBattleEvents while pending Ashley focus-exit start")
  end
  self:_ClearPendingAshleyFocusExitState(true, "NPCEB_CancelEnterBattleEvents")
  local eventQueue = self.EventQueue
  self.EventQueue = nil
  self.bIsExitEventQueue = nil
  self.bPendingPlayerOperable = false
  self.bCommitArmed = false
  self.bBattleStartCommitted = false
  if not eventQueue then
    self.bCameraShowHidCharacter = self:_RestoreHiddenCharacter(self.bCameraShowHidCharacter, "CancelEnterBattleEvents")
    return false
  end
  _SP.Logger.LogWithGFrameNumber("[NPCEB] CancelEnterBattleEvents")
  local wasAbortingEnterEvents = self.bAbortingEnterEvents
  self.bAbortingEnterEvents = true
  local startedEvents = {}
  for _, event in ipairs(eventQueue) do
    if event.state == EEBEventState.Running then
      startedEvents[#startedEvents + 1] = event
    end
    if event.timer then
      event.timer:Reset()
      event.timer:UnBind()
    end
    event.state = EEBEventState.Completed
  end
  for _, event in ipairs(startedEvents) do
    self:OnEventCompleted(event)
  end
  self.bCameraShowHidCharacter = self:_RestoreHiddenCharacter(self.bCameraShowHidCharacter, "CancelEnterBattleEvents")
  local TimeDilationModule = self:GetOtherSubModule("TimeDilation")
  if TimeDilationModule then
    TimeDilationModule:GetSubModuleSystem("TimeDilationDriveSystem"):CancelTimeDilation(_SP.DataManager.DataEnumTypeConfig.TimeDilationDriveType.ExposeShow)
  end
  self:UnloadRelevantGE()
  self.bAbortingEnterEvents = wasAbortingEnterEvents
  return true
end

function s_BW_NPCEB_Manager:_TryExitBattleRole(battleType)
  local wasAbortingEnterEvents = self.bAbortingEnterEvents
  local wasPending, wasArmed, wasCommitted = self.bPendingPlayerOperable, self.bCommitArmed, self.bBattleStartCommitted
  self.bAbortingEnterEvents = true
  local accepted = true == self:_CallNativeBridge("TryExitBattle", battleType)
  if accepted then
    self:CancelEnterBattleEvents()
    if self.bIsExitEventQueue then
      self.bNativeExitAccepted = true
    end
  else
    self.bPendingPlayerOperable, self.bCommitArmed, self.bBattleStartCommitted = wasPending, wasArmed, wasCommitted
  end
  self.bAbortingEnterEvents = wasAbortingEnterEvents
  return accepted
end

function s_BW_NPCEB_Manager:_GetExitBattleRequestType(tableType)
  local tableTypes = _SP.DataManager.DBConfig.TableType
  if self.bEnterRollback or tableType == tableTypes.C_ExitBattleForce or tableType == tableTypes.C_ExitBattleForceImmediate then
    return UE.EEnterExitBattleType.ForceExit
  elseif self.ExitBattleType == _SP.DataManager.DataEnumTypeConfig.NPCExitBattleType.Big then
    return UE.EEnterExitBattleType.SpecialExit
  end
  return UE.EEnterExitBattleType.NormalExit
end

function s_BW_NPCEB_Manager:_GetExitBattleEventPriority(tableType)
  local tableTypes = _SP.DataManager.DBConfig.TableType
  if tableType == tableTypes.C_ExitBattleForceImmediate then
    return 3
  elseif tableType == tableTypes.C_ExitBattleForce then
    return 2
  end
  return 1
end

function s_BW_NPCEB_Manager:_UpgradeExitBattleEvents(config, priority)
  local eventQueue = self.EventQueue
  local RoleManager = self:GetSystem(UE.USPRoleManagerSystem.StaticClass())
  if not RoleManager then
    return false
  end
  local outerState = RoleManager:GetRoleOuterState()
  if (outerState == UE.ESPRoleState.Battle or outerState == UE.ESPRoleState.HilbertBattle) and not self:_TryExitBattleRole(UE.EEnterExitBattleType.ForceExit) then
    return false
  end
  if self.EventQueue ~= eventQueue then
    return true
  end
  for _, event in ipairs(eventQueue) do
    if event.timer then
      event.timer:Reset()
      event.timer:UnBind()
    end
    event.state = EEBEventState.Completed
  end
  self:InitEventQueue(config, true, true, priority, true)
  self:StartEvents()
  return true
end

function s_BW_NPCEB_Manager:_FinishBattleWorldState()
  local WorldStateManager = _SP.WorldStateSystem:GetWorldStateManager()
  if WorldStateManager and WorldStateManager:IsTargetStateInQuene(UE.EWorldState.EWS_PreFight) then
    WorldStateManager:LeaveState(UE.EWorldState.EWS_PreFight)
  end
  _SP.WorldStateSystem:OnBattleFinish()
end

function s_BW_NPCEB_Manager:DoExitBattle(tableType, exitTypeName)
  _SP.Logger.LogWithGFrameNumber("[NPCEB] DoExitBattle, type: %s", exitTypeName)
  local EnterBattleEventsConfig = _SP.DataManager:GetTable(tableType)
  if EnterBattleEventsConfig then
    local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
    if nil ~= BattleFieldModule then
      local BattleFieldSystem = BattleFieldModule:GetSubModuleSystem("BattleFieldSystem")
      if nil ~= BattleFieldSystem then
        BattleFieldSystem:ReleaseBattleStateAudio("ExitBattle")
      end
    end
    local exitPriority = self:_GetExitBattleEventPriority(tableType)
    if self.bIsExitEventQueue and self.EventQueue then
      if exitPriority <= (self.ExitEventQueuePriority or 1) then
        return true
      end
      if self.bAbortingEnterEvents then
        return false
      end
      return self:_UpgradeExitBattleEvents(EnterBattleEventsConfig, exitPriority)
    end
    if self.bAbortingEnterEvents then
      return false
    end
    local nativeBridge = self.NativeBridgeSystem
    local isEntering
    if nativeBridge and type(nativeBridge.IsEnteringBattle) == "function" then
      isEntering = nativeBridge:IsEnteringBattle()
    end
    if type(isEntering) ~= "boolean" then
      _SP.Logger.LogWarn("[NPCEB] DoExitBattle, native enter status is unavailable")
      return false
    end
    local nativeExitAccepted = false
    if isEntering then
      nativeExitAccepted = self:_TryExitBattleRole(self:_GetExitBattleRequestType(tableType))
      if not nativeExitAccepted then
        return false
      end
    else
      self:CancelEnterBattleEvents()
    end
    self:InitEventQueue(EnterBattleEventsConfig, true, nativeExitAccepted, exitPriority)
    self:OnLeaveBattleEventsStart()
    self:StartEvents()
    return true
  else
    _SP.Logger.LogCfgError(tableType, nil, nil, "[NPCEB] DoExitBattle, EnterBattleEventsConfig is nil, type: %s", exitTypeName)
    return false
  end
end

function s_BW_NPCEB_Manager:ExposeExitBattle()
  if self.ExitBattleType == nil then
    self.ExitBattleType = _SP.DataManager.DataEnumTypeConfig.NPCExitBattleType.Little
  end
  if self.bForceBigPassive then
    self.ExitBattleType = _SP.DataManager.DataEnumTypeConfig.NPCExitBattleType.Big
  end
  if self.bForceLittlePassive then
    self.ExitBattleType = _SP.DataManager.DataEnumTypeConfig.NPCExitBattleType.Little
  end
  local tableType
  if self.ExitBattleType == _SP.DataManager.DataEnumTypeConfig.NPCExitBattleType.Big then
    tableType = _SP.DataManager.DBConfig.TableType.C_ExitBattleBig
  elseif self.ExitBattleType == _SP.DataManager.DataEnumTypeConfig.NPCExitBattleType.Little then
    tableType = _SP.DataManager.DBConfig.TableType.C_ExitBattleLittle
  elseif self.ExitBattleType == _SP.DataManager.DataEnumTypeConfig.NPCExitBattleType.Normal then
    tableType = _SP.DataManager.DBConfig.TableType.C_ExitBattleNormal
  end
  if tableType then
    return self:DoExitBattle(tableType, tostring(self.ExitBattleType))
  else
    _SP.Logger.LogError("[NPCEB] ExposeExitBattle, unknown ExitBattleType: %s", tostring(self.ExitBattleType))
    return false
  end
end

function s_BW_NPCEB_Manager:NormalExitBattle()
  return self:DoExitBattle(_SP.DataManager.DBConfig.TableType.C_ExitBattleLittle, "NormalExitBattle")
end

function s_BW_NPCEB_Manager:ForceExitBattle()
  return self:DoExitBattle(_SP.DataManager.DBConfig.TableType.C_ExitBattleForce, "ForceExitBattle")
end

function s_BW_NPCEB_Manager:ForceExitBattleImmediate()
  return self:DoExitBattle(_SP.DataManager.DBConfig.TableType.C_ExitBattleForceImmediate, "ForceExitBattleImmediate")
end

function s_BW_NPCEB_Manager:_CallNativeBridge(methodName, ...)
  local nativeBridge = self.NativeBridgeSystem
  local method = nativeBridge and nativeBridge[methodName]
  if type(method) ~= "function" then
    _SP.Logger.LogWarn("[NPCEB] _CallNativeBridge, bridge method is unavailable: %s", methodName)
    return false
  end
  return method(nativeBridge, ...)
end

function s_BW_NPCEB_Manager:NormalEnterBattle()
  return self:_CallNativeBridge("NormalEnterBattle")
end

function s_BW_NPCEB_Manager:ForceEnterBattle()
  return self:_CallNativeBridge("ForceEnterBattle")
end

function s_BW_NPCEB_Manager:NormalExitBattleRole()
  return self:_TryExitBattleRole(UE.EEnterExitBattleType.NormalExit)
end

function s_BW_NPCEB_Manager:ForceExitBattleRole()
  return self:_TryExitBattleRole(UE.EEnterExitBattleType.ForceExit)
end

function s_BW_NPCEB_Manager:SpecialEnterBattle()
  return self:_CallNativeBridge("SpecialEnterBattle")
end

function s_BW_NPCEB_Manager:SpecialExitBattleRole()
  return self:_TryExitBattleRole(UE.EEnterExitBattleType.SpecialExit)
end

function s_BW_NPCEB_Manager:SetExitBattleReason(Reason)
  return self:_CallNativeBridge("SetExitBattleReason", Reason)
end

function s_BW_NPCEB_Manager:GetExitBattleReason()
  local ExitReason = self:_CallNativeBridge("GetExitBattleReason")
  if nil == ExitReason or false == ExitReason then
    _SP.Logger.LogWarn("[NPCEB] GetExitBattleReason unavailable, returning None")
    return UE.ESPEnterExitBattleReason.None
  end
  return ExitReason
end

function s_BW_NPCEB_Manager:ExposeEnterBattle(gameEffectID, warpLocation)
  return self:_CallNativeBridge("ExposeEnterBattle", gameEffectID, warpLocation)
end

function s_BW_NPCEB_Manager:SpecialExposeEnterBattle(gameEffectID, warpLocation)
  return self:_CallNativeBridge("SpecialExposeEnterBattle", gameEffectID, warpLocation)
end

function s_BW_NPCEB_Manager:EnterBattleOnHorse()
  return self:_CallNativeBridge("EnterBattleOnHorse")
end

function s_BW_NPCEB_Manager:DirectSpecialExitBattle()
  if not self:SpecialExitBattleRole() then
    return false
  end
  self:_FinishBattleWorldState()
  local config = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ExitBattleLittle)
  if config then
    self:InitEventQueue(config, true, true)
    self:StartEvents()
  end
  return true
end

function s_BW_NPCEB_Manager:DirectNormalExitBattle()
  if not self:NormalExitBattleRole() then
    return false
  end
  self:_FinishBattleWorldState()
  local config = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ExitBattleBig)
  if config then
    self:InitEventQueue(config, true, true)
    self:StartEvents()
  end
  return true
end

function s_BW_NPCEB_Manager:_NewEmptyOverrideContext()
  return {
    BattleFieldID = nil,
    OverrideMonsterLevel = nil,
    MonsterAttributeScaleID = nil,
    MonsterAttributeRateMap = nil,
    StartBattleImmediately = nil,
    MonsterInBattleWave = nil,
    ContinuousFightCount = nil
  }
end

function s_BW_NPCEB_Manager:ApplyBattleOverrideContext(Param)
  if not self.OverrideContext then
    self.OverrideContext = self:_NewEmptyOverrideContext()
  end
  if not Param then
    return self.OverrideContext
  end
  local ctx = self.OverrideContext
  if Param.BattleAreaID ~= nil then
    self.CurrentBattleAreaID = Param.BattleAreaID
  end
  if nil ~= Param.BattleFieldID then
    ctx.BattleFieldID = Param.BattleFieldID
  end
  if nil ~= Param.OverrideMonsterLevel then
    ctx.OverrideMonsterLevel = Param.OverrideMonsterLevel
  end
  if nil ~= Param.MonsterAttributeScaleID then
    ctx.MonsterAttributeScaleID = Param.MonsterAttributeScaleID
  end
  if nil ~= Param.MonsterAttributeRateMap then
    ctx.MonsterAttributeRateMap = Param.MonsterAttributeRateMap
  end
  if nil ~= Param.MonsterInBattleWave then
    ctx.MonsterInBattleWave = Param.MonsterInBattleWave
  end
  if nil ~= Param.BattleAssetLoadHandle then
    ctx.BattleAssetLoadHandle = Param.BattleAssetLoadHandle
  end
  if nil ~= Param.ContinuousFightCount then
    ctx.ContinuousFightCount = Param.ContinuousFightCount
  end
  return ctx
end

function s_BW_NPCEB_Manager:_ResolveBattleFieldID(OverrideFieldID, BattleAreaID)
  if OverrideFieldID and OverrideFieldID > 0 then
    return OverrideFieldID
  end
  local BattleAreaModule = self.ParentSubModule:GetOtherSubModule("BattleAreaSubModule")
  return BattleAreaModule and BattleAreaModule:GetBattleFieldID(BattleAreaID) or nil
end

function s_BW_NPCEB_Manager:GetCurrentBattleFieldID()
  return self:_ResolveBattleFieldID(self.OverrideContext and self.OverrideContext.BattleFieldID, self.CurrentBattleAreaID)
end

function s_BW_NPCEB_Manager:TriggerDependentEvents(completedEvent)
  if self.bAbortingEnterEvents or not self.EventQueue then
    return
  end
  local eventQueue = self.EventQueue
  for _, dependentEvent in ipairs(eventQueue) do
    if self.EventQueue ~= eventQueue then
      return
    end
    if dependentEvent.preEvent == completedEvent.eventID and dependentEvent.state == EEBEventState.None then
      if dependentEvent.preEventDelay and dependentEvent.preEventDelay > 0 then
        dependentEvent.state = EEBEventState.Preparing
        dependentEvent.timer:Reset()
        dependentEvent.timer:Bind(self, function()
          self:TriggerEvent(dependentEvent)
        end)
        dependentEvent.timer:Start(false, dependentEvent.preEventDelay)
      else
        self:TriggerEvent(dependentEvent)
      end
    end
  end
end

function s_BW_NPCEB_Manager:_DoInitEnterBattle(Param, EntryKind, ManualGate)
  Param = Param or {}
  _SP.Logger.LogWithGFrameNumber("[NPCEB] _DoInitEnterBattle | EntryKind=%s upstream Param={Area=%s Field=%s Level=%s ScaleID=%s HasRateMap=%s BattleUID=%s FightCount=%s} ManualGate={LockInput=%s HoldStart=%s}", tostring(EntryKind), tostring(Param.BattleAreaID), tostring(Param.BattleFieldID), tostring(Param.OverrideMonsterLevel), tostring(Param.MonsterAttributeScaleID), tostring(Param.MonsterAttributeRateMap ~= nil), tostring(Param.battleUniqueID), tostring(Param.ContinuousFightCount), tostring(ManualGate and ManualGate.bNeedLockInput), tostring(ManualGate and ManualGate.bHoldingStartBattle))
  self:Reset()
  self._battleUniqueID = Param.battleUniqueID and Param.battleUniqueID > 0 and Param.battleUniqueID or 0
  if "Manual" == EntryKind then
    if not ManualGate then
      _SP.Logger.LogWarn("[NPCEB] _DoInitEnterBattle, EntryKind=Manual but ManualGate is nil; ProcessEventsWithManualHolding will NOT run")
    end
    self.CurrentBattleAreaID = Param.BattleAreaID
    self.IgnoreBattleAreaCheck = true
  elseif "Normal" == EntryKind then
    if Param.BattleAreaID ~= nil then
      self.CurrentBattleAreaID = Param.BattleAreaID
    end
    if not self:_IsRoleStateAllowEnterBattle() then
      return false
    end
    if not self:BattleAreaCheck() then
      return false
    end
  else
    _SP.Logger.LogError("[NPCEB] _DoInitEnterBattle, unknown EntryKind: %s", tostring(EntryKind))
    return false
  end
  self:ApplyBattleOverrideContext(Param)
  local tableType = "Manual" == EntryKind and _SP.DataManager.DBConfig.TableType.C_EEBManualTable or _SP.DataManager.DBConfig.TableType.C_EEBNormalTable
  local EnterBattleEventsConfig = _SP.DataManager:GetTable(tableType)
  if not EnterBattleEventsConfig then
    _SP.Logger.LogCfgError(tableType, nil, nil, "[NPCEB] _DoInitEnterBattle, EnterBattleEventsConfig table missing for EntryKind=%s", tostring(EntryKind))
    return false
  end
  self:InitEventQueue(EnterBattleEventsConfig)
  if ManualGate then
    self:ProcessEventsWithManualHolding(self.EventQueue, ManualGate.bNeedLockInput, ManualGate.bHoldingStartBattle)
  end
  local bAccepted = self:_BeginEnterBattleEvents(false)
  return bAccepted, self:GetCurrentBattleFieldID()
end

function s_BW_NPCEB_Manager:_IsRoleStateAllowEnterBattle()
  return self.NativeBridgeSystem and self.NativeBridgeSystem:CanEnterBattle() or false
end

function s_BW_NPCEB_Manager:PreCheckCanEnterBattle(Param)
  Param = Param or {}
  if not self:_IsRoleStateAllowEnterBattle() then
    return false
  end
  local BattleFieldID = self:_ResolveBattleFieldID(Param.BattleFieldID, Param.BattleAreaID)
  if not BattleFieldID or not (BattleFieldID > 0) then
    return false
  end
  return true, BattleFieldID
end

function s_BW_NPCEB_Manager:ReleaseManualWaiting(key, StartBattleImmediately)
  if self.bPendingStartAfterExitFocus then
    self.PendingManualReleases = self.PendingManualReleases or {}
    self.PendingManualReleases[#self.PendingManualReleases + 1] = {key = key, StartBattleImmediately = StartBattleImmediately}
    _SP.Logger.LogWithGFrameNumber("[NPCEB] ReleaseManualWaiting queued during Ashley focus-exit defer, key: %s, StartBattleImmediately: %s", tostring(key), tostring(StartBattleImmediately))
    return
  end
  if "LockInput" == key then
    _SP.Logger.LogWithGFrameNumber("[NPCEB] ReleaseManualWaiting LockInput")
    self:ForceCompleteEvent("Holding_LockInput")
  elseif "StartBattle" == key then
    _SP.Logger.LogWithGFrameNumber("[NPCEB] ReleaseManualWaiting StartBattle, StartBattleImmediately: %s", tostring(StartBattleImmediately))
    if nil ~= StartBattleImmediately then
      self.OverrideContext.StartBattleImmediately = StartBattleImmediately
    end
    self:ForceCompleteEvent("Holding_StartBattle")
  else
    _SP.Logger.LogWarn("[NPCEB] ReleaseManualWaiting, invalid key: %s", tostring(key))
  end
end

function s_BW_NPCEB_Manager:StartBattleWithPatrol(BattleAreaID, BattleFieldID, BattleAssetLoadHandle, NPCMonsterIDs, BattleMonsterIDs, bIsExpose, BattleOverrideParam)
  self:Reset()
  self._battleUniqueID = BattleOverrideParam and BattleOverrideParam.battleUniqueID and BattleOverrideParam.battleUniqueID > 0 and BattleOverrideParam.battleUniqueID or 0
  local Param = {}
  if BattleOverrideParam then
    for k, v in pairs(BattleOverrideParam) do
      Param[k] = v
    end
  end
  Param.BattleAreaID = nil
  if not Param.BattleFieldID or not (Param.BattleFieldID > 0) then
    Param.BattleFieldID = BattleFieldID
  end
  if Param.OverrideMonsterLevel and Param.OverrideMonsterLevel <= 0 then
    Param.OverrideMonsterLevel = nil
  end
  self:ApplyBattleOverrideContext(Param)
  _SP.Logger.LogWithGFrameNumber("[NPCEB] StartBattleWithPatrol | upstream BattleAreaID=%s BattleFieldID=%s BattleAssetLoadHanle=%s NPCMonsterIDs=%d bIsExpose=%s ParamLevel=%s ParamScaleID=%s ParamHasRateMap=%s | applied Field=%s Level=%s ScaleID=%s HasRateMap=%s", tostring(BattleAreaID), tostring(BattleFieldID), tostring(BattleAssetLoadHandle), NPCMonsterIDs and #NPCMonsterIDs or 0, tostring(bIsExpose), tostring(BattleOverrideParam and BattleOverrideParam.OverrideMonsterLevel), tostring(BattleOverrideParam and BattleOverrideParam.MonsterAttributeScaleID), tostring(BattleOverrideParam and nil ~= BattleOverrideParam.MonsterAttributeRateMap), tostring(self.OverrideContext.BattleFieldID), tostring(self.OverrideContext.OverrideMonsterLevel), tostring(self.OverrideContext.MonsterAttributeScaleID), tostring(nil ~= self.OverrideContext.MonsterAttributeRateMap))
  self.NPCManager = _SP.ModuleManager:GetSubModule("NPCMonster"):GetSubModuleSystem("NPCMonsterManager")
  if not self.NPCManager then
    _SP.Logger.LogWarn("[NPCEB] StartBattleWithPatrol, NPCManager is nil")
    return false, 0
  end
  local RoleManager = self:GetSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    return false, 0
  end
  self.NPCInstanceID = NPCMonsterIDs[1]
  self.CurrentBattleAreaID = BattleAreaID
  if not self:BattleAreaCheck() then
    if self:GetOtherSubModule("Popup") then
      local ToastIDToShow = bIsExpose and 1500100836 or 1500100835
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(ToastIDToShow)
    end
    self:Reset()
    return false, 0
  end
  local EnterBattleEventsConfig, NPCEnterBattleType
  if bIsExpose then
    EnterBattleEventsConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EEBExposePatrolTable)
  else
    EnterBattleEventsConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EEBActiveLittleTable)
    if self.RoleManagerSubModule and self.RoleManagerSubModule:IsRidingState() then
      NPCEnterBattleType = _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.ActiveOnHorse
      _SP.Logger.LogWithGFrameNumber("[NPCEB] StartBattleWithPatrol, EnterBattleType: ActiveHorse")
      EnterBattleEventsConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EEBActiveHorseTable)
    end
  end
  self.CurrentEnterBattleType = NPCEnterBattleType
  self.NPCType = _SP.DataManager.DataEnumTypeConfig.NPCType.Monster
  self.NPCDataCache = {
    location = self.NPCManager:GetNPCLocation(self.NPCInstanceID),
    feetlocation = self.NPCManager:GetNPCFeetLocation(self.NPCInstanceID),
    rotation = self.NPCManager:GetNPCRotation(self.NPCInstanceID)
  }
  local EnterBattleContext = {}
  EnterBattleContext.BattleAssetLoadHandle = BattleAssetLoadHandle
  EnterBattleContext.PatrolNPCIDs = {}
  EnterBattleContext.BattleMonsterIDs = {}
  for i, v in ipairs(NPCMonsterIDs) do
    EnterBattleContext.PatrolNPCIDs[i] = v
    EnterBattleContext.BattleMonsterIDs[i] = BattleMonsterIDs[i]
  end
  if bIsExpose then
    local ExposerCharacterID = self.RoleManagerSubModule:GetCurrentCharacterID()
    local CharacterExposeConfig = self:GetSubModuleOtherSystem("ConfigReader"):GetCurrentCharacterEEBConfig()
    if not CharacterExposeConfig then
      _SP.Logger.LogError("[NPCEB] StartBattleWithPatrol, CharacterExposeConfig is nil with character_id: %d", ExposerCharacterID)
      return false, BattleFieldID
    end
    EnterBattleContext.AttackHitType = CharacterExposeConfig.AttackHitType
    EnterBattleContext.NPCHitGE = CharacterExposeConfig.NPCHitGE
    EnterBattleContext.PlayerAttackGE = CharacterExposeConfig.PlayerAttackGE
    EnterBattleContext.NPCBeAttackedTime = CharacterExposeConfig.NPCBeAttackedTime
  end
  self.EnterBattleContext = EnterBattleContext
  self:InitEventQueue(EnterBattleEventsConfig)
  if self.EnterBattleContext then
    self:ProcessEventsWithExposeContext(self.EventQueue, self.EnterBattleContext)
  end
  local bAccepted = self:_BeginEnterBattleEvents(bIsExpose)
  return bAccepted, BattleFieldID
end

function s_BW_NPCEB_Manager:InitEnterBattleConfig(EnterBattleConfigID, NPCType, NPCInstanceID, BattleOverrideParam)
  self:InitializeExposeEnterBattleConfig()
  self:Reset()
  self._battleUniqueID = BattleOverrideParam and BattleOverrideParam.battleUniqueID and BattleOverrideParam.battleUniqueID > 0 and BattleOverrideParam.battleUniqueID or 0
  _SP.Logger.LogWithGFrameNumber("[NPCEB] InitEnterBattleConfig, ConfigID: %d, NPCType: %d, NPCInstanceID: %d, BattleUID: %d", EnterBattleConfigID, NPCType, NPCInstanceID, self._battleUniqueID)
  local BattleFieldID = 0
  local NPCEnterBattleConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCEnterBattleConfigTable)
  if not NPCEnterBattleConfigTable then
    _SP.Logger.LogCfgError("C_NPCEnterBattleConfigTable", nil, nil, "[NPCEB] InitEnterBattleConfig, NPCEnterBattleConfigTable is nil. Check if the table is correctly loaded.")
    return false, 0
  end
  local EnterBattleConfig = NPCEnterBattleConfigTable[EnterBattleConfigID]
  if not EnterBattleConfig then
    _SP.Logger.LogWarn("[NPCEB] InitEnterBattleConfig, EnterBattleConfig is nil. Check if EnterBattleConfigID is valid: %s", tostring(EnterBattleConfigID))
    return false, 0
  end
  local RoleManager = self:GetSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    return false, 0
  end
  local NPCEnterBattleType = EnterBattleConfig.NPCEnterBattleType
  if not NPCEnterBattleType then
    _SP.Logger.LogWarn("[NPCEB] InitEnterBattleConfig, NPCEnterBattleType is nil. Check if EnterBattleConfig contains valid NPCEnterBattleType.")
    return false, 0
  end
  if NPCType == _SP.DataManager.DataEnumTypeConfig.NPCType.Monster then
    self.NPCManager = self.ParentSubModule.MainModule.SubModules.NPCMonster.SubSystems.NPCMonsterManager
  elseif NPCType == _SP.DataManager.DataEnumTypeConfig.NPCType.Flow then
    self.NPCManager = self.ParentSubModule.MainModule.SubModules.NPCFlow.SubSystems.NPCFlowManager
  end
  self.NPCInstanceID = NPCInstanceID
  if not self:BattleAreaCheck() then
    if self:GetOtherSubModule("Popup") then
      local ToastIDToShow = NPCType == _SP.DataManager.DataEnumTypeConfig.NPCType.Flow and 1500100836 or 1500100835
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(ToastIDToShow)
    end
    self:Reset()
    return false, 0
  end
  local BattleAreaModule = self.ParentSubModule:GetOtherSubModule("BattleAreaSubModule")
  if not BattleAreaModule then
    _SP.Logger.LogError("[NPCEB] InitEnterBattleConfig, BattleAreaModule is nil!")
    self:Reset()
    return false, 0
  end
  BattleFieldID = BattleAreaModule:GetBattleFieldID(self.CurrentBattleAreaID)
  if self.bForceBigPassive then
    NPCEnterBattleType = _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.PassiveBig
  end
  if self.bForceLittlePassive then
    NPCEnterBattleType = _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.PassiveLittle
  end
  if nil ~= EnterBattleConfig then
    local EnterBattleEventsConfig
    if NPCEnterBattleType == _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.PassiveBig then
      _SP.Logger.LogWithGFrameNumber("[NPCEB] InitEnterBattleConfig, EnterBattleType: PassiveBig")
      local ExposerCharacterID = self.RoleManagerSubModule:GetCurrentCharacterID()
      local CharacterExposeConfig = self:GetSubModuleOtherSystem("ConfigReader"):GetCurrentCharacterEEBConfig()
      if not CharacterExposeConfig or nil == CharacterExposeConfig.SpecialEnterBattlePlayerShowGE or 0 == CharacterExposeConfig.SpecialEnterBattlePlayerShowGE then
        _SP.Logger.LogFormat("[NPCEB] InitEnterBattleConfig, SpecialEnterBattlePlayerShowGE is nil with character_id: %d, will perform PassiveLittleEnterBattle", ExposerCharacterID)
        NPCEnterBattleType = _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.PassiveLittle
      end
    end
    self.ExitBattleType = EnterBattleConfig.NPCExitBattleType
    if NPCEnterBattleType == _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.PassiveLittle then
      _SP.Logger.LogWithGFrameNumber("[NPCEB] InitEnterBattleConfig, EnterBattleType: PassiveLittle")
      EnterBattleEventsConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EEBPassiveLittleTable)
      self.ExitBattleType = self.ExitBattleType or _SP.DataManager.DataEnumTypeConfig.NPCExitBattleType.Little
    elseif NPCEnterBattleType == _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.PassiveBig then
      _SP.Logger.LogWithGFrameNumber("[NPCEB] InitEnterBattleConfig, EnterBattleType: PassiveBig")
      EnterBattleEventsConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EEBSpecialEnterBattleTable)
      self.ExitBattleType = self.ExitBattleType or _SP.DataManager.DataEnumTypeConfig.NPCExitBattleType.Big
    elseif NPCEnterBattleType == _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.ActiveLittle then
      _SP.Logger.LogWithGFrameNumber("[NPCEB] InitEnterBattleConfig, EnterBattleType: ActiveLittle")
      EnterBattleEventsConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EEBActiveLittleTable)
      if self.RoleManagerSubModule and self.RoleManagerSubModule:IsRidingState() then
        NPCEnterBattleType = _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.ActiveOnHorse
        _SP.Logger.LogWithGFrameNumber("[NPCEB] InitEnterBattleConfig, EnterBattleType: ActiveHorse")
        EnterBattleEventsConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EEBActiveHorseTable)
      end
    end
    self.CurrentEnterBattleType = NPCEnterBattleType
    self.OverrideContext.BattleFieldID = EnterBattleConfig.OverrideBattleLevelID
    if self.OverrideContext.BattleFieldID and self.OverrideContext.BattleFieldID > 0 then
      BattleFieldID = self.OverrideContext.BattleFieldID
    end
    self.BattleMonsterID = EnterBattleConfig.BattleMonsterID
    self.EnterBattleConfigID = EnterBattleConfigID
    local ExposeReaction = EnterBattleConfig.NPCExposeReactionType
    local NPCExposeReactionEnum = _SP.DataManager.DataEnumTypeConfig.NPCExposeReactionType
    local NPCExposeSubReactionEnum = _SP.DataManager.DataEnumTypeConfig.NPCExposeSubReactionType
    if not ExposeReaction or 0 == ExposeReaction then
      ExposeReaction = NPCExposeReactionEnum.None
    end
    self.CurrentExposeReaction = ExposeReaction
    self.CurrentExposeSubReaction = NPCExposeSubReactionEnum.Default
    if self.CurrentExposeReaction == NPCExposeReactionEnum.Henshin then
      local monsterEEBConfig = self:GetSubModuleOtherSystem("ConfigReader"):GetMonsterEEBConfig(self.BattleMonsterID)
      if self.CurrentEnterBattleType == _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.PassiveBig then
        self.CurrentExposeSubReaction = monsterEEBConfig.SpecialNPCExposeSubReactionType
      else
        self.CurrentExposeSubReaction = monsterEEBConfig.NPCExposeSubReactionType
      end
    end
    _SP.Logger.LogWithGFrameNumber("[NPCEB][Reaction] ConfigID:%d, ReactionType:%d (%s)", EnterBattleConfigID, ExposeReaction, ExposeReaction == NPCExposeReactionEnum.Henshin and "Henshin" or ExposeReaction == NPCExposeReactionEnum.Escape and "Escape" or ExposeReaction == NPCExposeReactionEnum.Taunt and "Taunt" or "Unknown")
    if EnterBattleEventsConfig then
      self.NPCType = NPCType
      self.NPCInstanceID = NPCInstanceID
      self.NPCDataCache = nil
      if NPCType == _SP.DataManager.DataEnumTypeConfig.NPCType.Monster then
        self.NPCManager = self.ParentSubModule.MainModule.SubModules.NPCMonster.SubSystems.NPCMonsterManager
        self.NPCDataCache = {
          location = self.NPCManager:GetNPCLocation(NPCInstanceID),
          feetlocation = self.NPCManager:GetNPCFeetLocation(NPCInstanceID),
          rotation = self.NPCManager:GetNPCRotation(NPCInstanceID)
        }
      elseif NPCType == _SP.DataManager.DataEnumTypeConfig.NPCType.Flow then
        self.NPCManager = self.ParentSubModule.MainModule.SubModules.NPCFlow.SubSystems.NPCFlowManager
        local ExposerCharacterID = self.RoleManagerSubModule:GetCurrentCharacterID()
        local CharacterExposeConfig = self:GetSubModuleOtherSystem("ConfigReader"):GetCurrentCharacterEEBConfig()
        if not CharacterExposeConfig then
          _SP.Logger.LogError("[NPCEB] InitEnterBattleConfig, CharacterExposeConfig is nil with character_id: %d", ExposerCharacterID)
          return false, BattleFieldID
        end
        local FNPCExposedParams = self.NativeBridgeSystem:RequestExposeEnterBattleParam(CharacterExposeConfig.AttackHitType, NPCInstanceID, self.CurrentExposeReaction, self.CurrentExposeSubReaction)
        self.EnterBattleContext = self:GenerateEnterBattleContext(FNPCExposedParams, ExposerCharacterID, NPCInstanceID, EnterBattleConfig.BattleMonsterID)
      end
      if not self.NPCManager then
        _SP.Logger.LogWarn("[NPCEB] InitEnterBattleConfig, NPCManager is nil")
        return false, BattleFieldID
      end
      if self.EnterBattleContext and self.CurrentEnterBattleType == _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.PassiveBig then
        local npcLoc = self.NPCManager:GetNPCLocation(NPCInstanceID)
        local pX, pY, pZ = self.RoleManagerSubModule:GetCharacterLocation()
        _SP.Logger.LogFormat("[NPCEB][PositionSelector] BEFORE: Monster=(%.1f, %.1f, %.1f), Player=(%.1f, %.1f, %.1f)", npcLoc.x, npcLoc.y, npcLoc.z, pX, pY, pZ)
        local posConfig = self:GetSubModuleOtherSystem("ConfigReader"):GetExposePositionConfig(self.BattleMonsterID)
        local BattleAreaModule = self.ParentSubModule:GetOtherSubModule("BattleAreaSubModule")
        local result = PositionSelector:FindExposeEntryPosition({
          x = npcLoc.x,
          y = npcLoc.y,
          z = npcLoc.z
        }, {
          x = pX,
          y = pY,
          z = pZ
        }, posConfig, {
          battleAreaModule = BattleAreaModule,
          currentBattleAreaID = self.CurrentBattleAreaID
        }, self.bDebugVisualize)
        self.EnterBattleContext.TargetCharacterPosition = result.characterPosition
        self.EnterBattleContext.TargetBasePoint = result.basePoint
        self.EnterBattleContext.bPositioningValid = result.valid
        self.EnterBattleContext.MonsterLocation = {
          x = npcLoc.x,
          y = npcLoc.y,
          z = npcLoc.z
        }
      end
      self:InitEventQueue(EnterBattleEventsConfig)
      if self.EnterBattleContext then
        self:ProcessEventsWithExposeContext(self.EventQueue, self.EnterBattleContext)
      end
      local bAccepted = self:_BeginEnterBattleEvents(NPCType == _SP.DataManager.DataEnumTypeConfig.NPCType.Flow)
      return bAccepted, BattleFieldID
    end
  end
  return false, BattleFieldID
end

function s_BW_NPCEB_Manager:InitEventQueue(EnterBattleEventsConfig, bExitEventQueue, bNativeExitAccepted, exitPriority, bFreshEvents)
  self.EventQueue = {}
  self.bIsExitEventQueue = true == bExitEventQueue
  self.bNativeExitAccepted = true == bExitEventQueue and true == bNativeExitAccepted
  if true == bExitEventQueue then
  end
  self.ExitEventQueuePriority = exitPriority or 1 or nil
  for i, eventConfig in pairs(EnterBattleEventsConfig) do
    local event = bFreshEvents and EEBEvent:New(eventConfig) or EventPool:GetEvent(eventConfig)
    event.eventID = i
    _SP.Logger.LogWithGFrameNumber("[NPCEB] InitEventQueue, eventID: %d, eventName: %s", event.eventID, event.eventName)
    self.EventQueue[#self.EventQueue + 1] = event
  end
  table.sort(self.EventQueue, function(a, b)
    return a.eventID < b.eventID
  end)
end

function s_BW_NPCEB_Manager:BattleAreaCheck()
  local BattleAreaModule = self.ParentSubModule:GetOtherSubModule("BattleAreaSubModule")
  if not BattleAreaModule then
    _SP.Logger.LogError("[NPCEB] BattleAreaCheck, BattleAreaModule is nil!")
    return false
  end
  local BattleAreaSystem = self:GetSystem(UE.USPGameBattleAreaSystem.StaticClass())
  if not BattleAreaSystem then
    _SP.Logger.LogFormat("[NPCEB] BattleAreaCheck, BattleAreaSystem is nil!")
    return false
  end
  if not self.CurrentBattleAreaID or self.CurrentBattleAreaID <= 0 then
    local location
    if self.NPCInstanceID and self.NPCInstanceID > 0 then
      location, _, _ = self:GetNPCLocAndRot(self.NPCInstanceID)
    else
      location = self:GetDangerLocation()
    end
    if location then
      self.CurrentBattleAreaID = BattleAreaSystem:FindBattleAreaForEnterBattle(location)
    end
  end
  if not self.CurrentBattleAreaID or self.CurrentBattleAreaID <= 0 then
    _SP.Logger.LogFormat("[NPCEB] BattleAreaCheck, CurrentBattleAreaID is invalid! CurrentBattleAreaID: %s", tostring(self.CurrentBattleAreaID))
    return false
  end
  BattleAreaModule:CheckBattleAreaIsReady(self.CurrentBattleAreaID)
  local X, Y, Z = self.RoleManagerSubModule:GetCharacterLocation()
  local PlayerLocation = UE.FVector(X, Y, Z)
  return BattleAreaSystem:CheckBattleAreaForEnterBattle(self.CurrentBattleAreaID, PlayerLocation, self:GetCurrentBattleFieldID() or 0, true)
end

function s_BW_NPCEB_Manager:PreloadRelevantGE()
  if self.EnterBattleContext and self.EnterBattleContext.SpecialEnterBattleMonsterCameraGE then
    self.LoadedGEHandles = self.NativeBridgeSystem:PreloadGameEffects({
      self.EnterBattleContext.SpecialEnterBattleMonsterCameraGE
    })
  end
end

function s_BW_NPCEB_Manager:UnloadRelevantGE()
  if self.LoadedGEHandles then
    self.NativeBridgeSystem:UnloadGameEffects(self.LoadedGEHandles)
    self.LoadedGEHandles = {}
  end
end

function s_BW_NPCEB_Manager:_GetCurControlCharacterMoveState()
  if not self.CharacterInfoFacade then
    self.CharacterInfoFacade = self:GetSystem(UE.USPCharacterInfoFacade.StaticClass())
  end
  if self.CharacterInfoFacade and self.CharacterInfoFacade.GetCurControlCharacterMoveState then
    return self.CharacterInfoFacade:GetCurControlCharacterMoveState()
  end
  return nil
end

function s_BW_NPCEB_Manager:_SetAshleyEnterBattleFocusBlocked(bBlocked, reason)
  local focusSubModule = self:GetOtherSubModule("FocusSubModule")
  if focusSubModule and type(focusSubModule.SetEnterBattleFocusBlocked) == "function" then
    focusSubModule:SetEnterBattleFocusBlocked(bBlocked, reason)
  end
end

function s_BW_NPCEB_Manager:_ClearPendingAshleyFocusExitState(bReleaseFocusBlock, reason)
  self.bPendingStartAfterExitFocus = false
  self.PendingStartFocusExitFrame = nil
  self.PendingStartFocusExitElapsed = 0
  self.PendingManualReleases = nil
  if bReleaseFocusBlock then
    self:_SetAshleyEnterBattleFocusBlocked(false, reason)
  end
end

function s_BW_NPCEB_Manager:_BeginEnterBattleEvents(bExposeBattle)
  local eventQueue = self.EventQueue
  local curCharacterID = self.RoleManagerSubModule and self.RoleManagerSubModule:GetCurrentCharacterID() or nil
  local bAshleyFocusExit = false
  local bExitedFocusParent = false
  local curWorldState = _SP.WorldStateSystem and _SP.WorldStateSystem:GetCurrentWorldState() or nil
  local curMoveState
  if curCharacterID == ASHLEY_CHARACTER_ID then
    local focusSubModule = self:GetOtherSubModule("FocusSubModule")
    if focusSubModule and type(focusSubModule.ForceExitFocusImmediately) == "function" then
      bExitedFocusParent = focusSubModule:ForceExitFocusImmediately("NPCEB_AshleyEnterBattle") == true
    end
    curMoveState = self:_GetCurControlCharacterMoveState()
    if bExitedFocusParent or curWorldState == UE.EWorldState.EWS_Focus or curMoveState == UE.ESPMoveState.Strafe then
      bAshleyFocusExit = true
    end
    if self.EventQueue ~= eventQueue or self.bAbortingEnterEvents then
      return false
    end
  end
  if bAshleyFocusExit then
    self:_SetAshleyEnterBattleFocusBlocked(true, "NPCEB_WaitAshleyFocusExit")
    self.bPendingStartAfterExitFocus = true
    self.PendingStartFocusExitFrame = UE.USPGameLuaFunctionLibrary.FrameNumber()
    self.PendingStartFocusExitElapsed = 0
    self.PendingManualReleases = nil
    local bPrepared = self:OnEnterBattleEventsStart(bExposeBattle, true)
    if self.EventQueue ~= eventQueue or not self.bPendingStartAfterExitFocus then
      return false
    end
    if not bPrepared or self.bAbortingEnterEvents then
      if self.NPCFlowManager then
        self.NPCFlowManager:SetEnteringBattle(false)
      end
      self:CancelEnterBattleEvents()
      return false
    end
    if not self:_TryResumeAshleyEnterBattle(0) then
      _SP.Logger.LogWithGFrameNumber("[NPCEB] Defer enter-battle start until Ashley Strafe/Focus exits | CharID=%s bExpose=%s ExitedFocusParent=%s WorldState=%s MoveState=%s DeferFrame=%s MaxWait=%.2fs", tostring(curCharacterID), tostring(bExposeBattle), tostring(bExitedFocusParent), tostring(curWorldState), tostring(curMoveState), tostring(self.PendingStartFocusExitFrame), ASHLEY_FOCUS_EXIT_MAX_WAIT_SECONDS)
    end
    return true
  end
  self:OnEnterBattleEventsStart(bExposeBattle, false)
  self:StartEvents()
  return true
end

function s_BW_NPCEB_Manager:OnEnterBattleEventsStart(bExposeBattle, bDeferWorldStatePreStart)
  if bExposeBattle then
    local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
    if nil ~= BattleFieldModule then
      local BattleFieldSystem = BattleFieldModule:GetSubModuleSystem("BattleFieldSystem")
      if nil ~= BattleFieldSystem then
        local BattleFieldID = self:GetCurrentBattleFieldID()
        BattleFieldSystem:PlayBattleAudio(BattleFieldID)
        BattleFieldSystem:PlayBattlePreAudio(BattleFieldID)
      end
    end
  end
  if nil ~= self.EnterBattleContext and nil ~= self.EnterBattleContext.BattleAssetLoadHandle then
    UE.USPBattleFieldSystem.SetPendingBattleFieldAssetLoadHandle_CPP(_SP.GetWorld(), self.EnterBattleContext.BattleAssetLoadHandle)
  end
  self:OnBeforeStartEvents()
  self.bPendingPlayerOperable = true
  self.bCommitArmed = false
  self.bBattleStartCommitted = false
  if not bDeferWorldStatePreStart then
    _SP.WorldStateSystem:OnBattlePreStart()
  end
  local BattleFieldSubModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if BattleFieldSubModule then
    local MonsterIDsToLoad
    if self.EnterBattleContext and self.EnterBattleContext.BattleMonsterIDs then
      MonsterIDsToLoad = self.EnterBattleContext.BattleMonsterIDs
    elseif self.BattleMonsterID then
      MonsterIDsToLoad = self.BattleMonsterID
    end
    if nil ~= MonsterIDsToLoad then
      BattleFieldSubModule:PreSpawnMonsterToPool(MonsterIDsToLoad)
    end
  end
  self:NotifyNPCFlowManagerStartBattle()
  if self.CurrentEnterBattleType == _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.PassiveLittle or self.CurrentEnterBattleType == _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.PassiveBig then
    local OldNPCID = self.EnterBattleContext.ExposedNPCID
    self.NPCDataCache = {
      location = self.NPCManager:GetNPCLocation(OldNPCID),
      feetlocation = self.NPCManager:GetNPCFeetLocation(OldNPCID),
      rotation = self.NPCManager:GetNPCRotation(OldNPCID)
    }
    if self.NPCFlowManager then
      local _loc = self.NPCDataCache.location
      local _rot = self.NPCDataCache.rotation
      _SP.Logger.LogFormat("[NPCEB] SetupExposedNPCForBattle [Call] OldNPCID=%s, Location=(X=%.2f, Y=%.2f, Z=%.2f), Rotation=(P=%.2f, Y=%.2f, R=%.2f), NPCPreHitAnimState=%s", tostring(OldNPCID), _loc and _loc.X or 0, _loc and _loc.Y or 0, _loc and _loc.Z or 0, _rot and _rot.Pitch or 0, _rot and _rot.Yaw or 0, _rot and _rot.Roll or 0, tostring(self.EnterBattleContext.NPCPreHitAnimState))
      self.EnterBattleContext.ExposedNPCID, self.EnterBattleContext.BattleAssetLoadHandle = self.NPCFlowManager:SetupExposedNPCForBattle(OldNPCID, self.NPCDataCache.location, self.NPCDataCache.rotation, self.EnterBattleContext.NPCPreHitAnimState)
      _SP.Logger.LogFormat("[NPCEB] SetupExposedNPCForBattle [Return] OldNPCID=%s -> NewExposedNPCID=%s", tostring(OldNPCID), tostring(self.EnterBattleContext.ExposedNPCID))
      if 0 == self.EnterBattleContext.ExposedNPCID then
        _SP.Logger.LogError("[NPCEB] OnEnterBattleEventsStart, SetupExposedNPCForBattle failed")
        return false
      end
    else
      _SP.Logger.LogError("[NPCEB] OnEnterBattleEventsStart, NPCFlowManager is nil")
      return false
    end
  end
  self.CurrentBattleInfo.bIsInBattle = true
  self.CurrentBattleInfo.bIsEnteringBattle = true
  return true
end

function s_BW_NPCEB_Manager:OnLeaveBattleEventsStart()
  self:OnBeforeStartEvents()
  self.CurrentBattleInfo.bIsLeavingBattle = true
  self.bPendingPlayerOperable = false
  self.bCommitArmed = false
  self.bBattleStartCommitted = false
  self:_ClearPendingAshleyFocusExitState(true, "NPCEB_LeaveBattleEventsStart")
  local TODModule = self:GetOtherSubModule("TODModule")
  if TODModule then
    local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
    local TODSystem = GameSystemManager and GameSystemManager:GetGameSystem(UE.USPTODSystem.StaticClass())
    local TODConfig = TODSystem and TODSystem.TODConfig
    if nil ~= TODConfig then
      TODModule:SetBattleTOD(false, TODConfig.BattleTODBlendTime)
    else
      _SP.Logger.LogWarn("[NPCEB] OnLeaveBattleEventsStart, unable to restore TOD: GameSystemManager, TODSystem or TODConfig is nil")
    end
  end
end

function s_BW_NPCEB_Manager:OnBeforeStartEvents()
  self:PreloadRelevantGE()
  local TimeDilationModule = self:GetOtherSubModule("TimeDilation")
  if TimeDilationModule then
    TimeDilationModule:GetSubModuleSystem("TimeDilationDriveSystem"):DriveTimeDilation(_SP.DataManager.DataEnumTypeConfig.TimeDilationDriveType.ExposeShow)
  end
end

function s_BW_NPCEB_Manager:OnExitBattleRoleCompleted()
  _SP.Logger.LogWithGFrameNumber("[NPCEB] OnExitBattleRoleCompleted -> OnLeaveBattleFinishDelegate:Broadcast")
  self.OnLeaveBattleFinishDelegate:Broadcast()
end

function s_BW_NPCEB_Manager:OnAllEventsCompleted()
  if self.CurrentBattleInfo.bIsLeavingBattle then
    if self.CurrentBattleInfo.ClusterID and self.CurrentBattleInfo.ClusterType and self.CurrentBattleInfo.bNeedNotifyNPCMonsterBattleResult then
      local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
      if NPCMonsterModule then
        local NPCMonsterSystem = NPCMonsterModule:GetSubModuleSystem("NPCMonsterManager")
        if NPCMonsterSystem then
          _SP.Logger.LogWithGFrameNumber("[NPCEB] OnAllEventsCompleted, NotifyBattleSuccess, ClusterID: %s, ClusterType: %s", tostring(self.CurrentBattleInfo.ClusterID), tostring(self.CurrentBattleInfo.ClusterType))
          NPCMonsterSystem:NotifyBattleSuccess(self.CurrentBattleInfo.ClusterID, self.CurrentBattleInfo.ClusterType)
        end
      end
    end
    if self.EnterBattleContext.ExposedNPCID and self.NPCFlowManager then
      self.NPCFlowManager:ExposedBattleFinishOld(self.CurrentBattleInfo.bNeedNotifyNPCFlowBattleResult == true)
    end
    self.bPendingPlayerOperable = false
    self.bCommitArmed = false
    self.bBattleStartCommitted = false
    self:_ClearPendingAshleyFocusExitState(true, "NPCEB_LeaveBattleAllCompleted")
    _SP.MusicManager:Release("Battle", nil, "LeaveBattleCompleted")
    self.CurrentBattleInfo:Reset()
  end
  local TimeDilationModule = self:GetOtherSubModule("TimeDilation")
  if TimeDilationModule then
    TimeDilationModule:GetSubModuleSystem("TimeDilationDriveSystem"):CancelTimeDilation(_SP.DataManager.DataEnumTypeConfig.TimeDilationDriveType.ExposeShow)
  end
  if self.CurrentEnterBattleType == _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.PassiveLittle or self.CurrentEnterBattleType == _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.PassiveBig then
  end
  self:UnloadRelevantGE()
end

function s_BW_NPCEB_Manager:StartEvents()
  _SP.Logger.LogWithGFrameNumber("[NPCEB] StartEvents")
  self.LogicTime = 0
  self.StartTime = os.clock()
  local eventQueue = self.EventQueue
  for _, event in ipairs(eventQueue) do
    if self.EventQueue ~= eventQueue then
      break
    end
    if event.preEvent == nil or 0 == event.preEvent then
      if event.preEventDelay and event.preEventDelay > 0 then
        event.state = EEBEventState.Preparing
        event.timer:Reset()
        event.timer:Bind(self, function()
          self:TriggerEvent(event)
        end)
        event.timer:Start(false, event.preEventDelay)
      else
        self:TriggerEvent(event)
      end
    end
  end
end

function s_BW_NPCEB_Manager:TriggerEvent(event)
  if self.bAbortingEnterEvents then
    return
  end
  local eventQueue = self.EventQueue
  local currentTime = os.clock() - self.StartTime
  _SP.Logger.LogWithGFrameNumber("[NPCEB] TriggerEvent, eventID: %d, name: %s, param: %s, logicTime: %.2f, realTime: %.2f", event.eventID, event.eventName, tostring(event.eventParam), self.LogicTime, currentTime)
  event.state = EEBEventState.Running
  local StartFunctionName = string.format("%s_Start", event.eventName)
  if nil ~= self[StartFunctionName] then
    _SP.Logger.LogWithGFrameNumber("[NPCEB] %s", event.profilerName_Start)
    self[StartFunctionName](self, event.eventParam, event)
  end
  if self.EventQueue ~= eventQueue then
    return
  end
  if not event.duration or not (event.duration > 0) then
    self:OnEventCompleted(event)
    if self.EventQueue == eventQueue then
      self:TriggerDependentEvents(event)
    end
  else
    event.state = EEBEventState.Running
    event.timer:Reset()
    event.timer:Bind(self, function()
      self:OnEventCompleted(event)
    end)
    event.timer:Start(false, event.duration)
  end
end

function s_BW_NPCEB_Manager:OnEventCompleted(event)
  local completionTime = os.clock() - self.StartTime
  _SP.Logger.LogWithGFrameNumber("[NPCEB] EventCompleted, name: %s, logicTime: %.2f, realTime: %.2f", event.eventName, self.LogicTime, completionTime)
  event.state = EEBEventState.Completed
  local EndFunctionName = string.format("%s_End", event.eventName)
  if nil ~= self[EndFunctionName] then
    _SP.Logger.LogWithGFrameNumber("[NPCEB] %s", event.profilerName_End)
    self[EndFunctionName](self, event.eventParam)
  end
end

function s_BW_NPCEB_Manager:GenerateEnterBattleContext(FNPCExposedParams, ExposerCharacterID, ExposedNPCID, ExposedMonsterID)
  local EnterBattleContext = {
    ExposedNPCID = ExposedNPCID,
    bFrontHit = FNPCExposedParams.bFrontHit,
    HitRotation = _SP.TypeConversion.toLuaRotator(FNPCExposedParams.HitTransform.Rotation:ToRotator()),
    NPCHitAnimState = FNPCExposedParams.NPCHitAnimState,
    NPCHitAnimDuration = FNPCExposedParams.NPCHitAnimDuration,
    NPCHenshinAnimState = FNPCExposedParams.NPCHenshinAnimState,
    NPCHenshinAnimDuration = FNPCExposedParams.NPCHenshinAnimDuration,
    NPCPreHitAnimState = FNPCExposedParams.NPCPreHitAnimState,
    NPCFadeOutDelayTime = FNPCExposedParams.NPCFadeOutDelayTime,
    NPCExposeReactionType = self.CurrentExposeReaction or _SP.DataManager.DataEnumTypeConfig.NPCExposeReactionType.None
  }
  local CharacterExposeConfig = self:GetSubModuleOtherSystem("ConfigReader"):GetCurrentCharacterEEBConfig()
  if not CharacterExposeConfig then
    _SP.Logger.LogError("[NPCEB] GenerateEnterBattleContext, CharacterExposeConfig is nil with character_id: %d", ExposerCharacterID)
    return
  end
  EnterBattleContext.AttackHitType = CharacterExposeConfig.AttackHitType
  EnterBattleContext.PlayerAttackGE = self.CurrentEnterBattleType == _SP.DataManager.DataEnumTypeConfig.NPCEnterBattleType.PassiveBig and CharacterExposeConfig.SpecialPlayerAttackGE and CharacterExposeConfig.SpecialPlayerAttackGE or CharacterExposeConfig.PlayerAttackGE
  EnterBattleContext.NPCHitGE = CharacterExposeConfig.NPCHitGE
  EnterBattleContext.NPCBeAttackedTime = CharacterExposeConfig.NPCBeAttackedTime
  EnterBattleContext.SpecialEnterBattlePlayerShowTime = CharacterExposeConfig.SpecialEnterBattlePlayerShowTime
  EnterBattleContext.CameraShowTimeOffset = CharacterExposeConfig.CameraShowTimeOffset
  EnterBattleContext.SpecialEBShowExposedMonsterTime = CharacterExposeConfig.SpecialEBShowExposedMonsterTime
  local MonsterExposeConfig = self:GetSubModuleOtherSystem("ConfigReader"):GetMonsterEEBConfig(ExposedMonsterID)
  if not MonsterExposeConfig then
    _SP.Logger.LogWarn("[NPCEB] GenerateEnterBattleContext, MonsterExposeConfig is nil with monster_id: %d", ExposedMonsterID)
    return
  end
  EnterBattleContext.SpecialEnterBattleMonsterCameraGE = MonsterExposeConfig.SpecialEnterBattleMonsterCameraGE
  EnterBattleContext.SpecialEnterBattleMonsterAnimTime = MonsterExposeConfig.SpecialEnterBattleMonsterAnimTime
  EnterBattleContext.MonsterSpawnToDrawWeaponTime = MonsterExposeConfig.MonsterSpawnToDrawWeaponTime
  EnterBattleContext.BattleAssetLoadHandle = nil
  return EnterBattleContext
end

function s_BW_NPCEB_Manager:ProcessEventsWithExposeContext(EventQueue, EnterBattleContext)
  local reactionType = EnterBattleContext.NPCExposeReactionType or _SP.DataManager.DataEnumTypeConfig.NPCExposeReactionType.None
  for _, event in pairs(EventQueue) do
    if event.eventName == "PlayerAttackGE" then
      event.eventParam.PlayerAttackGE = EnterBattleContext.PlayerAttackGE
    elseif event.eventName == "NPCHitShow" then
      event.eventParam.ExposedNPCID = EnterBattleContext.ExposedNPCID
      event.eventParam.HitRotation = EnterBattleContext.HitRotation
      event.eventParam.NPCHitAnimState = EnterBattleContext.NPCHitAnimState
      event.eventParam.NPCHenshinAnimState = EnterBattleContext.NPCHenshinAnimState
      event.eventParam.NPCFadeOutDelayTime = EnterBattleContext.NPCFadeOutDelayTime
      event.preEventDelay = EnterBattleContext.NPCBeAttackedTime
      event.duration = EnterBattleContext.NPCHitAnimDuration
    elseif event.eventName == "PatrolHitShow" then
      event.eventParam.HitNPCID = EnterBattleContext.PatrolNPCIDs[1]
      event.preEventDelay = EnterBattleContext.NPCBeAttackedTime
    elseif event.eventName == "NPCExposedShow" then
      event.eventParam.NPCHenshinAnimState = EnterBattleContext.NPCHenshinAnimState
      event.duration = EnterBattleContext.NPCHenshinAnimDuration
      _SP.Logger.LogWithGFrameNumber("[NPCEB][Reaction] NPCExposedShow duration:%.2f, reactionType:%d", event.duration or 0, reactionType)
    elseif event.eventName == "MonsterCameraShow" then
      event.duration = EnterBattleContext.SpecialEnterBattleMonsterAnimTime
    elseif event.eventName == "PlayerTakeOutWeaponShow" then
      if EnterBattleContext.SpecialEnterBattlePlayerShowTime ~= nil then
        event.duration = EnterBattleContext.SpecialEnterBattlePlayerShowTime
      end
    elseif event.eventName == "TransitionCamera" then
      event.preEventDelay = EnterBattleContext.CameraShowTimeOffset
    elseif event.eventName == "NPCCameraShow" then
    elseif event.eventName == "HideFirstMonster" then
      if nil ~= EnterBattleContext.SpecialEBShowExposedMonsterTime then
        event.duration = EnterBattleContext.SpecialEBShowExposedMonsterTime
      end
    elseif event.eventName == "SpecialDrawWeaponShow" then
      event.preEventDelay = EnterBattleContext.MonsterSpawnToDrawWeaponTime
      _SP.Logger.LogWithGFrameNumber("[NPCEB] SpecialDrawWeaponShow preEventDelay:%.2f", event.preEventDelay or 0)
    elseif event.eventName == "MonsterFacingCorrection" then
      if EnterBattleContext.bPositioningValid then
        event.eventParam.TargetFacingPoint = EnterBattleContext.TargetBasePoint
      else
        event.duration = 0
      end
    elseif event.eventName == "PlayerTeleport" then
      if EnterBattleContext.bPositioningValid then
        event.eventParam.TargetPosition = EnterBattleContext.TargetCharacterPosition
        event.eventParam.FacingTarget = EnterBattleContext.MonsterLocation
      else
        event.duration = 0
      end
    end
  end
end

function s_BW_NPCEB_Manager:ProcessEventsWithManualHolding(EventQueue, bHoldingLockInput, bHoldingStartBattle)
  for _, event in pairs(EventQueue) do
    if bHoldingStartBattle and event.eventName == "Holding_StartBattle" then
      event.duration = 99999
    elseif bHoldingLockInput and event.eventName == "Holding_LockInput" then
      event.duration = 99999
    end
  end
end

function s_BW_NPCEB_Manager:PlayerAttackGE_Start(eventParams, event)
  if not self.NativeBridgeSystem then
    _SP.Logger.LogWarn("[NPCEB] PlayerAttackGE_Start, NativeBridgeSystem is nil")
    return
  end
  local warpLocation = PositionSelector:GetWarpLocation(self.NPCDataCache)
  if not warpLocation then
    _SP.Logger.LogWarn("[NPCEB] PlayerAttackGE_Start, no warp location, won't warp player")
  end
  local GEDuration = self.NativeBridgeSystem:ExposeEnterBattle(self.EnterBattleContext.PlayerAttackGE, warpLocation)
  event.duration = GEDuration
end

function s_BW_NPCEB_Manager:SpecialAttackGE_Start(eventParams, event)
  if not self.NativeBridgeSystem then
    _SP.Logger.LogWarn("[NPCEB] SpecialAttackGE_Start, NativeBridgeSystem is nil")
    return
  end
  if self.CharacterInfoFacade ~= nil then
    local bSuccess, CharacterTransform = self.CharacterInfoFacade:GetCurrentCharacterTransform()
    if bSuccess then
      self.EnterBattleContext.PlayerInitTransform = CharacterTransform
    else
      _SP.Logger.LogWarn("[NPCEB] SpecialAttackGE_Start, GetCurrentCharacterTransform failed")
    end
  end
  local warpLocation = PositionSelector:GetWarpLocation(self.NPCDataCache)
  if not warpLocation then
    _SP.Logger.LogWarn("[NPCEB] SpecialAttackGE_Start, no warp location, won't warp player")
  end
  local GEDuration = self.NativeBridgeSystem:SpecialExposeEnterBattle(self.EnterBattleContext.PlayerAttackGE, warpLocation)
  event.duration = GEDuration
end

function s_BW_NPCEB_Manager:PlayerEnterBattleGE_Start(eventParams)
  if not self.NativeBridgeSystem then
    _SP.Logger.LogWarn("[NPCEB] PlayerEnterBattleGE_Start, NativeBridgeSystem is nil")
    return
  end
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  local IsStageBattleField = false
  if not BattleFieldModule then
    _SP.Logger.LogError("[NPCEB] PlayerEnterBattleGE_Start, BattleFieldModule is nil, won't start battle area")
  else
    IsStageBattleField = BattleFieldModule:IsStageBattleField(self.OverrideContext.BattleFieldID)
  end
  if self.RoleManagerSubModule and self.RoleManagerSubModule:IsRidingState() then
    self.NativeBridgeSystem:EnterBattleOnHorse()
  elseif BattleFieldModule and self.RoleManagerSubModule and IsStageBattleField then
    self.NativeBridgeSystem:ForceEnterBattle()
  else
    self.NativeBridgeSystem:NormalEnterBattle()
  end
end

function s_BW_NPCEB_Manager:PlayerTakeOutWeaponShow_Start()
  if not self.NativeBridgeSystem then
    _SP.Logger.LogWarn("[NPCEB] PlayerTakeOutWeaponShow_Start, NativeBridgeSystem is nil")
    return
  end
  self.NativeBridgeSystem:SpecialEnterBattle()
end

function s_BW_NPCEB_Manager:SpecialDrawWeaponShow_Start(eventParams, event)
  if not self.NativeBridgeSystem then
    _SP.Logger.LogWarn("[NPCEB] SpecialDrawWeaponShow_Start, NativeBridgeSystem is nil")
    return
  end
  self.bCameraShowHidCharacter = self:_RestoreHiddenCharacter(self.bCameraShowHidCharacter, "SpecialDrawWeaponShow_Start(Close MonsterCameraShow_Start)")
  self.NativeBridgeSystem:SpecialEnterBattle()
end

function s_BW_NPCEB_Manager:PlayerPostFightGE_Start(eventParams, event)
  if self.bNativeExitAccepted then
    self.bEnterRollback = false
    return
  end
  if not self.NativeBridgeSystem then
    _SP.Logger.LogWarn("[NPCEB] PlayerPostFightGE_Start, NativeBridgeSystem is nil")
    return
  end
  local bEnterRollback = self.bEnterRollback
  self.bEnterRollback = false
  _SP.Logger.LogWithGFrameNumber("[NPCEB] PlayerPostFightGE_Start, ExitBattleType: %s, bEnterRollback: %s", tostring(self.ExitBattleType), tostring(bEnterRollback))
  if bEnterRollback then
    self.NativeBridgeSystem:ForceExitBattle()
  elseif self.ExitBattleType == _SP.DataManager.DataEnumTypeConfig.NPCExitBattleType.Big then
    self.NativeBridgeSystem:SpecialExitBattle()
  else
    self.NativeBridgeSystem:NormalExitBattle()
  end
end

function s_BW_NPCEB_Manager:PlayerPreExitBattleGE_Start(eventParams, event)
  if self.bNativeExitAccepted then
    event.duration = 0
    return
  end
  _SP.Logger.LogWithGFrameNumber("[NPCEB] PlayerPreExitBattleGE_Start, ExitBattleType: %s", tostring(self.ExitBattleType))
  if not self.NativeBridgeSystem then
    _SP.Logger.LogWarn("[NPCEB] PlayerPreExitBattleGE_Start, NativeBridgeSystem is nil")
    return
  end
  local SpecialExitBattle = false
  if self.ExitBattleType == _SP.DataManager.DataEnumTypeConfig.NPCExitBattleType.Big then
    SpecialExitBattle = true
  end
  event.duration = self.NativeBridgeSystem:PlayerPreExitBattleGE(SpecialExitBattle)
end

function s_BW_NPCEB_Manager:PlayerForceExitBattle_Start()
  if self.bNativeExitAccepted then
    return
  end
  if not self.NativeBridgeSystem then
    _SP.Logger.LogWarn("[NPCEB] PlayerForceExitBattle_Start, NativeBridgeSystem is nil")
    return
  end
  _SP.Logger.LogWithGFrameNumber("[NPCEB] PlayerForceExitBattle_Start")
  self.NativeBridgeSystem:ForceExitBattle()
end

function s_BW_NPCEB_Manager:NPCHitShow_Start(eventParams)
  local PerfNPCID = self.NPCInstanceID
  if PerfNPCID > 0 then
    if self.NPCFlowManager then
      local HitRotation = _SP.TypeConversion.toUERotator(eventParams.HitRotation)
      self.NPCDataCache.rotation = _SP.TypeConversion.toLuaRotator(HitRotation)
      self.NPCFlowManager:UpdateNPCHitAnimation(PerfNPCID, HitRotation, eventParams.NPCHitAnimState, eventParams.NPCHenshinAnimState, eventParams.NPCFadeOutDelayTime)
    end
    local RoleManager = self:GetSystem(UE.USPRoleManagerSystem.StaticClass())
    if nil == RoleManager then
      return
    end
    RoleManager:PlayExposedNPCHitFX(self.EnterBattleContext.AttackHitType, PerfNPCID, self.EnterBattleContext.NPCHitGE, self.EnterBattleContext.bFrontHit)
    self:PlayExposeNPCHitGE(ExposeReactionGEField.Hit)
  end
  self:NPCFlowHide_Start(1)
end

function s_BW_NPCEB_Manager:NPCHitShow_End(eventParams)
  _SP.Logger.LogFormat("[NPCEB] NPCHitShow_End")
end

function s_BW_NPCEB_Manager:PatrolHitShow_Start(eventParams, event)
  local HitNPCID = eventParams.HitNPCID
  if HitNPCID and HitNPCID > 0 then
    if self.EnterBattleContext and self.EnterBattleContext.AttackHitType then
      local HitNPCID = eventParams.HitNPCID
      local duration = self.NPCManager:ClusterAttackedToPlayer(HitNPCID, self.EnterBattleContext.AttackHitType, self.EnterBattleContext.NPCHitGE)
      event.duration = duration
      _SP.Logger.LogFormat("[NPCEB] PatrolHitShow_Start, HitNPCID:%d, AttackHitType:%d, NPCHitGE:%s, duration:%.2f", HitNPCID, self.EnterBattleContext.AttackHitType, tostring(self.EnterBattleContext.NPCHitGE), duration)
      self:PlayExposeNPCHitGE(ExposeReactionGEField.Hit)
    end
  else
    _SP.Logger.LogWarn("[NPCEB] PatrolHitShow_Start, AttackHitType is nil, won't process NPCEncounter")
  end
  self:NPCFlowHide_Start(1)
end

function s_BW_NPCEB_Manager:_TryHideCharacterByTag(eventParams, logTag)
  if type(eventParams) ~= "table" or not self.RoleManagerSubModule then
    return false
  end
  for _, tag in pairs(eventParams) do
    if "HideCharacter" == tag then
      _SP.Logger.LogWithGFrameNumber("[NPCEB][Reaction] %s: HideCurrentCharacter (eventParams contains 'HideCharacter')", logTag)
      self.RoleManagerSubModule:HideCurrentCharacter()
      return true
    end
  end
  return false
end

function s_BW_NPCEB_Manager:_IsEventCompleted(eventName)
  if not self.EventQueue then
    return false
  end
  for _, event in ipairs(self.EventQueue) do
    if event.eventName == eventName then
      return event.state == EEBEventState.Completed
    end
  end
  return false
end

function s_BW_NPCEB_Manager:_RestoreHiddenCharacter(bHidFlag, logTag)
  if bHidFlag then
    if self.RoleManagerSubModule then
      _SP.Logger.LogWithGFrameNumber("[NPCEB][Reaction] %s: ShowCurrentCharacter", logTag)
      self.RoleManagerSubModule:ShowCurrentCharacter()
    else
      _SP.Logger.LogWarn("[NPCEB][Reaction] %s: bHidFlag=true but RoleManagerSubModule is nil, cannot restore character visibility", logTag)
    end
  end
  return false
end

function s_BW_NPCEB_Manager:NPCExposedShow_Start(eventParams)
  if type(eventParams) == "table" then
    for _, tag in pairs(eventParams) do
      if "HideCharacter" == tag then
        _SP.Logger.LogWarn("[NPCEB][Reaction] ExposedShow_Start: eventParams contains 'HideCharacter' but this path does NOT hide character. Ensure TransitionCamera is present in the same EventQueue to handle it.")
        break
      end
    end
  end
  if self.NPCFlowManager and self.CurrentExposeReaction == _SP.DataManager.DataEnumTypeConfig.NPCExposeReactionType.Henshin and self.CurrentExposeSubReaction == _SP.DataManager.DataEnumTypeConfig.NPCExposeSubReactionType.SlashCheek then
    _SP.Logger.LogWithGFrameNumber("[NPCEB][Reaction] ExposedShow_Start: SpecialHenshin ApplyNPCFaceLine, NPCInstanceID:%s", tostring(self.NPCInstanceID))
    self.NPCFlowManager:ApplyNPCFaceLine(self.NPCInstanceID)
  end
  if not self:PlayExposeNPCHitGE(ExposeReactionGEField.Start) then
    return
  end
  if self.NPCFlowManager and self.EnterBattleContext then
    local henshinAnimState = self.EnterBattleContext.NPCHenshinAnimState
    if henshinAnimState and 0 ~= henshinAnimState then
      self.NPCFlowManager:TryStartHenshinMotion(self.NPCInstanceID, henshinAnimState)
    end
  end
end

function s_BW_NPCEB_Manager:NPCExposedShow_End(eventParams)
  if self.bAbortingEnterEvents then
    return
  end
  if type(eventParams) == "table" then
    for _, tag in pairs(eventParams) do
      if "HideCharacter" == tag then
        _SP.Logger.LogWarn("[NPCEB][Reaction] ExposedShow_End: eventParams contains 'HideCharacter' but this path does NOT restore character. Ensure NPCCameraShow_End handles the paired restore via TransitionCamera flow.")
        break
      end
    end
  end
  self:PlayExposeNPCHitGE(ExposeReactionGEField.Finish)
end

function s_BW_NPCEB_Manager:NPCFlowHide_Start(eventParam)
  local Param = math.floor(tonumber(eventParam) or 0)
  if self.NPCFlowManager == nil and not self.bHasLoggedNPCFlowWarn then
    _SP.Logger.LogWarn("[NPCEB] NPCFlowHide_Start, NPCFlowManager is nil, Please ensure you really don't need NPC Flow. Otherwise this is an error.")
    self.bHasLoggedNPCFlowWarn = true
    return
  end
  self.NPCFlowManager:FlowHide(self:GetDangerLocation(), 1 == Param)
  local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    if nil ~= ScenarioSys then
      ScenarioSys:DTypeStartToEscape()
    end
  end
end

function s_BW_NPCEB_Manager:NPCEncounter_Start(eventParams, event)
  _SP.Logger.LogFormat("[NPCEB] NPCEncounter_Start")
  self.NPCManager:ClusterEncounterToPlayer()
end

function s_BW_NPCEB_Manager:NPCEncounter_End()
end

function s_BW_NPCEB_Manager:NPCCameraShow_Start(eventParams)
  local RoleManager = self:GetSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    return
  end
  local Location, Rotation = PositionSelector:GetMonsterInitTransform(self.NPCDataCache, self.EnterBattleContext)
  RoleManager:PlayMonsterShowGE(self.SubModuleConfig.GEIDMap.GEID_ExposedNPCCamera, Location, Rotation)
end

function s_BW_NPCEB_Manager:NPCCameraShow_End(eventParams)
  self.bCameraShowHidCharacter = self:_RestoreHiddenCharacter(self.bCameraShowHidCharacter, "NPCCameraShow_End")
end

function s_BW_NPCEB_Manager:NPCShowFX_Start(param)
end

function s_BW_NPCEB_Manager:StartBattleArea_Start()
  _SP.Logger.LogWithGFrameNumber("[NPCEB] StartBattleArea_Start")
  local bResult = false
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if not BattleFieldModule then
    _SP.Logger.LogError("[NPCEB] StartBattleArea_Start, BattleFieldModule is nil, won't start battle area")
    return
  end
  local CurrentBattleLevel = BattleFieldModule:GetBattleLevelIsRunning()
  if CurrentBattleLevel then
    _SP.Logger.LogWarn("[NPCEB] StartBattleArea_Start, BattleLevel is still running, would force clear current battle.")
    BattleFieldModule:EndCurrentBattle()
  end
  local BattleAssetLoadHandle
  if self.EnterBattleContext.ExposedNPCID then
    bResult = self:StartBattleAreaWithFlow(self.EnterBattleContext.ExposedNPCID)
    BattleAssetLoadHandle = self.EnterBattleContext.BattleAssetLoadHandle
    if self.NPCFlowManager then
      _SP.Logger.LogWithGFrameNumber("[NPCEB] StartBattleArea_Start, DestroyNPCID: %s", tostring(self.EnterBattleContext.ExposedNPCID))
      self.NPCFlowManager:DestroyExposedNPC(self.EnterBattleContext.ExposedNPCID)
    end
  elseif self.EnterBattleContext.PatrolNPCIDs then
    bResult = self:StartBattleAreaWithPatrol(self.EnterBattleContext.PatrolNPCIDs, self.EnterBattleContext.BattleMonsterIDs)
    BattleAssetLoadHandle = self.EnterBattleContext.BattleAssetLoadHandle
    local ClusterID, ClusterType = self.NPCManager:GetClusterInfoByInstanceID(self.NPCInstanceID)
    self.CurrentBattleInfo.ClusterID = ClusterID
    self.CurrentBattleInfo.ClusterType = ClusterType
    if ClusterID and ClusterID > 0 then
      self.NPCManager:DestroyClusterByBattle(ClusterID, ClusterType)
      _SP.Logger.LogWithGFrameNumber("[NPCEB] StartBattleArea_Start, DestroyClusterID: %s, ClusterType: %s", tostring(ClusterID), tostring(ClusterType))
    else
      _SP.Logger.LogWarn("[NPCEB] StartBattleArea_Start, skip DestroyCluster: instance %s not found in MonsterMap", tostring(self.NPCInstanceID))
    end
  else
    if self.IgnoreBattleAreaCheck and not self.CurrentBattleAreaID then
      local bSuccess, CharacterTransform
      if self.CharacterInfoFacade then
        bSuccess, CharacterTransform = self.CharacterInfoFacade:GetCurrentCharacterTransform()
      end
      local BattleAreaModule = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
      if bSuccess and CharacterTransform and BattleAreaModule then
        self.CurrentBattleAreaID = BattleAreaModule:FindBattleAreaByLocation(CharacterTransform.Translation)
      else
        _SP.Logger.LogWarn("[NPCEB] StartBattleArea_Start, character transform or BattleAreaModule is invalid, cannot find manual battle area")
      end
    end
    local bNeedBattleAreaCheck = not self.IgnoreBattleAreaCheck or not self.CurrentBattleAreaID or self.CurrentBattleAreaID <= 0
    if bNeedBattleAreaCheck and not self:BattleAreaCheck() then
      _SP.Logger.LogError("[NPCEB] StartBattleArea_Start, BattleAreaCheck failed, won't start battle area")
    else
      bResult = self:StartBattleAreaAt(self.CurrentBattleAreaID)
      BattleAssetLoadHandle = self.OverrideContext.BattleAssetLoadHandle
    end
  end
  if not bResult then
    _SP.Logger.LogError("[NPCEB] StartBattleArea_Start, StartBattleArea failed! Will execute force reset.")
    self:Reset(true)
    self.bEnterRollback = true
    if not self:ForceExitBattle() then
      self.bEnterRollback = false
    end
  else
    self.CurrentBattleInfo.CurrentBattleFieldID = self.OverrideContext.BattleFieldID
    local TODModule = self:GetOtherSubModule("TODModule")
    if TODModule then
      local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
      local TODSystem = GameSystemManager and GameSystemManager:GetGameSystem(UE.USPTODSystem.StaticClass())
      local TODConfig = TODSystem and TODSystem.TODConfig
      if nil ~= TODConfig then
        TODModule:SetBattleTOD(true, TODConfig.BattleTODBlendTime)
      else
        _SP.Logger.LogWarn("[NPCEB] StartBattleArea_Start, skip battle TOD: GameSystemManager, TODSystem or TODConfig is nil")
      end
    end
    local BattleAreaModule = self.ParentSubModule:GetOtherSubModule("BattleAreaSubModule")
    if nil ~= BattleAreaModule then
      BattleAreaModule:NotifyStartBattleField(BattleAssetLoadHandle)
    end
    _SP.Logger.LogFormat("[NPCEB] StartBattleArea_Start, succeeded. CurrentBattleFieldID: %d", self.CurrentBattleInfo.CurrentBattleFieldID)
  end
end

function s_BW_NPCEB_Manager:StartBattleArea_End()
  _SP.Logger.LogFormat("[NPCEB] StartBattleArea_End")
end

function s_BW_NPCEB_Manager:EnterFight_Start()
  _SP.Logger.LogWithGFrameNumber("[NPCEB] EnterFight_Start")
  if self.bPendingPlayerOperable and not self.bBattleStartCommitted then
    _SP.Logger.LogWithGFrameNumber("[NPCEB] EnterFight_Start fallback commit (cancelable edge missed)")
    self:OnPlayerOperableInBattle()
  end
end

function s_BW_NPCEB_Manager:PostFightDuration_Start()
  _SP.Logger.LogWithGFrameNumber("[NPCEB] PostFightDuration_Start")
  self:_FinishBattleWorldState()
  local BattleAreaModule = self.ParentSubModule:GetOtherSubModule("BattleAreaSubModule")
  if nil ~= BattleAreaModule then
    BattleAreaModule:NotifyBattleFinishChangeState()
  end
end

function s_BW_NPCEB_Manager:PostFightDuration_Tick(deltaTime, event)
  if self.NativeBridgeSystem and not self.NativeBridgeSystem:IsRoleTransitioning() then
    _SP.Logger.LogWithGFrameNumber("[NPCEB] PostFightDuration_Tick, player input released, force complete PostFightDuration event.")
    self:ForceCompleteEvent(event.eventName)
  end
end

function s_BW_NPCEB_Manager:PostFightDuration_End()
  _SP.Logger.LogWithGFrameNumber("[NPCEB] PostFightDuration_End")
  self:_FinishBattleWorldState()
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule then
    _SP.Logger.LogFormat("[NPCEB] PostFightDuration_End, force end current battle.")
    BattleFieldModule:EndCurrentBattle()
  end
  if self.NativeBridgeSystem and self.NativeBridgeSystem:IsRoleTransitioning() then
    _SP.Logger.LogWithGFrameNumber("[NPCEB] PostFightDuration_End, IsEnteringOrExitingBattle still true, forcing exit battle.")
    self.NativeBridgeSystem:ForceExitBattle()
  end
  _SP.WorldStateSystem:OnBattleFinishPost()
end

function s_BW_NPCEB_Manager:ForceEndBattle_Start(eventParams)
  _SP.Logger.LogWithGFrameNumber("[NPCEB] ForceEndBattle_Start")
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule then
    BattleFieldModule:FinishCurrentBattle()
  end
end

function s_BW_NPCEB_Manager:EndBattleImmediately_Start(eventParams)
  _SP.Logger.LogWithGFrameNumber("[NPCEB] EndBattleImmediately_Start")
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule then
    BattleFieldModule:EndCurrentBattle()
    BattleFieldModule:DestroyBattleGeneratedObjects()
    BattleFieldModule:DestroyBattleMonster()
  end
end

function s_BW_NPCEB_Manager:Blank_Start(eventParams)
end

function s_BW_NPCEB_Manager:Holding_LockInput_Start(eventParams)
  local RoleManager = self:GetSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    return
  end
  RoleManager:SetCharacterSwitchDisabled(true, "NPCEB_Holding_LockInput")
  RoleManager:SetCharacterInoperable(true, "NPCEB_Holding_LockInput")
end

function s_BW_NPCEB_Manager:Holding_LockInput_End(eventParams)
  local RoleManager = self:GetSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    return
  end
  RoleManager:SetCharacterSwitchDisabled(false, "NPCEB_Holding_LockInput")
  RoleManager:SetCharacterInoperable(false, "NPCEB_Holding_LockInput")
end

function s_BW_NPCEB_Manager:Holding_StartBattle_End(eventParams)
  if self.bAbortingEnterEvents then
    _SP.Logger.LogWarn("[NPCEB] Holding_StartBattle_End, bAbortingEnterEvents is True!")
    return
  end
  if not self.NativeBridgeSystem then
    _SP.Logger.LogWarn("[NPCEB] Holding_StartBattle_End, NativeBridgeSystem is nil")
    return
  end
  self.NativeBridgeSystem:ForceEnterBattle()
end

function s_BW_NPCEB_Manager:WallStart_Start()
  local BattleAreaModule = self.ParentSubModule:GetOtherSubModule("BattleAreaSubModule")
  if nil ~= BattleAreaModule then
    local location = self:GetDangerLocation()
    local SelectBattleAreaID = 0
    if self.CurrentBattleAreaID then
      SelectBattleAreaID = self.CurrentBattleAreaID
    else
      SelectBattleAreaID = BattleAreaModule:FindBattleAreaByLocation(location)
    end
    if 0 == SelectBattleAreaID then
      _SP.Logger.LogError("[NPCEB] WallStart_Start, cannot select valid BattleArea!")
    else
      BattleAreaModule:BattleAreaWallStartByID(SelectBattleAreaID)
      _SP.Logger.LogWithGFrameNumber("[NPCEB] WallStart_Start, BattleAreaWallStartByID(BattleAreaID:%d)", SelectBattleAreaID)
    end
  end
end

function s_BW_NPCEB_Manager:PlayAudioEvents_Start(eventParams)
  local CombatEvent = require("Global/GlobalSystem/MusicManager/MusicDefine").Event.AKE_Set_State_Gameplay_Combat
  for _, audioEventID in pairs(eventParams) do
    if audioEventID then
      local ID = math.tointeger(audioEventID)
      if ID == CombatEvent then
        if not _SP.MusicManager:HasRequest("Battle") then
          _SP.MusicManager:Warn("Skip", "TimelineCombat", "Battle", "reason=NoBattleRequest", ID)
        end
      elseif ID then
        _SP.AudioUtil.PlayAudioAt2DSync(ID)
      end
    end
  end
end

function s_BW_NPCEB_Manager:EnterTimeDilation_Start()
  self.ParentSubModule.MainModule.SubModules.SM_Common_NPCAvatar.SubSystems.BigWorldNPCManagerSystem:EnterTimeDilation()
end

function s_BW_NPCEB_Manager:CancelTimeDilation_Start()
  self.ParentSubModule.MainModule.SubModules.SM_Common_NPCAvatar.SubSystems.BigWorldNPCManagerSystem:CancelTimeDilation()
end

function s_BW_NPCEB_Manager:CancelSceneBlackEffect_Start()
  self.ParentSubModule.MainModule.SubModules.ExposeModule.SubSystems.Expose:CancelObserveEffect()
end

function s_BW_NPCEB_Manager:MonsterCameraShow_Start(eventParams)
  local RoleManager = self:GetSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    return
  end
  local Location, Rotation = PositionSelector:GetMonsterInitTransform(self.NPCDataCache, self.EnterBattleContext)
  if nil == self.EnterBattleContext.SpecialEnterBattleMonsterCameraGE or self.EnterBattleContext.SpecialEnterBattleMonsterCameraGE <= 0 then
    _SP.Logger.LogWarn("[NPCEB] MonsterCameraShow_Start, SpecialEnterBattleMonsterCameraGE is nil")
    return
  end
  RoleManager:PlayMonsterShowGE(self.EnterBattleContext.SpecialEnterBattleMonsterCameraGE, Location, Rotation)
  self.bCameraShowHidCharacter = self.bCameraShowHidCharacter or self:_TryHideCharacterByTag(eventParams, "MonsterCameraShow_Start")
end

function s_BW_NPCEB_Manager:TransitionCamera_Start(eventParams)
  self.bCameraShowHidCharacter = self.bCameraShowHidCharacter or self:_TryHideCharacterByTag(eventParams, "TransitionCamera_Start")
  if self.bCameraShowHidCharacter and self:_IsEventCompleted("NPCCameraShow") then
    self.bCameraShowHidCharacter = self:_RestoreHiddenCharacter(self.bCameraShowHidCharacter, "TransitionCamera_Start(NPCCameraShow already done)")
  end
  local RoleManager = self:GetSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    return
  end
  local returnTransform = PositionSelector:GetReturnTransform(self.EnterBattleContext, self.NPCDataCache)
  if nil ~= returnTransform then
    self.RoleManagerSubModule:TeleportCurrentCharacter(returnTransform, false, UE.ECameraResetMode.None)
  end
  local Location, Rotation = PositionSelector:GetMonsterInitTransform(self.NPCDataCache, self.EnterBattleContext)
  RoleManager:PlayMonsterShowGE(self.SubModuleConfig.GEIDMap.GEID_TransitionCamera, Location, Rotation)
end

function s_BW_NPCEB_Manager:HideFirstMonster_Start()
  local BattleFieldSystem = self:GetSystem(UE.USPBattleFieldSystem.StaticClass())
  if BattleFieldSystem then
    BattleFieldSystem:SetFirstMonsterHiddenInGame(true)
  end
end

function s_BW_NPCEB_Manager:HideFirstMonster_End()
  local BattleFieldSystem = self:GetSystem(UE.USPBattleFieldSystem.StaticClass())
  if BattleFieldSystem then
    BattleFieldSystem:SetFirstMonsterHiddenInGame(false)
  end
end

function s_BW_NPCEB_Manager:EnterBattleOnHorse_Start(eventParam, event)
  if not self.NativeBridgeSystem then
    _SP.Logger.LogWarn("[NPCEB] EnterBattleOnHorse_Start, NativeBridgeSystem is nil")
    return
  end
  self.NativeBridgeSystem:EnterBattleOnHorse()
end

function s_BW_NPCEB_Manager:MonsterFacingCorrection_Start(eventParams)
  local targetPoint = eventParams.TargetFacingPoint
  if not targetPoint then
    _SP.Logger.LogWarn("[NPCEB] MonsterFacingCorrection_Start, TargetFacingPoint is nil, skip")
    return
  end
  local monsterLoc = self.NPCDataCache and self.NPCDataCache.location
  if not monsterLoc then
    _SP.Logger.LogWarn("[NPCEB] MonsterFacingCorrection_Start, NPCDataCache.location is nil, skip")
    return
  end
  local monsterRot = self.NPCDataCache.rotation
  _SP.Logger.LogFormat("[NPCEB][PositionSelector] MonsterFacing BEFORE: pos=(%.1f, %.1f, %.1f) yaw=%.1f, target=(%.1f, %.1f, %.1f)", monsterLoc.x, monsterLoc.y, monsterLoc.z, monsterRot and monsterRot.yaw or 0, targetPoint.x, targetPoint.y, targetPoint.z)
  local dx = targetPoint.x - monsterLoc.x
  local dy = targetPoint.y - monsterLoc.y
  local yawDeg = math.deg(math.atan(dy, dx))
  local NPCAvatarSystem = self.ParentSubModule.MainModule.SubModules.SM_Common_NPCAvatar.SubSystems.BigWorldNPCManagerSystem
  local luaRot = _SP.BaseType.FRotator:new(0, yawDeg, 0)
  NPCAvatarSystem:SetNPCRotation(self.NPCInstanceID, luaRot)
  _SP.Logger.LogFormat("[NPCEB][PositionSelector] MonsterFacing AFTER: yaw=%.1f", yawDeg)
end

function s_BW_NPCEB_Manager:PlayerTeleport_Start(eventParams)
  local targetPos = eventParams.TargetPosition
  local facingTarget = eventParams.FacingTarget
  if not targetPos then
    _SP.Logger.LogWarn("[NPCEB] PlayerTeleport_Start, TargetPosition is nil, skip")
    return
  end
  local RoleManager = self:GetSystem(UE.USPRoleManagerSystem.StaticClass())
  if not RoleManager then
    return
  end
  local bpX, bpY, bpZ = self.RoleManagerSubModule:GetCharacterLocation()
  _SP.Logger.LogFormat("[NPCEB][PositionSelector] PlayerTeleport BEFORE: pos=(%.1f, %.1f, %.1f), target=(%.1f, %.1f, %.1f)", bpX, bpY, bpZ, targetPos.x, targetPos.y, targetPos.z)
  local yaw = 0
  if facingTarget then
    local dx = facingTarget.x - targetPos.x
    local dy = facingTarget.y - targetPos.y
    yaw = math.deg(math.atan(dy, dx))
  end
  local teleportTransform = _SP.TypeConversion.NewTransform(UE.FVector(targetPos.x, targetPos.y, targetPos.z), UE.FRotator(0, yaw, 0))
  self.RoleManagerSubModule:TeleportCurrentCharacter(teleportTransform, false, UE.ECameraResetMode.None)
  local apX, apY, apZ = self.RoleManagerSubModule:GetCharacterLocation()
  _SP.Logger.LogFormat("[NPCEB][PositionSelector] PlayerTeleport AFTER: pos=(%.1f, %.1f, %.1f) yaw=%.1f", apX, apY, apZ, yaw)
end

function s_BW_NPCEB_Manager:StartBattleBegin_Start(eventParams)
  self:_CallNativeBridge("StartBattleBegin")
end

function s_BW_NPCEB_Manager:ForceCompleteEvent(eventName)
  if not self.EventQueue then
    _SP.Logger.LogWarn("[NPCEB] ForceCompleteEvent, EventQueue is nil")
    return
  end
  local eventQueue = self.EventQueue
  for _, event in pairs(eventQueue) do
    if event.eventName == eventName and event.state ~= EEBEventState.Completed then
      self:OnEventCompleted(event)
      _SP.Logger.LogWithGFrameNumber("[NPCEB] ForceCompleteEvent, Event '%s' forced to complete", eventName)
      if self.EventQueue == eventQueue then
        self:TriggerDependentEvents(event)
      end
      return
    end
  end
  _SP.Logger.LogFormat("[NPCEB] ForceCompleteEvent, Event '%s' not found or already completed", eventName)
end

function s_BW_NPCEB_Manager:OnEnterWorldState(fromState, toState)
  if not self.bPendingStartAfterExitFocus and nil ~= toState and toState.EWS ~= UE.EWorldState.EWS_Normal and toState.EWS ~= UE.EWorldState.EWS_Focus then
    self:_SetAshleyEnterBattleFocusBlocked(false, "NPCEB_EnterWorldState")
  end
  if UE.EWorldState.EWS_Fight == toState.EWS then
    self.CurrentBattleInfo = self.CurrentBattleInfo or {}
  end
  if self.CurrentBattleInfo.bIsLeavingBattle and UE.EWorldState.EWS_Dialogue == toState.EWS then
    _SP.Logger.LogFormat("[NPCEB] OnEnterWorldState, Enter Dialogue State when leavingBattle, destroy battle monsters and generated objects.")
    local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
    if not BattleFieldModule then
      _SP.Logger.LogError("[NPCEB] OnEnterWorldState, BattleFieldModule is nil, cannot destroy battle monsters and generated objects.")
    else
      BattleFieldModule:EndCurrentBattle()
      BattleFieldModule:DestroyBattleMonster()
      BattleFieldModule:DestroyBattleGeneratedObjects()
    end
  end
  if UE.EWorldState.EWS_Die == toState.EWS then
    self.OnDefeatInBattleDelegate:Broadcast()
  end
end

function s_BW_NPCEB_Manager:OnPlayerOperableInBattle()
  if not (not self.bAbortingEnterEvents and self.bPendingPlayerOperable) or self.bBattleStartCommitted then
    return
  end
  self.bBattleStartCommitted = true
  self.bPendingPlayerOperable = false
  if self.RoleManagerSubModule then
    local CharacterOperatorSystem = self.RoleManagerSubModule:GetSubModuleSystem("CharacterOperatorSystem")
    if CharacterOperatorSystem then
      CharacterOperatorSystem:RefreshBattleAttributesToCharacters()
      CharacterOperatorSystem:InitCharacterAffix()
    end
  end
  _SP.WorldStateSystem:OnBattleStart()
  local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule then
    local BattleFieldSystem = BattleFieldModule:GetSubModuleSystem("BattleFieldSystem")
    if nil ~= BattleFieldSystem then
      BattleFieldSystem:PlayEnterBattleStateAudio()
    end
  end
end

function s_BW_NPCEB_Manager:BattleInfoTick(DeltaTime)
  if (_SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight or _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_UISystem) and self.CharacterInfoFacade then
    local bHasAnyHealthyCharacter = self.CharacterInfoFacade:HasAnyHealthyCharacter_CPP()
    if not bHasAnyHealthyCharacter and not self.CurrentBattleInfo.bHasBroadcastDeadEvent then
      self.OnAllCharacterDeadInBattleDelegate:Broadcast()
      self.CurrentBattleInfo.bHasBroadcastDeadEvent = true
    end
  end
end

function s_BW_NPCEB_Manager:_TryResumeAshleyEnterBattle(DeltaTime)
  local curFrame = UE.USPGameLuaFunctionLibrary.FrameNumber()
  local deferFrame = self.PendingStartFocusExitFrame
  if curFrame ~= deferFrame then
    local dilation = self.GlobalTimeModule and self.GlobalTimeModule:QueryCurrentDilationValue() or 1.0
    local effectiveDelta = (DeltaTime or 0) * (dilation or 1.0)
    self.PendingStartFocusExitElapsed = (self.PendingStartFocusExitElapsed or 0) + effectiveDelta
  end
  local curWorldState = _SP.WorldStateSystem and _SP.WorldStateSystem:GetCurrentWorldState() or nil
  local curMoveState = self:_GetCurControlCharacterMoveState()
  local curCharacterID = self.RoleManagerSubModule and self.RoleManagerSubModule:GetCurrentCharacterID() or nil
  local bRoleSwitchedAway = type(curCharacterID) == "number" and curCharacterID > 0 and curCharacterID ~= ASHLEY_CHARACTER_ID
  local bStrafeFocusCleared = curCharacterID == ASHLEY_CHARACTER_ID and type(curWorldState) == "number" and curWorldState > UE.EWorldState.EWS_Min and curWorldState < UE.EWorldState.EWS_Max and curWorldState ~= UE.EWorldState.EWS_Focus and type(curMoveState) == "number" and curMoveState >= 0 and curMoveState < UE.ESPMoveState.Count and curMoveState ~= UE.ESPMoveState.Strafe and curMoveState ~= UE.ESPMoveState.Fall and curMoveState ~= UE.ESPMoveState.Float
  local bTimedOut = self.PendingStartFocusExitElapsed >= ASHLEY_FOCUS_EXIT_MAX_WAIT_SECONDS
  if not bStrafeFocusCleared and not bRoleSwitchedAway and not bTimedOut then
    return false
  end
  local eventQueue = self.EventQueue
  local waitFrames = type(curFrame) == "number" and type(deferFrame) == "number" and curFrame - deferFrame or -1
  local waitElapsed = self.PendingStartFocusExitElapsed
  local pendingReleases = self.PendingManualReleases
  self:_ClearPendingAshleyFocusExitState(false)
  if bTimedOut and not bStrafeFocusCleared then
    _SP.Logger.LogWarn(string.format("[NPCEB] Ashley focus/strafe exit wait timed out, force resume enter-battle | DeferFrame=%s ResumeFrame=%s WaitFrames=%d WaitElapsed=%.3fs WorldState=%s MoveState=%s CharID=%s", tostring(deferFrame), tostring(curFrame), waitFrames, waitElapsed, tostring(curWorldState), tostring(curMoveState), tostring(curCharacterID)))
  else
    local resumeMessage = "[NPCEB] Resume deferred enter-battle start after Ashley Strafe/Focus exit"
    if bRoleSwitchedAway then
      resumeMessage = "[NPCEB] Resume enter-battle after switching away from Ashley"
    elseif curFrame == deferFrame then
      resumeMessage = "[NPCEB] Start enter-battle immediately after Ashley Strafe/Focus exit"
    end
    _SP.Logger.LogWithGFrameNumber(resumeMessage .. " | DeferFrame=%s ResumeFrame=%s WaitFrames=%d WaitElapsed=%.3fs WorldState=%s MoveState=%s CharID=%s PendingManualReleases=%d", tostring(deferFrame), tostring(curFrame), waitFrames, waitElapsed, tostring(curWorldState), tostring(curMoveState), tostring(curCharacterID), pendingReleases and #pendingReleases or 0)
  end
  _SP.WorldStateSystem:OnBattlePreStart()
  self:StartEvents()
  if pendingReleases then
    for _, req in ipairs(pendingReleases) do
      if self.bAbortingEnterEvents or self.EventQueue ~= eventQueue then
        break
      end
      self:ReleaseManualWaiting(req.key, req.StartBattleImmediately)
    end
  end
  if not self.bPendingStartAfterExitFocus and (not self.EventQueue or self.bAbortingEnterEvents) then
    self:_SetAshleyEnterBattleFocusBlocked(false, "NPCEB_ResumeAborted")
  end
  return true
end

function s_BW_NPCEB_Manager:OnCoreTickFast(DeltaTime)
  if self.bAbortingEnterEvents then
    return
  end
  if self.bPendingStartAfterExitFocus then
    self:_TryResumeAshleyEnterBattle(DeltaTime)
  end
  if not self.bAbortingEnterEvents and self.CurrentBattleInfo.bIsInBattle then
    self:BattleInfoTick(DeltaTime)
  end
  if self.bAbortingEnterEvents or self.bPendingStartAfterExitFocus then
    return
  end
  if self.bPendingPlayerOperable and self.NativeBridgeSystem then
    local cancelable = self.NativeBridgeSystem:IsRoleCancelable()
    if not cancelable then
      self.bCommitArmed = true
    elseif self.bCommitArmed then
      self:OnPlayerOperableInBattle()
    end
  end
  if not self.EventQueue then
    return
  end
  if self.GlobalTimeModule then
    DeltaTime = DeltaTime * self.GlobalTimeModule:QueryCurrentDilationValue()
  end
  self.LogicTime = self.LogicTime + DeltaTime
  local eventQueue = self.EventQueue
  local EventQueueAlive = false
  for _, event in ipairs(eventQueue) do
    if (event.state == EEBEventState.Preparing or event.state == EEBEventState.Running) and event.timer then
      if event.state == EEBEventState.Running then
        local TickFunctionName = string.format("%s_Tick", event.eventName)
        if nil ~= self[TickFunctionName] then
          self[TickFunctionName](self, DeltaTime, event)
          if self.EventQueue ~= eventQueue then
            return
          end
        end
      end
      if event.state == EEBEventState.Preparing then
        local bTimerDone = event.timer:TickEvent(DeltaTime)
        if self.EventQueue ~= eventQueue then
          return
        end
        if bTimerDone then
          event.timer:Start(false, event.duration)
        end
      elseif event.state == EEBEventState.Running then
        local bTimerDone = event.timer:TickEvent(DeltaTime)
        if self.EventQueue ~= eventQueue then
          return
        end
        if bTimerDone then
          self:TriggerDependentEvents(event)
        end
      end
      if self.EventQueue ~= eventQueue then
        return
      end
      EventQueueAlive = true
    end
  end
  if not EventQueueAlive then
    self.EventQueue = nil
    self.bIsExitEventQueue = nil
    self.bNativeExitAccepted = nil
    self.ExitEventQueuePriority = nil
    self:OnAllEventsCompleted()
    _SP.Logger.LogFormat("[NPCEB] EventQueue done!")
  end
end

function s_BW_NPCEB_Manager:LoadAudioAssets()
  self.audioIDHaveRequested = {}
  
  local function requestAudio(audioEventID)
    local id = math.tointeger(audioEventID)
    if nil == id or self.audioIDHaveRequested[id] then
      return
    end
    self.audioIDHaveRequested[id] = true
    _SP.AudioUtil.LoadAudioEventAssetAsync(id)
  end
  
  for _, audioEventID in pairs(self.SubModuleConfig.AudioEventIDMap) do
    requestAudio(audioEventID)
  end
  local ConfigsMayHaveAudioEvents = {}
  ConfigsMayHaveAudioEvents[#ConfigsMayHaveAudioEvents + 1] = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EEBActiveHorseTable)
  ConfigsMayHaveAudioEvents[#ConfigsMayHaveAudioEvents + 1] = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EEBPassiveLittleTable)
  ConfigsMayHaveAudioEvents[#ConfigsMayHaveAudioEvents + 1] = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EEBExposePatrolTable)
  ConfigsMayHaveAudioEvents[#ConfigsMayHaveAudioEvents + 1] = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EEBActiveLittleTable)
  ConfigsMayHaveAudioEvents[#ConfigsMayHaveAudioEvents + 1] = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EEBSpecialEnterBattleTable)
  ConfigsMayHaveAudioEvents[#ConfigsMayHaveAudioEvents + 1] = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EEBManualTable)
  ConfigsMayHaveAudioEvents[#ConfigsMayHaveAudioEvents + 1] = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EEBNormalTable)
  ConfigsMayHaveAudioEvents[#ConfigsMayHaveAudioEvents + 1] = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ExitBattleBig)
  ConfigsMayHaveAudioEvents[#ConfigsMayHaveAudioEvents + 1] = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ExitBattleLittle)
  ConfigsMayHaveAudioEvents[#ConfigsMayHaveAudioEvents + 1] = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ExitBattleNormal)
  ConfigsMayHaveAudioEvents[#ConfigsMayHaveAudioEvents + 1] = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ExitBattleForce)
  ConfigsMayHaveAudioEvents[#ConfigsMayHaveAudioEvents + 1] = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ExitBattleForceImmediate)
  for _, Config in pairs(ConfigsMayHaveAudioEvents) do
    for _, event in pairs(Config) do
      if event.EventName == "PlayAudioEvents" then
        for _, audioEventID in pairs(event.EventParam) do
          requestAudio(audioEventID)
        end
      end
    end
  end
end

function s_BW_NPCEB_Manager:GetSystem(systemClass)
  if self.SystemCache[systemClass] then
    return self.SystemCache[systemClass]
  end
  local system = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(systemClass)
  if nil == system then
    _SP.Logger.LogWarn("[NPCEB] GetSystem, %s is nil", tostring(systemClass))
    return nil
  end
  return system
end

function s_BW_NPCEB_Manager:NPCShowFX(param)
  local fxID = math.floor(tonumber(param) or 0)
  if fxID then
    self.NPCManager:NPCShowFX(self.NPCInstanceID, fxID)
  else
    _SP.Logger.LogWarn("[NPCEB] NPCShowFX, invalid FXID: %s", tostring(param))
  end
end

function s_BW_NPCEB_Manager:NPCShowHitFX(param)
  local fxID = math.floor(tonumber(param) or 0)
  if fxID then
    self.NPCManager:NPCShowHitFX(self.NPCInstanceID, fxID)
  else
    _SP.Logger.LogWarn("[NPCEB] NPCShowHitFX, invalid FXID: %s", tostring(param))
  end
end

function s_BW_NPCEB_Manager:GetBattleAssetsInfoByNPCInstance(NPCInstanceID)
  if not NPCInstanceID or 0 == NPCInstanceID then
    _SP.Logger.LogWarn("[NPCEB] GetBattleAssetsInfoByNPCInstance, invalid NPCInstanceID: %s", tostring(NPCInstanceID))
    return 0, nil
  end
  local ExposeSM = _SP.ModuleManager:GetSubModule("ExposeModule")
  if not ExposeSM then
    _SP.Logger.LogWarn("[NPCEB] GetBattleAssetsInfoByNPCInstance, ExposeModule unavailable, NPCInstanceID: %d", NPCInstanceID)
    return 0, nil
  end
  local EnterBattleConfigID = ExposeSM:GetEnterBattleConfigID(NPCInstanceID)
  if not EnterBattleConfigID or 0 == EnterBattleConfigID then
    _SP.Logger.LogFormat("[NPCEB] GetBattleAssetsInfoByNPCInstance, no EnterBattleConfigID for NPCInstanceID %d", NPCInstanceID)
    return 0, nil
  end
  local NPCEnterBattleConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCEnterBattleConfigTable)
  if not NPCEnterBattleConfigTable then
    _SP.Logger.LogCfgError("C_NPCEnterBattleConfigTable", nil, nil, "[NPCEB] GetBattleAssetsInfoByNPCInstance, NPCEnterBattleConfigTable missing")
    return 0, nil
  end
  local EnterBattleConfig = NPCEnterBattleConfigTable[EnterBattleConfigID]
  if not EnterBattleConfig then
    _SP.Logger.LogWarn("[NPCEB] GetBattleAssetsInfoByNPCInstance, EnterBattleConfig nil for ConfigID %d, NPCInstanceID %d", EnterBattleConfigID, NPCInstanceID)
    return 0, nil
  end
  local BattleFieldID = EnterBattleConfig.OverrideBattleLevelID or 0
  if 0 == BattleFieldID then
    _SP.Logger.LogFormat("[NPCEB] GetBattleAssetsInfoByNPCInstance, OverrideBattleLevelID=0 for ConfigID %d (NPCInstanceID %d), skip preload", EnterBattleConfigID, NPCInstanceID)
    return 0, nil
  end
  local PreSpawnMonsterIDs
  local BattleMonsterID = EnterBattleConfig.BattleMonsterID
  if BattleMonsterID and BattleMonsterID > 0 then
    PreSpawnMonsterIDs = UE.TArray(0)
    PreSpawnMonsterIDs:Add(BattleMonsterID)
  end
  return BattleFieldID, PreSpawnMonsterIDs
end

function s_BW_NPCEB_Manager:NPCFlowEscape(duration)
  if self.NPCFlowManager == nil and not self.bHasLoggedNPCFlowWarn then
    _SP.Logger.LogWarn("[NPCEB] NPCFlowEscape, NPCFlowManager is nil, Please ensure you really don't need NPC Flow. Otherwise this is an error.")
    self.bHasLoggedNPCFlowWarn = true
    return
  end
  self.NPCFlowManager:StartEscape(self:GetDangerLocation(), duration)
  local ScenarioSys = self.ParentSubModule.MainModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  ScenarioSys:DTypeStartToEscape()
end

function s_BW_NPCEB_Manager:GetDangerLocation()
  if self.NPCInstanceID then
    local DangerLocation, _, FeetLocation = self:GetNPCLocAndRot(self.NPCInstanceID)
    return DangerLocation
  else
    return self.RoleManagerSubModule:GetCharacterTransform().Translation
  end
end

function s_BW_NPCEB_Manager:NPCSurprise(duration)
  if self.NPCFlowManager == nil and not self.bHasLoggedNPCFlowWarn then
    _SP.Logger.LogWarn("[NPCEB] NPCSurprise, NPCFlowManager is nil, Please ensure you really don't need NPC Flow. Otherwise this is an error.")
    self.bHasLoggedNPCFlowWarn = true
    return
  end
  self.NPCFlowManager:NPCSurprise(self:GetDangerLocation(), duration)
end

function s_BW_NPCEB_Manager:NPCTurnBack(duration)
  if self.NPCFlowManager == nil and not self.bHasLoggedNPCFlowWarn then
    _SP.Logger.LogWarn("[NPCEB] NPCTurnBack, NPCFlowManager is nil, Please ensure you really don't need NPC Flow. Otherwise this is an error.")
    self.bHasLoggedNPCFlowWarn = true
    return
  end
  self.NPCFlowManager:NPCTurnBack(self:GetDangerLocation(), duration)
end

function s_BW_NPCEB_Manager:PlayerTakeOutWeapon()
  if not self.NativeBridgeSystem then
    _SP.Logger.LogWarn("[NPCEB] PlayerTakeOutWeapon, NativeBridgeSystem is nil")
    return
  end
  self.NativeBridgeSystem:NormalEnterBattle()
end

function s_BW_NPCEB_Manager:PlayerTakeOutWeaponShow()
  if not self.NativeBridgeSystem then
    _SP.Logger.LogWarn("[NPCEB] PlayerTakeOutWeaponShow, NativeBridgeSystem is nil")
    return
  end
  self.NativeBridgeSystem:SpecialEnterBattle()
end

function s_BW_NPCEB_Manager:ApplyFieldEffects(battleFieldInfo, BattleFieldID)
  _SP.Logger.LogFormat("[NPCEB] ApplyFieldEffects, BattleFieldID:%d", BattleFieldID)
  if not BattleFieldID or 0 == BattleFieldID then
    return
  end
  local FieldEffectCollector = self.ParentSubModule:GetOtherSubModule("FieldEffectCollector")
  if not FieldEffectCollector then
    return
  end
  local AffixIDList = {}
  FieldEffectCollector:GetBattleFieldAffixList(BattleFieldID, AffixIDList)
  if #AffixIDList > 0 then
    _SP.Logger.LogFormat("[NPCEB] ApplyFieldEffects, BattleFieldID:%d, AffixCount:%d, AffixIDs:[%s]", BattleFieldID, #AffixIDList, table.concat(AffixIDList, ","))
    for _, AffixID in ipairs(AffixIDList) do
      battleFieldInfo.OverrideAffixIDs:Add(AffixID)
    end
  end
  local MonsterIDList = {}
  local SpawnGroupList = {}
  FieldEffectCollector:GetExtraBattleMonsterList(BattleFieldID, MonsterIDList, SpawnGroupList)
  if #MonsterIDList > 0 then
    _SP.Logger.LogFormat("[NPCEB] ApplyFieldEffects, BattleFieldID:%d, ExtraMonsterCount:%d, MonsterIDs:[%s]", BattleFieldID, #MonsterIDList, table.concat(MonsterIDList, ","))
    for i, MonsterID in ipairs(MonsterIDList) do
      local monsterInfo = UE.FSPBattleMonsterParam()
      monsterInfo.MonsterID = MonsterID
      monsterInfo.SpawnGroup = SpawnGroupList[i]
      monsterInfo.MonsterBornMode = UE.ESPMonsterBornMode.ActiveBorn
      monsterInfo.UseTransform = monsterInfo.SpawnGroup == nil
      battleFieldInfo.MonsterParams:Add(monsterInfo)
    end
  end
end

local function _FmtBornMode(mode)
  if mode == UE.ESPMonsterBornMode.HitBorn then
    return "Hit"
  end
  if mode == UE.ESPMonsterBornMode.ActiveBorn then
    return "Active"
  end
  if mode == UE.ESPMonsterBornMode.ExposeBorn then
    return "Expose"
  end
  return tostring(mode)
end

function s_BW_NPCEB_Manager:_LogBattleFieldDispatch(siteName, battleFieldInfo, areaID)
  if not battleFieldInfo then
    return
  end
  local monsterDigest = {}
  local monsterCount = battleFieldInfo.MonsterParams and battleFieldInfo.MonsterParams:Length() or 0
  for i = 1, monsterCount do
    local m = battleFieldInfo.MonsterParams:Get(i)
    table.insert(monsterDigest, string.format("%s/%s", tostring(m.MonsterID), _FmtBornMode(m.MonsterBornMode)))
  end
  local affixDigest = {}
  local affixCount = battleFieldInfo.OverrideAffixIDs and battleFieldInfo.OverrideAffixIDs:Length() or 0
  for i = 1, affixCount do
    table.insert(affixDigest, tostring(battleFieldInfo.OverrideAffixIDs:Get(i)))
  end
  local monsterInBattleWaveDigest = {}
  local monsterInBattleWaveCount = battleFieldInfo.MonsterInBattleWave and battleFieldInfo.MonsterInBattleWave:Length() or 0
  for i = 1, monsterInBattleWaveCount do
    table.insert(monsterInBattleWaveDigest, tostring(battleFieldInfo.MonsterInBattleWave:Get(i)))
  end
  _SP.Logger.LogWithGFrameNumber("[NPCEB] %s Dispatch | downstream AreaID=%s LevelID=%s MonsterLevel=%s AttrScaleID=%s HasRateMap=%s StartImm=%s Monsters=%d[%s] Affixes=%d[%s] MonsterInBattleWave=%d[%s] ContinuousFightCount=%s", siteName, tostring(areaID), tostring(battleFieldInfo.BattleLevelID), tostring(battleFieldInfo.MonsterLevel), tostring(battleFieldInfo.MonsterAttributeScaleID), tostring(battleFieldInfo.MonsterAttributeRateMap ~= nil), tostring(battleFieldInfo.StartBattleImmediately), monsterCount, table.concat(monsterDigest, ","), affixCount, table.concat(affixDigest, ","), monsterInBattleWaveCount, table.concat(monsterInBattleWaveDigest, ","), tostring(battleFieldInfo.ContinuousFightCount))
end

function s_BW_NPCEB_Manager:_BuildBattleFieldInfo(extraMonsterParams)
  local ctx = self.OverrideContext or self:_NewEmptyOverrideContext()
  local info = UE.FSPGameBattleAreaParam()
  if ctx.BattleFieldID then
    info.BattleLevelID = ctx.BattleFieldID
  end
  if ctx.OverrideMonsterLevel then
    info.MonsterLevel = ctx.OverrideMonsterLevel
  end
  if ctx.MonsterAttributeRateMap then
    info.MonsterAttributeRateMap = ctx.MonsterAttributeRateMap
  end
  info.MonsterAttributeScaleID = ctx.MonsterAttributeScaleID or -1
  if ctx.StartBattleImmediately ~= nil then
    info.StartBattleImmediately = ctx.StartBattleImmediately
  end
  if ctx.MonsterInBattleWave then
    info.MonsterInBattleWave = ctx.MonsterInBattleWave
  end
  if nil ~= ctx.ContinuousFightCount then
    info.ContinuousFightCount = ctx.ContinuousFightCount
  end
  if extraMonsterParams then
    for _, mp in ipairs(extraMonsterParams) do
      info.MonsterParams:Add(mp)
    end
  end
  self:ApplyFieldEffects(info, ctx.BattleFieldID)
  return info
end

function s_BW_NPCEB_Manager:_StartBattleAreaCore(siteName, areaID, monsterParams)
  if not areaID then
    _SP.Logger.LogError("[NPCEB] %s, areaID is nil, cannot start battle area", siteName)
    return false
  end
  local BattleAreaModule = self.ParentSubModule:GetOtherSubModule("BattleAreaSubModule")
  if not BattleAreaModule then
    _SP.Logger.LogError("[NPCEB] %s, BattleAreaModule is nil, cannot start battle area", siteName)
    return false
  end
  local battleFieldInfo = self:_BuildBattleFieldInfo(monsterParams)
  self:_LogBattleFieldDispatch(siteName, battleFieldInfo, areaID)
  if self._battleUniqueID and self._battleUniqueID > 0 then
    local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
    if BattleFieldModule then
      BattleFieldModule:SetUniqueBattleID(self._battleUniqueID)
      _SP.Logger.LogWithGFrameNumber("[NPCEB] %s | SetUniqueBattleID=%d", siteName, self._battleUniqueID)
    else
      _SP.Logger.LogWarn("[NPCEB] %s | BattleFieldModule nil, cannot SetUniqueBattleID=%d", siteName, self._battleUniqueID)
    end
  end
  if BattleAreaModule:StartBattleAreaWithParam(areaID, battleFieldInfo) then
    _SP.Logger.LogWithGFrameNumber("[NPCEB] %s Success | AreaID=%s", siteName, tostring(areaID))
    return true
  end
  _SP.Logger.LogError("[NPCEB] %s Failed | AreaID=%s", siteName, tostring(areaID))
  return false
end

function s_BW_NPCEB_Manager:StartBattleAreaAt(InBattleAreaID)
  _SP.Logger.LogWithGFrameNumber("[NPCEB] StartBattleAreaAt | AreaID=%s", tostring(InBattleAreaID))
  local BattleAreaModule = self.ParentSubModule:GetOtherSubModule("BattleAreaSubModule")
  if not BattleAreaModule then
    return false
  end
  if not self.OverrideContext.BattleFieldID then
    self.OverrideContext.BattleFieldID = BattleAreaModule:GetBattleFieldID(self.CurrentBattleAreaID)
  end
  local ctx = self.OverrideContext
  if not ctx.BattleFieldID and not ctx.OverrideMonsterLevel then
    return false
  end
  return self:_StartBattleAreaCore("StartBattleAreaAt", InBattleAreaID, nil)
end

function s_BW_NPCEB_Manager:StartBattleAreaWithFlow(WorldNPCID)
  _SP.Logger.LogWithGFrameNumber("[NPCEB] StartBattleAreaWithFlow | WorldNPCID=%s", tostring(WorldNPCID))
  if not self.NPCManager then
    _SP.Logger.LogError("[NPCEB] StartBattleAreaWithFlow, NPCManager is nil, cannot start battle area with flow")
    return false
  end
  local BattleFieldSubModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if BattleFieldSubModule and self.EnterBattleConfigID then
    BattleFieldSubModule:SetEnterBattleConfigID(self.EnterBattleConfigID)
  end
  local feetloc, rotation = PositionSelector:GetMonsterInitTransform(self.NPCDataCache, self.EnterBattleContext)
  local monsterInfo = UE.FSPBattleMonsterParam()
  monsterInfo.MonsterID = self.BattleMonsterID
  monsterInfo.FlowNPCLocation = feetloc
  monsterInfo.FlowNPCRotation = rotation
  monsterInfo.MonsterBornMode = UE.ESPMonsterBornMode.ExposeBorn
  return self:_StartBattleAreaCore("StartBattleAreaWithFlow", self.CurrentBattleAreaID, {monsterInfo})
end

function s_BW_NPCEB_Manager:StartBattleAreaWithPatrol(NPCMonsterIDs, BattleMonsterIDs)
  _SP.Logger.LogWithGFrameNumber("[NPCEB] StartBattleAreaWithPatrol | NPCMonsterIDs=%s", table.concat(NPCMonsterIDs, ","))
  local monsterParams = {}
  if BattleMonsterIDs and #BattleMonsterIDs > 0 then
    for i, NPCMonsterID in ipairs(NPCMonsterIDs) do
      local monsterInfo = UE.FSPBattleMonsterParam()
      monsterInfo.MonsterID = BattleMonsterIDs[i]
      monsterInfo.FlowNPCLocation = self.NPCManager:GetNPCFeetLocation(NPCMonsterID)
      monsterInfo.FlowNPCRotation = self.NPCManager:GetNPCRotation(NPCMonsterID)
      monsterInfo.MonsterBornMode = 1 == i and self.EnterBattleContext.AttackHitType and UE.ESPMonsterBornMode.HitBorn or UE.ESPMonsterBornMode.ActiveBorn
      monsterParams[#monsterParams + 1] = monsterInfo
    end
  end
  return self:_StartBattleAreaCore("StartBattleAreaWithPatrol", self.CurrentBattleAreaID, monsterParams)
end

function s_BW_NPCEB_Manager:GetNPCLocAndRot(NPCInstanceID)
  if NPCInstanceID and self.NPCManager:IsNPCValid(NPCInstanceID) == true then
    local location = self.NPCManager:GetNPCLocation(NPCInstanceID)
    local feetlocation = self.NPCManager:GetNPCFeetLocation(NPCInstanceID)
    local rotation = self.NPCManager:GetNPCRotation(NPCInstanceID)
    return location, rotation, feetlocation
  end
  if self.NPCDataCache == nil then
    _SP.Logger.LogError("[NPCEB] GetNPCLocAndRot, NPC %s not found, and no cache", tostring(self.NPCInstanceID))
    return nil, nil
  end
  return self.NPCDataCache.location, self.NPCDataCache.rotation, self.NPCDataCache.feetlocation
end

function s_BW_NPCEB_Manager:NotifyNPCFlowManagerStartBattle()
  if self.NPCFlowManager then
    self.NPCFlowManager:SetEnteringBattle(true)
  elseif not self.bHasLoggedNPCFlowWarn then
    _SP.Logger.LogWarn("[NPCEB] NotifyNPCFlowManagerStartBattle, NPCFlowManager is nil, Please ensure you really don't need NPC Flow. Otherwise this is an error.")
    self.bHasLoggedNPCFlowWarn = true
  end
end

function s_BW_NPCEB_Manager:SetForceBigPassive(bForce)
  self.bForceBigPassive = bForce
  self.bForceLittlePassive = nil
end

function s_BW_NPCEB_Manager:SetForceLittlePassive(bForce)
  self.bForceLittlePassive = bForce
  self.bForceBigPassive = nil
end

function s_BW_NPCEB_Manager:NotifyBattleSuccessForOuterSys()
  if self.CurrentBattleInfo.ClusterID and self.CurrentBattleInfo.ClusterType then
    self.CurrentBattleInfo.bNeedNotifyNPCMonsterBattleResult = true
  end
  if self.EnterBattleContext.ExposedNPCID then
    self.CurrentBattleInfo.bNeedNotifyNPCFlowBattleResult = true
  end
end

function s_BW_NPCEB_Manager:PlayExposeNPCHitGE(geFieldName)
  local behavior = self.CurrentExposeReaction or _SP.DataManager.DataEnumTypeConfig.NPCExposeReactionType.None
  local subExposeReaction = self.CurrentExposeSubReaction or _SP.DataManager.DataEnumTypeConfig.NPCExposeSubReactionType.Default
  local reactionConfig = self:GetSubModuleOtherSystem("ConfigReader"):GetExposeReactionGEConfig(behavior, subExposeReaction)
  if not reactionConfig then
    _SP.Logger.LogWarn("[NPCEB][Reaction] PlayExposeNPCHitGE: no config for reactionType=%d, skip", behavior)
    return false
  end
  local geID = reactionConfig[geFieldName]
  _SP.Logger.LogWithGFrameNumber("[NPCEB][Reaction] PlayExposeNPCHitGE dispatch: type=%d, geID=%d", behavior, geID or 0)
  if not geID or 0 == geID then
    return false
  end
  local RoleManager = self:GetSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    return false
  end
  local loc = self.NPCManager:GetNPCFeetLocation(self.NPCInstanceID)
  local rot = self.NPCManager:GetNPCRotation(self.NPCInstanceID)
  local UE_Transform = _SP.TypeConversion.NewTransform(loc, rot)
  RoleManager:PlayGameEffectAt(geID, UE_Transform, UE.ESPGameEffectCallType.SPGECall_RoleManager_NPCExpose, false)
end

function s_BW_NPCEB_Manager:InitializeExposeEnterBattleConfig()
  if self.bExposeEnterBattleConfigInitialized then
    return true
  end
  if self.NativeBridgeSystem == nil then
    _SP.Logger.LogError("[NPCEB] NativeBridgeSystem is unavailable")
    return false
  end
  local bSuccess = self.NativeBridgeSystem:InitializeExposeEnterBattleConfig()
  if bSuccess then
    self.bExposeEnterBattleConfigInitialized = true
    _SP.Logger.LogFormat("[NPCEB] Expose enter battle config initialized")
  else
    _SP.Logger.LogError("[NPCEB] Native expose config initialization failed")
  end
  return bSuccess
end

function s_BW_NPCEB_Manager:IsRoleTransitioning()
  if not self.NativeBridgeSystem then
    _SP.Logger.LogWarn("[NPCEB] IsRoleTransitioning: NativeBridgeSystem is nil")
    return true
  end
  return self.NativeBridgeSystem:IsRoleTransitioning()
end

return s_BW_NPCEB_Manager
