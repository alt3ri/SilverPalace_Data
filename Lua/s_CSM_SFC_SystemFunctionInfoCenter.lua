local s_CSM_SFC_SystemFunctionInfoCenter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SFC_SystemFunctionInfoCenter:OnConstruct(waitingList)
  self.SystemFunctionInfoMap = {}
  self.SystemFunctionHandleMap = {}
  self.SystemFunctionObserverHandleMap = {}
  self.HandleClass = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemFunctionController/ModuleSystem/lt_SystemFunctionControllerHandle")
  self.FunctionInfoClass = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemFunctionController/ModuleSystem/lt_SystemFunctionControllerInfo")
  self.ObserverHandleClass = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemFunctionController/ModuleSystem/lt_SystemFunctionControllerObserverHandle")
  self.TempTablePool = require("Util/BusinessUtil/TempTablePool").New("SystemFunctionController")
  self.OnSystemFunctionUnlockDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSystemFunctionEnableDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSystemFunctionActiveDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSystemFunctionUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local TypeDecoderSystem = self:GetSubModuleOtherSystem("TypeDecoderSystem")
  if nil ~= TypeDecoderSystem then
    local FunctionTypeArray = TypeDecoderSystem:GetAllFunctionType()
    FunctionTypeArray:ForEach(function(i, item)
      self:CreateSystemFunctionInfo(i, item)
    end)
  else
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:OnInitialize TypeDecoderSystem is nil")
  end
end

function s_CSM_SFC_SystemFunctionInfoCenter:OnInitialize(waitingList)
  self:InitSystemFunctionValidState()
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetReconnectingEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.OnReconnecting)
  self.NetReconnectAckEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.ReconnectAck)
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_CSM_SFC_SystemFunctionInfoCenter:OnUnInitialize()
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
  _SP.SPUtil.ResetTable(self.SystemFunctionInfoMap)
  for _, Handle in pairs(self.SystemFunctionHandleMap) do
    Handle:OnDestroyHandle()
  end
  _SP.SPUtil.ResetTable(self.SystemFunctionHandleMap)
  for _, Handle in pairs(self.SystemFunctionObserverHandleMap) do
    Handle:OnDestroyHandle()
  end
  _SP.SPUtil.ResetTable(self.SystemFunctionObserverHandleMap)
  self.TempTablePool:Clear(not self.ParentSubModule:IsVerboseLog())
end

function s_CSM_SFC_SystemFunctionInfoCenter:OnReconnecting()
  local UISystem = _SP.SystemFunctionController.Config.SystemCategory.UISystem
  for SystemFunctionType, SystemFunctionConfig in pairs(_SP.SystemFunctionController.Config.SystemFunctionConfig) do
    if SystemFunctionConfig.Category == UISystem then
      self:SetSystemFunctionDisable(SystemFunctionType, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.Reconnecting, {})
    end
  end
end

function s_CSM_SFC_SystemFunctionInfoCenter:ReconnectAck()
end

function s_CSM_SFC_SystemFunctionInfoCenter:OnEstablish()
  local UISystem = _SP.SystemFunctionController.Config.SystemCategory.UISystem
  for SystemFunctionType, SystemFunctionConfig in pairs(_SP.SystemFunctionController.Config.SystemFunctionConfig) do
    if SystemFunctionConfig.Category == UISystem then
      self:StopSystemFunctionDisable(SystemFunctionType, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.Reconnecting)
    end
  end
end

function s_CSM_SFC_SystemFunctionInfoCenter:BorrowTempTable(no_log)
  return self.TempTablePool:BorrowTempTable(not self.ParentSubModule:IsVerboseLog() or no_log)
end

function s_CSM_SFC_SystemFunctionInfoCenter:ReturnTempTable(temp_table, no_log)
  self.TempTablePool:ReturnTempTable(temp_table, not self.ParentSubModule:IsVerboseLog() or no_log)
end

function s_CSM_SFC_SystemFunctionInfoCenter:CreateTableSnapshot(source, no_log)
  return self.TempTablePool:CreateTableSnapshot(source, not self.ParentSubModule:IsVerboseLog() or no_log)
end

function s_CSM_SFC_SystemFunctionInfoCenter:DestroyTableSnapshot(snapshot, no_log)
  self.TempTablePool:DestroyTableSnapshot(snapshot, not self.ParentSubModule:IsVerboseLog() or no_log)
