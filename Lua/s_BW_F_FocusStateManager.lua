local s_BW_F_FocusStateManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MAX_ELAPSED_TIME = 86400
local m_exp = math.exp
local ActiveStateNode = {}
local StateNode = {}
StateNode.__index = StateNode
local StateNodeType = {Normal = 0, Exclusive = 1}

function StateNode:New(name, nodeType)
  local obj = {
    Name = name,
    NodeType = nodeType or StateNodeType.Normal,
    Parent = nil,
    bIsActive = false,
    OnEnter = nil,
    OnExit = nil,
    OnUpdate = nil,
    elapsedTime = 0,
    Transitions = {},
    ProfilerInfo_OnEnter = string.format("FocusStateManager.Node[%q]:OnEnter", name),
    ProfilerInfo_OnUpdate = string.format("FocusStateManager.Node[%q]:OnUpdate", name),
    ProfilerInfo_OnExit = string.format("FocusStateManager.Node[%q]:OnExit", name)
  }
  setmetatable(obj, self)
  return obj
end

function StateNode:SetExclusive(bIsExclusive)
  self.NodeType = bIsExclusive and StateNodeType.Exclusive or StateNodeType.Normal
end

function StateNode:AddTransition(targetStateNode, condition)
  local NewTransition = {
    SourceNodeName = self.Name,
    Target = targetStateNode,
    ProfilerInfo_TransitionsInfo = string.format("FocusStateManager.Transition[%q->%q]", self.Name, targetStateNode.Name)
  }
  
  function NewTransition.Condition()
    local result = condition()
    return result
  end
  
  self.Transitions[#self.Transitions + 1] = NewTransition
  targetStateNode.Parent = self
end

function StateNode:Exit()
  if not self.bIsActive then
    return
  end
  for _, transition in ipairs(self.Transitions) do
    transition.Target:Exit()
  end
  if self.OnExit then
    self.OnExit()
  end
  self.elapsedTime = 0
  self.bIsActive = false
  ActiveStateNode[self.Name] = nil
  _SP.Logger.LogFormat("s_BW_F_FocusStateManager.StateNode:Exit %s", self.Name)
end

function StateNode:Update(deltaTime)
  if not self.bIsActive then
    self.bIsActive = true
    ActiveStateNode[self.Name] = true
    if self.OnEnter then
      self.OnEnter()
    end
  end
  self.elapsedTime = math.min(self.elapsedTime + deltaTime, MAX_ELAPSED_TIME)
  if self.OnUpdate then
    self.OnUpdate(deltaTime)
  end
  local NextTransition
  for _, transition in ipairs(self.Transitions) do
    if transition.Target.NodeType == StateNodeType.Exclusive and transition.Target.bIsActive and transition.Condition() then
      NextTransition = transition
      break
    end
  end
  if nil == NextTransition then
    for i, transition in ipairs(self.Transitions) do
      if (transition.Target.NodeType ~= StateNodeType.Exclusive or not transition.Target.bIsActive) and transition.Condition() then
        NextTransition = transition
        break
      end
    end
  end
  for _, transition in ipairs(self.Transitions) do
    if transition.Target.bIsActive and transition ~= NextTransition then
      transition.Target:Exit()
    end
  end
  return NextTransition and NextTransition.Target:Update(deltaTime) or self
end

function s_BW_F_FocusStateManager:GetStateInfo(fieldName)
  if self.StateInfo[fieldName] ~= nil then
    return self.StateInfo[fieldName]
  end
  return nil
end

function s_BW_F_FocusStateManager:OnConstruct(waitingList)
  self.PostProcessing = tonumber(self:GetSubModule():FindObserveConstConfig("PostProcessing") or 0.3)
  self.CapturePickUpTime = self.ParentSubModule:FindFocusConstConfig("CapturePickUpTime") or 0
  self.AbsorbAndCaptureActivationDelay = self.ParentSubModule:FindFocusConstConfig("AbsorbAndCaptureActivationDelay") or 0
  self.FocusStateBlendInTime = self.ParentSubModule:FindFocusConstConfig("FocusStateEnterTime") or 0
  self.AbsorbFXAppearTime = self.ParentSubModule:FindFocusConstConfig("AbsorbFXAppearTime") or 0.2
  self.AbsorbFXBlendInTime = self.ParentSubModule:FindFocusConstConfig("AbsorbFXBlendInTime") or 0.2
  self.CaptureFXAppearTime = self.ParentSubModule:FindFocusConstConfig("CaptureFXAppearTime") or 0.2
  self.CaptureFXBlendInTime = self.ParentSubModule:FindFocusConstConfig("CaptureFXBlendInTime") or 0.2
  self.AbsorbDistance = self.ParentSubModule:FindFocusConstConfig("AbsorbDistance") or 1000
  self.AbsorbRadius = self.ParentSubModule:FindFocusConstConfig("AbsorbRadius") or 200
  self.AbsorbConeApexOffset = self.ParentSubModule:FindFocusConstConfig("AbsorbConeApexOffset") or 0
  self.AbsorbConeLeftOffset = self.ParentSubModule:FindFocusConstConfig("AbsorbConeLeftOffset") or 0
  self.AbsorbedValueAudioKey = 0
  self.Delegate_OnAbsorbedValueAdd = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnAbsorbedValueMinus = _SP.DeclarationUtil.LuaDelegate()
  self.MaxAbsorbedValue = self.ParentSubModule:FindFocusConstConfig("MaxAbsorbedValue") or 1200
  self.ObserveAbsorbedValueCost = self.ParentSubModule:FindFocusConstConfig("ObserveAbsorbedValueCost") or 100
  self.FocusAbsorbedValueCost = self.ParentSubModule:FindFocusConstConfig("FocusAbsorbedValueCost") or 10
  self.AbsorbedValueRecovery = self.ParentSubModule:FindFocusConstConfig("AbsorbedValueRecovery") or 300
  self.ExitAndEnterFocusTimeInterval = self.ParentSubModule:FindFocusConstConfig("ExitAndEnterFocusTimeInterval") or 0.3
  self.CurrentAbsorbedValue = self.MaxAbsorbedValue
  self.elapsedTimeSinceExitFocusParent = nil
  self.StateNode = StateNode
  self.StateInfo = {}
  self.AudioLauncher = {}
  self.OperationSensitivity = {Focus = 1, Action = 1}
  self:SetOperationSensitivity(self.SubModuleConfig.FocusStateType.Focus, tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "MobileObserveSensitivityCoefficient")) or 1)
  self:SetOperationSensitivity(self.SubModuleConfig.FocusStateType.Action, tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "MobilePhysicsGrabSensitivityCoefficient")) or 1)
  self.MultiCastDelegate_OnExposeMonster = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAbsorbStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnObserveProgressChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCaptureStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetReconnectingEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.OnReconnecting)
  self.NetReconnectAckEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.ReconnectAck)
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self.InputListenerSystem = self:GetSubModuleOtherSystem("InputListener")
end

