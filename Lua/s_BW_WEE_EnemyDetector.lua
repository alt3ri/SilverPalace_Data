local s_BW_WEE_EnemyDetector = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TargetInfo = {}
TargetInfo.__index = TargetInfo
local EncounterRequestMode = {Auto = 1, Input = 2}

local function GetEncounterRequestModeName(RequestMode)
  if RequestMode == EncounterRequestMode.Auto then
    return "Auto"
  elseif RequestMode == EncounterRequestMode.Input then
    return "Input"
  end
  return "Invalid"
end

function TargetInfo:New()
  local instance = {
    NPCType = 0,
    InstanceID = 0,
    Position = _SP.BaseType.FVector:new(0, 0, 0),
    AvatarID = 0,
    bAvailable = false
  }
  setmetatable(instance, TargetInfo)
  return instance
end

function TargetInfo:SetTarget(NPCType, InstanceID, Position, AvatarID)
  if Position then
    self.Position.x = Position.X or Position.x or 0
    self.Position.y = Position.Y or Position.y or 0
    self.Position.z = Position.Z or Position.z or 0
  else
    self.Position.x = 0
    self.Position.y = 0
    self.Position.z = 0
  end
  local bChanged = self.NPCType ~= NPCType or self.InstanceID ~= InstanceID
  if not bChanged then
    return false
  end
  if 0 == NPCType or 0 == InstanceID then
    self.NPCType = 0
    self.InstanceID = 0
    self.bAvailable = false
    return true
  end
  self.NPCType = NPCType
  self.InstanceID = InstanceID
  self.AvatarID = AvatarID
  return bChanged
end

function TargetInfo:SetAvailable(bAvailable)
  local bChanged
  if 0 == self.NPCType or 0 == self.InstanceID then
    bChanged = self.bAvailable ~= false
    self.bAvailable = false
    return bChanged
  end
  bChanged = self.bAvailable ~= bAvailable
  if not bChanged then
    return false
  end
  self.bAvailable = bAvailable
  return bChanged
end

function TargetInfo:GetAvailableTarget()
  if 0 == self.NPCType or 0 == self.InstanceID then
    return nil
  end
  if not self.bAvailable then
    return nil
  end
  return self.NPCType, self.InstanceID, self.Position, self.AvatarID
end

function TargetInfo:Clear()
  local bChanged = self:SetTarget(0, 0, nil, 0)
  return bChanged
end

function s_BW_WEE_EnemyDetector:GM_TogglePatrolEncounterAvailable()
  self.GM_bDisablePatrolEncounter = not self.GM_bDisablePatrolEncounter
  return not self.GM_bDisablePatrolEncounter
end

function s_BW_WEE_EnemyDetector:RefreshEncounterState()
  local State = self.EncounterState
  State.bRoleStateBlocked, State.WorldState, State.bWorldStateOK, State.bIsRiding, State.bWithWings, State.bIsFlying, State.bStableRiding, State.bIsNormalLoco = self.QueryEncounterState(self.CharacterInfoFacade)
  State.bCanStartBattle = self.WorldEnemyEncounter:CanStartBattle()
  return State
end

function s_BW_WEE_EnemyDetector:CanAutoEncounter(State)
  local bCanEncounter = State.bIsNormalLoco and State.bCanStartBattle and State.bWorldStateOK or State.bStableRiding
  return bCanEncounter and not State.bIsFlying and not State.bRoleStateBlocked and not self.GM_bDisablePatrolEncounter and self.bPatrolEncounterEnabled
end

function s_BW_WEE_EnemyDetector:CanInputEncounter(State)
  return State.bIsNormalLoco and State.bCanStartBattle and State.bWorldStateOK and not State.bRoleStateBlocked and not State.bIsRiding
end

