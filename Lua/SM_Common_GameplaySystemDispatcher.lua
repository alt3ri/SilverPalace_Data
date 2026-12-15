local SM_Common_GameplaySystemDispatcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_GameplaySystemDispatcher.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_GameplaySystemDispatcher/SMC_Common_GameplaySystemDispatcher"):New()
SM_Common_GameplaySystemDispatcher.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_GameplaySystemDispatcher/SL_Common_GameplaySystemDispatcher"):New()

function SM_Common_GameplaySystemDispatcher:RequestSystemPipeline(SystemFunctionType)
  return self.SubSystems.Dispatcher:RequestSystemPipeline(SystemFunctionType)
end

function SM_Common_GameplaySystemDispatcher:ReleaseSystemPipeline(SystemFunctionType)
  self.SubSystems.Dispatcher:ReleaseSystemPipeline(SystemFunctionType)
end

function SM_Common_GameplaySystemDispatcher:PushRequest(SystemFunctionType, Params, Exclusivity)
  if nil == Exclusivity then
    Exclusivity = _SP.SystemFunctionController.Config.GameplayExclusivity.Strong
  end
  if self:IsWaitingQueueEmpty() and self.SubSystems.Dispatcher:IsActivatingSystem(SystemFunctionType) and not self.SubSystems.Dispatcher:IsDeactivatingSystem(SystemFunctionType) and self.SubSystems.Dispatcher:IsSystemAcceptUpdate(SystemFunctionType) then
    self.SubSystems.Dispatcher:CacheUpdateParamForCurrentSystem(Params, Exclusivity)
  elseif self:IsWaitingQueueEmpty() and self.SubSystems.Dispatcher:IsCurrentSystem(SystemFunctionType) and not self.SubSystems.Dispatcher:IsDeactivatingSystem(SystemFunctionType) and self.SubSystems.Dispatcher:IsSystemAcceptUpdate(SystemFunctionType) then
    self.SubSystems.Dispatcher:UpdateCurrentSystem(Params, Exclusivity)
  else
    self:EnqueueNext(self:BuildGameplaySystemParam(SystemFunctionType, Params, Exclusivity))
  end
  local CurrentExclusivity = self.SubSystems.Dispatcher:GetCurrentExclusivity()
  if Exclusivity > CurrentExclusivity then
    _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] Change current exclusivity from %s to %s", tostring(CurrentExclusivity), tostring(Exclusivity))
    self.SubSystems.Dispatcher:SetCurrentExclusivity(Exclusivity)
    if self._is_activated then
      local SystemFunctionGroupSwitchState = _SP.SystemFunctionController.Config.SwitchState
      local GroupState = _SP.SystemFunctionController:GetGroupState("GameplaySystemDispatcher")
      if GroupState == SystemFunctionGroupSwitchState.Waiting then
        self._is_activated = false
        self:OnSystemExit()
        self:Start()
      end
    end
  end
end

function SM_Common_GameplaySystemDispatcher:Start(InCurrentFrame)
  if not self:GetBIsActive() or self._is_activated then
    return
  end
  local GameplaySystemParam = self.GameSystemRequestQueue[1]
  if nil == GameplaySystemParam then
    return
  end
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] Start with %s", _SP.SystemFunctionController:GetSystemFunctionName(GameplaySystemParam.SystemType))
  local GameplayExclusivity = _SP.SystemFunctionController.Config.GameplayExclusivity
  local CurrentExclusivity = self.SubSystems.Dispatcher:GetCurrentExclusivity()
  local SwitchResult = false
  if CurrentExclusivity == GameplayExclusivity.None then
    SwitchResult = _SP.SystemFunctionController:SwitchGroupBySystemLogicImmediately("GameplaySystemDispatcher", nil, nil, {
      ForceNotToWaitDeActiveFinish = not not InCurrentFrame
    })
  else
    SwitchResult = _SP.SystemFunctionController:SwitchGroupByUserOperationImmediately("GameplaySystemDispatcher", nil, nil, {
      ForceNotToWaitDeActiveFinish = not not InCurrentFrame,
      Irreversible = CurrentExclusivity == GameplayExclusivity.Strong
    })
  end
  if SwitchResult then
    self._is_activated = true
  end
