local lt_SystemFunctionSubModuleGroupSwitcher_SysNormal = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemFunctionController/SubModuleGroupSwitcher/Normal/lt_SystemFunctionSubModuleGroupSwitcher_Normal")

function lt_SystemFunctionSubModuleGroupSwitcher_SysNormal:SwitchType()
  return "lt_SystemFunctionSubModuleGroupSwitcher_SysNormal"
end

function lt_SystemFunctionSubModuleGroupSwitcher_SysNormal:SwitchStep_ContextFrom_StopControlSystemFunctionActive()
  lt_SystemFunctionSubModuleGroupSwitcher_SysNormal.Super.SwitchStep_ContextFrom_StopControlSystemFunctionActive(self)
  if self.Context_To ~= nil and self.Context_To:IsForceNotToWaitDeActiveFinish() then
    if not self:IsSwitching() then
      return
    end
    local _, StepName = self:GetCurrentStep()
    if "SwitchStep_ContextFrom_StopControlSystemFunctionActive" ~= StepName then
      return
    end
    self:LogWithGFrameNumber("%s won't wait %s deactivate finish !", self.Context_To.SystemFunctionGroup, nil ~= self.Context_From and self.Context_From.SystemFunctionGroup or "None")
    self.WaitingDeActiveSystemList = nil
    self:CheckStepToSkip()
  end
end

function lt_SystemFunctionSubModuleGroupSwitcher_SysNormal:SwitchStep_ContextFrom_SystemFunctionDeActiveFinish(SystemFunctionType)
  if self.Context_To ~= nil and self.Context_To:IsForceNotToWaitDeActiveFinish() then
    if not self:IsSwitching() then
      return
    end
    local _, StepName = self:GetCurrentStep()
    if "SwitchStep_ContextFrom_StopControlSystemFunctionActive" ~= StepName then
      return
    end
    self:LogWithGFrameNumber("%s won't wait %s deactivate finish !", self.Context_To.SystemFunctionGroup, nil ~= self.Context_From and self.Context_From.SystemFunctionGroup or "None")
    self.WaitingDeActiveSystemList = nil
    self:CheckStepToSkip()
  else
    lt_SystemFunctionSubModuleGroupSwitcher_SysNormal.Super.SwitchStep_ContextFrom_SystemFunctionDeActiveFinish(self, SystemFunctionType)
  end
end

function lt_SystemFunctionSubModuleGroupSwitcher_SysNormal:SwitchStep_ContextTo_StartControlSystemFunctionActive()
  self:Track_PreSystemEnter()
  if self.Context_To ~= nil and not self:IsAlreadyFailed() then
    if self.ParentSystem:StartControlSystemFunctionActive(self.Context_To) then
      if self.Context_To.SystemFunctionGroupConfig.ActiveTimeoutSeconds > 0 then
        self:StartTimeoutCheck(self.Context_To.SystemFunctionGroupConfig.ActiveTimeoutSeconds, "SwitchStep_ContextTo_SystemFunctionActiveFinish_Timeout")
      end
      self.WaitingActiveSystemList = true
      self.ParentSystem:SetSystemFunctionActive(self.Context_To, self.Context_To.CurrentActiveSystemList)
    else
      self:SetFailureReason(_SP.SystemFunctionController.Config.SwitchResult.SystemFunctionActive)
    end
  elseif self.Context_To == nil and self.PlayFade then
    local FadeOutDuration = _SP.ModuleManager.ModuleManagerConfig.BlackBoardFadeOutTime
    if self.VerboseLog then
      self:LogWithGFrameNumber("SwitchStep_ContextTo_StartControlSystemFunctionActive: Wait fade out for %s secs", tostring(FadeOutDuration))
    end
    if nil ~= self.SwitchTransitionID then
      self.WaitingFadeOutBlack = true
      _SP.UIManager:EndTransition(self.SwitchTransitionID, FadeOutDuration, "SystemFunctionSubModuleGroupSwitcher_SysNormal:FinishSwitch")
    end
  end
  self:Track_PostSystemEnter()
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_SysNormal:SwitchStep_ContextTo_SystemFunctionActiveFinish(SystemFunctionType)
  if self.PlayFade then
    local FadeOutDuration = _SP.ModuleManager.ModuleManagerConfig.BlackBoardFadeOutTime
    if self.VerboseLog then
      self:LogWithGFrameNumber("SwitchStep_ContextTo_SystemFunctionActiveFinish: Wait fade out for %s secs", tostring(FadeOutDuration))
    end
    if self.SwitchTransitionID ~= nil then
      self.WaitingFadeOutBlack = true
      _SP.UIManager:EndTransition(self.SwitchTransitionID, FadeOutDuration, "SystemFunctionSubModuleGroupSwitcher_SysNormal:FinishSwitch")
    end
  end
  lt_SystemFunctionSubModuleGroupSwitcher_SysNormal.Super.SwitchStep_ContextTo_SystemFunctionActiveFinish(self, SystemFunctionType)
end

return lt_SystemFunctionSubModuleGroupSwitcher_SysNormal