function s_BW_WEE_EnemyDetector:EnsureGameplaySystemPipeline()
  if self.GameplaySystemHandle ~= nil then
    return true
  end
  local GameplaySystemDispatcher = self.GameplaySystemDispatcher or self:GetOtherSubModule("GameplaySystemDispatcher")
  if nil == GameplaySystemDispatcher then
    return false
  end
  local SystemType = _SP.SystemFunctionController.Config.SystemFunctionType.PatrolEncounterBattle
  self.GameplaySystemDispatcher = GameplaySystemDispatcher
  self.GameplaySystemHandle = GameplaySystemDispatcher:RequestSystemPipeline(SystemType)
  if self.GameplaySystemHandle == nil then
    self.GameplaySystemDispatcher = nil
    return false
  end
  self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
  self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
  self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare)
  self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
  _SP.Logger.Log("[WEE][Detect][GSD] pipeline registered for PatrolEncounterBattle")
  return true
end

function s_BW_WEE_EnemyDetector:RequestEncounterEvaluation(RequestMode, NPCInstanceID, NPCType)
  local Request = {
    Mode = RequestMode,
    NPCInstanceID = NPCInstanceID,
    NPCType = NPCType
  }
  if RequestMode == EncounterRequestMode.Input or self.PendingEncounterRequest == nil then
    self.PendingEncounterRequest = Request
  end
  if not self:EnsureGameplaySystemPipeline() then
    local PendingRequest = self.PendingEncounterRequest
    self.PendingEncounterRequest = nil
    local bStarted = self:ExecuteEncounterEvaluation(PendingRequest)
    _SP.Logger.LogFormat("[WEE][Detect][GSD] unavailable, immediate evaluation | Mode=%s Started=%s", GetEncounterRequestModeName(PendingRequest and PendingRequest.Mode), tostring(bStarted))
    return bStarted, true
  end
  local GameplaySystemDispatcher = self.GameplaySystemDispatcher
  local SystemType = _SP.SystemFunctionController.Config.SystemFunctionType.PatrolEncounterBattle
  if GameplaySystemDispatcher:CheckHasSystemStartedOrQueued(SystemType) then
    return true, false
  end
  GameplaySystemDispatcher:PushRequest(SystemType, {}, _SP.SystemFunctionController.Config.GameplayExclusivity.None)
  GameplaySystemDispatcher:Start()
  _SP.Logger.LogFormat("[WEE][Detect][GSD] request submitted | Mode=%s", GetEncounterRequestModeName(RequestMode))
  return true, false
end

function s_BW_WEE_EnemyDetector:ExecuteEncounterEvaluation(Request)
  if nil == Request then
    _SP.Logger.LogWarn("[WEE][Detect][GSD] discarded | request is nil")
    return false
  end
  local RequestMode = Request.Mode
  local State = self:RefreshEncounterState()
  if RequestMode == EncounterRequestMode.Auto then
    if not self:CanAutoEncounter(State) then
      _SP.Logger.LogFormat("[WEE][Detect][GSD] Auto discarded | NL=%s CSB=%s WS=%s Riding=%s GM=%s Enabled=%s", tostring(State.bIsNormalLoco), tostring(State.bCanStartBattle), tostring(State.WorldState), tostring(State.bIsRiding), tostring(self.GM_bDisablePatrolEncounter), tostring(self.bPatrolEncounterEnabled))
      return false
    end
    local NPCInstanceID = self.QueryPatrolRequest()
    if not NPCInstanceID or NPCInstanceID <= 0 then
      _SP.Logger.Log("[WEE][Detect][GSD] Auto discarded | no current patrol request")
      self.LastPatrolReqID = 0
      self.LastPatrolReqFailedID = 0
      return false
    end
    local bStarted = self.WorldEnemyEncounter:TryStartBattle_Patrol(NPCInstanceID, false)
    if not bStarted then
      self.LastPatrolReqID = 0
      self.LastPatrolReqFailedID = 0
    end
    _SP.Logger.LogFormat("[WEE][Detect][GSD] Auto evaluated | NPCInstID=%d Started=%s", NPCInstanceID, tostring(bStarted))
    return bStarted
  elseif RequestMode == EncounterRequestMode.Input then
    if not self:CanInputEncounter(State) then
      _SP.Logger.LogFormat("[WEE][Detect][GSD] Input discarded | NL=%s CSB=%s WS=%s Riding=%s", tostring(State.bIsNormalLoco), tostring(State.bCanStartBattle), tostring(State.WorldState), tostring(State.bIsRiding))
      return false
    end
    local NPCInstanceID = Request.NPCInstanceID
    local NPCType = Request.NPCType
    if not NPCInstanceID or NPCInstanceID <= 0 then
      _SP.Logger.Log("[WEE][Detect][GSD] Input discarded | key-time target is invalid")
      return false
    end
    local bStarted = false
    if 1 == NPCType then
      bStarted = self.WorldEnemyEncounter:TryStartBattle_Expose(NPCInstanceID)
    elseif 2 == NPCType then
      bStarted = self.WorldEnemyEncounter:TryStartBattle_Patrol(NPCInstanceID, true)
    end
    _SP.Logger.LogFormat("[WEE][Detect][GSD] Input evaluated | NPCType=%s NPCInstID=%d Started=%s", tostring(NPCType), NPCInstanceID, tostring(bStarted))
    return bStarted
  end
  _SP.Logger.LogWarn("[WEE][Detect][GSD] discarded | invalid request mode")
  return false