end

function s_CSM_SFC_SystemFunctionInfoCenter:IsSystemFunctionUnlock(SystemFunctionType, Source)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:IsSystemFunctionUnlock FunctionInfo is nil, SystemFunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return false
  end
  return FunctionInfo:IsUnlock(Source)
end

function s_CSM_SFC_SystemFunctionInfoCenter:GetSystemFunctionLockSources(SystemFunctionType, OutLockSources)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:GetSystemFunctionLockSources FunctionInfo is nil, SystemFunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return OutLockSources
  end
  return FunctionInfo:GetLockSources(OutLockSources)
end

function s_CSM_SFC_SystemFunctionInfoCenter:GetSystemFunctionUnlockSources(SystemFunctionType, OutUnlockSources)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:GetSystemFunctionUnlockSources FunctionInfo is nil, SystemFunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return OutUnlockSources
  end
  return FunctionInfo:GetUnlockSources(OutUnlockSources)
end

function s_CSM_SFC_SystemFunctionInfoCenter:SetSystemFunctionUnlockState(SystemFunctionType, UnlockState, Source)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:SetFunctionUnlockState FunctionInfo is nil, SystemFunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:SetSystemFunctionUnlockState: SystemFunctionType=%s, UnlockState=%s, Source=%s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType), tostring(UnlockState), tostring(Source))
  return FunctionInfo:SetUnlockState(UnlockState, Source)
end

function s_CSM_SFC_SystemFunctionInfoCenter:GetFunctionIsEnable(FunctionType)
  local FunctionInfo = self:FindFunctionInfo(FunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:GetFunctionIsEnable FunctionInfo is nil, FunctionType: %s", tostring(FunctionType))
    return false
  end
  return FunctionInfo:CheckCurrentIsEnable()
end

function s_CSM_SFC_SystemFunctionInfoCenter:GetFunctionHaveBeDisabled(FunctionType)
  local FunctionInfo = self:FindFunctionInfo(FunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:GetFunctionHaveBeDisabled FunctionInfo is nil, FunctionType: %s", tostring(FunctionType))
    return false
  end
  return FunctionInfo:GetFunctionHaveBeDisabled()
end

function s_CSM_SFC_SystemFunctionInfoCenter:SetSystemFunctionEnable(SystemFunctionType, SystemFunctionEnableReason, ParamsTbl)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:SetSystemFunctionEnable FunctionInfo is nil, FunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return
  end
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:SetSystemFunctionEnable: SystemFunctionType=%s, SystemFunctionEnableReason=%s, ParamsTbl=%s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType), tostring(SystemFunctionEnableReason), type(ParamsTbl) == "table" and _SP.TableToString(ParamsTbl, 1) or tostring(ParamsTbl))
  FunctionInfo:SetEnable(SystemFunctionEnableReason, ParamsTbl)
end

function s_CSM_SFC_SystemFunctionInfoCenter:StopSystemFunctionEnable(SystemFunctionType, SystemFunctionEnableReason)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:StopSystemFunctionEnable FunctionInfo is nil, FunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return
  end
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:StopSystemFunctionEnable: SystemFunctionType=%s, SystemFunctionEnableReason=%s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType), tostring(SystemFunctionEnableReason))
  FunctionInfo:OnStopEnable(SystemFunctionEnableReason)
end

function s_CSM_SFC_SystemFunctionInfoCenter:SetSystemFunctionDisable(SystemFunctionType, SystemFunctionDisableReason, ParamsTbl)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:SetSystemFunctionDisable FunctionInfo is nil, FunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return
  end
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:SetSystemFunctionDisable: SystemFunctionType=%s, SystemFunctionEnableReason=%s, ParamsTbl=%s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType), tostring(SystemFunctionDisableReason), type(ParamsTbl) == "table" and _SP.TableToString(ParamsTbl, 1) or tostring(ParamsTbl))
  FunctionInfo:SetDisable(SystemFunctionDisableReason, ParamsTbl)
end

