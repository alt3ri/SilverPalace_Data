local s_CSM_SFC_SystemFunctionSwitchController = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SFC_SystemFunctionSwitchController:OnConstruct()
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:OnConstruct")
  
  local function ParseConstNumber(key)
    local value_str = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_SystemGroupConstConfig, key)
    local value = tonumber(value_str)
    if nil == value then
      _SP.Logger.LogCfgError("C_SystemGroupConstConfig", key, nil, "s_CSM_SFC_SystemFunctionSwitchController:OnConstruct: C_SystemGroupConstConfig %s = \"%s\" is invalid !", tostring(key), tostring(value_str))
    end
    return value
  end
  
  self.Const = {
    PastMutexStackCountMax = ParseConstNumber("PastMutexStackCountMax") or 0
  }
  self.ContextClass = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemFunctionController/ModuleSystem/lt_SystemFunctionControllerGroupSwitcherObject")
  self.SystemFunctionInfoCenter = self:GetSubModuleOtherSystem("SystemFunctionInfoCenter")
  self.GroupValidStateMap = {}
  self.CutInMutexQueue = {}
  self.LineUpMutexQueue = {}
  self.SwitchingContextMap = {}
  self.CurrentContextMap = {}
  self.PendingKillContextMap = {}
  self.PastMutexStack = {}
  self.BackgroundStack = {}
  self.SwitchingMutexOrBackgroundContext = nil
  self.CurrentMutexOrBackgroundContext = nil
  self.WorldStateCountMap = {}
  self.DisableInputCount = 0
  self.GamePauseReasonCountMap = {}
  self.GlobalSystemPauseGroupMap = {}
  self.SystemParamCheckFunctionMap = {}
  self.DelayedSwitchRequestQueue = {}
  self.SwitchStartDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SwitchBeforeStepDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SwitchAfterStepDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SwitchFinishDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SwitchFailedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SwitchWastedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SwitchCheckFailedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SubModuleLoadFinishedBindID = self.ParentSubModule.MainModule:RegisterSubModuleLoadFinishDelegate(self, self._OnSubModuleLoadFinished)
  self.SubModuleUnLoadFinishedBindID = self.ParentSubModule.MainModule:RegisterSubModuleUnLoadFinishDelegate(self, self._OnSubModuleUnLoadFinished)
end

function s_CSM_SFC_SystemFunctionSwitchController:OnInitialize()
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:OnInitialize")
  self:InitSystemFunctionGroupValidState()
  self.TimeDilationModule = self:GetOtherSubModule("TimeDilation")
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.OnWorldStateEnterBindID = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChanged)
  self.OnWorldStateLeaveBindID = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnWorldStateChanged)
  self.NetDisConnectedEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisconnected)
  self.NetReconnectingEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.OnReconnecting)
  self.NetReconnectAckEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.ReconnectAck)
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self.Initialized = true
end

function s_CSM_SFC_SystemFunctionSwitchController:OnActive()
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:OnActive")
  if self.DelayedSwitchRequestQueue ~= nil then
    local ContextList = self.DelayedSwitchRequestQueue
    self.DelayedSwitchRequestQueue = nil
    for _, Context_To in ipairs(ContextList) do
      if nil == self:SwitchContext(Context_To) then
        self:OnSwitchWasted(Context_To)
      end
    end
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:OnUnInitialize()
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:OnUnInitialize")
  self.Initialized = false
  self.ParentSubModule.MainModule:UnRegisterSubModuleLoadFinishDelegate(self.SubModuleLoadFinishedBindID)
  self.ParentSubModule.MainModule:UnRegisterSubModuleUnLoadFinishDelegate(self.SubModuleUnLoadFinishedBindID)
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateEnterBindID)
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.OnWorldStateLeaveBindID)
  if self.NetDisConnectedEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetDisConnectedEventID)
    self.NetDisConnectedEventID = nil
  end
  if self.NetReconnectingEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnectingEventID)
    self.NetReconnectingEventID = nil
  end
  if self.NetReconnectAckEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnectAckEventID)
    self.NetReconnectAckEventID = nil
  end
  if self.NetOnEstablishEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
    self.NetOnEstablishEventID = nil
  end
  if nil ~= self.EscapeKeyHandle then
    local InputSystem = self:GetOtherSubModule("InputSystem")
    if nil ~= InputSystem then
      InputSystem:UnBindLogicKeyEvent(self.EscapeKeyHandle)
    else
      _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:OnUnInitialize: Module \"InputSystem\" not found !")
    end
  end
  local switching_context_map = {}
  local FadeOutDuration = _SP.ModuleManager.ModuleManagerConfig.BlackBoardFadeOutTime
  for Switcher, SwitchInfo in pairs(self.SwitchingContextMap) do
    if nil ~= SwitchInfo.Context_From then
      switching_context_map[SwitchInfo.Context_From] = true
      self:CancelGamePause(SwitchInfo.Context_From)
      SwitchInfo.Context_From:OnTrackDeActive()
    end
    if nil ~= SwitchInfo.Context_To then
      switching_context_map[SwitchInfo.Context_To] = true
      self:CancelGamePause(SwitchInfo.Context_To)
      SwitchInfo.Context_To:OnTrackDeActive()
    end
    if nil ~= Switcher.SwitchTransitionID then
      _SP.UIManager:EndTransition(Switcher.SwitchTransitionID, FadeOutDuration, "s_CSM_SFC_SystemFunctionSwitchController:OnUnInitialize")
    end
    _SP.UIManager:EnableInput(string.format("SystemFunctionController_From_%s_To_%s", nil ~= SwitchInfo.Context_From and SwitchInfo.Context_From.SystemFunctionGroup or "None", nil ~= SwitchInfo.Context_To and SwitchInfo.Context_To.SystemFunctionGroup or "None"))
  end
  for _, Context in pairs(self.CurrentContextMap) do
    if not switching_context_map[Context] then
      self:CancelGamePause(Context)
      Context:OnTrackDeActive()
    end
  end
  _SP.SPUtil.ResetTable(self.CutInMutexQueue)
  _SP.SPUtil.ResetTable(self.LineUpMutexQueue)
  _SP.SPUtil.ResetTable(self.SwitchingContextMap)
  _SP.SPUtil.ResetTable(self.CurrentContextMap)
  _SP.SPUtil.ResetTable(self.PendingKillContextMap)
  _SP.SPUtil.ResetTable(self.PastMutexStack)
  _SP.SPUtil.ResetTable(self.BackgroundStack)
  self.SwitchingMutexOrBackgroundContext = nil
  self.CurrentMutexOrBackgroundContext = nil
  for WorldState, _ in pairs(self.WorldStateCountMap) do
    _SP.WorldStateSystem:LeaveState(WorldState)
  end
  _SP.SPUtil.ResetTable(self.WorldStateCountMap)
  self.DisableInputCount = 0
  if nil ~= self.TimeDilationModule then
    for Reason, Count in pairs(self.GamePauseReasonCountMap) do
      for i = 1, Count do
        self.TimeDilationModule:CancelGamePause(Reason)
      end
    end
  end
  _SP.SPUtil.ResetTable(self.GamePauseReasonCountMap)
  for SystemFunctionGroup, PauseType in pairs(self.GlobalSystemPauseGroupMap) do
    _SP.OwningGameInstance:CancelGlobalSystemPause(PauseType, "SystemFunctionGroup_" .. SystemFunctionGroup)
  end
  _SP.SPUtil.ResetTable(self.GlobalSystemPauseGroupMap)
  _SP.SPUtil.ShowMouseCursor(false, "SystemFunctionController")
  self:StopDisableInput()
end

function s_CSM_SFC_SystemFunctionSwitchController:OnCoreTick(DeltaTime)
  if self.DelayedSwitchRequestQueue ~= nil then
    return
  end
  if not self:IsMutexOrBackgroundSwitching() then
    local CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
    local NewSwitchingContext = self:DequeueGroupContext(self.CutInMutexQueue, CurrentWorldState)
    if nil == NewSwitchingContext then
      local IsEmptyOrPendingKill = false
      local IsBackground = false
      if nil ~= self.CurrentMutexOrBackgroundContext then
        IsEmptyOrPendingKill = self:IsPendingKill(self.CurrentMutexOrBackgroundContext.SystemFunctionGroup)
        IsBackground = self.CurrentMutexOrBackgroundContext:IsBackground()
      else
        IsEmptyOrPendingKill = true
      end
      if IsEmptyOrPendingKill or IsBackground then
        NewSwitchingContext = self:DequeueGroupContext(self.LineUpMutexQueue, CurrentWorldState)
        if nil == NewSwitchingContext then
          NewSwitchingContext = self:DequeueGroupContext(self.PastMutexStack, CurrentWorldState)
        end
      end
      if nil == NewSwitchingContext then
        NewSwitchingContext = self:TrySwitchBackgroundGroup(CurrentWorldState)
      end
    end
  end
  for SystemFunctionGroup, Context_From in pairs(self.PendingKillContextMap) do
    if not self:IsSwitching(SystemFunctionGroup) and (not Context_From:IsMutexOrBackground() or Context_From == self.CurrentMutexOrBackgroundContext) then
      self:TryStartSwitch(Context_From, nil)
    end
  end
  local SwitchingContextMap = self.SystemFunctionInfoCenter:CreateTableSnapshot(self.SwitchingContextMap, true)
  for Switcher, SwitchInfo in pairs(SwitchingContextMap) do
    if not Switcher:IsStart() then
      Switcher:StartSwitch_Base(SwitchInfo.Context_From, SwitchInfo.Context_To)
    elseif not Switcher:IsFinish() then
      Switcher:CoreTick_Base(DeltaTime)
    end
  end
  self.SystemFunctionInfoCenter:DestroyTableSnapshot(SwitchingContextMap, true)
end

