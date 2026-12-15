local s_CSM_P_GetAwayFromStuck = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_P_GetAwayFromStuck:OnConstruct(waitingList)
  self.TimeSum = nil
  self.ProtectedTime = 0
  self.StopTime = 0
end

function s_CSM_P_GetAwayFromStuck:OnInitialize(waitingList)
  local Controller = self.ParentSubModule:GetOtherSubModule("SystemFunctionController")
  if Controller then
    self.SysControlHandle = Controller:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.GetAwayFromStuck)
    self.SysControlHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFuncActive)
    self.SysControlHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFuncDeActive)
  end
  self:_RegisterSystemParamCheck()
  self.Delegate_RefreshPercent = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_WaitingBreak = _SP.DeclarationUtil.LuaDelegate()
  self.StuckEscapeSM = self.ParentSubModule:GetOtherSubModule("StuckEscape")
end

function s_CSM_P_GetAwayFromStuck:OnInitializeNetworkData(waitingList)
end

function s_CSM_P_GetAwayFromStuck:OnActive()
end

function s_CSM_P_GetAwayFromStuck:OnTimeTick(DeltaTime)
  if not self.TimeSum then
    return
  end
  self.TimeSum = self.TimeSum + DeltaTime
  if self.ProtectedTime then
    if self.TimeSum > 5 then
      self.ProtectedTime = nil
      if self:_HasOtherUIOpened() then
        _SP.Logger.LogWarn("[GetAwayFromStuck] other UI opened when countdown end, break")
        self:RegisterBreakOpt()
        return
      end
      _SP.Logger.LogWarn("[GetAwayFromStuck] HUD still switching when countdown end, jump directly")
      self:JumpReq()
      return
    end
    if self.TimeSum > 0 then
      self.Delegate_RefreshPercent:ExecuteIfBind(self.TimeSum, false)
    end
    if self.TimeSum > self.ProtectedTime and not _SP.SystemFunctionController:IsMutexOrBackgroundSwitching() then
      self.ProtectedTime = nil
      self:RegisterBreakOpt()
    end
  elseif self.StopTime then
    if self.TimeSum > self.StopTime then
      self:SetCDTimeUIShow(false)
      self:ExitSystem()
    end
  elseif self.TimeSum > 5 then
    self:JumpReq()
  else
    self.Delegate_RefreshPercent:ExecuteIfBind(self.TimeSum, false)
  end
end

function s_CSM_P_GetAwayFromStuck:OnClear(waitingList)
end

function s_CSM_P_GetAwayFromStuck:OnUnInitialize()
  self:_UnRegisterSystemParamCheck()
  if self.SysControlHandle then
    self.SysControlHandle:UnRegisterOnSystemFunctionActive()
    self.SysControlHandle:UnRegisterOnSystemFunctionDeActive()
    self.SysControlHandle = nil
  end
  self.Delegate_RefreshPercent:UnBind()
  self.Delegate_WaitingBreak:UnBind()
end

function s_CSM_P_GetAwayFromStuck:OnSystemFuncActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  self.CDTimeIsShow = false
  self._bJumpRequested = false
  if self:_HasOtherUIOpened() then
    _SP.Logger.LogWarn("[GetAwayFromStuck] other UI opened, exit on active")
    self:_NotifySystemFunctionActiveFinish()
    self:ExitSystem()
    return
  end
  self:SetCDTimeUIShow(true)
  if self.StuckEscapeSM then
    self.StuckEscapeSM:SetSetStuckEscapeActive()
  end
end

function s_CSM_P_GetAwayFromStuck:_HasOtherUIOpened()
  local SystemFunctionController = _SP.SystemFunctionController
  local GroupCategory = _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupCategory
  local SwitchState = SystemFunctionController.Config.SwitchState
  local _, MismatchList = SystemFunctionController:GetCurrentGroupsByCategory({
    GroupCategory.Background,
    GroupCategory.Floating
  })
  for i = 1, #MismatchList do
    local State = SystemFunctionController:GetGroupState(MismatchList[i])
    if State ~= SwitchState.DeActivating and State ~= SwitchState.PendingKill and State ~= SwitchState.Past then
      _SP.Logger.LogWarn("[GetAwayFromStuck] opened group: " .. tostring(MismatchList[i]) .. " state: " .. tostring(State))
      return true
    end
  end
  return false
end