function s_BW_F_FocusStateManager:OnInitialize()
  self:InitFocusStateTree()
  self.ExposeModule = self:GetOtherSubModule("ExposeModule")
  if self.ExposeModule then
    self.ExposeSys = self.ExposeModule:GetSubModuleSystem("Expose")
    self.ObserveFinishDelegateHandle = self.ExposeSys.MultiCastDelegate_OnProgressReachMax:Register(self, self.OnObserveFinished)
  else
    _SP.Logger.LogError("s_BW_F_FocusStateManager:OnInitialize ExposeModule is nil")
  end
  if _SP.ModuleManager:GetSubModule("RoleManager") and _SP.ModuleManager:GetSubModule("RoleManager"):GetSubModuleSystem("CharacterOperatorSystem") then
    _SP.ModuleManager:GetSubModule("RoleManager"):GetSubModuleSystem("CharacterOperatorSystem").onCurrentCharacterChangedEvent:Register(self, self.OnActiveCharacterChanged)
  end
  self.audioIDHaveRequested = {}
  for _, audioEventID in pairs(self.SubModuleConfig.AudioEventIDMap) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioEventID)
    self.audioIDHaveRequested[audioEventID] = true
  end
  ActiveStateNode = {}
  self.ActiveStateNode = ActiveStateNode
  self.StateInfo = {
    IsAbsorbing = false,
    ObservingNPCInstanceID = nil,
    AdsorbingInteractingObjectInstanceID = nil,
    IsCaptureHolding = false,
    IsKeepHolding = false
  }
  self.bCaptureEnabled = true
  self.bObserveEnabled = true
  self.bExposeEnabled = true
  self.bEnterBattleFocusBlocked = false
  self.SettingChangeHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnSettingChanged)
  self.InputDeviceChangeHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:RegisterSystemFunctionHandle()
  self:SetSystemEnabled()
end

function s_BW_F_FocusStateManager:OnActive(waitingList)
end

function s_BW_F_FocusStateManager:OnClear(waitingList)
  if self.NetReconnectingEventID ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnectingEventID)
    self.NetReconnectingEventID = nil
  end
  if nil ~= self.NetReconnectAckEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnectAckEventID)
    self.NetReconnectAckEventID = nil
  end
  if nil ~= self.NetOnEstablishEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
    self.NetOnEstablishEventID = nil
  end
end

function s_BW_F_FocusStateManager:OnUnInitialize()
  _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.SettingChangeHandle)
  self.SettingChangeHandle = nil
  _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangeHandle)
  self.InputDeviceChangeHandle = nil
  self:SetSystemDisabled()
  self:UnRegisterSystemFunctionHandle()
  if self.ObserveFinishDelegateHandle and self.ExposeSys then
    self.ExposeSys.MultiCastDelegate_OnProgressReachMax:UnRegister(self.ObserveFinishDelegateHandle)
    self.ObserveFinishDelegateHandle = nil
  end
  if self.CharacterChangeHandle then
    if _SP.ModuleManager:GetSubModule("RoleManager") and _SP.ModuleManager:GetSubModule("RoleManager"):GetSubModuleSystem("CharacterOperatorSystem") then
      _SP.ModuleManager:GetSubModule("RoleManager"):GetSubModuleSystem("CharacterOperatorSystem").onCurrentCharacterChangedEvent:UnRegister(self.CharacterChangeHandle)
    end
    self.CharacterChangeHandle = nil
  end
  if nil ~= self.audioIDHaveRequested then
    for k, v in pairs(self.audioIDHaveRequested) do
      _SP.AudioUtil.ReleaseAudioEventAsset(k)
    end
    self.audioIDHaveRequested = nil
  end
  self:ClearAllOperationSensitivity()
  self.RootNode:Exit()
  self.RootNode = nil
  self.PreHeatNode = nil
  self.FocusParentNode = nil
  self.bEnterBattleFocusBlocked = false
  self.StateInfo = nil
  self.ActiveStateNode = {}
  self.InputListenerSystem = nil
  self.InputSystemSubModule = nil
end