end

function s_BW_WEE_EnemyDetector:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  OutActivePrepareParams.ExecuteAll = true
end

function s_BW_WEE_EnemyDetector:OnGameSystemActiveStart(Params)
  local Request = self.PendingEncounterRequest
  self.PendingEncounterRequest = nil
  self:ExecuteEncounterEvaluation(Request)
  if self.GameplaySystemHandle then
    self.GameplaySystemHandle:OnSystemActiveFinished()
    self.GameplaySystemHandle:TryExit()
  end
end

function s_BW_WEE_EnemyDetector:OnGameSystemDeActivePrepare(Params, OutDeActivePrepareParams)
end

function s_BW_WEE_EnemyDetector:OnGameSystemDeActiveStart(Params)
  if self.GameplaySystemHandle then
    self.GameplaySystemHandle:OnSystemDeActiveFinished()
  end
end

function s_BW_WEE_EnemyDetector:OnFastCoreTick(DeltaTime)
  local EncounterState = self:RefreshEncounterState()
  local bCanEncounterPatrol = self:CanAutoEncounter(EncounterState)
  if bCanEncounterPatrol then
    local MonsterNPCInstanceID = self.QueryPatrolRequest()
    if MonsterNPCInstanceID and MonsterNPCInstanceID > 0 then
      if self.LastPatrolReqID ~= MonsterNPCInstanceID then
        _SP.Logger.LogFormat("[WEE][Detect] PatrolReq RECEIVED | NPCInstID=%d", MonsterNPCInstanceID)
        self.LastPatrolReqID = MonsterNPCInstanceID
        self.LastPatrolReqFailedID = 0
        local bRequested, bImmediate = self:RequestEncounterEvaluation(EncounterRequestMode.Auto)
        if bImmediate and bRequested then
          return
        elseif bRequested then
          self.LastPatrolReqFailedID = 0
        elseif self.LastPatrolReqFailedID ~= MonsterNPCInstanceID then
          _SP.Logger.LogFormat("[WEE][Detect] PatrolReq GSD REQUEST FAILED | NPCInstID=%d", MonsterNPCInstanceID)
          self.LastPatrolReqFailedID = MonsterNPCInstanceID
        end
      end
    elseif self.LastPatrolReqID and self.LastPatrolReqID > 0 then
      _SP.Logger.LogFormat("[WEE][Detect] PatrolReq CLEARED | LastID=%d", self.LastPatrolReqID)
      self.LastPatrolReqID = 0
      self.LastPatrolReqFailedID = 0
    end
  elseif self.LastPatrolReqID and self.LastPatrolReqID > 0 then
    if not self.LastPatrolReqCondRejectLogged then
      local Reject = self.GM_bDisablePatrolEncounter and "GM_DISABLED" or EncounterState.bRoleStateBlocked and "RoleStateBlocked" or not EncounterState.bCanStartBattle and "CanStartBattle=false" or not EncounterState.bIsNormalLoco and "NotNormalLocomotion" or not EncounterState.bWorldStateOK and string.format("WorldState=%s", tostring(EncounterState.WorldState)) or "UnknownReject"
      _SP.Logger.LogFormat("[WEE][Detect] PatrolReq DROPPED | LastID=%d Reason=%s | NL=%s CSB=%s WS=%s Riding(Stable=%s,Trans=%s) GM=%s", self.LastPatrolReqID, Reject, tostring(EncounterState.bIsNormalLoco), tostring(EncounterState.bCanStartBattle), tostring(EncounterState.WorldState), tostring(EncounterState.bStableRiding), tostring(self.RoleManager:IsTransitingRidingState()), tostring(self.GM_bDisablePatrolEncounter))
      self.LastPatrolReqCondRejectLogged = true
    end
    self.LastPatrolReqID = 0
    self.LastPatrolReqFailedID = 0
  end
  if bCanEncounterPatrol then
    self.LastPatrolReqCondRejectLogged = false
  end
  if not self.bActive then
    return
  end
  local bCanStartFightByExpose = self:CanInputEncounter(EncounterState)
  local Out_NPCInstanceID, Out_NPCType, Out_UE_UIOffset, Out_NPCAvatarID = 0, 0, nil, 0
  if bCanStartFightByExpose then
    Out_NPCInstanceID, Out_NPCType, Out_UE_UIOffset, Out_NPCAvatarID = self.QueryAttackableNPC(self.FilterRadius, self.bDrawDebug)
  end
  local TargetChanged = self.TargetInfo:SetTarget(Out_NPCType, Out_NPCInstanceID, Out_UE_UIOffset, Out_NPCAvatarID)
  local AvailableChanged = self.TargetInfo:SetAvailable(bCanStartFightByExpose)
  if TargetChanged or AvailableChanged then
    _SP.Logger.LogFormat("[WEE][Detect] Target | NPCType=%d InstID=%d Pos=(%s) Available=%s (TargetChg=%s AvailChg=%s)", self.TargetInfo.NPCType, self.TargetInfo.InstanceID, tostring(self.TargetInfo.Position), tostring(self.TargetInfo.bAvailable), tostring(TargetChanged), tostring(AvailableChanged))
    self.OnSelectableTargetStateChangeDelegate:Broadcast(self.TargetInfo.InstanceID, self.TargetInfo.bAvailable, self.TargetInfo.Position)
  end
  if self.InputKey_QueryAttack then
    self.InputKey_QueryAttack = false
    if not bCanStartFightByExpose then
      _SP.Logger.LogFormat("[WEE][Detect] Input REJECTED | NoScan Reason=bCanStartFightByExpose=false | NL=%s CSB=%s WS=%s Riding=%s", tostring(EncounterState.bIsNormalLoco), tostring(EncounterState.bCanStartBattle), tostring(EncounterState.WorldState), tostring(EncounterState.bIsRiding))
    elseif Out_NPCInstanceID and Out_NPCInstanceID > 0 then
      if 1 == Out_NPCType or 2 == Out_NPCType then
        local bRequested, bImmediate = self:RequestEncounterEvaluation(EncounterRequestMode.Input, Out_NPCInstanceID, Out_NPCType)
        if bRequested then
          if bImmediate then
            _SP.Logger.Log("[WEE][Detect] Input immediate fallback evaluated")
          else
            _SP.Logger.LogFormat("[WEE][Detect] Input GSD REQUESTED | NPCType=%s NPCInstID=%d", tostring(Out_NPCType), Out_NPCInstanceID)
          end
          return
        end
      else
        _SP.Logger.LogFormat("[WEE][Detect] Input REJECTED | NPCInstID=%d NPCType=%s (unsupported type)", Out_NPCInstanceID, tostring(Out_NPCType))
      end
    else
      _SP.Logger.LogFormat("[WEE][Detect] Input REJECTED | NoTarget (FindAttackableNPC returned nil/0)")
    end
  end
  local NPCType, InstanceID, Offset, AvatarID = self.TargetInfo:GetAvailableTarget()
  local NavModule = (InstanceID or self.CurrentNavID) and _SP.ModuleManager:GetSubModule("NavigationSubModule")
  if NavModule then
    if self.CurrentNavID and InstanceID ~= self.CurrentNavID then
      NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.Encounter, self.CurrentNavID)
      self.CurrentNavID = nil
    end
    if not self.CurrentNavID and InstanceID and AvatarID then
      local NavParam = NavModule:GetNavParam()
      NavParam.WorldID = _SP.ModuleManager:GetSubModule("WorldRegionModule"):GetCurrentWorldID()
      NavParam.bAutoExitNav = false
      NavParam.bTrackOnBorder = false
      NavParam.ConsumerID = AvatarID
      NavParam.SocketName = ""
      NavParam.OffsetLocationX = Offset.x
      NavParam.OffsetLocationY = Offset.y
      NavParam.OffsetLocationZ = Offset.z
      NavParam.FunctionConsumerType = 1 == NPCType and UE.ESPActorType.e_at_Pedestrian or UE.ESPActorType.e_at_PatrolNPC
      NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.Encounter, InstanceID, NavParam)
      self.CurrentNavID = InstanceID
    end
  end