end

function SM_Common_GameplaySystemDispatcher:IsActivatingOrActived()
  local gameplaySystem = "GameplaySystemDispatcher"
  return _SP.SystemFunctionController:IsActiveGroup(gameplaySystem) or _SP.SystemFunctionController:IsGroupSwitching(gameplaySystem)
end

function SM_Common_GameplaySystemDispatcher:RegisterSystemDispatchBeginDelegate(lua_object, callback, ...)
  return self.SubSystems.Dispatcher:RegisterSystemDispatchBeginDelegate(lua_object, callback, ...)
end

function SM_Common_GameplaySystemDispatcher:UnRegisterSystemDispatchBeginDelegate(bind_id)
  self.SubSystems.Dispatcher:UnRegisterSystemDispatchBeginDelegate(bind_id)
end

function SM_Common_GameplaySystemDispatcher:RegisterSystemActivePrepareDelegate(lua_object, callback, ...)
  return self.SubSystems.Dispatcher:RegisterSystemActivePrepareDelegate(lua_object, callback, ...)
end

function SM_Common_GameplaySystemDispatcher:UnRegisterSystemActivePrepareDelegate(bind_id)
  self.SubSystems.Dispatcher:UnRegisterSystemActivePrepareDelegate(bind_id)
end

function SM_Common_GameplaySystemDispatcher:RegisterSystemActiveStartDelegate(lua_object, callback, ...)
  return self.SubSystems.Dispatcher:RegisterSystemActiveStartDelegate(lua_object, callback, ...)
end

function SM_Common_GameplaySystemDispatcher:UnRegisterSystemActiveStartDelegate(bind_id)
  self.SubSystems.Dispatcher:UnRegisterSystemActiveStartDelegate(bind_id)
end

function SM_Common_GameplaySystemDispatcher:RegisterSystemActiveFinishDelegate(lua_object, callback, ...)
  return self.SubSystems.Dispatcher:RegisterSystemActiveFinishDelegate(lua_object, callback, ...)
end

function SM_Common_GameplaySystemDispatcher:UnRegisterSystemActiveFinishDelegate(bind_id)
  self.SubSystems.Dispatcher:UnRegisterSystemActiveFinishDelegate(bind_id)
end

function SM_Common_GameplaySystemDispatcher:RegisterSystemDeActivePrepareDelegate(lua_object, callback, ...)
  return self.SubSystems.Dispatcher:RegisterSystemDeActivePrepareDelegate(lua_object, callback, ...)
end

function SM_Common_GameplaySystemDispatcher:UnRegisterSystemDeActivePrepareDelegate(bind_id)
  self.SubSystems.Dispatcher:UnRegisterSystemDeActivePrepareDelegate(bind_id)
end

function SM_Common_GameplaySystemDispatcher:RegisterSystemDeActiveStartDelegate(lua_object, callback, ...)
  return self.SubSystems.Dispatcher:RegisterSystemDeActiveStartDelegate(lua_object, callback, ...)
end

function SM_Common_GameplaySystemDispatcher:UnRegisterSystemDeActiveStartDelegate(bind_id)
  self.SubSystems.Dispatcher:UnRegisterSystemDeActiveStartDelegate(bind_id)
end

function SM_Common_GameplaySystemDispatcher:RegisterSystemDeActiveFinishDelegate(lua_object, callback, ...)
  return self.SubSystems.Dispatcher:RegisterSystemDeActiveFinishDelegate(lua_object, callback, ...)
end

function SM_Common_GameplaySystemDispatcher:UnRegisterSystemDeActiveFinishDelegate(bind_id)
  self.SubSystems.Dispatcher:UnRegisterSystemDeActiveFinishDelegate(bind_id)
end