function s_BW_F_FocusStateManager:InitFocusStateTree()
  self.NodeDefine = {
    ROOT = "ROOT",
    IDLE = "IDLE",
    PREHEAT = "PREHEAT",
    FOCUS_PARENT = "FOCUS_PARENT",
    FOCUS = "FOCUS",
    ACTION = "ACTION",
    POST_FIRE = "POST_FIRE",
    OBSERVE = "OBSERVE",
    OBSERVE_NPC = "OBSERVE_NPC",
    OBSERVE_ANY = "OBSERVE_ANY",
    CAPTURE_PARENT = "CAPTURE_PARENT",
    CAPTURE = "CAPTURE",
    HOLD = "HOLD",
    ABSORB = "ABSORB",
    FIRE = "FIRE",
    EXPOSED = "EXPOSED"
  }
  self.RootNode = StateNode:New(self.NodeDefine.ROOT)
  self.RootNode.bIsActive = true
  local IdleNode = StateNode:New(self.NodeDefine.IDLE)
  local PreHeatNode = StateNode:New(self.NodeDefine.PREHEAT)
  local FocusParentNode = StateNode:New(self.NodeDefine.FOCUS_PARENT)
  self.PreHeatNode = PreHeatNode
  self.FocusParentNode = FocusParentNode
  local FocusNode = StateNode:New(self.NodeDefine.FOCUS)
  local ActionNode = StateNode:New(self.NodeDefine.ACTION, StateNodeType.Exclusive)
  local FireNode = StateNode:New(self.NodeDefine.FIRE)
  local PostFire = StateNode:New(self.NodeDefine.POST_FIRE, StateNodeType.Exclusive)
  local ObserveNode = StateNode:New(self.NodeDefine.OBSERVE)
  local ObserveAnyNode = StateNode:New(self.NodeDefine.OBSERVE_ANY)
  local ObserveNPCNode = StateNode:New(self.NodeDefine.OBSERVE_NPC, StateNodeType.Exclusive)
  local ExposedNode = StateNode:New(self.NodeDefine.EXPOSED)
  local CaptureParentNode = StateNode:New(self.NodeDefine.CAPTURE_PARENT)
  local CaptureNode = StateNode:New(self.NodeDefine.CAPTURE)
  local HoldNode = StateNode:New(self.NodeDefine.HOLD)
  local AbsorbNode = StateNode:New(self.NodeDefine.ABSORB)
  
  function IdleNode.OnEnter()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:IdleNode.OnEnter")
  end
  
  function IdleNode.OnUpdate(deltaTime)
    if self.elapsedTimeSinceExitFocusParent then
      self.elapsedTimeSinceExitFocusParent = math.min(self.elapsedTimeSinceExitFocusParent + deltaTime, self.ExitAndEnterFocusTimeInterval)
    end
  end
  
  function IdleNode.OnExit()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:IdleNode.OnExit")
  end
  
  function PreHeatNode.OnEnter()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:PreHeatNode.OnEnter")
  end
  
  function PreHeatNode.OnUpdate(deltaTime)
  end
  
  function PreHeatNode.OnExit()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:PreHeatNode.OnExit")
    self:ClearFocus()
  end
  
  function FocusParentNode.OnEnter()
    self.elapsedTimeSinceExitFocusParent = nil
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:FocusParentNode.OnEnter")
    _SP.WorldStateSystem:OnFocusStart()
    self:RoleManagerRequestFocus()
    self:GetSubModuleOtherSystem("TraceChecker"):InitFocusTrace()
  end
  
  function FocusParentNode.OnUpdate(deltaTime)
  end
  
  function FocusParentNode.OnExit()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:FocusParentNode.OnExit")
    self:RoleManagerExitFocus()
    _SP.WorldStateSystem:OnFocusEnd()
    self:ClearFocus()
    self:ClearAllOperationSensitivity()
    self.elapsedTimeSinceExitFocusParent = 0
  end
  
  function FocusNode.OnEnter()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:FocusNode.OnEnter")
    _SP.AudioUtil.PlayAudioAt2DSync(self.SubModuleConfig.AudioEventIDMap.Sys_UI_Interact_Screen_Focus_On)
    self:ApplyOperationSensitivity(self.SubModuleConfig.FocusStateType.Focus)
    self:StartFocusTimeDilation()
    self.ExposeModule:StartObserveBar()
  end
  
  function FocusNode.OnExit()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:FocusNode.OnExit")
    self:ClearOperationSensitivity(self.SubModuleConfig.FocusStateType.Focus)
    if not FireNode.NPCInstanceIDToFire then
      _SP.AudioUtil.PlayAudioAt2DSync(self.SubModuleConfig.AudioEventIDMap.Sys_UI_Interact_Screen_Focus_Off)
    end
    self:CancelFocusTimeDilation()
    self.ExposeModule:EndObserveBar()
  end
  
  function ActionNode.OnEnter()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:ActionNode.OnEnter")
    self:ApplyOperationSensitivity(self.SubModuleConfig.FocusStateType.Action)
    local RoleManager = self:GetOtherSubModule("RoleManager")
    if nil ~= RoleManager then
      RoleManager:RequestAbsorb(self.AbsorbFXAppearTime, self.AbsorbFXBlendInTime)
    else
      _SP.Logger.LogWarn("s_BW_Foc_AbsorbSystem:ActionNode.OnEnter RoleManager is nil, cannot request Absorb")
      return
    end
  end
  
  function ActionNode.OnUpdate()
    if ActionNode.elapsedTime < self.AbsorbAndCaptureActivationDelay then
      return
    end
    local InteractingObjectSubModule = self:GetOtherSubModule("InteractingObjectSubModule")
    if nil ~= InteractingObjectSubModule then
      local DeviceType, AccDelta = UE.EHardwareDevicePrimaryType.Unspecified, 0
      if self.InputListenerSystem then
        DeviceType, AccDelta = self.InputListenerSystem:GetCaptureAimInfo()
      end
      local bInCaptureHolding, CaptureID, bKeepHolding = InteractingObjectSubModule:InteractingObjectActionIn(DeviceType, AccDelta)
      self.StateInfo.IsCaptureHolding = bInCaptureHolding
      self.StateInfo.IsAbsorbing = not bInCaptureHolding
      self.StateInfo.IsKeepHolding = bKeepHolding
      if true == bInCaptureHolding then
        HoldNode.HoldingInteractingObjInstanceID = CaptureID
      elseif nil ~= HoldNode.HoldingInteractingObjInstanceID then
        HoldNode.HoldingInteractingObjInstanceID = nil
        self:ClearFocus()
      end
    end
  end
  
  function ActionNode.OnExit()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:ActionNode.OnExit")
    self:ClearOperationSensitivity(self.SubModuleConfig.FocusStateType.Action)
    local RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
    if nil ~= RoleManagerSubModule then
      RoleManagerSubModule:ExitActionState(self.ActionOutCmd_ThrowOut)
    end
    local InteractingObjectSubModule = self:GetOtherSubModule("InteractingObjectSubModule")
    if nil ~= InteractingObjectSubModule then
      if self.ActionOutCmd_ThrowOut then
        InteractingObjectSubModule:InteractingObjectActionThrowOut()
        self.AudioLauncher[self.SubModuleConfig.AudioEventSlot.CAPTURE_END] = self.SubModuleConfig.AudioEventIDMap.Capture_ThrowOut
        self.ActionOutCmd_ThrowOut = false
        self.StateInfo.IsKeepHolding = false
      else
        InteractingObjectSubModule:InteractingObjectActionOut()
      end
    end
  end
  
  function PostFire.OnEnter()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:PostFire.OnEnter")
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:PostFire: Has Locked the entrance to the FocusNode, until WorldState enter PreFight or Fight")
    if self:GetOtherSubModule("WorldEnemyEncounter") and self:GetOtherSubModule("WorldEnemyEncounter"):TryStartBattle_Expose(FireNode.NPCInstanceIDToFire) then
      self.MultiCastDelegate_OnExposeMonster:Broadcast(FireNode.NPCInstanceIDToFire)
      _SP.Logger.LogFormat("s_BW_F_FocusStateManager:PostFire.OnEnter, Start battle with NPCInstanceID: %d", FireNode.NPCInstanceIDToFire)
    else
      _SP.Logger.LogWarn("s_BW_F_FocusStateManager:PostFire.OnEnter, Failed to start battle with NPCInstanceID: %d", FireNode.NPCInstanceIDToFire)
    end
    FireNode.NPCInstanceIDToFire = nil
    self:ClearFocus()
  end
  
  function PostFire.OnUpdate(deltaTime)
    if self:IsFightingWorldState() then
      PostFire.bHolding = false
    end
  end
  
  function PostFire.OnExit()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:PostFire.OnExit")
  end
  
  function ObserveNode.OnEnter()
    ObserveNode.SmoothedSurveyProgress = 0
  end
  
  function ObserveNode.OnUpdate(deltaTime)
    self.OnObserveProgressChanged:Broadcast(ObserveAnyNode.CurrentObservingID or 0, ObserveAnyNode.SurveyProgress)
  end
  
  function ObserveNode.OnExit()
    ObserveNode.SmoothedSurveyProgress = 0
    self.OnObserveProgressChanged:Broadcast(ObserveAnyNode.CurrentObservingID or 0, 0)
  end
  
  function ObserveAnyNode.OnEnter()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:ObserveAnyNode.OnEnter")
    FocusNode:SetExclusive(true)
    self.StateInfo.AdsorbingInteractingObjectInstanceID = ObserveAnyNode.CurrentObservingID
  end
  
  function ObserveAnyNode.OnUpdate(deltaTime)
  end
  
  function ObserveAnyNode.OnExit()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:ObserveAnyNode.OnExit")
    FocusNode:SetExclusive(false)
    local InteractingObjectSubModule = self:GetOtherSubModule("InteractingObjectSubModule")
    if nil ~= InteractingObjectSubModule then
      InteractingObjectSubModule:InteractingObjectSurveyOut()
    end
    ObserveAnyNode.CurrentObservingID = nil
    ObserveAnyNode.SurveyProgress = 0
    self.StateInfo.AdsorbingInteractingObjectInstanceID = nil
  end
  
  function ObserveNPCNode.OnEnter()
    FocusNode:SetExclusive(true)
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:ObserveNPCNode.OnEnter")
    _SP.AudioUtil.PlayAudioAt2DSync(self.SubModuleConfig.AudioEventIDMap.OnObserveNPC)
    _SP.AudioUtil.PlayAudioAt2DSync(self.SubModuleConfig.AudioEventIDMap.Sys_UI_Interact_Screen_Unmask_On)
    self:StartObserveTimeDilation()
    local roleManager = self:GetOtherSubModule("RoleManager")
    if nil ~= roleManager then
      roleManager:StartExpose()
    end
    ObserveNPCNode.ObservingNPCInstanceID = ObserveNPCNode.TracedNPCInstanceID
    local NPCFlowSubModule = self:GetOtherSubModule("NPCFlow")
    if nil == NPCFlowSubModule then
      _SP.Logger.LogError("s_BW_E_Expose:GetNPCGroupID NPCFlowSubModule is nil")
      return
    end
    NPCFlowSubModule:SetAllNPCMarkVisibility(false)
    local NPCType
    if ObserveNPCNode.TracedNPCType == UE.ESPActorType.e_at_Pedestrian then
      NPCType = NPCFlowSubModule:GetNPCType(ObserveNPCNode.ObservingNPCInstanceID)
    elseif ObserveNPCNode.TracedNPCType == UE.ESPActorType.e_at_SceneNPC then
      NPCType = _SP.DataManager.DataEnumTypeConfig.NPCMarkType.Plot
    end
    self.ExposeModule:StartObserve(ObserveNPCNode.ObservingNPCInstanceID, NPCType)
    self.StateInfo.ObservingNPCInstanceID = ObserveNPCNode.ObservingNPCInstanceID
  end
  
  function ObserveNPCNode.OnUpdate(deltaTime)
    self.ExposeModule:ObserveTick(deltaTime)
  end
  
  function ObserveNPCNode.OnExit()
    FocusNode:SetExclusive(false)
    _SP.AudioUtil.PlayAudioAt2DSync(self.SubModuleConfig.AudioEventIDMap.OnEndObserveNPC)
    self:CancelObserveTimeDilation()
    self.ExposeModule:EndObserve()
    _SP.AudioUtil.PlayAudioAt2DSync(self.SubModuleConfig.AudioEventIDMap.AKE_Stop_Sys_UI_Interact_Screen_Unmask_PCT_LP)
    local roleManager = self:GetOtherSubModule("RoleManager")
    if nil ~= roleManager then
      roleManager:ExitExpose()
    end
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:ObserveNodeNPC.OnExit")
    local NPCFlowSubModule = self:GetOtherSubModule("NPCFlow")
    if nil == NPCFlowSubModule then
      _SP.Logger.LogError("s_BW_E_Expose:GetNPCGroupID NPCFlowSubModule is nil")
      return
    end
    NPCFlowSubModule:SetAllNPCMarkVisibility(true)
    ObserveNPCNode.ObservingNPCInstanceID = nil
    self.StateInfo.ObservingNPCInstanceID = nil
  end
  
  function CaptureParentNode.OnEnter()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:CaptureParentNode.OnEnter")
    self.AudioLauncher[self.SubModuleConfig.AudioEventSlot.CAPTURE_START] = self.SubModuleConfig.AudioEventIDMap.Capture_Start
  end
  
  function CaptureParentNode.OnUpdate(deltaTime)
  end
  
  function CaptureParentNode.OnExit()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:CaptureParentNode.OnExit")
  end
  
  function ExposedNode.OnEnter()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:ExposedNode.OnEnter")
    _SP.AudioUtil.PlayAudioAt2DSync(self.SubModuleConfig.AudioEventIDMap.Sys_UI_Interact_Screen_Unmask_Danger)
    local currentTraceID
    currentTraceID = ObserveNPCNode.ObservingNPCInstanceID
    if currentTraceID then
      self:GetOtherSubModule("RoleManager"):PlayNPCBeExposedGameEffect(36011, currentTraceID)
    end
  end
  
  function ExposedNode.OnUpdate(deltaTime)
  end
  
  function ExposedNode.OnExit()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:ExposedNode.OnExit")
    local RoleManager = self:GetOtherSubModule("RoleManager")
    if RoleManager then
      RoleManager:StopNPCBeExposedGameEffect()
    end
    self:ClearFocus()
  end
  
  function FireNode.OnEnter()
    FireNode.NPCInstanceIDToFire = ObserveNPCNode.ObservingNPCInstanceID
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:FireNode.OnEnter")
  end
  
  function FireNode.OnExit()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:FireNode.OnExit")
  end
  
  function CaptureNode.OnEnter()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:CaptureNode.OnEnter")
    self.OnCaptureStateChanged:Broadcast(true, self.StateInfo.IsKeepHolding)
  end
  
  function CaptureNode.OnExit()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:CaptureNode.OnExit")
    self.StateInfo.IsCaptureHolding = false
    self.OnCaptureStateChanged:Broadcast(false, self.StateInfo.IsKeepHolding)
  end
  
  function HoldNode.OnEnter()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:HoldNode.OnEnter")
    local RoleManager = self:GetOtherSubModule("RoleManager")
    if nil ~= RoleManager then
      RoleManager:RequestCapture(HoldNode.HoldingInteractingObjInstanceID, 0, self.CaptureFXBlendInTime)
    end
    self.AudioLauncher[self.SubModuleConfig.AudioEventSlot.CAPTURE_START] = self.SubModuleConfig.AudioEventIDMap.Capture_Start
    self.bHasEnteredHoldNode = true
  end
  
  function HoldNode.OnExit()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:HoldNode.OnExit")
    HoldNode.HoldingInteractingObjInstanceID = nil
    self.bHasEnteredHoldNode = false
    _SP.AudioUtil.PlayAudioAt2DSync(self.SubModuleConfig.AudioEventIDMap.Capture_StopLoop)
    self.AudioLauncher[self.SubModuleConfig.AudioEventSlot.CAPTURE_END] = self.SubModuleConfig.AudioEventIDMap.Capture_End
  end
  
  function AbsorbNode.OnEnter()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:AbsorbNode.OnEnter")
    self.AudioLauncher[self.SubModuleConfig.AudioEventSlot.ABSORB_START] = self.SubModuleConfig.AudioEventIDMap.Absorbed_Start
    self.StateInfo.IsAbsorbing = true
    self.OnAbsorbStateChanged:Broadcast(true)
  end
  
  function AbsorbNode.OnExit()
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:AbsorbNode.OnExit")
    local InteractingObjectSubModule = self:GetOtherSubModule("InteractingObjectSubModule")
    if nil ~= InteractingObjectSubModule then
      InteractingObjectSubModule:InteractingObjectAbsorbedOut()
    end
    _SP.AudioUtil.PlayAudioAt2DSync(self.SubModuleConfig.AudioEventIDMap.Absorbed_StopLoop)
    self.AudioLauncher[self.SubModuleConfig.AudioEventSlot.ABSORB_END] = self.SubModuleConfig.AudioEventIDMap.Absorbed_End
    self.StateInfo.IsAbsorbing = false
    self.OnAbsorbStateChanged:Broadcast(false)
  end
  
  self.RootNode:AddTransition(IdleNode, function()
    return self.bSystemEnabled
  end)
  IdleNode:AddTransition(PostFire, function()
    return FireNode.NPCInstanceIDToFire or PostFire.bHolding
  end)
  IdleNode:AddTransition(PreHeatNode, function()
    if self.bEnterBattleFocusBlocked then
      self:ClearFocus()
      return false
    end
    if self.bCharacterChanged then
      self.bCharacterChanged = nil
      self:ClearFocus()
      return false
    end
    if self.elapsedTimeSinceExitFocusParent and self.elapsedTimeSinceExitFocusParent < self.ExitAndEnterFocusTimeInterval then
      self:ClearInputFlag()
      return false
    end
    if not self:IsWorldStateNormalOrFocus() then
      self:ClearInputFlag()
      return false
    end
    if not self:GetOtherSubModule("RoleManager"):IsCharacterInNormalLocomotion() then
      self:ClearInputFlag()
      return false
    end
    if (not self.InputPasskey_Focus or self:IsRidingState()) and (not (self.InputPasskey_Focus and self:IsRidingState() and _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.RideObserve)) or not _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.SystemFunctionController.Config.SystemFunctionType.RideObserve)) and (not self.InputPasskey_Action or self:IsRidingState()) and not self.bHasEnteredHoldNode then
      self:ClearInputFlag()
      return false
    end
    return true
  end)
  PreHeatNode:AddTransition(FocusParentNode, function()
    if PreHeatNode.elapsedTime < self.FocusStateBlendInTime then
      return false
    end
    if not ((not self.InputPasskey_Focus or self.bObserveEnabled) and (not (self.InputPasskey_Action or self.bHasEnteredHoldNode) or self:IsRidingState() or self.bCaptureEnabled)) or self:CheckCanExposeMonster() and not self.bExposeEnabled then
      self:ClearInputFlag()
      return false
    end
    return true
  end)
  FocusParentNode:AddTransition(ActionNode, function()
    local bPass = (self.InputPasskey_Action or self.bHasEnteredHoldNode) and not self:IsRidingState()
    if bPass and not self.bCaptureEnabled then
      if not self._bCaptureBlockLogged then
        _SP.Logger.LogFormat("s_BW_F_FocusStateManager: ACTION blocked by SystemFunctionController (Capture disabled)")
        self._bCaptureBlockLogged = true
      end
      return false
    end
    return bPass
  end)
  ActionNode:AddTransition(CaptureNode, function()
    return self.StateInfo.IsCaptureHolding == true
  end)
  ActionNode:AddTransition(AbsorbNode, function()
    return self.StateInfo.IsAbsorbing == true
  end)
  CaptureNode:AddTransition(HoldNode, function()
    return HoldNode.HoldingInteractingObjInstanceID
  end)
  FocusParentNode:AddTransition(FocusNode, function()
    if self.InputPasskey_Focus and not self.bObserveEnabled then
      if not self._bObserveBlockLogged then
        _SP.Logger.LogFormat("s_BW_F_FocusStateManager: FOCUS blocked by SystemFunctionController (Observe disabled)")
        self._bObserveBlockLogged = true
      end
      return false
    end
    return self.InputPasskey_Focus
  end)
  FocusNode:AddTransition(ObserveNPCNode, function()
    if not (self.CurrentAbsorbedValue > 0) then
      return false
    end
    local TraceType, TracedID = self:GetSubModuleOtherSystem("TraceChecker"):NPCTrace(ObserveNPCNode.ObservingNPCInstanceID)
    if not TracedID or TracedID <= 0 then
      return false
    end
    ObserveNPCNode.TracedNPCType = TraceType
    ObserveNPCNode.TracedNPCInstanceID = TracedID
    return TracedID > 0 and (ObserveNPCNode.ObservingNPCInstanceID == nil and true or ObserveNPCNode.ObservingNPCInstanceID == TracedID)
  end)
  FocusNode:AddTransition(ObserveNode, function()
    return true
  end)
  ObserveNode:AddTransition(ObserveAnyNode, function()
    local InteractingObjectSubModule = self:GetOtherSubModule("InteractingObjectSubModule")
    if nil ~= InteractingObjectSubModule then
      ObserveAnyNode.CurrentObservingID, ObserveAnyNode.SurveyProgress = InteractingObjectSubModule:InteractingObjectSurveyIn()
      self.StateInfo.AdsorbingInteractingObjectInstanceID = ObserveAnyNode.CurrentObservingID
    end
    return nil ~= ObserveAnyNode.CurrentObservingID
  end)
  ObserveNPCNode:AddTransition(ExposedNode, function()
    local bPass = self.ExposeSys:CheckCanExposeMonster()
    if bPass and not self.bExposeEnabled then
      if not self._bExposeBlockLogged then
        _SP.Logger.LogFormat("s_BW_F_FocusStateManager: EXPOSED blocked by SystemFunctionController (Expose disabled)")
        self._bExposeBlockLogged = true
      end
      return false
    end
    return bPass
  end)
  ExposedNode:AddTransition(FireNode, function()
    local bPass = not self:IsRidingState() and self.InputPasskey_Fire
    return bPass
  end)