function s_CSM_SFC_SystemFunctionSwitchController:InitSystemFunctionGroupValidState()
  local SystemFunctionGroupConfigMap = _SP.SystemFunctionController.Config.SystemFunctionGroupConfig
  if nil == SystemFunctionGroupConfigMap then
    _SP.Logger.LogError("s_CSM_SFC_SystemFunctionSwitchController:InitSystemFunctionGroupValidState: _SP.SystemFunctionController.Config.SystemFunctionGroupConfig is nil !")
    return
  end
  for _, SystemFunctionGroupConfig in pairs(SystemFunctionGroupConfigMap) do
    local ValidState = true
    for _, SystemFunctionType in ipairs(SystemFunctionGroupConfig.EnterSystemTypeList) do
      if not self.SystemFunctionInfoCenter:CheckSystemFunctionValid(SystemFunctionType) then
        ValidState = false
        break
      end
    end
    self.GroupValidStateMap[SystemFunctionGroupConfig.Name] = ValidState
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:GetGroupInvalidSystems(SystemFunctionGroup, OutInvalidSystems)
  if self.GroupValidStateMap[SystemFunctionGroup] then
    return false
  end
  local GroupConfig = _SP.SystemFunctionController.Config.SystemFunctionGroupConfig[SystemFunctionGroup]
  if nil == GroupConfig then
    return false
  end
  for _, SystemFunctionType in ipairs(GroupConfig.SystemTypeList) do
    if not self.SystemFunctionInfoCenter:CheckSystemFunctionValid(SystemFunctionType) then
      OutInvalidSystems[#OutInvalidSystems + 1] = SystemFunctionType
    end
  end
  return #OutInvalidSystems > 0
end

function s_CSM_SFC_SystemFunctionSwitchController:GetGroupInvalidModules(SystemFunctionGroup, OutInvalidModules)
  if self.GroupValidStateMap[SystemFunctionGroup] then
    return false
  end
  local GroupConfig = _SP.SystemFunctionController.Config.SystemFunctionGroupConfig[SystemFunctionGroup]
  if nil == GroupConfig then
    return false
  end
  for _, SystemFunctionType in ipairs(GroupConfig.SystemTypeList) do
    if not self.SystemFunctionInfoCenter:CheckSystemFunctionValid(SystemFunctionType) then
      local SystemConfig = _SP.SystemFunctionController.Config.SystemFunctionConfig[SystemFunctionType]
      if nil ~= SystemConfig and type(SystemConfig.SubModuleName) == "string" then
        OutInvalidModules[#OutInvalidModules + 1] = SystemConfig.SubModuleName
      end
    end
  end
  return #OutInvalidModules > 0
end

function s_CSM_SFC_SystemFunctionSwitchController:OnWorldStateChanged(FromWorldState, ToWorldState)
  local CurrentWorldState = ToWorldState.EWS
  for _, Context in pairs(self.CurrentContextMap) do
    if not Context:CanSwitchDuringWorldState(CurrentWorldState) then
      local SwitchFromReason = Context:IsCritical() and _SP.SystemFunctionController.Config.SwitchReason.GroupManagement or _SP.SystemFunctionController.Config.SwitchReason.UserOperation
      self:MarkPendingKill(Context, SwitchFromReason)
    end
  end
  for _, SwitchInfo in pairs(self.SwitchingContextMap) do
    if SwitchInfo.Context_To ~= nil and not SwitchInfo.Context_To:CanSwitchDuringWorldState(CurrentWorldState) then
      local SwitchFromReason = SwitchInfo.Context_To:IsCritical() and _SP.SystemFunctionController.Config.SwitchReason.GroupManagement or _SP.SystemFunctionController.Config.SwitchReason.UserOperation
      self:MarkPendingKill(SwitchInfo.Context_To, SwitchFromReason)
    end
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:OnDisconnected()
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:OnDisconnected")
  for _, SwitchInfo in pairs(self.SwitchingContextMap) do
    if SwitchInfo.Context_To ~= nil and SwitchInfo.Context_To:CloseOnDisconnect() then
      self:ExitSystemFunctionGroup(SwitchInfo.Context_To)
      if SwitchInfo.Context_To:IsMutex() then
        SwitchInfo.Context_To:Set("IsExclusive", true)
      end
    end
  end
  for _, Context in pairs(self.CurrentContextMap) do
    if Context:CloseOnDisconnect() then
      self:ExitSystemFunctionGroup(Context)
      if Context:IsMutex() then
        self:ClearPastMutexStack()
      end
    end
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:OnReconnecting()
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:OnReconnecting")
end

function s_CSM_SFC_SystemFunctionSwitchController:ReconnectAck()
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:ReconnectAck")
end

function s_CSM_SFC_SystemFunctionSwitchController:OnEstablish()
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:OnEstablish")
end

function s_CSM_SFC_SystemFunctionSwitchController:CreateSwitcher(SwitcherType)
  local SwitcherPath = self.SubModuleConfig.SubModuleSwitcherPath[SwitcherType]
  if not SwitcherPath then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CreateSwitcher: SwitcherPath not found by SwitcherType = %q", SwitcherType)
    return nil
  end
  local SwitcherClass = _SP.MakeClass(SwitcherPath)
  if not SwitcherClass then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CreateSwitcher: Make switcher class failed by class path = %q", SwitcherPath)
    return nil
  end
  local Switcher = SwitcherClass.New()
  if nil == Switcher then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CreateSwitcher: Instantiate switcher class failed by class path = %q", SwitcherPath)
    return nil
  end
  Switcher:Initialize_Base(self)
  Switcher.VerboseLog = self.ParentSubModule:IsVerboseLog()
  return Switcher
end

function s_CSM_SFC_SystemFunctionSwitchController:CreateSwitcherHandle(SwitcherType)
  local SwitcherHandlePath = self.SubModuleConfig.SubModuleSwitcherHandlePath[SwitcherType]
  if not SwitcherHandlePath then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CreateSwitcherHandle: SwitcherHandlePath not found by SwitcherType = %q", SwitcherType)
    return nil
  end
  local SwitcherHandleClass = _SP.MakeClass(SwitcherHandlePath)
  if not SwitcherHandleClass then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CreateSwitcherHandle: Make switcher class failed by class path = %q", SwitcherHandlePath)
    return nil
  end
  local SwitcherHandle = SwitcherHandleClass.New()
  if nil == SwitcherHandle then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CreateSwitcherHandle: Instantiate switcher class failed by class path = %q", SwitcherHandlePath)
    return nil
  end
  SwitcherHandle:Initialize_Base()
  return SwitcherHandle
end

function s_CSM_SFC_SystemFunctionSwitchController:GetSwitchingGroup(SystemFunctionGroup)
  for Switcher, SwitchInfo in pairs(self.SwitchingContextMap) do
    if SwitchInfo.Context_From ~= nil and SwitchInfo.Context_From.SystemFunctionGroup == SystemFunctionGroup then
      return SwitchInfo.Context_From, _SP.SystemFunctionController.Config.SwitchState.DeActivating, Switcher
    elseif nil ~= SwitchInfo.Context_To and SwitchInfo.Context_To.SystemFunctionGroup == SystemFunctionGroup then
      return SwitchInfo.Context_To, _SP.SystemFunctionController.Config.SwitchState.Activating, Switcher
    end
  end
  return nil, nil, nil
end

function s_CSM_SFC_SystemFunctionSwitchController:GetGroupStateAndContext(SystemFunctionGroup)
  local SwitchState = _SP.SystemFunctionController.Config.SwitchState
  local TempContext, TempState = self:GetSwitchingGroup(SystemFunctionGroup)
  if nil ~= TempContext and nil ~= TempState then
    return TempState, TempContext
  end
  TempContext = self.PendingKillContextMap[SystemFunctionGroup]
  if nil ~= TempContext then
    return SwitchState.PendingKill, TempContext
  end
  TempContext = self.CurrentContextMap[SystemFunctionGroup]
  if nil ~= TempContext then
    return SwitchState.Active, TempContext
  end
  local GroupConfig = _SP.SystemFunctionController.Config.SystemFunctionGroupConfig[SystemFunctionGroup]
  if nil == GroupConfig then
    return SwitchState.None, nil
  end
  local Category = _SP.SystemFunctionController.Config.GroupCategory
  local GroupCategory = GroupConfig.Category
  if GroupCategory == Category.Background then
    for _, Context in ipairs(self.BackgroundStack) do
      if Context.SystemFunctionGroup == SystemFunctionGroup then
        return SwitchState.Past, Context
      end
    end
  elseif GroupCategory == Category.Mutex then
    for _, Context in pairs(self.CutInMutexQueue) do
      if Context.SystemFunctionGroup == SystemFunctionGroup then
        return SwitchState.Waiting, Context
      end
    end
    for _, Context in pairs(self.LineUpMutexQueue) do
      if Context.SystemFunctionGroup == SystemFunctionGroup then
        return SwitchState.Waiting, Context
      end
    end
    for _, Context in pairs(self.PastMutexStack) do
      if Context.SystemFunctionGroup == SystemFunctionGroup then
        return SwitchState.Past, Context
      end
    end
  elseif GroupCategory == Category.Dependent then
    for _, Context in pairs(self.CutInMutexQueue) do
      TempContext = Context:GetAttachedDependentGroup(SystemFunctionGroup)
      if nil ~= TempContext then
        return SwitchState.Waiting, TempContext
      end
    end
    for _, Context in pairs(self.LineUpMutexQueue) do
      TempContext = Context:GetAttachedDependentGroup(SystemFunctionGroup)
      if nil ~= TempContext then
        return SwitchState.Waiting, TempContext
      end
    end
    for _, Context in pairs(self.PastMutexStack) do
      TempContext = Context:GetAttachedDependentGroup(SystemFunctionGroup)
      if nil ~= TempContext then
        return SwitchState.Past, TempContext
      end
    end
  end
  return SwitchState.None, nil
end

function s_CSM_SFC_SystemFunctionSwitchController:CanSwitch(Context_From, Context_To)
  if nil == Context_To then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CanSwitch: Context is nil !")
    return false
  end
  local IsValid, Message = Context_To:IsValid()
  if not IsValid then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CanSwitch: %s !", Message)
    return false
  end
  local CurrentMainModule = _SP.ModuleManager.CurrentModule
  if nil == CurrentMainModule then
    _SP.Logger.LogError("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CanSwitch: _SP.ModuleManager.CurrentModule is nil !")
    return false
  end
  if not self:IsSystemFunctionGroupValid(Context_To.SystemFunctionGroup) then
    local InvalidModules = self.SystemFunctionInfoCenter:BorrowTempTable()
    local SubModulesText = self:GetGroupInvalidModules(Context_To.SystemFunctionGroup, InvalidModules) and table.concat(InvalidModules, ", ") or ""
    self.SystemFunctionInfoCenter:ReturnTempTable(InvalidModules)
    return false, string.format("Sub modules { %s } not in current main module %s", SubModulesText, tostring(_SP.FindValueKeyInTbl(_SP.CommonDefine.ModuleType, CurrentMainModule.ModuleType)))
  end
  if Context_To:IsSwitchByUserOperation() then
    if nil ~= self.SwitchingMutexOrBackgroundContext then
      local message = ""
      if nil ~= self.SwitchingMutexOrBackgroundContext.Context_From then
        message = string.format("Can't switch %s by user operation during %s deactivating", Context_To.SystemFunctionGroup, self.SwitchingMutexOrBackgroundContext.Context_From.SystemFunctionGroup)
      elseif nil ~= self.SwitchingMutexOrBackgroundContext.Context_To then
        message = string.format("Can't switch %s by user operation during %s activating", Context_To.SystemFunctionGroup, self.SwitchingMutexOrBackgroundContext.Context_To.SystemFunctionGroup)
      end
      return false, message
    end
    if self:IsActiveGroup("GameplaySystemDispatcher") then
      return false, string.format("Can't switch %s by user operation during GameplaySystemDispatcher", Context_To.SystemFunctionGroup)
    end
  end
  if self:IsSwitching(Context_To.SystemFunctionGroup) then
    return false, string.format("Currently switching %s", Context_To.SystemFunctionGroup)
  end
  if self:IsActiveGroup(Context_To.SystemFunctionGroup) and not self:IsPendingKill(Context_To.SystemFunctionGroup) then
    return false, string.format("%s is now active", Context_To.SystemFunctionGroup)
  end
  if not Context_To:CanSwitchDuringWorldState(_SP.WorldStateSystem:GetCurrentWorldState()) then
    return false, string.format("Can't switch %s during world state %q", Context_To.SystemFunctionGroup, _SP.WorldStateSystem:GetCurrentWorldState())
  end
  for _, SystemFunctionType in ipairs(Context_To.SystemFunctionGroupConfig.SystemTypeList) do
    for _, SwitchInfo in pairs(self.SwitchingContextMap) do
      if nil ~= SwitchInfo.Context_From then
        for _, SwitchingSystemFunctionType in ipairs(SwitchInfo.Context_From.SystemFunctionGroupConfig.SystemTypeList) do
          if SwitchingSystemFunctionType == SystemFunctionType then
            _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CanSwitch: SystemFunctionType %s is switching in group %s, can't start another switch in group %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType), SwitchInfo.Context_From.SystemFunctionGroup, Context_To.SystemFunctionGroup)
            return false
          end
        end
      end
      if nil ~= SwitchInfo.Context_To then
        for _, SwitchingSystemFunctionType in ipairs(SwitchInfo.Context_To.SystemFunctionGroupConfig.SystemTypeList) do
          if SwitchingSystemFunctionType == SystemFunctionType then
            _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CanSwitch: SystemFunctionType %s is switching in group %s, can't start another switch in group %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType), SwitchInfo.Context_To.SystemFunctionGroup, Context_To.SystemFunctionGroup)
            return false
          end
        end
      end
    end
    if not Context_To:IsBackground() then
      for _, ActiveGroupContext in pairs(self.CurrentContextMap) do
        if ActiveGroupContext ~= Context_From and ActiveGroupContext.SystemFunctionGroup ~= Context_To.SystemFunctionGroup then
          for _, SwitchedSystemFunctionType in ipairs(ActiveGroupContext.SystemFunctionGroupConfig.SystemTypeList) do
            if SwitchedSystemFunctionType == SystemFunctionType then
              _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CanSwitch: SystemFunctionType %s is switched in group %s, can't start another switch in group %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType), ActiveGroupContext.SystemFunctionGroup, Context_To.SystemFunctionGroup)
              return false
            end
          end
        end
      end
    end
  end
  if nil == self.SystemFunctionInfoCenter then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CanSwitch: SystemFunctionInfoCenter not found !")
    return false
  end
  local Params = self.SystemFunctionInfoCenter:BorrowTempTable()
  local ActiveParams = self.SystemFunctionInfoCenter:BorrowTempTable()
  Params.ActiveParams = ActiveParams
  for _, SystemFunctionType in pairs(Context_To.SystemFunctionGroupConfig.EnterSystemTypeList) do
    local FunctionInfo = self.SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
    if nil == FunctionInfo then
      _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CanSwitch: System function info not found by SystemFunctionType = %s !", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
      self.SystemFunctionInfoCenter:ReturnTempTable(ActiveParams)
      self.SystemFunctionInfoCenter:ReturnTempTable(Params)
      return false
    end
    if not FunctionInfo:IsUnlock() then
      self.SystemFunctionInfoCenter:ReturnTempTable(ActiveParams)
      self.SystemFunctionInfoCenter:ReturnTempTable(Params)
      return false, string.format("System %s is locked !", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType)), SystemFunctionType
    end
    if not FunctionInfo:CheckCurrentIsEnable() then
      self.SystemFunctionInfoCenter:ReturnTempTable(ActiveParams)
      self.SystemFunctionInfoCenter:ReturnTempTable(Params)
      return false, string.format("System %s is disable ! Details: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType), _SP.TableToString(FunctionInfo.FunctionEnableData.DisableInfoMap, 3)), SystemFunctionType
    end
    _SP.SPUtil.ResetTable(ActiveParams)
    ActiveParams[Context_To.ActiveReason] = Context_To.ActiveParams
    local ParamValid, ParamMessage, CannotSwitchSystemType = self:IsSystemParamValid(SystemFunctionType, Params)
    if not ParamValid then
      self.SystemFunctionInfoCenter:ReturnTempTable(ActiveParams)
      self.SystemFunctionInfoCenter:ReturnTempTable(Params)
      return false, string.format("System %s can't active ! %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType), "string" == type(ParamMessage) and "Message: " .. ParamMessage or ""), CannotSwitchSystemType or SystemFunctionType
    end
    _SP.SPUtil.ResetTable(Params)
  end
  self.SystemFunctionInfoCenter:ReturnTempTable(ActiveParams)
  self.SystemFunctionInfoCenter:ReturnTempTable(Params)
  return true
end

function s_CSM_SFC_SystemFunctionSwitchController:TryStartSwitch(Context_From, Context_To)
  local VerboseLog = self.ParentSubModule:IsVerboseLog()
  local Category, SwitcherType
  if nil ~= Context_To then
    if Context_To:IsNoQueue() then
      local SwitchState = _SP.SystemFunctionController.Config.SwitchState
      local State, ExistingContext = self:GetGroupStateAndContext(Context_To.SystemFunctionGroup)
      if nil ~= ExistingContext then
        if State == SwitchState.Active then
          if type(Context_To.ActiveReason) == "string" then
            self:EnqueueExtraActiveParams(ExistingContext, Context_To.ActiveReason, Context_To.ActiveParams, _SP.SystemFunctionController.Config.UpdateReason.Active)
          else
            _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:TryStartSwitch: Need active reason to update %s", Context_To.SystemFunctionGroup)
          end
          return false
        elseif State >= SwitchState.Activating and State <= SwitchState.DeActivating then
          if type(Context_To.ActiveReason) == "string" then
            self:EnqueueExtraActiveParams(ExistingContext, Context_To.ActiveReason, Context_To.ActiveParams)
          else
            _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:TryStartSwitch: Need active reason to update %s", Context_To.SystemFunctionGroup)
          end
          return false
        end
      end
    end
    local CanSwitch, Message, SystemFunctionType = self:CanSwitch(Context_From, Context_To)
    if not CanSwitch then
      if nil ~= Message then
        if VerboseLog then
          _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:TryStartSwitch: Failure message: %s, SystemFunctionGroup: %s", Message, Context_To:ToString(nil, VerboseLog))
        else
          _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:TryStartSwitch: Failure message: %s, SystemFunctionGroup: %s", Message, Context_To.SystemFunctionGroup)
        end
      end
      if SystemFunctionType then
        self.SwitchCheckFailedDelegate:Broadcast(SystemFunctionType)
      end
      self.SwitchFailedDelegate:Broadcast(Context_To)
      return false
    end
    if nil ~= Context_From and Context_From.SystemFunctionGroupConfig.Category ~= Context_To.SystemFunctionGroupConfig.Category and Context_From:IsMutexOrBackground() ~= Context_To:IsMutexOrBackground() then
      _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:TryStartSwitch: Different group category, from %s\r\nto %s", Context_From:ToString(nil, VerboseLog), Context_To:ToString(nil, VerboseLog))
      return false
    end
    Category = Context_To.SystemFunctionGroupConfig.Category
    SwitcherType = Context_To.SystemFunctionGroupConfig.SwitcherType
    if VerboseLog then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:TryStartSwitch: Real start switch %sto %s", nil ~= Context_From and string.format("from %s\r\n", Context_From:ToString(nil, VerboseLog)) or "", Context_To:ToString(nil, VerboseLog))
    else
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:TryStartSwitch: Real start switch %sto %s", nil ~= Context_From and string.format("from %s ", Context_From.SystemFunctionGroup) or "", Context_To.SystemFunctionGroup)
    end
  elseif nil ~= Context_From then
    Category = Context_From.SystemFunctionGroupConfig.Category
    SwitcherType = Context_From.SystemFunctionGroupConfig.SwitcherType
    if VerboseLog then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:TryStartSwitch: Real start close %s", Context_From:ToString(nil, VerboseLog))
    else
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:TryStartSwitch: Real start close %s", Context_From.SystemFunctionGroup)
    end
  else
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:TryStartSwitch: Context_From and Context_To can't be nil together !")
    return false
  end
  if type(SwitcherType) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:TryStartSwitch: Invalid switcher type = %s", tostring(SwitcherType))
    return false
  end
  local Switcher = self:CreateSwitcher(SwitcherType)
  if nil == Switcher then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:TryStartSwitch: Create switcher failed by type = %d", SwitcherType)
    return false
  end
  local SwitchInfo = {Context_From = Context_From, Context_To = Context_To}
  if Category == _SP.SystemFunctionController.Config.GroupCategory.Mutex or Category == _SP.SystemFunctionController.Config.GroupCategory.Background then
    self.SwitchingMutexOrBackgroundContext = SwitchInfo
  end
  self.SwitchingContextMap[Switcher] = SwitchInfo
  return true, Switcher
end

function s_CSM_SFC_SystemFunctionSwitchController:DequeueGroupContext(ContextQueue, CurrentWorldState)
  while #ContextQueue > 0 do
    local Context_To = ContextQueue[1]
    if not (not _SP.SystemFunctionController.Config.DequeueLimitWorldStateMap[CurrentWorldState] or Context_To:CanSwitchDuringWorldState(CurrentWorldState)) then
      break
    end
    table.remove(ContextQueue, 1)
    if self:TryStartSwitch(self.CurrentMutexOrBackgroundContext, Context_To) then
      return Context_To
    else
      self:OnSwitchWasted(Context_To)
    end
  end
  return nil
end

function s_CSM_SFC_SystemFunctionSwitchController:TrySwitchBackgroundGroup(CurrentWorldState)
  if self.CurrentMutexOrBackgroundContext ~= nil and self.CurrentMutexOrBackgroundContext:IsMutex() and not self:IsPendingKill(self.CurrentMutexOrBackgroundContext.SystemFunctionGroup) then
    return nil
  end
  while #self.BackgroundStack > 0 do
    local Context_To = self.BackgroundStack[1]
    if not (not _SP.SystemFunctionController.Config.DequeueLimitWorldStateMap[CurrentWorldState] or Context_To:CanSwitchDuringWorldState(CurrentWorldState)) then
      break
    end
    if Context_To ~= self.CurrentMutexOrBackgroundContext then
      if self:TryStartSwitch(self.CurrentMutexOrBackgroundContext, Context_To) then
        return Context_To
      else
        table.remove(self.BackgroundStack, 1)
        self:OnSwitchWasted(Context_To)
      end
    elseif self:IsPendingKill(Context_To.SystemFunctionGroup) then
      table.remove(self.BackgroundStack, 1)
    else
      break
    end
  end
  return nil
end

function s_CSM_SFC_SystemFunctionSwitchController:_OnSubModuleLoadFinished(SubModuleName, SubModule)
  local SwitchingContextMap = self.SystemFunctionInfoCenter:CreateTableSnapshot(self.SwitchingContextMap)
  for Switcher, SwitchInfo in pairs(SwitchingContextMap) do
    if SwitchInfo.Context_To ~= nil then
      Switcher:OnSubModuleLoadFinished(SubModuleName)
    end
  end
  self.SystemFunctionInfoCenter:DestroyTableSnapshot(SwitchingContextMap)
end

function s_CSM_SFC_SystemFunctionSwitchController:_OnSubModuleUnLoadFinished(SubModuleName)
  local DeActivatingContextMap = self.SystemFunctionInfoCenter:BorrowTempTable()
  local SwitchingContextMap = self.SystemFunctionInfoCenter:CreateTableSnapshot(self.SwitchingContextMap)
  for Switcher, SwitchInfo in pairs(SwitchingContextMap) do
    if SwitchInfo.Context_From ~= nil then
      DeActivatingContextMap[SwitchInfo.Context_From] = true
      Switcher:OnSubModuleUnLoadFinished(SubModuleName)
    end
  end
  self.SystemFunctionInfoCenter:DestroyTableSnapshot(SwitchingContextMap)
  for _, Context in pairs(self.CurrentContextMap) do
    local HasSubModule, SystemFunctionType = Context:HasSubModule(SubModuleName)
    if HasSubModule and SystemFunctionType and not DeActivatingContextMap[Context] then
      _SP.Logger.LogError("s_CSM_SFC_SystemFunctionSwitchController:_OnSubModuleUnLoadFinished: Unloaded SubModule %s is used by System %s in Group %s !", SubModuleName, self.ParentSubModule:GetSystemFunctionName(SystemFunctionType), Context.SystemFunctionGroup)
    end
  end
  self.SystemFunctionInfoCenter:ReturnTempTable(DeActivatingContextMap)
end

function s_CSM_SFC_SystemFunctionSwitchController:AttachDependentGroup(OwnerGroup, DependentGroup)
  local Result = true
  local SwitcherHandle = DependentGroup.SwitcherHandle
  local AttachedDependentGroup = OwnerGroup:GetAttachedDependentGroup(DependentGroup.SystemFunctionGroup)
  if nil ~= AttachedDependentGroup then
    _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:AttachDependentGroup: %s already attached to %s, invoke update ...", DependentGroup.SystemFunctionGroup, OwnerGroup.SystemFunctionGroup)
    SwitcherHandle = AttachedDependentGroup.SwitcherHandle
    AttachedDependentGroup:EnqueueExtraActiveParams(DependentGroup.ActiveReason, DependentGroup.ActiveParams)
    if self:IsActiveGroup(DependentGroup.SystemFunctionGroup) then
      self:OnExtraActiveParams(AttachedDependentGroup, _SP.SystemFunctionController.Config.UpdateReason.Active)
    end
  else
    Result = OwnerGroup:AttachDependentGroup(DependentGroup)
    if Result and self:IsActiveGroup(OwnerGroup.SystemFunctionGroup) then
      Result = self:TryStartSwitch(nil, DependentGroup)
      if not Result then
        OwnerGroup:DetachDependentGroup(DependentGroup.SystemFunctionGroup)
      end
    end
    if Result then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:AttachDependentGroup: Attach %s to %s", DependentGroup.SystemFunctionGroup, OwnerGroup.SystemFunctionGroup)
      DependentGroup.CurrentOwnerGroup = OwnerGroup
    end
  end
  return Result, SwitcherHandle
end

function s_CSM_SFC_SystemFunctionSwitchController:TrySwitchAllDependentGroup(OwnerGroup)
  if nil == OwnerGroup then
    return
  end
  local AttachedDependentGroups = OwnerGroup:GetAttachedDependentGroups()
  if nil == AttachedDependentGroups then
    return
  end
  AttachedDependentGroups = _SP.CopyTable(AttachedDependentGroups, self.SystemFunctionInfoCenter:BorrowTempTable())
  for _, AttachedDependentGroup in pairs(AttachedDependentGroups) do
    if not self:TryStartSwitch(nil, AttachedDependentGroup) then
      self:DetachDependentGroup(OwnerGroup, AttachedDependentGroup)
      self:OnSwitchWasted(AttachedDependentGroup)
    end
  end
  self.SystemFunctionInfoCenter:ReturnTempTable(AttachedDependentGroups)
end

function s_CSM_SFC_SystemFunctionSwitchController:DetachDependentGroup(OwnerGroup, DependentGroup)
  if nil == OwnerGroup or not OwnerGroup:HasAttachedDependentGroup(DependentGroup) then
    return
  end
  OwnerGroup:DetachDependentGroup(DependentGroup.SystemFunctionGroup)
  DependentGroup.CurrentOwnerGroup = nil
  self:MarkPendingKill(DependentGroup, _SP.SystemFunctionController.Config.SwitchReason.GroupManagement)
end

function s_CSM_SFC_SystemFunctionSwitchController:DetachAllDependentGroup(OwnerGroup)
  if nil == OwnerGroup then
    return
  end
  local AttachedDependentGroups = OwnerGroup:GetAttachedDependentGroups()
  if nil == AttachedDependentGroups then
    return
  end
  OwnerGroup:DetachAllDependentGroup()
  for _, DependentGroup in pairs(AttachedDependentGroups) do
    DependentGroup.CurrentOwnerGroup = nil
    self:MarkPendingKill(DependentGroup, _SP.SystemFunctionController.Config.SwitchReason.GroupManagement)
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:MarkPendingKill(Context, SwitchFromReason)
  if self:IsActiveGroup(Context.SystemFunctionGroup) or self:IsSwitching(Context.SystemFunctionGroup) then
    if type(SwitchFromReason) == "number" then
      Context.SwitchFromReason = SwitchFromReason
    end
    self.PendingKillContextMap[Context.SystemFunctionGroup] = Context
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:UnMarkPendingKill(Context)
  self.PendingKillContextMap[Context.SystemFunctionGroup] = nil
end

function s_CSM_SFC_SystemFunctionSwitchController:ClearCurrentGroup(IncludeCriticalGroup)
  for _, Context in pairs(self.CurrentContextMap) do
    if not Context:IsCritical() or IncludeCriticalGroup then
      self:MarkPendingKill(Context, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
    end
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:ClearCutInMutexQueue(IncludeCriticalGroup)
  if not IncludeCriticalGroup then
    for i = #self.CutInMutexQueue, 1, -1 do
      if not self.CutInMutexQueue[i]:IsCritical() then
        table.remove(self.CutInMutexQueue, i)
      end
    end
  else
    _SP.SPUtil.ResetTable(self.CutInMutexQueue)
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:ClearLineUpMutexQueue(IncludeCriticalGroup)
  if not IncludeCriticalGroup then
    for i = #self.LineUpMutexQueue, 1, -1 do
      if not self.LineUpMutexQueue[i]:IsCritical() then
        table.remove(self.LineUpMutexQueue, i)
      end
    end
  else
    _SP.SPUtil.ResetTable(self.LineUpMutexQueue)
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:ClearPastMutexStack(IncludeCriticalGroup)
  if not IncludeCriticalGroup then
    for i = #self.PastMutexStack, 1, -1 do
      if not self.PastMutexStack[i]:IsCritical() then
        table.remove(self.PastMutexStack, i)
      end
    end
  else
    _SP.SPUtil.ResetTable(self.PastMutexStack)
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:ClearBackgroundStack(IncludeCriticalGroup)
  if not IncludeCriticalGroup then
    for i = #self.BackgroundStack, 1, -1 do
      if not self.BackgroundStack[i]:IsCritical() then
        table.remove(self.BackgroundStack, i)
      end
    end
  else
    _SP.SPUtil.ResetTable(self.BackgroundStack)
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:ClearAllGroup(IncludeCriticalGroup)
  for _, SwitchInfo in pairs(self.SwitchingContextMap) do
    if SwitchInfo.Context_To ~= nil and (not SwitchInfo.Context_To:IsCritical() or IncludeCriticalGroup) then
      self:MarkPendingKill(SwitchInfo.Context_To, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
    end
  end
  self:ClearCurrentGroup(IncludeCriticalGroup)
  self:ClearCutInMutexQueue(IncludeCriticalGroup)
  self:ClearLineUpMutexQueue(IncludeCriticalGroup)
  self:ClearPastMutexStack(IncludeCriticalGroup)
  self:ClearBackgroundStack(IncludeCriticalGroup)
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:ClearAllGroup: Cleared all groups%s", IncludeCriticalGroup and " including critical groups" or "")
end

function s_CSM_SFC_SystemFunctionSwitchController:EnqueueExtraActiveParams(Context, ActiveReason, ActiveParams, Reason)
  if nil == Context then
    return
  end
  Context:EnqueueExtraActiveParams(ActiveReason, ActiveParams)
  if nil ~= Reason then
    self:OnExtraActiveParams(Context, Reason)
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:OnExtraActiveParams(Context, Reason)
  if nil == Context or not self:IsActiveGroup(Context.SystemFunctionGroup) then
    return
  end
  if nil == Context.ExtraActiveParams then
    return
  end
  local LastElement = Context.ExtraActiveParams[#Context.ExtraActiveParams]
  if nil == LastElement then
    return
  end
  for _, SystemFunctionType in ipairs(Context.SystemFunctionGroupConfig.SystemTypeList) do
    local FunctionInfo = self.SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
    if nil ~= FunctionInfo and FunctionInfo:IsCurrentActive() then
      for _, Element in ipairs(Context.ExtraActiveParams) do
        self:CallSystemUpdate(SystemFunctionType, Reason, Element.ActiveReason, Element.ActiveParams)
      end
    end
    self.SystemFunctionInfoCenter:StopSystemFunctionLoad(SystemFunctionType, Context.ActiveReason)
    self.SystemFunctionInfoCenter:SetSystemFunctionLoad(SystemFunctionType, LastElement.ActiveReason, LastElement.ActiveParams, Context.SwitcherHandle)
    self.SystemFunctionInfoCenter:StopSystemFunctionActive(SystemFunctionType, Context.ActiveReason)
    self.SystemFunctionInfoCenter:SetSystemFunctionActive(SystemFunctionType, LastElement.ActiveReason, LastElement.ActiveParams, Context.SwitcherHandle)
  end
  Context.ActiveReason = LastElement.ActiveReason
  Context.ActiveParams = LastElement.ActiveParams
  Context:ClearExtraActiveParams()
end

function s_CSM_SFC_SystemFunctionSwitchController:OnSwitchStart(Switcher)
  if nil == Switcher or nil == self.SwitchingContextMap[Switcher] then
    return
  end
  local Context_From = Switcher.Context_From
  local SystemFunctionGroup_From = nil ~= Context_From and Context_From.SystemFunctionGroup or nil
  local Context_To = Switcher.Context_To
  local SystemFunctionGroup_To = nil ~= Context_To and Context_To.SystemFunctionGroup or nil
  if nil ~= Context_From then
    for _, SystemFunctionType in ipairs(Context_From.SystemFunctionGroupConfig.SystemTypeList) do
      local Handle = self.SystemFunctionInfoCenter.SystemFunctionHandleMap[SystemFunctionType]
      if nil ~= Handle then
        Handle:OnSwitchStart(Context_From.SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_From)
      end
    end
    Context_From.SwitcherHandle:OnSwitchStart(SystemFunctionGroup_From, SystemFunctionGroup_To)
    for _, SystemFunctionType in ipairs(Context_From.SystemFunctionGroupConfig.SystemTypeList) do
      local ObserverHandle = self.SystemFunctionInfoCenter:FindObserverHandle(SystemFunctionType)
      if nil ~= ObserverHandle then
        ObserverHandle:OnSwitchStart(SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_From)
      end
    end
    if Context_From:IsDependent() then
      local CurrentOwnerGroup = Context_From:GetCurrentOwnerGroup()
      if nil ~= CurrentOwnerGroup then
        self:DetachDependentGroup(CurrentOwnerGroup, Context_From)
      end
    else
      self:DetachAllDependentGroup(Context_From)
    end
  end
  if nil ~= Context_To then
    for _, SystemFunctionType in ipairs(Context_To.SystemFunctionGroupConfig.SystemTypeList) do
      local Handle = self.SystemFunctionInfoCenter.SystemFunctionHandleMap[SystemFunctionType]
      if nil ~= Handle then
        Handle:OnSwitchStart(Context_To.SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_To)
      end
    end
    Context_To.SwitcherHandle:OnSwitchStart(SystemFunctionGroup_From, SystemFunctionGroup_To)
    for _, SystemFunctionType in ipairs(Context_To.SystemFunctionGroupConfig.SystemTypeList) do
      local ObserverHandle = self.SystemFunctionInfoCenter:FindObserverHandle(SystemFunctionType)
      if nil ~= ObserverHandle then
        ObserverHandle:OnSwitchStart(SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_To)
      end
    end
  end
  self.SwitchStartDelegate:Broadcast(SystemFunctionGroup_From, SystemFunctionGroup_To)
end

function s_CSM_SFC_SystemFunctionSwitchController:OnSwitchBeforeStep(Switcher, StepName)
  if nil == Switcher or nil == self.SwitchingContextMap[Switcher] then
    return
  end
  local Context_From = Switcher.Context_From
  local SystemFunctionGroup_From = nil ~= Context_From and Context_From.SystemFunctionGroup or nil
  local Context_To = Switcher.Context_To
  local SystemFunctionGroup_To = nil ~= Context_To and Context_To.SystemFunctionGroup or nil
  if nil ~= Context_From then
    for _, SystemFunctionType in ipairs(Context_From.SystemFunctionGroupConfig.SystemTypeList) do
      local Handle = self.SystemFunctionInfoCenter.SystemFunctionHandleMap[SystemFunctionType]
      if nil ~= Handle then
        Handle:OnSwitchBeforeStep(Context_From.SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_From, StepName)
      end
    end
    Context_From.SwitcherHandle:OnSwitchBeforeStep(SystemFunctionGroup_From, SystemFunctionGroup_To, StepName)
    for _, SystemFunctionType in ipairs(Context_From.SystemFunctionGroupConfig.SystemTypeList) do
      local ObserverHandle = self.SystemFunctionInfoCenter:FindObserverHandle(SystemFunctionType)
      if nil ~= ObserverHandle then
        ObserverHandle:OnSwitchBeforeStep(SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_From, StepName)
      end
    end
  end
  if nil ~= Context_To then
    for _, SystemFunctionType in ipairs(Context_To.SystemFunctionGroupConfig.SystemTypeList) do
      local Handle = self.SystemFunctionInfoCenter.SystemFunctionHandleMap[SystemFunctionType]
      if nil ~= Handle then
        Handle:OnSwitchBeforeStep(Context_To.SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_To, StepName)
      end
    end
    Context_To.SwitcherHandle:OnSwitchBeforeStep(SystemFunctionGroup_From, SystemFunctionGroup_To, StepName)
    for _, SystemFunctionType in ipairs(Context_To.SystemFunctionGroupConfig.SystemTypeList) do
      local ObserverHandle = self.SystemFunctionInfoCenter:FindObserverHandle(SystemFunctionType)
      if nil ~= ObserverHandle then
        ObserverHandle:OnSwitchBeforeStep(SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_To, StepName)
      end
    end
  end
  self.SwitchBeforeStepDelegate:Broadcast(SystemFunctionGroup_From, SystemFunctionGroup_To, StepName)
end

function s_CSM_SFC_SystemFunctionSwitchController:OnSwitchAfterStep(Switcher, StepName)
  if nil == Switcher or nil == self.SwitchingContextMap[Switcher] then
    return
  end
  local Context_From = Switcher.Context_From
  local SystemFunctionGroup_From = nil ~= Context_From and Context_From.SystemFunctionGroup or nil
  local Context_To = Switcher.Context_To
  local SystemFunctionGroup_To = nil ~= Context_To and Context_To.SystemFunctionGroup or nil
  if nil ~= Context_From then
    for _, SystemFunctionType in ipairs(Context_From.SystemFunctionGroupConfig.SystemTypeList) do
      local Handle = self.SystemFunctionInfoCenter.SystemFunctionHandleMap[SystemFunctionType]
      if nil ~= Handle then
        Handle:OnSwitchAfterStep(Context_From.SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_From, StepName)
      end
    end
    Context_From.SwitcherHandle:OnSwitchAfterStep(SystemFunctionGroup_From, SystemFunctionGroup_To, StepName)
    for _, SystemFunctionType in ipairs(Context_From.SystemFunctionGroupConfig.SystemTypeList) do
      local ObserverHandle = self.SystemFunctionInfoCenter:FindObserverHandle(SystemFunctionType)
      if nil ~= ObserverHandle then
        ObserverHandle:OnSwitchAfterStep(SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_From, StepName)
      end
    end
  end
  if nil ~= Context_To then
    for _, SystemFunctionType in ipairs(Context_To.SystemFunctionGroupConfig.SystemTypeList) do
      local Handle = self.SystemFunctionInfoCenter.SystemFunctionHandleMap[SystemFunctionType]
      if nil ~= Handle then
        Handle:OnSwitchAfterStep(Context_To.SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_To, StepName)
      end
    end
    Context_To.SwitcherHandle:OnSwitchAfterStep(SystemFunctionGroup_From, SystemFunctionGroup_To, StepName)
    for _, SystemFunctionType in ipairs(Context_To.SystemFunctionGroupConfig.SystemTypeList) do
      local ObserverHandle = self.SystemFunctionInfoCenter:FindObserverHandle(SystemFunctionType)
      if nil ~= ObserverHandle then
        ObserverHandle:OnSwitchAfterStep(SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_To, StepName)
      end
    end
  end
  self.SwitchAfterStepDelegate:Broadcast(SystemFunctionGroup_From, SystemFunctionGroup_To, StepName)
end

function s_CSM_SFC_SystemFunctionSwitchController:OnSwitchFinish(Switcher, Result)
  if nil == Switcher or nil == self.SwitchingContextMap[Switcher] then
    return
  end
  self.SwitchingContextMap[Switcher] = nil
  local Context_From = Switcher.Context_From
  local SystemFunctionGroup_From = nil ~= Context_From and Context_From.SystemFunctionGroup or nil
  local Context_To = Switcher.Context_To
  local SystemFunctionGroup_To = nil ~= Context_To and Context_To.SystemFunctionGroup or nil
  if nil ~= self.SwitchingMutexOrBackgroundContext and self.SwitchingMutexOrBackgroundContext.Context_From == Context_From and self.SwitchingMutexOrBackgroundContext.Context_To == Context_To then
    self.SwitchingMutexOrBackgroundContext = nil
    self.CurrentMutexOrBackgroundContext = Context_To
  end
  if nil ~= Context_From then
    self.CurrentContextMap[SystemFunctionGroup_From] = nil
    self.PendingKillContextMap[SystemFunctionGroup_From] = nil
    for _, SystemFunctionType in ipairs(Context_From.SystemFunctionGroupConfig.SystemTypeList) do
      local Handle = self.SystemFunctionInfoCenter.SystemFunctionHandleMap[SystemFunctionType]
      if nil ~= Handle then
        Handle:OnSwitchFinish(Context_From.SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_From, Result)
      end
    end
    Context_From.SwitcherHandle:OnSwitchFinish(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
    for _, SystemFunctionType in ipairs(Context_From.SystemFunctionGroupConfig.SystemTypeList) do
      local ObserverHandle = self.SystemFunctionInfoCenter:FindObserverHandle(SystemFunctionType)
      if nil ~= ObserverHandle then
        ObserverHandle:OnSwitchFinish(SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_From, Result)
      end
    end
    if Context_From:IsMutex() then
      if Context_From.SwitchFromReason == _SP.SystemFunctionController.Config.SwitchReason.GroupManagement then
        if Context_From:Irreversible() then
          self:ClearPastMutexStack()
        else
          table.insert(self.PastMutexStack, 1, Context_From)
          if #self.PastMutexStack > self.Const.PastMutexStackCountMax then
            self:OnSwitchWasted(table.remove(self.PastMutexStack))
          end
        end
      end
    elseif Context_From:IsBackground() and Context_From.SwitchFromReason == _SP.SystemFunctionController.Config.SwitchReason.UserOperation then
      if nil == Context_To or Context_To:IsBackground() then
        for Index, ExistingContext in ipairs(self.BackgroundStack) do
          if Context_From == ExistingContext then
            table.remove(self.BackgroundStack, Index)
            break
          end
        end
      else
        self.PendingKillContextMap[SystemFunctionGroup_From] = Context_From
      end
    end
    local Element = Context_From:DequeueExtraActiveParams()
    if nil ~= Element then
      Context_From.ActiveReason = Element.ActiveReason
      Context_From.ActiveParams = Element.ActiveParams
      Context_From.DeActiveReason = Element.ActiveReason
      Context_From.DeActiveParams = Element.ActiveParams
      Context_From.SwitchToReason = _SP.SystemFunctionController.Config.SwitchReason.GroupManagement
      self:SwitchContext(Context_From)
    end
  end
  if nil ~= Context_To then
    self.CurrentContextMap[SystemFunctionGroup_To] = Context_To
    Context_To.SwitchToReason = _SP.SystemFunctionController.Config.SwitchReason.GroupManagement
    if Result == _SP.SystemFunctionController.Config.SwitchResult.Success then
      if Context_To:IsExclusive() then
        self:ClearPastMutexStack()
      end
    else
      self:MarkPendingKill(Context_To, _SP.SystemFunctionController.Config.SwitchReason.GroupManagement)
    end
    for _, SystemFunctionType in ipairs(Context_To.SystemFunctionGroupConfig.SystemTypeList) do
      local Handle = self.SystemFunctionInfoCenter.SystemFunctionHandleMap[SystemFunctionType]
      if nil ~= Handle then
        Handle:OnSwitchFinish(Context_To.SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_To, Result)
      end
    end
    Context_To.SwitcherHandle:OnSwitchFinish(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
    for _, SystemFunctionType in ipairs(Context_To.SystemFunctionGroupConfig.SystemTypeList) do
      local ObserverHandle = self.SystemFunctionInfoCenter:FindObserverHandle(SystemFunctionType)
      if nil ~= ObserverHandle then
        ObserverHandle:OnSwitchFinish(SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_To, Result)
      end
    end
    self:OnExtraActiveParams(Context_To, _SP.SystemFunctionController.Config.UpdateReason.Active)
    self:TrySwitchAllDependentGroup(Context_To)
  end
  self:OnUpdateMouseCursor()
  self.SwitchFinishDelegate:Broadcast(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
end

function s_CSM_SFC_SystemFunctionSwitchController:OnSwitchWasted(Context)
  if nil == Context then
    return
  end
  Context.SwitcherHandle:OnSwitchWasted()
  self.SwitchWastedDelegate:Broadcast(Context)
end

function s_CSM_SFC_SystemFunctionSwitchController:StartControlSystemFunctionLoad(Context, WaitingList, ApplyImmediately)
  if nil == Context or nil == WaitingList then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:StartControlSystemFunctionLoad: %s", Context.SystemFunctionGroup)
  for _, SystemFunctionType in ipairs(Context.SystemFunctionGroupConfig.SystemTypeList) do
    local FunctionInfo = self.SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
    if nil ~= FunctionInfo then
      FunctionInfo:SetLoadState(Context.ActiveReason, Context.ActiveParams, WaitingList, Context.SwitcherHandle)
      if ApplyImmediately then
        FunctionInfo:CheckAndApplyLoadStateChanged()
      end
    else
      _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:StartControlSystemFunctionLoad: FunctionInfo not found by SystemFunctionType = %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    end
  end
  return true
end

function s_CSM_SFC_SystemFunctionSwitchController:StopControlSystemFunctionLoad(Context, ApplyImmediately)
  if nil == Context then
    return
  end
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:StopControlSystemFunctionLoad: %s", Context.SystemFunctionGroup)
  for _, SystemFunctionType in ipairs(Context.SystemFunctionGroupConfig.SystemTypeList) do
    local FunctionInfo = self.SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
    if nil ~= FunctionInfo then
      FunctionInfo:StopLoadState(Context.ActiveReason)
      if ApplyImmediately then
        FunctionInfo:CheckAndApplyLoadStateChanged()
      end
    else
      _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:StopControlSystemFunctionLoad: FunctionInfo not found by SystemFunctionType = %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    end
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:StartControlSystemFunctionActive(Context, ApplyImmediately)
  if nil == Context then
    return false, 0
  end
  local ActiveCount = 0
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:StartControlSystemFunctionActive: %s", Context.SystemFunctionGroup)
  for _, SystemFunctionType in ipairs(Context.SystemFunctionGroupConfig.SystemTypeList) do
    local FunctionInfo = self.SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
    if nil ~= FunctionInfo then
      FunctionInfo:SetActiveState(Context.ActiveReason, Context.ActiveParams, Context.SwitcherHandle)
    end
  end
  for _, SystemFunctionType in ipairs(Context.CurrentActiveSystemList) do
    local FunctionInfo = self.SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
    if nil ~= FunctionInfo then
      if FunctionInfo:IsCurrentActive() then
        self:CallSystemUpdate(SystemFunctionType, _SP.SystemFunctionController.Config.UpdateReason.Active, Context.ActiveReason, Context.ActiveParams, nil, nil, Context.SwitcherHandle)
        self:OnSystemFunctionActiveFinish(SystemFunctionType)
      else
        ActiveCount = ActiveCount + 1
        if ApplyImmediately then
          FunctionInfo:CheckAndApplyActiveStateChanged()
        end
      end
    else
      _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:StartControlSystemFunctionActive: FunctionInfo not found by SystemFunctionType = %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    end
  end
  return true, ActiveCount
end

function s_CSM_SFC_SystemFunctionSwitchController:SetSystemFunctionActive(Context, SystemFunctionTypeList)
  if nil == Context or type(SystemFunctionTypeList) ~= "table" or #SystemFunctionTypeList < 1 then
    return
  end
  Context = self.CurrentContextMap[Context.SystemFunctionGroup] or self:GetSwitchingGroup(Context.SystemFunctionGroup)
  if nil == Context then
    return
  end
  local SystemFunctionConfig = _SP.SystemFunctionController.Config.SystemFunctionConfig
  if nil == SystemFunctionConfig then
    _SP.Logger.LogError("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:SetSystemFunctionActive: _SP.SystemFunctionController.Config.SystemFunctionConfig is nil !")
    return
  end
  local SystemFunctionTypeMap = self.SystemFunctionInfoCenter:BorrowTempTable()
  for _, SystemFunctionType in pairs(SystemFunctionTypeList) do
    SystemFunctionTypeMap[SystemFunctionType] = true
  end
  if SystemFunctionTypeList ~= Context.CurrentActiveSystemList then
    _SP.SPUtil.ResetTable(Context.CurrentActiveSystemList)
    _SP.CopyTable(SystemFunctionTypeList, Context.CurrentActiveSystemList)
  end
  for _, SystemFunctionType in ipairs(Context.SystemFunctionGroupConfig.SystemTypeList) do
    local FunctionInfo = self.SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
    if nil ~= FunctionInfo then
      if SystemFunctionTypeMap[SystemFunctionType] then
        FunctionInfo:StopDeActiveState(Context.DeActiveReason)
      else
        FunctionInfo:SetDeActiveState(Context.DeActiveReason, Context.DeActiveParams, Context.SwitcherHandle)
      end
    else
      _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:StopControlSystemFunctionActive: FunctionInfo not found by SystemFunctionType = %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    end
  end
  self.SystemFunctionInfoCenter:ReturnTempTable(SystemFunctionTypeMap)
  for _, SystemFunctionType in ipairs(Context.SystemFunctionGroupConfig.SystemTypeList) do
    local FunctionInfo = self.SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
    if nil ~= FunctionInfo then
      FunctionInfo:CheckAndApplyActiveStateChanged()
    end
  end
  self:OnUpdateMouseCursor()
end

function s_CSM_SFC_SystemFunctionSwitchController:StopControlSystemFunctionActive(Context, KeepActiveSystemTypes, ApplyImmediately)
  if nil == Context then
    return false, 0
  end
  local DeActiveCount = 0
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:StopControlSystemFunctionActive: %s", Context.SystemFunctionGroup)
  for _, SystemFunctionType in ipairs(Context.SystemFunctionGroupConfig.SystemTypeList) do
    local FunctionInfo = self.SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
    if nil ~= FunctionInfo then
      if FunctionInfo:IsCurrentActive() then
        local KeepActive = false
        if nil ~= KeepActiveSystemTypes then
          for _, KeepActiveSystemType in ipairs(KeepActiveSystemTypes) do
            if SystemFunctionType == KeepActiveSystemType then
              KeepActive = true
              break
            end
          end
        end
        if not KeepActive then
          if ApplyImmediately then
            FunctionInfo:SetDeActiveState(Context.DeActiveReason, Context.DeActiveParams, Context.SwitcherHandle)
            FunctionInfo:CheckAndApplyActiveStateChanged()
          end
          DeActiveCount = DeActiveCount + 1
        else
          self:CallSystemUpdate(SystemFunctionType, _SP.SystemFunctionController.Config.UpdateReason.DeActive, nil, nil, Context.DeActiveReason, Context.DeActiveParams, Context.SwitcherHandle)
          self:OnSystemFunctionDeActiveFinish(SystemFunctionType)
        end
      end
      FunctionInfo:StopActiveState(Context.ActiveReason)
      FunctionInfo:StopDeActiveState(Context.DeActiveReason)
    else
      _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:StopControlSystemFunctionActive: FunctionInfo not found by SystemFunctionType = %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    end
  end
  return true, DeActiveCount
end

function s_CSM_SFC_SystemFunctionSwitchController:EnterWorldState(WorldState)
  local Count = self.WorldStateCountMap[WorldState]
  if nil ~= Count then
    self.WorldStateCountMap[WorldState] = Count + 1
  else
    self.WorldStateCountMap[WorldState] = 1
    _SP.WorldStateSystem:EnterState(WorldState)
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_SFC_SystemFunctionSwitchController:EnterWorldState: %s = %s", tostring(WorldState), tostring(self.WorldStateCountMap[WorldState]))
end

function s_CSM_SFC_SystemFunctionSwitchController:LeaveWorldState(WorldState)
  local Count = self.WorldStateCountMap[WorldState]
  if nil == Count then
    return
  end
  Count = Count - 1
  _SP.Logger.LogWithGFrameNumber("s_CSM_SFC_SystemFunctionSwitchController:LeaveWorldState: %s = %s", tostring(WorldState), tostring(Count))
  if Count > 0 then
    self.WorldStateCountMap[WorldState] = Count
  else
    self.WorldStateCountMap[WorldState] = nil
    _SP.WorldStateSystem:LeaveState(WorldState)
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:StartDisableInput()
  self.DisableInputCount = self.DisableInputCount + 1
  if self.DisableInputCount > 1 then
    return
  end
  _SP.UIManager:DisableInput("SystemFunctionController")
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if nil ~= RoleManager then
    RoleManager:DisableAllInputAction(true)
  else
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:StartDisableInput: Module \"RoleManager\" not found !")
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:StopDisableInput()
  self.DisableInputCount = math.max(self.DisableInputCount - 1, 0)
  if self.DisableInputCount > 0 then
    return
  end
  _SP.UIManager:EnableInput("SystemFunctionController")
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if nil ~= RoleManager then
    RoleManager:DisableAllInputAction(false)
  else
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:StopDisableInput: Module \"RoleManager\" not found !")
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:RequestGamePause(Context)
  if nil == Context then
    return
  end
  local PauseGameReason = Context:GetPauseGameReason()
  if nil ~= PauseGameReason and nil ~= self.TimeDilationModule then
    self.GamePauseReasonCountMap[PauseGameReason] = (self.GamePauseReasonCountMap[PauseGameReason] or 0) + 1
    self.TimeDilationModule:RequestGamePause(PauseGameReason)
  end
  local PauseType = Context:GetPauseType()
  if nil ~= PauseType and nil == self.GlobalSystemPauseGroupMap[Context.SystemFunctionGroup] then
    _SP.OwningGameInstance:RequestGlobalSystemPause(PauseType, "SystemFunctionGroup_" .. Context.SystemFunctionGroup)
    self.GlobalSystemPauseGroupMap[Context.SystemFunctionGroup] = PauseType
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:CancelGamePause(Context)
  if nil == Context then
    return
  end
  local PauseType = Context:GetPauseType()
  if nil ~= PauseType and nil ~= self.GlobalSystemPauseGroupMap[Context.SystemFunctionGroup] then
    _SP.OwningGameInstance:CancelGlobalSystemPause(PauseType, "SystemFunctionGroup_" .. Context.SystemFunctionGroup)
    self.GlobalSystemPauseGroupMap[Context.SystemFunctionGroup] = nil
  end
  local PauseGameReason = Context:GetPauseGameReason()
  if nil ~= PauseGameReason and nil ~= self.TimeDilationModule then
    local Count = (self.GamePauseReasonCountMap[PauseGameReason] or 0) - 1
    if Count > 0 then
      self.GamePauseReasonCountMap[PauseGameReason] = Count
    else
      self.GamePauseReasonCountMap[PauseGameReason] = nil
    end
    self.TimeDilationModule:CancelGamePause(PauseGameReason)
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:RequestUIBlur(Context)
  if nil == Context then
    return
  end
  if not Context:IsNeedBlur() then
    return
  end
  _SP.UIManager:StartBlur("SystemFunctionController")
end

function s_CSM_SFC_SystemFunctionSwitchController:CancelUIBlur(Context)
  if nil == Context then
    return
  end
  if not Context:IsNeedBlur() then
    return
  end
  _SP.UIManager:EndBlur("SystemFunctionController")
end

function s_CSM_SFC_SystemFunctionSwitchController:CallSystemUpdate(SystemFunctionType, UpdateReason, ActiveReason, ActiveParams, DeActiveReason, DeActiveParams, SwitcherHandle)
  local FunctionInfo = self.SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
  if nil == FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CallSystemUpdate: FunctionInfo not found by SystemFunctionType = %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return
  end
  local Params = self.SystemFunctionInfoCenter:BorrowTempTable()
  local ActiveParamsMap = type(ActiveReason) == "string" and nil ~= ActiveParams and self.SystemFunctionInfoCenter:BorrowTempTable() or nil
  local DeActiveParamsMap = type(DeActiveReason) == "string" and nil ~= DeActiveParams and self.SystemFunctionInfoCenter:BorrowTempTable() or nil
  FunctionInfo.FunctionActiveData:BuildActiveParams(Params)
  if nil ~= ActiveParamsMap then
    ActiveParamsMap[ActiveReason] = ActiveParams
    Params.ActiveParams = ActiveParamsMap
  end
  if nil ~= DeActiveParamsMap then
    DeActiveParamsMap[DeActiveReason] = DeActiveParams
    Params.DeActiveParams = DeActiveParamsMap
  end
  if nil ~= SwitcherHandle then
    Params.SwitcherHandle = SwitcherHandle
    Params.SwitcherParams = SwitcherHandle.SwitcherParams[SystemFunctionType]
  end
  self.SystemFunctionInfoCenter:OnSystemFunctionUpdate(SystemFunctionType, Params, UpdateReason)
  if nil ~= ActiveParamsMap then
    self.SystemFunctionInfoCenter:ReturnTempTable(ActiveParamsMap)
  end
  if nil ~= DeActiveParamsMap then
    self.SystemFunctionInfoCenter:ReturnTempTable(DeActiveParamsMap)
  end
  self.SystemFunctionInfoCenter:ReturnTempTable(Params)
end

function s_CSM_SFC_SystemFunctionSwitchController:OnUpdateMouseCursor()
  local ShowCursor = false
  local SystemFunctionConfig = _SP.SystemFunctionController.Config.SystemFunctionConfig
  if nil ~= SystemFunctionConfig then
    for _, SwitchInfo in pairs(self.SwitchingContextMap) do
      if nil ~= SwitchInfo.Context_To then
        for _, SystemFunctionType in ipairs(SwitchInfo.Context_To.CurrentActiveSystemList) do
          local Config = SystemFunctionConfig[SystemFunctionType]
          if nil ~= Config then
            if Config.ShowCursor then
              ShowCursor = true
              break
            end
          else
            _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:OnUpdateMouseCursor: SystemFunctionConfig not found by SystemFunctionType = %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
          end
        end
        if ShowCursor then
          break
        end
      end
    end
    if ShowCursor then
      goto lbl_88
    end
    for _, Context in pairs(self.CurrentContextMap) do
      for _, SystemFunctionType in ipairs(Context.CurrentActiveSystemList) do
        local Config = SystemFunctionConfig[SystemFunctionType]
        if nil ~= Config then
          if Config.ShowCursor then
            ShowCursor = true
            break
          end
        else
          _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:OnUpdateMouseCursor: SystemFunctionConfig not found by SystemFunctionType = %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
        end
      end
      if ShowCursor then
        break
      end
    end
  else
    _SP.Logger.LogError("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:OnUpdateMouseCursor: _SP.SystemFunctionController.Config.SystemFunctionConfig is nil !")
  end
  ::lbl_88::
  _SP.SPUtil.ShowMouseCursor(ShowCursor, "SystemFunctionController")
end

function s_CSM_SFC_SystemFunctionSwitchController:CollectGarbage()
  local kb_count_before = collectgarbage("count")
  local GCManager = UE.USPGCManager.Get(_SP.GetWorld())
  if nil == GCManager then
    _SP.Logger.LogError("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CollectGarbage GCManager is nil.")
    return
  end
  GCManager:ForceTriggerFullGC()
  local kb_count_after = collectgarbage("count")
  UE.UKismetSystemLibrary.CollectGarbage()
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:CollectGarbage: %.2f KB collected", kb_count_before - kb_count_after)
end

function s_CSM_SFC_SystemFunctionSwitchController:IsSystemFunctionGroupValid(SystemFunctionGroup)
  return not not self.GroupValidStateMap[SystemFunctionGroup]
end

function s_CSM_SFC_SystemFunctionSwitchController:BuildSwitchContext(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, OverrideConfig)
  local GroupConfig = _SP.SystemFunctionController.Config.SystemFunctionGroupConfig[SystemFunctionGroup]
  if nil == GroupConfig then
    _SP.Logger.LogError("s_CSM_SFC_SystemFunctionSwitchController:BuildSwitchContext: System function group config not found by %s", SystemFunctionGroup)
    return nil
  end
  return self.ContextClass.New(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, self:CreateSwitcherHandle(GroupConfig.SwitcherType), OverrideConfig)
end

function s_CSM_SFC_SystemFunctionSwitchController:SwitchContext(Context_To)
  if nil == Context_To then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:SwitchContext: Context is nil !")
    return nil
  end
  if nil ~= self.DelayedSwitchRequestQueue then
    _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:SwitchContext: %s will be switched after initialization", Context_To.SystemFunctionGroup)
    self.DelayedSwitchRequestQueue[#self.DelayedSwitchRequestQueue + 1] = Context_To
    return Context_To.SwitcherHandle
  end
  if Context_To.SwitchToReason == _SP.SystemFunctionController.Config.SwitchReason.UserOperation and _SP.SystemFunctionController.Config.UserOperationLimitWorldStateMap[_SP.WorldStateSystem:GetCurrentWorldState()] then
    _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:SwitchContext: Can't switch %s by user operation during world state %s", Context_To.SystemFunctionGroup, tostring(_SP.WorldStateSystem:GetCurrentWorldState()))
    return nil
  end
  local IsValid, Message = Context_To:IsValid()
  if not IsValid then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:SwitchContext: %s !", Message)
    return nil
  end
  if not self:IsSystemFunctionGroupValid(Context_To.SystemFunctionGroup) then
    local InvalidModules = self.SystemFunctionInfoCenter:BorrowTempTable()
    if self:GetGroupInvalidModules(Context_To.SystemFunctionGroup, InvalidModules) then
      _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:SwitchContext: Sub modules { %s } not in current main module %s", table.concat(InvalidModules, ", "), tostring(_SP.FindValueKeyInTbl(_SP.CommonDefine.ModuleType, _SP.ModuleManager.CurrentModuleType)))
    end
    self.SystemFunctionInfoCenter:ReturnTempTable(InvalidModules)
    return nil
  end
  local VerboseLog = self.ParentSubModule:IsVerboseLog()
  if Context_To:IsFloating() then
    if self:TryStartSwitch(nil, Context_To) then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:SwitchContext: Floating group: %s", Context_To:ToString(nil, VerboseLog))
      return Context_To.SwitcherHandle
    end
    return nil
  end
  if Context_To:IsDependent() then
    local DependentMap = Context_To:HasDependentGroupConfig() and Context_To:BuildDependentGroupConfigMap() or nil
    if nil == DependentMap then
      return nil
    end
    for _, SwitchInfo in pairs(self.SwitchingContextMap) do
      if nil ~= SwitchInfo.Context_To and SwitchInfo.Context_To:IsMutexOrBackground() and DependentMap[SwitchInfo.Context_To.SystemFunctionGroup] then
        local Result, SwitcherHandle = self:AttachDependentGroup(SwitchInfo.Context_To, Context_To)
        return Result and SwitcherHandle or nil
      end
    end
    for _, Context in ipairs(self.CutInMutexQueue) do
      if DependentMap[Context.SystemFunctionGroup] then
        local Result, SwitcherHandle = self:AttachDependentGroup(Context, Context_To)
        return Result and SwitcherHandle or nil
      end
    end
    for _, Context in pairs(self.CurrentContextMap) do
      if Context:IsMutexOrBackground() and DependentMap[Context.SystemFunctionGroup] then
        local Result, SwitcherHandle = self:AttachDependentGroup(Context, Context_To)
        return Result and SwitcherHandle or nil
      end
    end
    for _, Context in ipairs(self.LineUpMutexQueue) do
      if DependentMap[Context.SystemFunctionGroup] then
        local Result, SwitcherHandle = self:AttachDependentGroup(Context, Context_To)
        return Result and SwitcherHandle or nil
      end
    end
    for _, Context in ipairs(self.PastMutexStack) do
      if DependentMap[Context.SystemFunctionGroup] then
        local Result, SwitcherHandle = self:AttachDependentGroup(Context, Context_To)
        return Result and SwitcherHandle or nil
      end
    end
    for _, Context in ipairs(self.BackgroundStack) do
      if DependentMap[Context.SystemFunctionGroup] then
        local Result, SwitcherHandle = self:AttachDependentGroup(Context, Context_To)
        return Result and SwitcherHandle or nil
      end
    end
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:SwitchContext: No group can be dependent: %s", Context_To:ToString(nil, VerboseLog))
    return nil
  end
  local SwitchState = _SP.SystemFunctionController.Config.SwitchState
  local State, ExistingContext = self:GetGroupStateAndContext(Context_To.SystemFunctionGroup)
  if Context_To:IsBackground() then
    if State ~= SwitchState.None then
      _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:SwitchContext: Attempt to switch background group %s which is %s", Context_To.SystemFunctionGroup, self:GetGroupStateName(State))
      return nil
    end
    table.insert(self.BackgroundStack, 1, Context_To)
    _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:SwitchContext: Push background group: %s", Context_To:ToString(nil, VerboseLog))
    return Context_To.SwitcherHandle
  end
  if State == SwitchState.Past then
    local Found = false
    for Index, ExistingContext in ipairs(self.PastMutexStack) do
      if ExistingContext.SystemFunctionGroup == Context_To.SystemFunctionGroup then
        Found = true
      end
      if Found then
        table.remove(self.PastMutexStack, Index)
      end
    end
  elseif State ~= SwitchState.None then
    if nil ~= ExistingContext then
      self:DetachAllDependentGroup(ExistingContext)
      self:EnqueueExtraActiveParams(ExistingContext, Context_To.ActiveReason, Context_To.ActiveParams, State == SwitchState.Active and _SP.SystemFunctionController.Config.UpdateReason.Active or nil)
      return ExistingContext.SwitcherHandle
    else
      _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:SwitchContext: Attempt to switch mutex group %s which is %s", Context_To.SystemFunctionGroup, self:GetGroupStateName(State))
      return nil
    end
  end
  local Index = 1
  if Context_To:IsSwitchByUserOperation() then
    if #self.CutInMutexQueue > 0 or self:IsMutexOrBackgroundSwitching() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:SwitchContext: Can't switch %s by user operation during another group activating", Context_To.SystemFunctionGroup)
      return nil
    end
    Index = #self.CutInMutexQueue + 1
    self.CutInMutexQueue[Index] = Context_To
  else
    Index = #self.LineUpMutexQueue + 1
    self.LineUpMutexQueue[Index] = Context_To
    Index = Index + #self.CutInMutexQueue
  end
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:SwitchContext: Enqueue mutex group to position %d: %s", Index, Context_To:ToString(nil, VerboseLog))
  return Context_To.SwitcherHandle
end

function s_CSM_SFC_SystemFunctionSwitchController:SwitchGroup(SystemFunctionGroup, SwitchReason, ActiveParams, ActiveReason, OverrideConfig)
  return self:SwitchContext(self:BuildSwitchContext(SystemFunctionGroup, SwitchReason, ActiveReason or SystemFunctionGroup, ActiveParams, OverrideConfig))
end

function s_CSM_SFC_SystemFunctionSwitchController:SwitchGroupImmediately(SystemFunctionGroup, SwitchReason, ActiveParams, ActiveReason, OverrideConfig)
  local SwitcherHandle = self:SwitchContext(self:BuildSwitchContext(SystemFunctionGroup, SwitchReason, ActiveReason or SystemFunctionGroup, ActiveParams, OverrideConfig))
  if nil == SwitcherHandle then
    return false, nil
  end
  self:OnCoreTick(0)
  if self:GetGroupState(SystemFunctionGroup) == _SP.SystemFunctionController.Config.SwitchState.None then
    return false, nil
  end
  return true, SwitcherHandle
end

function s_CSM_SFC_SystemFunctionSwitchController:ExitSystemFunctionGroup(Context_From, DeActiveReason, DeActiveParams)
  if nil == Context_From then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:ExitSystemFunctionGroup: %s", Context_From.SystemFunctionGroup)
  local Context_ToExit = self.CurrentContextMap[Context_From.SystemFunctionGroup]
  if nil == Context_ToExit then
    Context_ToExit = self:GetSwitchingGroup(Context_From.SystemFunctionGroup)
  end
  if nil ~= Context_ToExit then
    self:MarkPendingKill(Context_ToExit, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
    if type(DeActiveReason) == "string" then
      for _, SystemFunctionType in ipairs(Context_ToExit.SystemFunctionGroupConfig.SystemTypeList) do
        local FunctionInfo = self.SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
        if nil ~= FunctionInfo then
          local DeActiveInfoTbl = FunctionInfo.FunctionActiveData.DeActiveInfoMap[Context_ToExit.DeActiveReason]
          if nil ~= DeActiveInfoTbl then
            DeActiveInfoTbl.ParamsTbl = DeActiveParams
            FunctionInfo.FunctionActiveData.DeActiveInfoMap[Context_ToExit.DeActiveReason] = nil
            FunctionInfo.FunctionActiveData.DeActiveInfoMap[DeActiveReason] = DeActiveInfoTbl
          end
        else
          _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:ExitSystemFunctionGroup: FunctionInfo not found by SystemFunctionType = %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
        end
      end
      Context_ToExit.DeActiveReason = DeActiveReason
      Context_ToExit.DeActiveParams = DeActiveParams
    end
    return true
  elseif Context_From:IsBackground() then
    for Index, Context in ipairs(self.BackgroundStack) do
      if Context.SystemFunctionGroup == Context_From.SystemFunctionGroup then
        table.remove(self.BackgroundStack, Index)
        return true
      end
    end
  elseif Context_From:IsMutex() then
    for Index, Context in ipairs(self.CutInMutexQueue) do
      if Context.SystemFunctionGroup == Context_From.SystemFunctionGroup then
        table.remove(self.CutInMutexQueue, Index)
        return true
      end
    end
    for Index, Context in ipairs(self.LineUpMutexQueue) do
      if Context.SystemFunctionGroup == Context_From.SystemFunctionGroup then
        table.remove(self.LineUpMutexQueue, Index)
        return true
      end
    end
    for Index, Context in ipairs(self.PastMutexStack) do
      if Context.SystemFunctionGroup == Context_From.SystemFunctionGroup then
        table.remove(self.PastMutexStack, Index)
        return true
      end
    end
  elseif Context_From:IsDependent() then
    for _, SwitchInfo in pairs(self.SwitchingContextMap) do
      if nil ~= SwitchInfo.Context_To and SwitchInfo.Context_To:HasAttachedDependentGroup(Context_From) then
        SwitchInfo.Context_To:DetachDependentGroup(Context_From.SystemFunctionGroup)
        return true
      end
    end
    for _, Context in pairs(self.CurrentContextMap) do
      if Context:HasAttachedDependentGroup(Context_From) then
        Context:DetachDependentGroup(Context_From.SystemFunctionGroup)
        return true
      end
    end
    for _, Context in ipairs(self.CutInMutexQueue) do
      if Context:HasAttachedDependentGroup(Context_From) then
        Context:DetachDependentGroup(Context_From.SystemFunctionGroup)
        return true
      end
    end
    for _, Context in ipairs(self.LineUpMutexQueue) do
      if Context:HasAttachedDependentGroup(Context_From) then
        Context:DetachDependentGroup(Context_From.SystemFunctionGroup)
        return true
      end
    end
    for _, Context in ipairs(self.PastMutexStack) do
      if Context:HasAttachedDependentGroup(Context_From) then
        Context:DetachDependentGroup(Context_From.SystemFunctionGroup)
        return true
      end
    end
    for _, Context in ipairs(self.BackgroundStack) do
      if Context:HasAttachedDependentGroup(Context_From) then
        Context:DetachDependentGroup(Context_From.SystemFunctionGroup)
        return true
      end
    end
  end
  return false
end

function s_CSM_SFC_SystemFunctionSwitchController:ExitToBackground(DeActiveReason, DeActiveParams)
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:ExitToBackground: DeActiveReason=%s, DeActiveParams=%s", tostring(DeActiveReason), type(DeActiveParams) == "table" and _SP.TableToString(DeActiveParams, 1) or tostring(DeActiveParams))
  for _, Context in pairs(self.CurrentContextMap) do
    if not Context:IsBackground() and not Context:IsFloating() then
      self:ExitSystemFunctionGroup(Context, DeActiveReason, DeActiveParams)
    end
  end
  self:ClearPastMutexStack(true)
end

function s_CSM_SFC_SystemFunctionSwitchController:ExitAllSystemFunctionGroup(Context_From, DeActiveReason, DeActiveParams, IncludeCriticalGroup)
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:ExitAllSystemFunctionGroup: Context_From=%s, DeActiveReason=%s, DeActiveParams=%s, IncludeCriticalGroup=%s", nil ~= Context_From and Context_From.SystemFunctionGroup or "nil", tostring(DeActiveReason), type(DeActiveParams) == "table" and _SP.TableToString(DeActiveParams, 1) or tostring(DeActiveParams), tostring(IncludeCriticalGroup))
  if nil ~= Context_From then
    self:ExitSystemFunctionGroup(Context_From, DeActiveReason, DeActiveParams)
  end
  for _, Context in pairs(self.CurrentContextMap) do
    if Context ~= Context_From and (not Context:IsCritical() or IncludeCriticalGroup) then
      self:ExitSystemFunctionGroup(Context, DeActiveReason, DeActiveParams)
    end
  end
  self:ClearPastMutexStack(IncludeCriticalGroup)
end

function s_CSM_SFC_SystemFunctionSwitchController:ExitCurrentMutexGroup()
  if self.CurrentMutexOrBackgroundContext == nil then
    return
  end
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:ExitCurrentMutexGroup")
  self:ExitSystemFunctionGroup(self.CurrentMutexOrBackgroundContext)
end

function s_CSM_SFC_SystemFunctionSwitchController:GetGroupStateName(State)
  return _SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.SwitchState, State) or string.format("UnknownState(%s)", tostring(State))
end

function s_CSM_SFC_SystemFunctionSwitchController:GetGroupState(SystemFunctionGroup)
  local State = self:GetGroupStateAndContext(SystemFunctionGroup)
  return State
end

function s_CSM_SFC_SystemFunctionSwitchController:IsGroupExist(SystemFunctionGroup)
  return self:GetGroupState(SystemFunctionGroup) ~= _SP.SystemFunctionController.Config.SwitchState.None
end

function s_CSM_SFC_SystemFunctionSwitchController:IsSwitching(SystemFunctionGroup)
  if type(SystemFunctionGroup) == "string" then
    return self:GetSwitchingGroup(SystemFunctionGroup) ~= nil
  else
    return nil ~= next(self.SwitchingContextMap)
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:IsSwitchingFrom(SystemFunctionGroup)
  local Context, Type = self:GetSwitchingGroup(SystemFunctionGroup)
  return nil ~= Context and Type == _SP.SystemFunctionController.Config.SwitchState.DeActivating
end

function s_CSM_SFC_SystemFunctionSwitchController:IsSwitchingTo(SystemFunctionGroup)
  local Context, Type = self:GetSwitchingGroup(SystemFunctionGroup)
  return nil ~= Context and Type == _SP.SystemFunctionController.Config.SwitchState.Activating
end

function s_CSM_SFC_SystemFunctionSwitchController:GetAnotherSwitchingGroup(SystemFunctionGroup)
  for _, SwitchInfo in pairs(self.SwitchingContextMap) do
    if SwitchInfo.Context_From ~= nil and SwitchInfo.Context_From.SystemFunctionGroup == SystemFunctionGroup then
      return nil ~= SwitchInfo.Context_To and SwitchInfo.Context_To.SystemFunctionGroup or nil, _SP.SystemFunctionController.Config.SwitchState.Activating
    elseif nil ~= SwitchInfo.Context_To and SwitchInfo.Context_To.SystemFunctionGroup == SystemFunctionGroup then
      return SwitchInfo.Context_From ~= nil and SwitchInfo.Context_From.SystemFunctionGroup or nil, _SP.SystemFunctionController.Config.SwitchState.DeActivating
    end
  end
  return nil, nil
end

function s_CSM_SFC_SystemFunctionSwitchController:IsMutexOrBackgroundSwitching()
  return self.SwitchingMutexOrBackgroundContext ~= nil
end

function s_CSM_SFC_SystemFunctionSwitchController:IsActivating(SystemFunctionGroup)
  if type(SystemFunctionGroup) == "string" then
    return self:IsSwitchingTo(SystemFunctionGroup)
  else
    for _, SwitchInfo in pairs(self.SwitchingContextMap) do
      if SwitchInfo.Context_To ~= nil then
        return true
      end
    end
  end
  return false
end

function s_CSM_SFC_SystemFunctionSwitchController:IsFirstActivating(SystemFunctionGroup)
  local Context, Type = self:GetSwitchingGroup(SystemFunctionGroup)
  return nil ~= Context and Context.SwitchToReason ~= _SP.SystemFunctionController.Config.SwitchReason.GroupManagement and Type == _SP.SystemFunctionController.Config.SwitchState.Activating
end

function s_CSM_SFC_SystemFunctionSwitchController:IsJumpingBack(SystemFunctionGroup)
  local Context, Type = self:GetSwitchingGroup(SystemFunctionGroup)
  return nil ~= Context and Context.SwitchToReason == _SP.SystemFunctionController.Config.SwitchReason.GroupManagement and Type == _SP.SystemFunctionController.Config.SwitchState.Activating
end

function s_CSM_SFC_SystemFunctionSwitchController:IsDeActivating(SystemFunctionGroup)
  if type(SystemFunctionGroup) == "string" then
    return self:IsSwitchingFrom(SystemFunctionGroup)
  else
    for _, SwitchInfo in pairs(self.SwitchingContextMap) do
      if SwitchInfo.Context_From ~= nil then
        return true
      end
    end
  end
  return false
end

function s_CSM_SFC_SystemFunctionSwitchController:IsJumpingOut(SystemFunctionGroup)
  local Context, Type = self:GetSwitchingGroup(SystemFunctionGroup)
  return nil ~= Context and Context.SwitchFromReason == _SP.SystemFunctionController.Config.SwitchReason.GroupManagement and Type == _SP.SystemFunctionController.Config.SwitchState.DeActivating
end

function s_CSM_SFC_SystemFunctionSwitchController:IsLastDeActivating(SystemFunctionGroup)
  local Context, Type = self:GetSwitchingGroup(SystemFunctionGroup)
  return nil ~= Context and Context.SwitchFromReason ~= _SP.SystemFunctionController.Config.SwitchReason.GroupManagement and Type == _SP.SystemFunctionController.Config.SwitchState.DeActivating
end

function s_CSM_SFC_SystemFunctionSwitchController:IsActiveGroup(SystemFunctionGroup)
  return self.CurrentContextMap[SystemFunctionGroup] ~= nil
end

function s_CSM_SFC_SystemFunctionSwitchController:IsPendingKill(SystemFunctionGroup)
  return type(SystemFunctionGroup) == "string" and self.PendingKillContextMap[SystemFunctionGroup] ~= nil
end

function s_CSM_SFC_SystemFunctionSwitchController:GetSwitchingSystemParams(SystemFunctionType, OutSystemParams)
  for _, SwitchInfo in pairs(self.SwitchingContextMap) do
    local context
    if SwitchInfo.Context_From ~= nil and SwitchInfo.Context_From:HasSystem(SystemFunctionType) then
      context = SwitchInfo.Context_From
    elseif nil ~= SwitchInfo.Context_To and SwitchInfo.Context_To:HasSystem(SystemFunctionType) then
      context = SwitchInfo.Context_To
    end
    if nil ~= context then
      if nil == OutSystemParams then
        OutSystemParams = {}
      end
      OutSystemParams.ActiveParams = {
        [context.ActiveReason] = context.ActiveParams
      }
      OutSystemParams.DeActiveParams = {
        [context.DeActiveReason] = context.DeActiveParams
      }
      OutSystemParams.SwitcherHandle = context.SwitcherHandle
      OutSystemParams.SwitcherParams = context.SwitcherHandle.SwitcherParams[SystemFunctionType]
      return true, OutSystemParams
    end
  end
  return false, nil
end

function s_CSM_SFC_SystemFunctionSwitchController:GetSwitchingSwitcherHandle(SystemFunctionType)
  for _, SwitchInfo in pairs(self.SwitchingContextMap) do
    if SwitchInfo.Context_From ~= nil and SwitchInfo.Context_From:HasSystem(SystemFunctionType) then
      return SwitchInfo.Context_From.SwitcherHandle
    elseif nil ~= SwitchInfo.Context_To and SwitchInfo.Context_To:HasSystem(SystemFunctionType) then
      return SwitchInfo.Context_To.SwitcherHandle
    end
  end
  return nil
end

function s_CSM_SFC_SystemFunctionSwitchController:GetActiveSwitcherHandle(SystemFunctionType)
  for _, Context in pairs(self.CurrentContextMap) do
    if Context:HasSystem(SystemFunctionType) then
      return Context.SwitcherHandle
    end
  end
  return nil
end

function s_CSM_SFC_SystemFunctionSwitchController:GetCurrentGroups(OutSystemGroups)
  for _, Context in pairs(self.CurrentContextMap) do
    if nil == OutSystemGroups then
      OutSystemGroups = {}
    end
    OutSystemGroups[#OutSystemGroups + 1] = Context.SystemFunctionGroup
  end
  return OutSystemGroups
end

function s_CSM_SFC_SystemFunctionSwitchController:GetCurrentGroupsByCategory(Categories, OutMatchList, OutMismatchList)
  if nil == OutMatchList then
    OutMatchList = {}
  end
  if nil == OutMismatchList then
    OutMismatchList = {}
  end
  if not Categories or 0 == #Categories then
    return OutMatchList, OutMismatchList
  end
  local CategoryMap = {}
  for _, Category in ipairs(Categories) do
    CategoryMap[Category] = true
  end
  for _, SwitchInfo in pairs(self.SwitchingContextMap) do
    if nil ~= SwitchInfo.Context_To then
      if CategoryMap[SwitchInfo.Context_To.SystemFunctionGroupConfig.Category] then
        OutMatchList[#OutMatchList + 1] = SwitchInfo.Context_To.SystemFunctionGroupConfig.Name
      else
        OutMismatchList[#OutMismatchList + 1] = SwitchInfo.Context_To.SystemFunctionGroupConfig.Name
      end
    end
  end
  for _, Switcher in ipairs(self.CutInMutexQueue) do
    if CategoryMap[Switcher.SystemFunctionGroupConfig.Category] then
      OutMatchList[#OutMatchList + 1] = Switcher.SystemFunctionGroupConfig.Name
    else
      OutMismatchList[#OutMismatchList + 1] = Switcher.SystemFunctionGroupConfig.Name
    end
  end
  for _, Switcher in ipairs(self.LineUpMutexQueue) do
    if CategoryMap[Switcher.SystemFunctionGroupConfig.Category] then
      OutMatchList[#OutMatchList + 1] = Switcher.SystemFunctionGroupConfig.Name
    else
      OutMismatchList[#OutMismatchList + 1] = Switcher.SystemFunctionGroupConfig.Name
    end
  end
  for _, Context in pairs(self.CurrentContextMap) do
    if CategoryMap[Context.SystemFunctionGroupConfig.Category] then
      OutMatchList[#OutMatchList + 1] = Context.SystemFunctionGroupConfig.Name
    else
      OutMismatchList[#OutMismatchList + 1] = Context.SystemFunctionGroupConfig.Name
    end
  end
  return OutMatchList, OutMismatchList
end

function s_CSM_SFC_SystemFunctionSwitchController:OnSystemFunctionActiveFinish(SystemFunctionType)
  if self.ParentSubModule:IsVerboseLog() then
    _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:OnSystemFunctionActiveFinish: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
  end
  local SwitchingMap = _SP.CopyTable(self.SwitchingContextMap, self.SystemFunctionInfoCenter:BorrowTempTable())
  for Switcher, SwitchInfo in pairs(SwitchingMap) do
    if Switcher.SwitchStep_ContextTo_SystemFunctionActiveFinish ~= nil and nil ~= SwitchInfo.Context_To and SwitchInfo.Context_To:HasSystem(SystemFunctionType) then
      Switcher:SwitchStep_ContextTo_SystemFunctionActiveFinish(SystemFunctionType)
    end
  end
  self.SystemFunctionInfoCenter:ReturnTempTable(SwitchingMap)
end

function s_CSM_SFC_SystemFunctionSwitchController:OnSystemFunctionDeActiveFinish(SystemFunctionType)
  if self.ParentSubModule:IsVerboseLog() then
    _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:OnSystemFunctionDeActiveFinish: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
  end
  local SwitchingMap = _SP.CopyTable(self.SwitchingContextMap, self.SystemFunctionInfoCenter:BorrowTempTable())
  for Switcher, SwitchInfo in pairs(SwitchingMap) do
    if Switcher.SwitchStep_ContextFrom_SystemFunctionDeActiveFinish ~= nil and nil ~= SwitchInfo.Context_From and SwitchInfo.Context_From:HasSystem(SystemFunctionType) then
      Switcher:SwitchStep_ContextFrom_SystemFunctionDeActiveFinish(SystemFunctionType)
    end
  end
  self.SystemFunctionInfoCenter:ReturnTempTable(SwitchingMap)
end

function s_CSM_SFC_SystemFunctionSwitchController:RegisterSystemParamCheckFunction(SystemFunctionType, LuaObject, Function)
  if not self.ParentSubModule:IsSystemFunctionTypeValid(SystemFunctionType) then
    _SP.Logger.LogError("s_CSM_SFC_SystemFunctionSwitchController:RegisterSystemParamCheckFunction: Invalid system function type = %s", tostring(SystemFunctionType))
    return false
  end
  local FunctionInfo = self.SystemParamCheckFunctionMap[SystemFunctionType]
  if nil ~= FunctionInfo then
    _SP.Logger.LogWarn("s_CSM_SFC_SystemFunctionSwitchController:RegisterSystemParamCheckFunction: System %s's parameter check function already registered !", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return false
  end
  self.SystemParamCheckFunctionMap[SystemFunctionType] = {LuaObject = LuaObject, Function = Function}
  return true
end

function s_CSM_SFC_SystemFunctionSwitchController:UnRegisterSystemParamCheckFunction(SystemFunctionType)
  if not self.ParentSubModule:IsSystemFunctionTypeValid(SystemFunctionType) then
    _SP.Logger.LogError("s_CSM_SFC_SystemFunctionSwitchController:UnRegisterSystemParamCheckFunction: Invalid system function type = %s", tostring(SystemFunctionType))
    return false
  end
  local FunctionInfo = self.SystemParamCheckFunctionMap[SystemFunctionType]
  if nil == FunctionInfo then
    _SP.Logger.LogWarn("s_CSM_SFC_SystemFunctionSwitchController:UnRegisterSystemParamCheckFunction: System %s's parameter check function not registered !", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return false
  end
  self.SystemParamCheckFunctionMap[SystemFunctionType] = nil
  return true
end

function s_CSM_SFC_SystemFunctionSwitchController:IsSystemParamValid(SystemFunctionType, Params, SwitchSource)
  local FunctionInfo = self.SystemParamCheckFunctionMap[SystemFunctionType]
  if nil == FunctionInfo then
    return true
  end
  local result, message, CannotSwitchSystemType = FunctionInfo.Function(FunctionInfo.LuaObject, Params, SwitchSource or _SP.SystemFunctionController.Config.SwitchSource.SwitchContext)
  return result, message, CannotSwitchSystemType
end

function s_CSM_SFC_SystemFunctionSwitchController:GetTrackActionID(SystemFunctionGroup)
  for _, SwitchInfo in pairs(self.SwitchingContextMap) do
    if SwitchInfo.Context_From ~= nil and SwitchInfo.Context_From.SystemFunctionGroup == SystemFunctionGroup then
      return SwitchInfo.Context_From:GetTrackActionID()
    elseif nil ~= SwitchInfo.Context_To and SwitchInfo.Context_To.SystemFunctionGroup == SystemFunctionGroup then
      return SwitchInfo.Context_To:GetTrackActionID()
    end
  end
  for _, Context in pairs(self.CurrentContextMap) do
    if Context.SystemFunctionGroup == SystemFunctionGroup then
      return Context:GetTrackActionID()
    end
  end
  return nil
end

function s_CSM_SFC_SystemFunctionSwitchController:SetTrackActiveParams(SystemFunctionGroup, TrackActiveParams)
  for _, SwitchInfo in pairs(self.SwitchingContextMap) do
    if SwitchInfo.Context_To ~= nil and SwitchInfo.Context_To.SystemFunctionGroup == SystemFunctionGroup then
      SwitchInfo.Context_To:SetTrackActiveParams(TrackActiveParams)
    end
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:AppendTrackActiveParams(SystemFunctionGroup, key, value)
  for _, SwitchInfo in pairs(self.SwitchingContextMap) do
    if SwitchInfo.Context_To ~= nil and SwitchInfo.Context_To.SystemFunctionGroup == SystemFunctionGroup then
      SwitchInfo.Context_To:AppendTrackActiveParams(key, value)
    end
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:SetTrackDeActiveParams(SystemFunctionGroup, TrackDeActiveParams)
  for _, SwitchInfo in pairs(self.SwitchingContextMap) do
    if SwitchInfo.Context_From ~= nil and SwitchInfo.Context_From.SystemFunctionGroup == SystemFunctionGroup then
      SwitchInfo.Context_From:SetTrackDeActiveParams(TrackDeActiveParams)
    end
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:AppendTrackDeActiveParams(SystemFunctionGroup, key, value)
  for _, SwitchInfo in pairs(self.SwitchingContextMap) do
    if SwitchInfo.Context_From ~= nil and SwitchInfo.Context_From.SystemFunctionGroup == SystemFunctionGroup then
      SwitchInfo.Context_From:AppendTrackDeActiveParams(key, value)
    end
  end
end

function s_CSM_SFC_SystemFunctionSwitchController:RegisterSwitchStartDelegate(LuaObject, Callback, ...)
  return self.SwitchStartDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_SFC_SystemFunctionSwitchController:UnRegisterSwitchStartDelegate(BindID)
  self.SwitchStartDelegate:UnRegister(BindID)
end

function s_CSM_SFC_SystemFunctionSwitchController:RegisterSwitchBeforeStepDelegate(LuaObject, Callback, ...)
  return self.SwitchBeforeStepDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_SFC_SystemFunctionSwitchController:UnRegisterSwitchBeforeStepDelegate(BindID)
  self.SwitchBeforeStepDelegate:UnRegister(BindID)
end

function s_CSM_SFC_SystemFunctionSwitchController:RegisterSwitchAfterStepDelegate(LuaObject, Callback, ...)
  return self.SwitchAfterStepDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_SFC_SystemFunctionSwitchController:UnRegisterSwitchAfterStepDelegate(BindID)
  self.SwitchAfterStepDelegate:UnRegister(BindID)
end

function s_CSM_SFC_SystemFunctionSwitchController:RegisterSwitchFinishDelegate(LuaObject, Callback, ...)
  return self.SwitchFinishDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_SFC_SystemFunctionSwitchController:UnRegisterSwitchFinishDelegate(BindID)
  self.SwitchFinishDelegate:UnRegister(BindID)
end

function s_CSM_SFC_SystemFunctionSwitchController:RegisterSwitchFailedDelegate(LuaObject, Callback, ...)
  return self.SwitchFailedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_SFC_SystemFunctionSwitchController:UnRegisterSwitchFailedDelegate(BindID)
  self.SwitchFailedDelegate:UnRegister(BindID)
end

function s_CSM_SFC_SystemFunctionSwitchController:RegisterSwitchCheckFailedDelegate(LuaObject, Callback, ...)
  return self.SwitchCheckFailedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_SFC_SystemFunctionSwitchController:UnRegisterSwitchCheckFailedDelegate(BindID)
  self.SwitchCheckFailedDelegate:UnRegister(BindID)
end

function s_CSM_SFC_SystemFunctionSwitchController:RegisterSwitchWastedDelegate(LuaObject, Callback, ...)
  return self.SwitchWastedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_SFC_SystemFunctionSwitchController:UnRegisterSwitchWastedDelegate(BindID)
  self.SwitchWastedDelegate:UnRegister(BindID)
end

local TempDependentMap = {}

function s_CSM_SFC_SystemFunctionSwitchController:HasMutexGroupCanAttach(SystemFunctionGroup)
  local GroupConfig = _SP.SystemFunctionController.Config.SystemFunctionGroupConfig[SystemFunctionGroup]
  if not GroupConfig then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:HasGroupCanAttach: SystemFunctionGroupConfig not found by SystemFunctionGroup = %s", SystemFunctionGroup)
    return false
  end
  if GroupConfig.Category ~= _SP.SystemFunctionController.Config.GroupCategory.Dependent then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionSwitchController:HasGroupCanAttach: SystemFunctionGroup %s is not Dependent category", SystemFunctionGroup)
    return false
  end
  if not GroupConfig.DependentGroups then
    return false
  end
  if 0 == #GroupConfig.DependentGroups then
    return false
  end
  _SP.SPUtil.ResetTable(TempDependentMap)
  for _, DependentGroup in ipairs(GroupConfig.DependentGroups) do
    TempDependentMap[DependentGroup] = true
  end
  for _, SwitchInfo in pairs(self.SwitchingContextMap) do
    if SwitchInfo.Context_To ~= nil and SwitchInfo.Context_To:IsMutex() and TempDependentMap[SwitchInfo.Context_To.SystemFunctionGroup] then
      return true
    end
  end
  for _, Context in ipairs(self.CutInMutexQueue) do
    if TempDependentMap[Context.SystemFunctionGroup] then
      return true
    end
  end
  for _, Context in pairs(self.CurrentContextMap) do
    if Context:IsMutex() and TempDependentMap[Context.SystemFunctionGroup] then
      return true
    end
  end
  for _, Context in ipairs(self.LineUpMutexQueue) do
    if TempDependentMap[Context.SystemFunctionGroup] then
      return true
    end
  end
  for _, Context in ipairs(self.PastMutexStack) do
    if TempDependentMap[Context.SystemFunctionGroup] then
      return true
    end
  end
  return false
end

return s_CSM_SFC_SystemFunctionSwitchController