function SM_Common_GameplaySystemDispatcher:RegisterSystemDispatchEndDelegate(lua_object, callback, ...)
  return self.SubSystems.Dispatcher:RegisterSystemDispatchEndDelegate(lua_object, callback, ...)
end

function SM_Common_GameplaySystemDispatcher:UnRegisterSystemDispatchEndDelegate(bind_id)
  self.SubSystems.Dispatcher:UnRegisterSystemDispatchEndDelegate(bind_id)
end

function SM_Common_GameplaySystemDispatcher:RegisterLatestSystemStartPrepareDelegate(lua_object, callback, ...)
  return self.SubSystems.Dispatcher:RegisterLatestSystemStartPrepareDelegate(lua_object, callback, ...)
end

function SM_Common_GameplaySystemDispatcher:UnRegisterLatestSystemStartPrepareDelegate(bind_id)
  self.SubSystems.Dispatcher:UnRegisterLatestSystemStartPrepareDelegate(bind_id)
end

function SM_Common_GameplaySystemDispatcher:RegisterLatestSystemStopPrepareDelegate(lua_object, callback, ...)
  return self.SubSystems.Dispatcher:RegisterLatestSystemStopPrepareDelegate(lua_object, callback, ...)
end

function SM_Common_GameplaySystemDispatcher:UnRegisterLatestSystemStopPrepareDelegate(bind_id)
  self.SubSystems.Dispatcher:UnRegisterLatestSystemStopPrepareDelegate(bind_id)
end

function SM_Common_GameplaySystemDispatcher:OnConstruct(MainModuleConfig)
  self.GameSystemRequestQueue = {}
  self._is_activated = false
  self._gameplay_system_param_cache = {}
  self.bEnableDebug = true
end

function SM_Common_GameplaySystemDispatcher:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.GameplaySystemDispatcher
  })
  self.ExclusivitySystemTypeMap = {
    [_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TaskBattle] = true,
    [_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.PatrolEncounterBattle] = true
  }
end

function SM_Common_GameplaySystemDispatcher:OnUnInitialize(MainModuleConfig)
end

function SM_Common_GameplaySystemDispatcher:OnSubModuleActive(WaitingList)
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] OnSubModuleActive")
  self:Start()
end

function SM_Common_GameplaySystemDispatcher:NeedAutoTickSystem()
  return true
end

function SM_Common_GameplaySystemDispatcher:OnCoreTick()
  if not self:IsWaitingQueueEmpty() and not self._is_activated then
    self:Start()
  end
end

function SM_Common_GameplaySystemDispatcher:NeedAutoTickSubModule()
  return true
end

function SM_Common_GameplaySystemDispatcher:OnSystemFunctionActive(Params)
  self:StartNext()
end

function SM_Common_GameplaySystemDispatcher:OnSystemFunctionDeActive(Params)
  if self.HandleProxy then
    self.HandleProxy:OnSystemFunctionDeActiveFinish()
  end
  self._is_activated = false
  self.SubSystems.Dispatcher:SetCurrentExclusivity(_SP.SystemFunctionController.Config.GameplayExclusivity.None)
end

function SM_Common_GameplaySystemDispatcher:StartNext()
  self.SubSystems.Dispatcher:Start()
end

function SM_Common_GameplaySystemDispatcher:BuildGameplaySystemParam(SystemFunctionType, Params, Exclusivity)
  local gameplay_system_param
  if #self._gameplay_system_param_cache > 0 then
    gameplay_system_param = table.remove(self._gameplay_system_param_cache)
  else
    gameplay_system_param = {}
  end
  gameplay_system_param.SystemType = SystemFunctionType
  gameplay_system_param.Params = Params
  gameplay_system_param.Exclusivity = Exclusivity
  return gameplay_system_param
end

function SM_Common_GameplaySystemDispatcher:EnqueueNext(gameplay_system_param)
  self.GameSystemRequestQueue[#self.GameSystemRequestQueue + 1] = gameplay_system_param
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] Enqueue system %s, remaining %s", _SP.SystemFunctionController:GetSystemFunctionName(gameplay_system_param.SystemType), tostring(#self.GameSystemRequestQueue))
end