end

function s_BW_F_FocusStateManager:OnCoreTick(DeltaTime)
  self:ResetCachedFlags()
  local currentNode = self.RootNode:Update(DeltaTime)
  for k, v in pairs(self.AudioLauncher) do
    if nil ~= v then
      _SP.AudioUtil.PlayAudioAt2DSync(v)
      self.AudioLauncher[k] = nil
    end
  end
  self:TickAbsorbedValue(DeltaTime, currentNode.Name)
end

function s_BW_F_FocusStateManager:OnLKeyPressed(FunctionCallFrom)
  if self.bEnterBattleFocusBlocked then
    return
  end
  if not self:IsWorldStateNormalOrFocus() then
    return
  end
  if self.ActiveStateNode[self.NodeDefine.OBSERVE_ANY] then
    return
  end
  _SP.Logger.LogFormat("s_BW_F_FocusStateManager:OnLKeyPressed FunctionCallFrom=%s", FunctionCallFrom)
  if self.ActiveStateNode[self.NodeDefine.EXPOSED] then
    self.InputPasskey_Fire = true
  elseif self.ActiveStateNode[self.NodeDefine.FOCUS] then
    self.InputPasskey_Focus = false
  elseif self.ActiveStateNode[self.NodeDefine.ACTION] then
    self.InputPasskey_Action = false
    self.bHasEnteredHoldNode = false
    self.ActionOutCmd_ThrowOut = true
  else
    self.InputPasskey_Action = true
  end