function s_CSM_SFC_SystemFunctionInfoCenter:StopSystemFunctionDisable(SystemFunctionType, SystemFunctionDisableReason)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:StopSystemFunctionDisable FunctionInfo is nil, FunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return
  end
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:StopSystemFunctionDisable: SystemFunctionType=%s, SystemFunctionDisableReason=%s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType), tostring(SystemFunctionDisableReason))
  FunctionInfo:OnStopDisable(SystemFunctionDisableReason)
end

function s_CSM_SFC_SystemFunctionInfoCenter:IsSystemFunctionDisableByReason(SystemFunctionType, SystemFunctionDisableReason)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:IsSystemFunctionDisableByReason FunctionInfo is nil, FunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return
  end
  return FunctionInfo:IsDisableByReason(SystemFunctionDisableReason)
end

function s_CSM_SFC_SystemFunctionInfoCenter:GetDisableInfoByReason(DisableSource)
  for SystemFunctionType, FunctionInfo in pairs(self.SystemFunctionInfoMap) do
    local disableInfoMap = FunctionInfo:GetDisableInfoMap()
    local disableInfo = disableInfoMap and disableInfoMap[DisableSource]
    if disableInfo then
      return disableInfo, SystemFunctionType
    end
  end
  return nil, nil
end

function s_CSM_SFC_SystemFunctionInfoCenter:GetDisableInfoMap(SystemFunctionType)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:GetDisableInfoMap FunctionInfo is nil, FunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return
  end
  return FunctionInfo:GetDisableInfoMap()
end

function s_CSM_SFC_SystemFunctionInfoCenter:CheckAndApplyEnableStateChanged(SystemFunctionType)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if nil == FunctionInfo then
    return
  end
  FunctionInfo:CheckAndApplyEnableStateChanged()
end

function s_CSM_SFC_SystemFunctionInfoCenter:SetSystemFunctionLoad(SystemFunctionType, SystemFunctionLoadReason, ParamsTbl, WaitingList, SwitcherHandle)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:SetSystemFunctionLoad FunctionInfo is nil, FunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return
  end
  FunctionInfo:SetLoadState(SystemFunctionLoadReason, ParamsTbl, WaitingList, SwitcherHandle)
end

function s_CSM_SFC_SystemFunctionInfoCenter:StopSystemFunctionLoad(SystemFunctionType, SystemFunctionLoadReason)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:StopSystemFunctionLoad FunctionInfo is nil, FunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return
  end
  FunctionInfo:StopLoadState(SystemFunctionLoadReason)
end

function s_CSM_SFC_SystemFunctionInfoCenter:SetSystemFunctionActive(SystemFunctionType, SystemFunctionActiveReason, ParamsTbl, SwitcherHandle)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:SetSystemFunctionActive FunctionInfo is nil, FunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return
  end
  FunctionInfo:SetActiveState(SystemFunctionActiveReason, ParamsTbl, SwitcherHandle)
end

function s_CSM_SFC_SystemFunctionInfoCenter:StopSystemFunctionActive(SystemFunctionType, SystemFunctionActiveReason)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:StopSystemFunctionLoad FunctionInfo is nil, FunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return
  end
  FunctionInfo:StopActiveState(SystemFunctionActiveReason)
end

function s_CSM_SFC_SystemFunctionInfoCenter:SetSystemFunctionDeActive(SystemFunctionType, SystemFunctionDeActiveReason, ParamsTbl, SwitcherHandle)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:SetSystemFunctionDeActive FunctionInfo is nil, FunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return
  end
  FunctionInfo:SetDeActiveState(SystemFunctionDeActiveReason, ParamsTbl, SwitcherHandle)
end

function s_CSM_SFC_SystemFunctionInfoCenter:StopSystemFunctionDeActive(SystemFunctionType, SystemFunctionDeActiveReason)
  local FunctionInfo = self:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:StopSystemFunctionDeActive FunctionInfo is nil, FunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
    return
  end
  FunctionInfo:StopDeActiveState(SystemFunctionDeActiveReason)
end

