local lt_SystemFunctionSubModuleGroupSwitcher_HUD = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemFunctionController/SubModuleGroupSwitcher/Normal/lt_SystemFunctionSubModuleGroupSwitcher_Normal")

function lt_SystemFunctionSubModuleGroupSwitcher_HUD:SwitchType()
  return "lt_SystemFunctionSubModuleGroupSwitcher_HUD"
end

function lt_SystemFunctionSubModuleGroupSwitcher_HUD:StartSwitch()
  lt_SystemFunctionSubModuleGroupSwitcher_HUD.Super.StartSwitch(self)
  self.IsHUDSwitch = self.Context_From ~= nil and self.Context_From:IsBackground() and nil ~= self.Context_To and self.Context_To:IsBackground()
  if self.IsHUDSwitch then
    for _, SystemType_From in ipairs(self.Context_From.SystemFunctionGroupConfig.SystemTypeList) do
      for _, SystemType_To in ipairs(self.Context_To.SystemFunctionGroupConfig.SystemTypeList) do
        if SystemType_From == SystemType_To then
          if nil == self.OverlappingSystemTypes then
            self.OverlappingSystemTypes = {}
          end
          self.OverlappingSystemTypes[#self.OverlappingSystemTypes + 1] = SystemType_From
        end
      end
    end
  end
end

function lt_SystemFunctionSubModuleGroupSwitcher_HUD:IsOverlappingSystemType(SystemFunctionType)
  if self.OverlappingSystemTypes == nil then
    return false
  end
  for _, OverlappingSystemType in ipairs(self.OverlappingSystemTypes) do
    if OverlappingSystemType == SystemFunctionType then
      return true
    end
  end
  return false
end

function lt_SystemFunctionSubModuleGroupSwitcher_HUD:SwitchStep_ContextFrom_StopControlSystemFunctionActive()
  if not self.IsHUDSwitch then
    lt_SystemFunctionSubModuleGroupSwitcher_HUD.Super.SwitchStep_ContextFrom_StopControlSystemFunctionActive(self)
    return
  end
  if self.PlayFade then
    local FadeInDuration = _SP.ModuleManager.ModuleManagerConfig.BlackBoardFadeInTime
    if self.VerboseLog then
      self:LogWithGFrameNumber("[SystemFunctionController] lt_SystemFunctionSubModuleGroupSwitcher_HUD:SwitchStep_ContextFrom_StopControlSystemFunctionActive: Wait fade in for %s secs", tostring(FadeInDuration))
    end
    self.SwitchTransitionID = _SP.UIManager:StartTransition(1, FadeInDuration, "lt_SystemFunctionSubModuleGroupSwitcher_HUD:StartSwitch")
    if self.SwitchTransitionID ~= nil then
      self.WaitingFadeInToBlack = true
      _SP.UIManager:SetTransitionDelegate(self.SwitchTransitionID, self, self.SwitchStep_FadeInToBlack_Finish, self.SwitchStep_FadeOutBlack_Finish)
    end
  end
  local SystemFunctionInfoCenter = self.ParentSystem.SystemFunctionInfoCenter
  for _, SystemFunctionType in ipairs(self.Context_From.SystemFunctionGroupConfig.SystemTypeList) do
    local FunctionInfo = SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
    if nil ~= FunctionInfo then
      if self:IsOverlappingSystemType(SystemFunctionType) then
        self.ParentSystem:CallSystemUpdate(SystemFunctionType, _SP.SystemFunctionController.Config.UpdateReason.DeActive, nil, nil, self.Context_From.DeActiveReason, self.Context_From.DeActiveParams, self.Context_From.SwitcherHandle)
        self.ParentSystem:OnSystemFunctionDeActiveFinish(SystemFunctionType)
      elseif FunctionInfo:IsCurrentActive() then
        FunctionInfo:SetDeActiveState(self.Context_From.DeActiveReason, self.Context_From.DeActiveParams, self.Context_From.SwitcherHandle)
        FunctionInfo:CheckAndApplyActiveStateChanged()
      end
      FunctionInfo:StopActiveState(self.Context_From.ActiveReason)
      FunctionInfo:StopDeActiveState(self.Context_From.DeActiveReason)
    else
      _SP.Logger.LogWarn("[SystemFunctionController] lt_SystemFunctionSubModuleGroupSwitcher_HUD:SwitchStep_ContextFrom_StopControlSystemFunctionActive: FunctionInfo not found by SystemFunctionType = %s", tostring(SystemFunctionType))
    end
  end
  self.WaitingDeActiveSystemList = true
  if not self:CheckAllSystemFunctionDeActiveFinished() and self.Context_From.SystemFunctionGroupConfig.DeActiveTimeoutSeconds > 0 then
    self:StartTimeoutCheck(self.Context_From.SystemFunctionGroupConfig.DeActiveTimeoutSeconds, "SwitchStep_ContextFrom_SystemFunctionDeActiveFinish_Timeout")
  end
  self:Track_SystemLeave()
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_HUD:SwitchStep_ContextTo_StartControlSystemFunctionActive()
  if not self.IsHUDSwitch then
    lt_SystemFunctionSubModuleGroupSwitcher_HUD.Super.SwitchStep_ContextTo_StartControlSystemFunctionActive(self)
    return
  end
  if self.PlayFade then
    local FadeOutDuration = _SP.ModuleManager.ModuleManagerConfig.BlackBoardFadeOutTime
    if self.VerboseLog then
      self:LogWithGFrameNumber("[SystemFunctionController] lt_SystemFunctionSubModuleGroupSwitcher_HUD:SwitchStep_ContextTo_StartControlSystemFunctionActive: Wait fade out for %s secs", tostring(FadeOutDuration))
    end
    if self.SwitchTransitionID ~= nil then
      self.WaitingFadeOutBlack = true
      _SP.UIManager:EndTransition(self.SwitchTransitionID, FadeOutDuration, "lt_SystemFunctionSubModuleGroupSwitcher_HUD:FinishSwitch")
    end
  end
  self:Track_PreSystemEnter()
  local SystemFunctionInfoCenter = self.ParentSystem.SystemFunctionInfoCenter
  for _, SystemFunctionType in ipairs(self.Context_To.SystemFunctionGroupConfig.SystemTypeList) do
    local FunctionInfo = SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
    if nil ~= FunctionInfo then
      FunctionInfo:SetActiveState(self.Context_To.ActiveReason, self.Context_To.ActiveParams, self.Context_To.SwitcherHandle)
    end
  end
  for _, SystemFunctionType in ipairs(self.Context_To.SystemFunctionGroupConfig.SystemTypeList) do
    local FunctionInfo = SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
    if nil ~= FunctionInfo then
      if self:IsOverlappingSystemType(SystemFunctionType) then
        self.ParentSystem:CallSystemUpdate(SystemFunctionType, _SP.SystemFunctionController.Config.UpdateReason.Active, self.Context_To.ActiveReason, self.Context_To.ActiveParams, nil, nil, self.Context_To.SwitcherHandle)
        self.ParentSystem:OnSystemFunctionActiveFinish(SystemFunctionType)
      else
        FunctionInfo:CheckAndApplyActiveStateChanged()
      end
    else
      _SP.Logger.LogWarn("[SystemFunctionController] lt_SystemFunctionSubModuleGroupSwitcher_HUD:SwitchStep_ContextTo_StartControlSystemFunctionActive: FunctionInfo not found by SystemFunctionType = %s", tostring(SystemFunctionType))
    end
  end
  self.WaitingActiveSystemList = true
  if not self:CheckAllSystemFunctionActiveFinished() and self.Context_To.SystemFunctionGroupConfig.ActiveTimeoutSeconds > 0 then
    self:StartTimeoutCheck(self.Context_To.SystemFunctionGroupConfig.ActiveTimeoutSeconds, "SwitchStep_ContextTo_SystemFunctionActiveFinish_Timeout")
  end
  self:Track_PostSystemEnter()
  self:CheckStepToSkip()
end

return lt_SystemFunctionSubModuleGroupSwitcher_HUD