end

function s_BW_F_FocusStateManager:OnLKeyReleased(FunctionCallFrom)
  if self:IsWorldStateNormalOrFocus() then
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:OnLKeyReleased FunctionCallFrom=%s", FunctionCallFrom)
  end
  self.InputPasskey_Action = false
end

function s_BW_F_FocusStateManager:OnRKeyPressed(FunctionCallFrom)
  if self.bEnterBattleFocusBlocked then
    return
  end
  if not self:IsWorldStateNormalOrFocus() then
    return
  end
  _SP.Logger.LogFormat("s_BW_F_FocusStateManager:OnRKeyPressed FunctionCallFrom=%s", FunctionCallFrom)
  if self.ActiveStateNode[self.NodeDefine.EXPOSED] then
    self.InputPasskey_Focus = false
  elseif self.ActiveStateNode[self.NodeDefine.ACTION] then
    self.InputPasskey_Action = false
    if not self.StateInfo.IsKeepHolding then
      self.bHasEnteredHoldNode = false
    end
  else
    self.InputPasskey_Focus = true
  end
end

function s_BW_F_FocusStateManager:OnRKeyReleased(FunctionCallFrom)
  if self:IsWorldStateNormalOrFocus() then
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:OnRKeyReleased FunctionCallFrom=%s", FunctionCallFrom)
  end
  if self.ActiveStateNode[self.NodeDefine.EXPOSED] then
  else
    self.InputPasskey_Focus = false
  end