end

function s_BW_WEE_EnemyDetector:OnConstruct(waitingList)
  self.FilterRadius = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_FocusConfig, "FocusDistance")) or 500
  self.bDrawDebug = false
  self.OnSelectableTargetStateChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TargetInfo = TargetInfo:New()
  self.EncounterState = {}
  self.PendingEncounterRequest = nil
  self.GameplaySystemDispatcher = nil
  self.GameplaySystemHandle = nil
end

function s_BW_WEE_EnemyDetector:OnInitialize(waitingList)
  self.WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if not self.WorldEnemyEncounter then
    _SP.Logger:LogError("s_BW_WEE_EnemyDetector:OnInitialize: WorldEnemyEncounter is nil!")
    return
  end
  self.RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  if not self.RoleManager then
    _SP.Logger:LogError("s_BW_WEE_EnemyDetector:OnInitialize: RoleManager is nil!")
    return
  end
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  self.CharacterInfoFacade = GameSystemManager and GameSystemManager:GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if not self.CharacterInfoFacade then
    _SP.Logger.LogError("s_BW_WEE_EnemyDetector:OnInitialize: CharacterInfoFacade is nil!")
    return
  end
  self.QueryEncounterState = self.CharacterInfoFacade.GetEncounterState_CPP
  self.QueryAttackableNPC = UE.USPGameTraceSystem.FindAttackableNPC_CPP
  self.QueryPatrolRequest = UE.USPGameTraceSystem.GetNPCMonsterRequestFightWithPlayer_CPP
  if not self:EnsureGameplaySystemPipeline() then
    _SP.Logger.LogWarn("[WEE][Detect][GSD] GameplaySystemDispatcher is nil")
  end
  _SP.ModuleManager:GetSubModule("InputSystem"):BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.EnterAbsorb, true, self, self.OnLKeyPress)
  _SP.ModuleManager:GetSubModule("InputSystem"):BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.EnterAbsorb, false, self, self.OnLKeyRelease)
  self.LastPatrolReqID = 0
  self.LastPatrolReqFailedID = 0
  self.LastPatrolReqCondRejectLogged = false
  self.bPatrolEncounterEnabled = true
  self.OnFastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  self:SetSystemEnabled(true)
  self:RegisterSystemFunctionHandle()