function s_CSM_SFC_SystemFunctionInfoCenter:OnSystemFunctionUnlockStateChange(FunctionType, bIsUnlock, ParamsTblList)
  local Info = self:FindFunctionInfo(FunctionType)
  if not Info then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:OnSystemFunctionUnlockStateChange Info is nil, FunctionType: %s", tostring(FunctionType))
    return
  end
  local SystemFunctionName = self.ParentSubModule:GetSystemFunctionName(FunctionType)
  local ObserverHandle = self:FindObserverHandle(FunctionType)
  if nil ~= ObserverHandle then
    ParamsTblList.ObserverParams = ObserverHandle:GetAllObserverParams()
  end
  local Handle = self.SystemFunctionHandleMap[FunctionType]
  if nil ~= Handle then
    if bIsUnlock then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:OnSystemFunctionUnlockStateChange: %s Unlock", SystemFunctionName)
      Handle:OnUnLock(ParamsTblList)
    else
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:OnSystemFunctionUnlockStateChange: %s Lock", SystemFunctionName)
      Handle:OnLock(ParamsTblList)
    end
  end
  if nil ~= ObserverHandle then
    if bIsUnlock then
      ObserverHandle:OnUnLock(ParamsTblList)
    else
      ObserverHandle:OnLock(ParamsTblList)
    end
  end
  self.OnSystemFunctionUnlockDelegate:Broadcast(FunctionType, bIsUnlock, ParamsTblList)
end

function s_CSM_SFC_SystemFunctionInfoCenter:OnSystemFunctionEnableStateChange(FunctionType, bIsEnable, ParamsTblList)
  local Info = self:FindFunctionInfo(FunctionType)
  if not Info then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:OnSystemFunctionEnableStateChange Info is nil, FunctionType: %s", tostring(FunctionType))
    return
  end
  local SystemFunctionName = self.ParentSubModule:GetSystemFunctionName(FunctionType)
  local ObserverHandle = self:FindObserverHandle(FunctionType)
  if nil ~= ObserverHandle then
    ParamsTblList.ObserverParams = ObserverHandle:GetAllObserverParams()
  end
  local Handle = self.SystemFunctionHandleMap[FunctionType]
  if nil ~= Handle then
    if bIsEnable then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:OnSystemFunctionEnableStateChange: %s Enabled", SystemFunctionName)
      Handle:OnEnable(ParamsTblList)
    else
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:OnSystemFunctionEnableStateChange: %s Disabled", SystemFunctionName)
      Handle:OnDisable(ParamsTblList)
    end
  end
  if nil ~= ObserverHandle then
    if bIsEnable then
      ObserverHandle:OnEnable(ParamsTblList)
    else
      ObserverHandle:OnDisable(ParamsTblList)
    end
  end
  self.OnSystemFunctionEnableDelegate:Broadcast(FunctionType, bIsEnable, ParamsTblList)
end

function s_CSM_SFC_SystemFunctionInfoCenter:OnSystemFunctionLoadStateChange(FunctionType, bIsLoad, ParamsTblList, WaitingList)
  local ObserverHandle = self:FindObserverHandle(FunctionType)
  if nil ~= ObserverHandle then
    ParamsTblList.ObserverParams = ObserverHandle:GetAllObserverParams()
  end
  local SystemFunctionName = self.ParentSubModule:GetSystemFunctionName(FunctionType)
  local Handle = self.SystemFunctionHandleMap[FunctionType]
  if nil ~= Handle then
    if bIsLoad then
      Handle:OnLoad(WaitingList, ParamsTblList)
    else
      Handle:OnUnLoad(ParamsTblList)
    end
  end
  if nil ~= ObserverHandle then
    if bIsLoad then
      ObserverHandle:OnLoad(WaitingList, ParamsTblList)
    else
      ObserverHandle:OnUnLoad(ParamsTblList)
    end
  end
end

function s_CSM_SFC_SystemFunctionInfoCenter:OnSystemFunctionActiveStateChange(FunctionType, bIsActive, ParamsTblList)
  local ObserverHandle = self:FindObserverHandle(FunctionType)
  if nil ~= ObserverHandle then
    ParamsTblList.ObserverParams = ObserverHandle:GetAllObserverParams()
  end
  local SystemFunctionName = self.ParentSubModule:GetSystemFunctionName(FunctionType)
  local Handle = self.SystemFunctionHandleMap[FunctionType]
  if nil ~= Handle then
    if bIsActive then
      Handle:OnActive(ParamsTblList)
    else
      Handle:OnDeActive(ParamsTblList)
    end
  else
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:OnSystemFunctionActiveStateChange: %s handle not registered !", SystemFunctionName)
  end
  if nil ~= ObserverHandle then
    if bIsActive then
      ObserverHandle:OnActive(ParamsTblList)
    else
      ObserverHandle:OnDeActive(ParamsTblList)
    end
  end
  self.OnSystemFunctionActiveDelegate:Broadcast(FunctionType, bIsActive, ParamsTblList)