end

function s_BW_F_FocusStateManager:IsWorldStateNormalOrFocus()
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if WorldState == UE.EWorldState.EWS_Normal or WorldState == UE.EWorldState.EWS_Focus then
    return true
  end
  return false
end

function s_BW_F_FocusStateManager:IsFightingWorldState()
  return _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight or _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_PreFight or _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_PostFight
end

function s_BW_F_FocusStateManager:IsPurchasingHouse()
  if self.bIsPurchasingHouse ~= nil then
    return self.bIsPurchasingHouse
  end
  local HouseRegion = _SP.ModuleManager:GetSubModule("HouseRegion")
  if HouseRegion then
    self.bIsPurchasingHouse = HouseRegion:IsPurchasing()
    return self.bIsPurchasingHouse
  end
  return false
end

function s_BW_F_FocusStateManager:IsRidingState()
  if self.bIsRidingState ~= nil then
    return self.bIsRidingState
  end
  local RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
  if nil ~= RoleManagerSubModule then
    self.bIsRidingState = RoleManagerSubModule:IsRidingState()
    return self.bIsRidingState
  end
  return false
end

function s_BW_F_FocusStateManager:RoleManagerRequestFocus()
  local RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
  if nil == RoleManagerSubModule then
    return
  end
  if not RoleManagerSubModule:RequestFocus() then
    return
  end
  if self:IsRidingState() == true then
    _SP.CameraSystem:ActiveStrafeCameraOnVehicle()
  end
end

function s_BW_F_FocusStateManager:RoleManagerExitFocus()
  _SP.Logger.Log("s_BW_Foc_FocusStateFlowSystem:RoleManagerExitFocus bIsExpose : " .. tostring(bIsExpose))
  local RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
  if nil ~= RoleManagerSubModule then
    if self:IsRidingState() == true then
      _SP.CameraSystem:ResetStrafeCameraOnVehicle()
    end
    RoleManagerSubModule:ExitFocus()
  end
end

function s_BW_F_FocusStateManager:StartFocusTimeDilation()
  _SP.Logger.LogWithGFrameNumber("s_BW_Foc_FocusStateFlowSystem:StartFocusTimeDilation")
  local TimeDilationModule = self:GetOtherSubModule("TimeDilation"):GetSubModuleSystem("TimeDilationDriveSystem")
  if TimeDilationModule then
    TimeDilationModule:DriveTimeDilation(_SP.DataManager.DataEnumTypeConfig.TimeDilationDriveType.EnterFocus)
  end
end

function s_BW_F_FocusStateManager:CancelFocusTimeDilation()
  _SP.Logger.LogWithGFrameNumber("s_BW_Foc_FocusStateFlowSystem:CancelFocusTimeDilation")
  local TimeDilationModule = self:GetOtherSubModule("TimeDilation"):GetSubModuleSystem("TimeDilationDriveSystem")
  if TimeDilationModule then
    TimeDilationModule:CancelTimeDilation(_SP.DataManager.DataEnumTypeConfig.TimeDilationDriveType.EnterFocus)
  end
end

function s_BW_F_FocusStateManager:StartObserveTimeDilation()
  _SP.Logger.LogWithGFrameNumber("s_BW_Foc_FocusStateFlowSystem:StartObserveTimeDilation")
  local TimeDilationModule = self:GetOtherSubModule("TimeDilation"):GetSubModuleSystem("TimeDilationDriveSystem")
  if TimeDilationModule then
    TimeDilationModule:DriveTimeDilation(_SP.DataManager.DataEnumTypeConfig.TimeDilationDriveType.FocusNPC)
  end
end

function s_BW_F_FocusStateManager:CancelObserveTimeDilation()
  _SP.Logger.LogWithGFrameNumber("s_BW_Foc_FocusStateFlowSystem:CancelObserveTimeDilation")
  local TimeDilationModule = self:GetOtherSubModule("TimeDilation"):GetSubModuleSystem("TimeDilationDriveSystem")
  if TimeDilationModule then
    TimeDilationModule:CancelTimeDilation(_SP.DataManager.DataEnumTypeConfig.TimeDilationDriveType.FocusNPC)
  end
end

function s_BW_F_FocusStateManager:ClearFocus()
  self:ClearFocusFlag()
  self:ClearInputFlag()
end

function s_BW_F_FocusStateManager:ForceExitFocusImmediately(Reason)
  local bWasInFocusParent = self.FocusParentNode ~= nil and self.FocusParentNode.bIsActive == true or nil ~= self.ActiveStateNode and true == self.ActiveStateNode[self.NodeDefine.FOCUS_PARENT]
  local bWasInPreHeat = nil ~= self.PreHeatNode and true == self.PreHeatNode.bIsActive
  self:ClearFocus()
  if bWasInPreHeat then
    _SP.Logger.LogWithGFrameNumber("s_BW_F_FocusStateManager:ForceExitFocusImmediately reason=%s wasInFocusParent=%s", tostring(Reason), tostring(bWasInFocusParent))
    self.PreHeatNode:Exit()
  end
  return bWasInFocusParent
end

function s_BW_F_FocusStateManager:SetEnterBattleFocusBlocked(bBlocked, Reason)
  local bTarget = true == bBlocked
  if self.bEnterBattleFocusBlocked ~= bTarget then
    self.bEnterBattleFocusBlocked = bTarget
    _SP.Logger.LogWithGFrameNumber("s_BW_F_FocusStateManager:SetEnterBattleFocusBlocked blocked=%s reason=%s", tostring(bTarget), tostring(Reason))
  end
  if bTarget then
    self:ClearFocus()
  end
end

function s_BW_F_FocusStateManager:ClearFocusFlag()
  if self.StateInfo then
    self.StateInfo.IsKeepHolding = false
  end
  self.bHasEnteredHoldNode = false
  self.ActionOutCmd_ThrowOut = false
end

function s_BW_F_FocusStateManager:ClearInputFlag()
  self.InputPasskey_Focus = false
  self.InputPasskey_Action = false
  self.InputPasskey_Fire = false