end

function s_BW_WEE_EnemyDetector:OnInitializeNetworkData(waitingList)
end

function s_BW_WEE_EnemyDetector:OnActive()
end

function s_BW_WEE_EnemyDetector:OnClear(waitingList)
end

function s_BW_WEE_EnemyDetector:OnUnInitialize()
  self.QueryEncounterState = nil
  self.CharacterInfoFacade = nil
  self.QueryAttackableNPC = nil
  self.QueryPatrolRequest = nil
  self.GM_bDisablePatrolEncounter = nil
  self.PendingEncounterRequest = nil
  self:SetSystemEnabled(false)
  self:UnRegisterSystemFunctionHandle()
  _SP.ModuleManager:GetSubModule("InputSystem"):UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, true, self)
  _SP.ModuleManager:GetSubModule("InputSystem"):UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, false, self)
  if self.OnFastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    self.OnFastCoreTickHandle = nil
  end
  if self.GameplaySystemDispatcher then
    self.GameplaySystemDispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.PatrolEncounterBattle)
  end
  self.GameplaySystemHandle = nil
  self.GameplaySystemDispatcher = nil
end

function s_BW_WEE_EnemyDetector:OnSystemStateChanged(bDisabled)
  if bDisabled then
    self:SetSystemEnabled(false)
  else
    self:SetSystemEnabled(true)
  end