end

function s_CSM_SFC_SystemFunctionInfoCenter:OnSystemFunctionUpdate(FunctionType, ParamsTblList, Reason)
  local ObserverHandle = self:FindObserverHandle(FunctionType)
  if nil ~= ObserverHandle then
    ParamsTblList.ObserverParams = ObserverHandle:GetAllObserverParams()
  end
  local Handle = self.SystemFunctionHandleMap[FunctionType]
  if nil ~= Handle then
    Handle:OnUpdate(ParamsTblList, Reason)
  end
  if nil ~= ObserverHandle then
    ObserverHandle:OnUpdate(ParamsTblList, Reason)
  end
  self.OnSystemFunctionUpdateDelegate:Broadcast(FunctionType, ParamsTblList, Reason)
end

function s_CSM_SFC_SystemFunctionInfoCenter:GetFunctionInfoMap()
  return self.SystemFunctionInfoMap
end

function s_CSM_SFC_SystemFunctionInfoCenter:CreateSystemFunctionInfo(index, SystemFunctionType)
  if self.ParentSubModule:IsVerboseLog() then
    _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:CreateSystemFunctionInfo FunctionType: %s", self.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
  end
  self.SystemFunctionInfoMap[SystemFunctionType] = self.FunctionInfoClass.New(SystemFunctionType, self)
end

function s_CSM_SFC_SystemFunctionInfoCenter:InitSystemFunctionValidState()
  for _, FunctionInfo in pairs(self.SystemFunctionInfoMap) do
    local SystemFunctionConfig = _SP.SystemFunctionController.Config.SystemFunctionConfig[FunctionInfo.SPSystemFunctionType]
    if nil ~= SystemFunctionConfig then
      if type(SystemFunctionConfig.SubModuleName) == "string" then
        FunctionInfo.IsValid = nil ~= _SP.ModuleManager.CurrentModule:FindSubModuleConfig(SystemFunctionConfig.SubModuleName)
      else
        FunctionInfo.IsValid = true
      end
    end
  end
end

function s_CSM_SFC_SystemFunctionInfoCenter:RequestSystemFunctionHandle(SubFunctionType)
  local RetHandle = self:FindOrCreateFunctionHandle(SubFunctionType)
  return RetHandle
end

function s_CSM_SFC_SystemFunctionInfoCenter:ReleaseSystemFunctionHandle(SubFunctionType)
  local Handle = self.SystemFunctionHandleMap[SubFunctionType]
  if nil == Handle then
    return
  end
  self.SystemFunctionHandleMap[SubFunctionType] = nil
  Handle:OnDestroyHandle()
end

function s_CSM_SFC_SystemFunctionInfoCenter:RequestSystemObserverHandle(SubFunctionType)
  local RetHandle = self:FindOrCreateObserverHandle(SubFunctionType)
  return RetHandle
end

function s_CSM_SFC_SystemFunctionInfoCenter:FindFunctionInfo(FunctionType)
  return self.SystemFunctionInfoMap[FunctionType]
end

function s_CSM_SFC_SystemFunctionInfoCenter:FindOrCreateFunctionHandle(FunctionType)
  if self.SystemFunctionHandleMap[FunctionType] then
    return self.SystemFunctionHandleMap[FunctionType]
  end
  local NewHandle = self.HandleClass.New(FunctionType, self)
  self.SystemFunctionHandleMap[FunctionType] = NewHandle
  return NewHandle
end

function s_CSM_SFC_SystemFunctionInfoCenter:FindObserverHandle(FunctionType)
  return self.SystemFunctionObserverHandleMap[FunctionType]
end

function s_CSM_SFC_SystemFunctionInfoCenter:FindOrCreateObserverHandle(FunctionType)
  if self.SystemFunctionObserverHandleMap[FunctionType] then
    return self.SystemFunctionObserverHandleMap[FunctionType]
  end
  local NewHandle = self.ObserverHandleClass.New(FunctionType, self)
  self.SystemFunctionObserverHandleMap[FunctionType] = NewHandle
  return NewHandle