end

function s_BW_F_FocusStateManager:OnObserveFinished(NPCInstanceID, ObserveMarkType)
  local NPCFlowSubModule = self:GetOtherSubModule("NPCFlow")
  if nil ~= NPCFlowSubModule then
    if NPCFlowSubModule:SetNPCMark(NPCInstanceID, ObserveMarkType) then
      _SP.Logger.LogFormat("s_BW_F_FocusStateManager:OnObserveFinished NPCInstanceID : %q, ObserveMarkType : %q", NPCInstanceID, ObserveMarkType)
    else
      _SP.Logger.LogFormat("s_BW_F_FocusStateManager:Try mark NPCInstanceID : %q, ObserveMarkType : %q failed", NPCInstanceID, ObserveMarkType)
    end
  else
    _SP.Logger.LogWarn("s_BW_F_FocusStateManager:ExposedNode.OnEnter NPCFlowSubModule is nil")
  end
end

function s_BW_F_FocusStateManager:SmoothTo(cur, target, dt, speed)
  if speed <= 0 then
    return target
  end
  local x = speed * dt
  local alpha
  if x < 1.0E-4 then
    alpha = x - 0.5 * x * x
    if alpha < 0 then
      alpha = 0
    end
  else
    alpha = 1 - m_exp(-x)
  end
  local delta = target - cur
  if delta > -1.0E-8 and delta < 1.0E-8 then
    return target
  end
  return cur + delta * alpha
end

function s_BW_F_FocusStateManager:TickAbsorbedValue(DeltaTime, State)
  local OldValue = self.CurrentAbsorbedValue
  local NewValue = OldValue
  if State == self.NodeDefine.OBSERVE_NPC or State == self.NodeDefine.EXPOSED then
    local Cost = self.ObserveAbsorbedValueCost
    local MaxValue = self.MaxAbsorbedValue
    NewValue = math.max(OldValue - Cost * DeltaTime, 0)
    if OldValue ~= NewValue then
      self.CurrentAbsorbedValue = NewValue
      local ObserveConfig = self.ParentSubModule.SubModuleConfig.FocusState.Observe
      self.Delegate_OnAbsorbedValueMinus:ExecuteIfBind(NewValue / MaxValue, ObserveConfig)
    end
    if NewValue <= 0 then
      self:ClearFocus()
    end
  elseif self.ActiveStateNode[self.NodeDefine.FOCUS] then
    local Cost = self.FocusAbsorbedValueCost
    local MaxValue = self.MaxAbsorbedValue
    NewValue = math.max(OldValue - Cost * DeltaTime, 0)
    if OldValue ~= NewValue then
      self.CurrentAbsorbedValue = NewValue
      self.Delegate_OnAbsorbedValueMinus:ExecuteIfBind(NewValue / MaxValue, 0)
    end
  else
    self.AbsorbedValueAudioKey = 1
    local Recovery = self.AbsorbedValueRecovery
    local MaxValue = self.MaxAbsorbedValue
    NewValue = math.min(OldValue + Recovery * DeltaTime, MaxValue)
    if OldValue ~= NewValue then
      self.CurrentAbsorbedValue = NewValue
      self.Delegate_OnAbsorbedValueAdd:ExecuteIfBind(NewValue / MaxValue)
    end
  end
  if self.AbsorbedValueAudioKey > 0 and OldValue > NewValue and NewValue / self.MaxAbsorbedValue <= 0.1 then
    self.AbsorbedValueAudioKey = 0
    _SP.AudioUtil.PlayAudioAt2DSync(self.SubModuleConfig.AudioEventIDMap.OnStaminaLow)
  end
end

function s_BW_F_FocusStateManager:ResetCachedFlags()
  self.bIsRidingState = nil
  self.bIsPurchasingHouse = nil
end

function s_BW_F_FocusStateManager:OnActiveCharacterChanged()
  self.bCharacterChanged = true
end

function s_BW_F_FocusStateManager:SetSystemEnabled()
  if self.bSystemEnabled then
    return
  end
  self:ClearFocus()
  self.bSystemEnabled = true
  self:GetSubModuleOtherSystem("InputListener"):RegisterFocusInputActions()
  _SP.Logger.LogFormat("s_BW_F_FocusStateManager:SetSystemEnabled")
end

function s_BW_F_FocusStateManager:SetSystemDisabled()
  if not self.bSystemEnabled then
    return
  end
  self:ClearFocus()
  self:GetSubModuleOtherSystem("InputListener"):UnRegisterFocusInputActions()
  self.bSystemEnabled = false
  _SP.Logger.LogFormat("s_BW_F_FocusStateManager:SetSystemDisabled")
end

function s_BW_F_FocusStateManager:SetCaptureEnabled()
  self.bCaptureEnabled = true
  self._bCaptureBlockLogged = false
  _SP.Logger.LogFormat("s_BW_F_FocusStateManager:SetCaptureEnabled")
end

function s_BW_F_FocusStateManager:SetCaptureDisabled()
  self.bCaptureEnabled = false
  _SP.Logger.LogFormat("s_BW_F_FocusStateManager:SetCaptureDisabled")
end

function s_BW_F_FocusStateManager:SetObserveEnabled()
  self.bObserveEnabled = true
  self._bObserveBlockLogged = false
  _SP.Logger.LogFormat("s_BW_F_FocusStateManager:SetObserveEnabled")
end

function s_BW_F_FocusStateManager:SetObserveDisabled()
  self.bObserveEnabled = false
  _SP.Logger.LogFormat("s_BW_F_FocusStateManager:SetObserveDisabled")
end

function s_BW_F_FocusStateManager:SetExposeEnabled()
  self.bExposeEnabled = true
  self._bExposeBlockLogged = false
  _SP.Logger.LogFormat("s_BW_F_FocusStateManager:SetExposeEnabled")
end

function s_BW_F_FocusStateManager:SetExposeDisabled()
  self.bExposeEnabled = false
  _SP.Logger.LogFormat("s_BW_F_FocusStateManager:SetExposeDisabled")
end

function s_BW_F_FocusStateManager:OnVehicleStateChanged(VehicleState, MonitorType)
  self:ClearFocus()
end