end

function s_BW_WEE_EnemyDetector:RegisterSystemFunctionHandle()
  if _SP.SystemFunctionController then
    self.SystemControlHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.FastExpose)
    if self.SystemControlHandle then
      self.SystemControlHandle:RegisterOnSystemFunctionEnable(self, self.EnableSystem)
      self.SystemControlHandle:RegisterOnSystemFunctionDisable(self, self.DisableSystem)
    end
    self.PatrolEncounterHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.PatrolEncounterBattle)
    if self.PatrolEncounterHandle then
      self.PatrolEncounterHandle:RegisterOnSystemFunctionEnable(self, self.EnablePatrolEncounter)
      self.PatrolEncounterHandle:RegisterOnSystemFunctionDisable(self, self.DisablePatrolEncounter)
    end
  end
end

function s_BW_WEE_EnemyDetector:UnRegisterSystemFunctionHandle()
  if self.SystemControlHandle then
    self.SystemControlHandle:UnRegisterOnSystemFunctionEnable()
    self.SystemControlHandle:UnRegisterOnSystemFunctionDisable()
    self.SystemControlHandle = nil
  end
  if self.PatrolEncounterHandle then
    self.PatrolEncounterHandle:UnRegisterOnSystemFunctionEnable()
    self.PatrolEncounterHandle:UnRegisterOnSystemFunctionDisable()
    self.PatrolEncounterHandle = nil
  end
end

function s_BW_WEE_EnemyDetector:EnableSystem()
  self:SetSystemEnabled(true)
end

function s_BW_WEE_EnemyDetector:DisableSystem()
  self:SetSystemEnabled(false)
end

function s_BW_WEE_EnemyDetector:EnablePatrolEncounter()
  self.bPatrolEncounterEnabled = true
end

function s_BW_WEE_EnemyDetector:DisablePatrolEncounter()
  self.bPatrolEncounterEnabled = false
end

function s_BW_WEE_EnemyDetector:SetSystemEnabled(bEnabled)
  if self.bActive == bEnabled then
    return
  end
  _SP.Logger.LogFormat("[WEE][Detect] Active | %s -> %s", tostring(self.bActive), tostring(bEnabled))
  if bEnabled then
    self.bActive = true
  else
    self.bActive = false
    self:ClearInputFlag()
    self.LastPatrolReqID = 0
    self.LastPatrolReqFailedID = 0
  end
  if not self.bActive then
    self.TargetInfo:Clear()
    _SP.Logger.LogFormat("[WEE][Detect] Target | CLEARED on Deactivate (NPCType=0 InstID=0 Available=false)")
    self.OnSelectableTargetStateChangeDelegate:Broadcast(self.TargetInfo.InstanceID, self.TargetInfo.bAvailable, self.TargetInfo.Position)
  end
  if self.CurrentNavID then
    local NavModule = _SP.ModuleManager:GetSubModule("NavigationSubModule")
    if NavModule then
      NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.Encounter, self.CurrentNavID)
    end
    self.CurrentNavID = nil
  end
end

function s_BW_WEE_EnemyDetector:ClearInputFlag()
  self.InputKey_QueryAttack = false
end

function s_BW_WEE_EnemyDetector:OnLKeyPress()
  if not self.bActive then
    return
  end
  self.InputKey_QueryAttack = true
end

function s_BW_WEE_EnemyDetector:OnLKeyRelease()
end

return s_BW_WEE_EnemyDetector