function s_CSM_P_GetAwayFromStuck:_NotifySystemFunctionActiveFinish()
  if not self.SysControlHandle then
    _SP.Logger.LogWarn("[GetAwayFromStuck] SysControlHandle is nil, skip active finish")
    return
  end
  self.SysControlHandle:OnSystemFunctionActiveFinish()
end

function s_CSM_P_GetAwayFromStuck:_RegisterSystemParamCheck()
  self._param_check_registered = _SP.SystemFunctionController:RegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.GetAwayFromStuck, self, self._CheckSystemParam)
  if not self._param_check_registered then
    _SP.Logger.LogWarn("[GetAwayFromStuck] register system param check failed")
  end
end

function s_CSM_P_GetAwayFromStuck:_UnRegisterSystemParamCheck()
  if not self._param_check_registered then
    return
  end
  _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.GetAwayFromStuck)
  self._param_check_registered = false
end

function s_CSM_P_GetAwayFromStuck:_CheckSystemParam(Params, SwitchSource)
  if self:_HasOtherUIOpened() then
    return false, "other UI opened"
  end
  return true
end

function s_CSM_P_GetAwayFromStuck:OnSystemFuncDeActive(Params)
  _SP.Logger.Log("[GetAwayFromStuck] OnSystemFuncDeActive")
  local bWidgetShown = self.CDTimeIsShow
  self:SetCDTimeUIShow(false)
  self:UnRegisterBreakOpt()
  self:_ClearStuckEscapeActive()
  self.SwitcherHandle = nil
  if not bWidgetShown then
    self:_NotifySystemFunctionDeActiveFinish()
  end
end

function s_CSM_P_GetAwayFromStuck:_NotifySystemFunctionDeActiveFinish()
  if not self.SysControlHandle then
    _SP.Logger.LogWarn("[GetAwayFromStuck] SysControlHandle is nil, skip deactive finish")
    return
  end
  self.SysControlHandle:OnSystemFunctionDeActiveFinish()
end

function s_CSM_P_GetAwayFromStuck:_ClearStuckEscapeActive()
  if self._bJumpRequested then
    return
  end
  if self.StuckEscapeSM then
    self.StuckEscapeSM:ClearStuckEscapeActive()
  end
end

function s_CSM_P_GetAwayFromStuck:UpdateShowTimer()
end

function s_CSM_P_GetAwayFromStuck:SetCDTimeUIShow(IsShow)
  if self.CDTimeIsShow == IsShow then
    return
  else
    self.CDTimeIsShow = IsShow
  end
  if not self.CDTimeIsShow then
    self.ParentSubModule:CloseWidget("UMG_Common_GetAwayFromStuck")
    if self.OnCoreTickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
      self.OnCoreTickHandle = nil
    end
    self.TimeSum = nil
  else
    self.ParentSubModule:OpenWidget("UMG_Common_GetAwayFromStuck")
    self.TimeSum = 0
    self.ProtectedTime = 3
    self.StopTime = nil
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnTimeTick)
  end
end

function s_CSM_P_GetAwayFromStuck:RegisterBreakOpt()
  if self.StuckEscapeSM then
    self.BindIdStuckEscapeEndDele = self.StuckEscapeSM:BindStuckEscapeEndDelegate(self, self.WaitingBreak)
    self.StuckEscapeSM:OnStuckEscapeBegin()
  end
end

function s_CSM_P_GetAwayFromStuck:UnRegisterBreakOpt()
  if self.StuckEscapeSM and self.BindIdStuckEscapeEndDele then
    self.StuckEscapeSM:UnBindStuckEscapeEndDelegate(self.BindIdStuckEscapeEndDele)
    self.BindIdStuckEscapeEndDele = nil
  end
end

function s_CSM_P_GetAwayFromStuck:WaitingBreak()
  self:UnRegisterBreakOpt()
  self.Delegate_WaitingBreak:ExecuteIfBind(self.TimeSum)
  self.TimeSum = 0
  self.StopTime = 1
end

function s_CSM_P_GetAwayFromStuck:JumpReq()
  self._bJumpRequested = true
  self.TimeSum = nil
  self:SetCDTimeUIShow(false)
  self:UnRegisterBreakOpt()
  self:JumpSuccess()
  if self.StuckEscapeSM then
    self.StuckEscapeSM:OnTravalMap()
  end
end

function s_CSM_P_GetAwayFromStuck:JumpSuccess()
  self:ExitSystem()
end

function s_CSM_P_GetAwayFromStuck:ExitSystem()
  self:UnRegisterBreakOpt()
  self:_ClearStuckEscapeActive()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return s_CSM_P_GetAwayFromStuck