function s_BW_F_FocusStateManager:RegisterSystemFunctionHandle()
  if _SP.SystemFunctionController then
    self.SystemControlHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.Focus)
    if self.SystemControlHandle then
      self.SystemControlHandle:RegisterOnSystemFunctionEnable(self, self.SetSystemEnabled)
      self.SystemControlHandle:RegisterOnSystemFunctionDisable(self, self.SetSystemDisabled)
    end
    self.SystemControlHandle_Capture = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.Capture)
    if self.SystemControlHandle_Capture then
      self.SystemControlHandle_Capture:RegisterOnSystemFunctionEnable(self, self.SetCaptureEnabled)
      self.SystemControlHandle_Capture:RegisterOnSystemFunctionDisable(self, self.SetCaptureDisabled)
    end
    self.SystemControlHandle_Observe = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.Observe)
    if self.SystemControlHandle_Observe then
      self.SystemControlHandle_Observe:RegisterOnSystemFunctionEnable(self, self.SetObserveEnabled)
      self.SystemControlHandle_Observe:RegisterOnSystemFunctionDisable(self, self.SetObserveDisabled)
    end
    self.SystemControlHandle_Expose = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.Expose)
    if self.SystemControlHandle_Expose then
      self.SystemControlHandle_Expose:RegisterOnSystemFunctionEnable(self, self.SetExposeEnabled)
      self.SystemControlHandle_Expose:RegisterOnSystemFunctionDisable(self, self.SetExposeDisabled)
    end
  end
  local SystemObserverModule = _SP.ModuleManager:GetSubModule("SystemStateObserver")
  if SystemObserverModule then
    self.VehicleStateHandle = SystemObserverModule:RegisterStateChanged(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.VehicleState, self, self.OnVehicleStateChanged)
  end
end

function s_BW_F_FocusStateManager:UnRegisterSystemFunctionHandle()
  if self.SystemControlHandle then
    self.SystemControlHandle:UnRegisterOnSystemFunctionEnable()
    self.SystemControlHandle:UnRegisterOnSystemFunctionDisable()
    self.SystemControlHandle = nil
  end
  if self.SystemControlHandle_Capture then
    self.SystemControlHandle_Capture:UnRegisterOnSystemFunctionEnable()
    self.SystemControlHandle_Capture:UnRegisterOnSystemFunctionDisable()
    self.SystemControlHandle_Capture = nil
  end
  if self.SystemControlHandle_Observe then
    self.SystemControlHandle_Observe:UnRegisterOnSystemFunctionEnable()
    self.SystemControlHandle_Observe:UnRegisterOnSystemFunctionDisable()
    self.SystemControlHandle_Observe = nil
  end
  if self.SystemControlHandle_Expose then
    self.SystemControlHandle_Expose:UnRegisterOnSystemFunctionEnable()
    self.SystemControlHandle_Expose:UnRegisterOnSystemFunctionDisable()
    self.SystemControlHandle_Expose = nil
  end
  local SystemObserverModule = _SP.ModuleManager:GetSubModule("SystemStateObserver")
  if self.VehicleStateHandle and SystemObserverModule then
    SystemObserverModule:UnRegisterStateChanged(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.VehicleState, self.VehicleStateHandle)
    self.VehicleStateHandle = nil
  end
end

function s_BW_F_FocusStateManager:CheckCanExposeMonster()
  if self and self.ExposeSys and self.ActiveStateNode[self.NodeDefine.EXPOSED] then
    return self.ExposeSys:CheckCanExposeMonster()
  end
  return false
end

function s_BW_F_FocusStateManager:OnReconnecting()
  self:SetSystemDisabled()
end

function s_BW_F_FocusStateManager:ReconnectAck()
end

function s_BW_F_FocusStateManager:OnEstablish()
  self:SetSystemEnabled()
end

function s_BW_F_FocusStateManager:SetOperationSensitivity(FocusState, Sensitivity)
  if self.SubModuleConfig.FocusStateType.Focus == FocusState then
    self.OperationSensitivity.Focus = Sensitivity and Sensitivity > 0 and Sensitivity or self.OperationSensitivity.Focus
  elseif self.SubModuleConfig.FocusStateType.Action == FocusState then
    self.OperationSensitivity.Action = Sensitivity and Sensitivity > 0 and Sensitivity or self.OperationSensitivity.Action
  end
end

function s_BW_F_FocusStateManager:GetInputSystemSubModule()
  if self.InputSystemSubModule == nil then
    self.InputSystemSubModule = self:GetOtherSubModule("InputSystem")
  end
  return self.InputSystemSubModule
end

function s_BW_F_FocusStateManager:GetOperationSensitivityConfig(FocusState)
  local FocusStateType = self.SubModuleConfig.FocusStateType
  local ESettingID = _SP.DataManager.DataEnumTypeConfig.ESettingID
  if FocusStateType.Focus == FocusState then
    return "Focus", self.OperationSensitivity.Focus, ESettingID.FocusRSensitivity
  elseif FocusStateType.Action == FocusState then
    return "Absorb", self.OperationSensitivity.Action, ESettingID.FocusLSensitivity
  end
  return nil, nil, nil
end

function s_BW_F_FocusStateManager:OnSettingChanged(ChangedSettingIDs)
  self:RefreshOperationSensitivity(ChangedSettingIDs)
end

function s_BW_F_FocusStateManager:OnInputDeviceChanged()
  self:RefreshOperationSensitivity()
end

function s_BW_F_FocusStateManager:RefreshOperationSensitivity(ChangedSettingIDs)
  local InputSystem = self:GetInputSystemSubModule()
  if nil == InputSystem then
    return
  end
  local FocusStateType = self.SubModuleConfig.FocusStateType
  for NodeName, FocusState in pairs({
    [self.NodeDefine.FOCUS] = FocusStateType.Focus,
    [self.NodeDefine.ACTION] = FocusStateType.Action
  }) do
    if self.ActiveStateNode[NodeName] then
      local _, _, BaseSettingID = self:GetOperationSensitivityConfig(FocusState)
      local SettingID = InputSystem:GetControlSettingID(BaseSettingID)
      if nil == ChangedSettingIDs or true == ChangedSettingIDs[SettingID] then
        self:ApplyOperationSensitivity(FocusState)
      end
    end
  end
end

function s_BW_F_FocusStateManager:ApplyOperationSensitivity(FocusState)
  local GameplayName, Sensitivity, BaseSettingID = self:GetOperationSensitivityConfig(FocusState)
  if nil == GameplayName then
    return
  end
  local InputSystem = self:GetInputSystemSubModule()
  if nil == InputSystem then
    _SP.Logger.LogError("s_BW_F_FocusStateManager:ApplyOperationSensitivity InputSystem is nil")
    return
  end
  local SettingValue = InputSystem:GetControlSettingValue(BaseSettingID)
  if nil == SettingValue or SettingValue <= 0 then
    _SP.Logger.LogFormat("s_BW_F_FocusStateManager:ApplyOperationSensitivity SettingValue Is nil or <= 0")
    return
  end
  local Scalar = SettingValue / 5.0
  if _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.Touch then
    Scalar = Sensitivity * SettingValue
  end
  InputSystem:SetGameplaySensitivityUniform(GameplayName, Scalar, true)
end

function s_BW_F_FocusStateManager:ClearOperationSensitivity(FocusState)
  local GameplayName = self:GetOperationSensitivityConfig(FocusState)
  if nil == GameplayName then
    return
  end
  local InputSystem = self:GetInputSystemSubModule()
  if nil == InputSystem then
    return
  end
  InputSystem:ResetGameplaySensitivity(GameplayName, true)
end

function s_BW_F_FocusStateManager:ClearAllOperationSensitivity()
  self:ClearOperationSensitivity(self.SubModuleConfig.FocusStateType.Focus)
  self:ClearOperationSensitivity(self.SubModuleConfig.FocusStateType.Action)
end

return s_BW_F_FocusStateManager