function SM_Common_GameplaySystemDispatcher:IsWaitingQueueEmpty()
  return 0 == #self.GameSystemRequestQueue
end

function SM_Common_GameplaySystemDispatcher:PeekNextBatch(out_batch_params)
  local first = self.GameSystemRequestQueue[1]
  if nil == first then
    return nil
  end
  out_batch_params[#out_batch_params + 1] = first
  for i = 2, #self.GameSystemRequestQueue do
    if self.GameSystemRequestQueue[i].SystemType == first.SystemType then
      out_batch_params[#out_batch_params + 1] = self.GameSystemRequestQueue[i]
    else
      break
    end
  end
end

function SM_Common_GameplaySystemDispatcher:DequeueNext(SystemFunctionType)
  if self.GameSystemRequestQueue[1] ~= nil and self.GameSystemRequestQueue[1].SystemType == SystemFunctionType then
    local gameplay_system_param = table.remove(self.GameSystemRequestQueue, 1)
    _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] Dequeue system %s, remaining %s", _SP.SystemFunctionController:GetSystemFunctionName(gameplay_system_param.SystemType), tostring(#self.GameSystemRequestQueue))
    _SP.SPUtil.ResetTable(gameplay_system_param)
    self._gameplay_system_param_cache[#self._gameplay_system_param_cache + 1] = gameplay_system_param
    return true
  else
    return false
  end
end

function SM_Common_GameplaySystemDispatcher:DequeueNextBatch(SystemFunctionType)
  local count = 0
  while self.GameSystemRequestQueue[1] ~= nil and self.GameSystemRequestQueue[1].SystemType == SystemFunctionType do
    local gameplay_system_param = table.remove(self.GameSystemRequestQueue, 1)
    _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] Dequeue system %s, remaining %s", _SP.SystemFunctionController:GetSystemFunctionName(gameplay_system_param.SystemType), tostring(#self.GameSystemRequestQueue))
    _SP.SPUtil.ResetTable(gameplay_system_param)
    self._gameplay_system_param_cache[#self._gameplay_system_param_cache + 1] = gameplay_system_param
    count = count + 1
  end
  return count
end

function SM_Common_GameplaySystemDispatcher:OnSystemExit()
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] OnSystemExit")
  self.HandleProxy:TryExitSystem()
end

function SM_Common_GameplaySystemDispatcher:GetWaitOrCurrentSystemTypeName()
  return self.SubSystems.Dispatcher:GetWaitOrCurrentSystemTypeName()
end

function SM_Common_GameplaySystemDispatcher:CheckHasSystemStartedOrQueued(SystemFunctionType)
  local DispatcherSys = self.SubSystems.Dispatcher
  if DispatcherSys:IsActivatingSystem(SystemFunctionType) then
    return true
  end
  if DispatcherSys:IsCurrentSystem(SystemFunctionType) then
    return true
  end
  if DispatcherSys:IsDeactivatingSystem(SystemFunctionType) then
    return true
  end
  for i = 1, #self.GameSystemRequestQueue do
    if self.GameSystemRequestQueue[i].SystemType == SystemFunctionType then
      return true
    end
  end
  return false
end

function SM_Common_GameplaySystemDispatcher:CheckIsExclusivityStartedAndQueue(Source)
  local bBlock = false
  for SystemType, _ in pairs(self.ExclusivitySystemTypeMap) do
    if self:CheckHasSystemStartedOrQueued(SystemType) then
      bBlock = true
      _SP.Logger.LogWithGFrameNumber("SM_Common_GameplaySystemDispatcher:CheckIsExclusivityStartedAndQueue, ExclusivitySystemType: %s, Source: %s", _SP.SystemFunctionController:GetSystemFunctionName(SystemType), tostring(Source))
    end
  end
  if bBlock then
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowToastWidgetByID(1831500016)
    end
  end
  return bBlock
end

function SM_Common_GameplaySystemDispatcher:IsDebug()
  return false
end

return SM_Common_GameplaySystemDispatcher