end

function s_CSM_SFC_SystemFunctionInfoCenter:CheckSystemFunctionValid(FunctionType)
  local FunctionInfo = self:FindFunctionInfo(FunctionType)
  return nil ~= FunctionInfo and FunctionInfo.IsValid
end

function s_CSM_SFC_SystemFunctionInfoCenter:CheckSystemFunctionEnable(FunctionType)
  local FunctionInfo = self:FindFunctionInfo(FunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:CheckSystemFunctionEnable FunctionInfo is nil, FunctionType: %s", tostring(FunctionType))
    return false
  end
  return FunctionInfo:CheckCurrentIsEnable()
end

function s_CSM_SFC_SystemFunctionInfoCenter:GetSystemFunctionActive(FunctionType)
  local FunctionInfo = self:FindFunctionInfo(FunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:CheckSystemFunctionEnable FunctionInfo is nil, FunctionType: %s", tostring(FunctionType))
    return false
  end
  return FunctionInfo:IsCurrentActive()
end

function s_CSM_SFC_SystemFunctionInfoCenter:GetSystemFunctionActiveParams(FunctionType, OutActiveParams)
  if nil == OutActiveParams then
    OutActiveParams = {}
  end
  local FunctionInfo = self:FindFunctionInfo(FunctionType)
  if nil == FunctionInfo then
    return OutActiveParams
  end
  local SystemFunctionSwitchController = self:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController or not SystemFunctionSwitchController:GetSwitchingSystemParams(FunctionType, OutActiveParams) then
    FunctionInfo.FunctionActiveData:BuildActiveParams(OutActiveParams)
  end
  local ObserverHandle = self:FindObserverHandle(FunctionType)
  if nil ~= ObserverHandle then
    OutActiveParams.ObserverParams = ObserverHandle:GetAllObserverParams()
  end
  return OutActiveParams
end

function s_CSM_SFC_SystemFunctionInfoCenter:IsSystemFunctionHasDeActiveReasons(FunctionType)
  local FunctionInfo = self:FindFunctionInfo(FunctionType)
  if not FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionInfoCenter:IsSystemFunctionHasDeActiveReason FunctionInfo is nil, FunctionType: %s", tostring(FunctionType))
    return false
  end
  return FunctionInfo:HasDeActiveReasons()
end

function s_CSM_SFC_SystemFunctionInfoCenter:RegisterOnSystemFunctionUnlock(LuaObj, Callback, ...)
  return self.OnSystemFunctionUnlockDelegate:Register(LuaObj, Callback, ...)
end

function s_CSM_SFC_SystemFunctionInfoCenter:UnRegisterOnSystemFunctionUnlock(BindID)
  self.OnSystemFunctionUnlockDelegate:UnRegister(BindID)
end

function s_CSM_SFC_SystemFunctionInfoCenter:RegisterOnSystemFunctionEnable(LuaObj, Callback, ...)
  return self.OnSystemFunctionEnableDelegate:Register(LuaObj, Callback, ...)
end

function s_CSM_SFC_SystemFunctionInfoCenter:UnRegisterOnSystemFunctionEnable(BindID)
  self.OnSystemFunctionEnableDelegate:UnRegister(BindID)
end

function s_CSM_SFC_SystemFunctionInfoCenter:RegisterOnSystemFunctionActive(LuaObj, Callback, ...)
  return self.OnSystemFunctionActiveDelegate:Register(LuaObj, Callback, ...)
end

function s_CSM_SFC_SystemFunctionInfoCenter:UnRegisterOnSystemFunctionActive(BindID)
  self.OnSystemFunctionActiveDelegate:UnRegister(BindID)
end

function s_CSM_SFC_SystemFunctionInfoCenter:RegisterOnSystemFunctionUpdate(LuaObj, Callback, ...)
  return self.OnSystemFunctionUpdateDelegate:Register(LuaObj, Callback, ...)
end

function s_CSM_SFC_SystemFunctionInfoCenter:UnRegisterOnSystemFunctionUpdate(BindID)
  self.OnSystemFunctionUpdateDelegate:UnRegister(BindID)
end

return s_CSM_SFC_SystemFunctionInfoCenter
