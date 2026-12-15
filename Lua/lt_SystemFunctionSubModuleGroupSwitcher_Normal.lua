local lt_SystemFunctionSubModuleGroupSwitcher_Normal = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemFunctionController/SubModuleGroupSwitcher/lt_SystemFunctionSubModuleGroupSwitcher_Base")
local FastSwitchStep = {
  [1] = "SwitchStep_EnterWorldState",
  [2] = "SwitchStep_ContextTo_LoadSubModules",
  [3] = "SwitchStep_ContextTo_StartControlSystemFunctionLoad",
  [4] = "SwitchStep_ContextFrom_StopControlSystemFunctionActive",
  [5] = "SwitchStep_ContextTo_StartControlSystemFunctionActive",
  [6] = "SwitchStep_ContextFrom_StopControlSystemFunctionLoad",
  [7] = "SwitchStep_ContextFrom_UnLoadSubModules",
  [8] = "SwitchStep_LeaveWorldState",
  [9] = "SwitchStep_Finish"
}
local SlowSwitchStep = {
  [1] = "SwitchStep_EnterWorldState",
  [2] = "SwitchStep_ContextFrom_StopControlSystemFunctionActive",
  [3] = "SwitchStep_ContextFrom_StopControlSystemFunctionLoad",
  [4] = "SwitchStep_ContextFrom_UnLoadSubModules",
  [5] = "SwitchStep_ContextTo_LoadSubModules",
  [6] = "SwitchStep_ContextTo_StartControlSystemFunctionLoad",
  [7] = "SwitchStep_ContextTo_StartControlSystemFunctionActive",
  [8] = "SwitchStep_LeaveWorldState",
  [9] = "SwitchStep_Finish"
}

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:Initialize()
  self.CurrentTimerEvent = nil
  self.CurrentWaitingList = nil
  self.TimeoutTimerEvent = nil
  self.WaitingFrameCount = nil
  self.WaitingCallback = nil
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:GetSwitchSteps()
  return self.PlayFade and SlowSwitchStep or FastSwitchStep
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchType()
  return "lt_SystemFunctionSubModuleGroupSwitcher_Normal"
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:StartSwitch()
  local SystemFunctionConfig = _SP.SystemFunctionController.Config.SystemFunctionConfig
  if nil == SystemFunctionConfig then
    _SP.Logger.LogError("StartSwitch: _SP.SystemFunctionController.Config.SystemFunctionConfig is nil !")
    self:FinishSwitch(_SP.SystemFunctionController.Config.SwitchResult.ConfigError)
    return
  end
  local CurrentMainModule = _SP.ModuleManager.CurrentModule
  if nil == CurrentMainModule then
    _SP.Logger.LogError("StartSwitch: _SP.ModuleManager.CurrentModule is nil !")
    self:FinishSwitch(_SP.SystemFunctionController.Config.SwitchResult.CriticalError)
    return
  end
  local PlayFade = false
  local TransitionStyleID = 1
  if nil ~= self.Context_From then
    for i = #self.Context_From.SystemFunctionGroupConfig.SystemTypeList, 1, -1 do
      local SystemFunctionType = self.Context_From.SystemFunctionGroupConfig.SystemTypeList[i]
      local Config = SystemFunctionConfig[SystemFunctionType]
      if nil ~= Config then
        local SubModuleConfig = CurrentMainModule:FindSubModuleConfig(Config.SubModuleName)
        if nil ~= SubModuleConfig then
          if not CurrentMainModule:CheckSubModuleShouldConstructOnLoading(SubModuleConfig) then
            local found = false
            if nil ~= self.NeedUnloadList then
              for _, ExistingSubModuleName in pairs(self.NeedUnloadList) do
                if ExistingSubModuleName == Config.SubModuleName then
                  found = true
                  break
                end
              end
            else
              self.NeedUnloadList = {}
            end
            if not found then
              self.NeedUnloadList[#self.NeedUnloadList + 1] = Config.SubModuleName
            end
          end
        elseif not _SP.SystemFunctionController.Config.DevTempSystemNotExistWhiteList[SystemFunctionType] then
          _SP.Logger.LogWarn("StartSwitch: SubModuleConfig not found by MainModuleType = %s, MainModulePath = %s, SubModuleName = %s", tostring(CurrentMainModule.ModuleType), tostring(CurrentMainModule.MainModulePath), tostring(Config.SubModuleName))
        end
      else
        _SP.Logger.LogWarn("StartSwitch: SystemFunctionConfig not found by SystemFunctionType = %s", tostring(SystemFunctionType))
      end
    end
    if self.Context_From:PlayFade() then
      PlayFade = true
    end
  end
  if nil ~= self.Context_To then
    for _, SystemFunctionType in ipairs(self.Context_To.SystemFunctionGroupConfig.SystemTypeList) do
      local Config = SystemFunctionConfig[SystemFunctionType]
      if nil ~= Config then
        local found_unload = false
        if nil ~= self.NeedUnloadList then
          for i = #self.NeedUnloadList, 1, -1 do
            if self.NeedUnloadList[i] == Config.SubModuleName then
              table.remove(self.NeedUnloadList, i)
              if nil == self.ExchangeSourceList then
                self.ExchangeSourceList = {}
              end
              self.ExchangeSourceList[#self.ExchangeSourceList + 1] = Config.SubModuleName
              found_unload = true
              break
            end
          end
        end
        if not found_unload then
          local SubModuleConfig = CurrentMainModule:FindSubModuleConfig(Config.SubModuleName)
          if nil ~= SubModuleConfig then
            if not CurrentMainModule:CheckSubModuleShouldConstructOnLoading(SubModuleConfig) then
              local found = false
              if nil ~= self.NeedLoadList then
                for _, ExistingSubModuleName in pairs(self.NeedLoadList) do
                  if ExistingSubModuleName == Config.SubModuleName then
                    found = true
                    break
                  end
                end
              else
                self.NeedLoadList = {}
              end
              if not found then
                self.NeedLoadList[#self.NeedLoadList + 1] = Config.SubModuleName
              end
            end
          else
            _SP.Logger.LogWarn("StartSwitch: SubModuleConfig not found by MainModuleType = %s, MainModulePath = %s, SubModuleName = %s", tostring(CurrentMainModule.ModuleType), tostring(CurrentMainModule.MainModulePath), tostring(Config.SubModuleName))
          end
        end
      else
        _SP.Logger.LogWarn("StartSwitch: SystemFunctionConfig not found by SystemFunctionType = %s", tostring(SystemFunctionType))
      end
    end
    if self.Context_To:PlayFade() then
      PlayFade = true
      TransitionStyleID = math.max(TransitionStyleID, self.Context_To:TransitionStyleID())
    end
  end
  if nil ~= self.Context_From and nil ~= self.Context_To then
    if nil ~= self.NeedUnloadList and self.Context_From:IsBackground() and not self.Context_To:IsBackground() then
      _SP.SPUtil.ResetTable(self.NeedUnloadList)
    end
    if nil ~= self.NeedLoadList and self.Context_To:IsBackground() and self.Context_To:IsSwitchByGroupManagement() then
      _SP.SPUtil.ResetTable(self.NeedLoadList)
    end
    for _, SystemType_From in ipairs(self.Context_From.CurrentActiveSystemList) do
      for _, SystemType_To in ipairs(self.Context_To.CurrentActiveSystemList) do
        if SystemType_From == SystemType_To then
          if nil == self.KeepActiveSystemTypes then
            self.KeepActiveSystemTypes = {}
          end
          self.KeepActiveSystemTypes[#self.KeepActiveSystemTypes + 1] = SystemType_From
        end
      end
    end
    if nil ~= self.ExchangeSourceList then
      for _, sub_module_name in ipairs(self.ExchangeSourceList) do
        CurrentMainModule:ExchangeLoadSource(sub_module_name, self.Context_From:GetSubModuleLoadSource(), self.Context_To:GetSubModuleLoadSource())
      end
    end
  end
  self.CurrentMainModule = CurrentMainModule
  self.PlayFade = PlayFade
  self.TransitionStyleID = TransitionStyleID
  self:LogWithGFrameNumber("StartSwitch: Ready to switch, MainModuleType = %s, MainModulePath = %s%s%s%s", tostring(CurrentMainModule.ModuleType), tostring(CurrentMainModule.MainModulePath), nil ~= self.NeedUnloadList and #self.NeedUnloadList > 0 and string.format(", NeedUnloadSubModules = { %s }", table.concat(self.NeedUnloadList, ", ")) or "", nil ~= self.NeedLoadList and #self.NeedLoadList > 0 and string.format(", NeedLoadSubModules = { %s }", table.concat(self.NeedLoadList, ", ")) or "", nil ~= self.ExchangeSourceList and #self.ExchangeSourceList > 0 and string.format(", ExchangeSourceSubModules = { %s }", table.concat(self.ExchangeSourceList, ", ")) or "")
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:IsKeepActiveSystemType(SystemFunctionType)
  if self.KeepActiveSystemTypes == nil then
    return false
  end
  for _, KeepActiveSystemType in ipairs(self.KeepActiveSystemTypes) do
    if KeepActiveSystemType == SystemFunctionType then
      return true
    end
  end
  return false
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:MarkWaiting(FrameCount, Callback)
  self.WaitingFrameCount = FrameCount or -1
  self.WaitingCallback = Callback
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:MoveToNextStep()
  self.WaitingFrameCount = nil
  self.WaitingCallback = nil
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:GetWaitingCallbackMethod(WaitingCallbackName)
  if nil == WaitingCallbackName then
    local StepNum, StepName = self:GetCurrentStep()
    if nil == StepName then
      _SP.Logger.LogWarn("StartTimerEvent: Step %d not found in step list: %s", StepNum, _SP.TableToString(self:GetSwitchSteps(), 1))
      return nil, nil
    end
    WaitingCallbackName = string.format("%s_Finish", StepName)
  end
  local WaitingCallbackMethod = self[WaitingCallbackName]
  if type(WaitingCallbackMethod) ~= "function" then
    _SP.Logger.LogWarn("StartTimerEvent: Method %s not found", WaitingCallbackName)
    return nil, nil
  end
  return WaitingCallbackName, WaitingCallbackMethod
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:StartTimerEvent(Duration, WaitingCallbackName)
  local WaitingCallbackName, WaitingCallbackMethod = self:GetWaitingCallbackMethod(WaitingCallbackName)
  if nil == WaitingCallbackMethod then
    return nil
  end
  if nil ~= self.CurrentTimerEvent then
    _SP.Logger.LogWarn("StartTimerEvent: Last timer event not stopped !")
    self:StopTimerEvent()
  end
  self.CurrentTimerEvent = _SP.DeclarationUtil:LuaTimerEvent()
  self.CurrentTimerEvent:Bind(self, WaitingCallbackMethod)
  self.CurrentTimerEvent:Start(false, Duration)
  if self.VerboseLog then
    self:LogWithGFrameNumber("StartTimerEvent: %s", WaitingCallbackName)
  end
  return self.CurrentTimerEvent
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:StopTimerEvent()
  if self.CurrentTimerEvent == nil then
    return
  end
  if self.VerboseLog then
    self:LogWithGFrameNumber("StopTimerEvent")
  end
  self.CurrentTimerEvent:UnBind()
  self.CurrentTimerEvent = nil
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:StartWaitingList(WaitingCallbackName)
  local WaitingCallbackName, WaitingCallbackMethod = self:GetWaitingCallbackMethod(WaitingCallbackName)
  if nil == WaitingCallbackMethod then
    return nil
  end
  if nil ~= self.CurrentWaitingList then
    _SP.Logger.LogWarn("StartWaitingList: Last waiting list not stopped !")
    self:StopWaitingList()
  end
  self.CurrentWaitingList = _SP.DeclarationUtil.WaitingList(string.format("Waiting_%s", WaitingCallbackName))
  self.CurrentWaitingList:BindCallBack(self, WaitingCallbackMethod)
  self.CurrentWaitingList:StartCheck()
  if self.VerboseLog then
    self:LogWithGFrameNumber("StartWaitingList: %s", self.CurrentWaitingList.LogMark)
  end
  return self.CurrentWaitingList
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:StopWaitingList()
  if self.CurrentWaitingList == nil then
    return
  end
  if self.VerboseLog then
    self:LogWithGFrameNumber("StopWaitingList: %s", self.CurrentWaitingList.LogMark)
  end
  self.CurrentWaitingList:UnBindCallBack()
  self.CurrentWaitingList = nil
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:StartTimeoutCheck(Duration, WaitingCallbackName)
  local WaitingCallbackName, WaitingCallbackMethod = self:GetWaitingCallbackMethod(WaitingCallbackName)
  if nil == WaitingCallbackMethod then
    return nil
  end
  if nil ~= self.TimeoutTimerEvent then
    _SP.Logger.LogWarn("StartTimeoutCheck: Last timer event not stopped !")
    self:StopTimeoutCheck()
  end
  self.TimeoutTimerEvent = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimeoutTimerEvent:Bind(self, WaitingCallbackMethod)
  self.TimeoutTimerEvent:Start(false, Duration)
  if self.VerboseLog then
    self:LogWithGFrameNumber("StartTimeoutCheck: %s", WaitingCallbackName)
  end
  return self.TimeoutTimerEvent
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:StopTimeoutCheck()
  if self.TimeoutTimerEvent == nil then
    return
  end
  if self.VerboseLog then
    self:LogWithGFrameNumber("StopTimeoutCheck")
  end
  self.TimeoutTimerEvent:UnBind()
  self.TimeoutTimerEvent = nil
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:CheckStepToSkip()
  if not self:IsStart() or self:IsFinish() then
    return
  end
  if self.CurrentTimerEvent ~= nil then
    self:MarkWaiting()
    return
  end
  if nil ~= self.CurrentWaitingList then
    if self.CurrentWaitingList:CheckWaitingListIsEmpty() then
      self:StopWaitingList()
    else
      self:MarkWaiting()
      return
    end
  end
  if self.WaitingLoadSubModules then
    self:MarkWaiting()
    return
  end
  if self.WaitingFadeInToBlack then
    self:MarkWaiting()
    return
  end
  if self.WaitingFadeOutBlack then
    self:MarkWaiting()
    return
  end
  if self.WaitingActiveSystemList then
    self:MarkWaiting()
    return
  end
  if self.WaitingDeActiveSystemList then
    self:MarkWaiting()
    return
  end
  if self.WaitingUnloadSubModules then
    self:MarkWaiting()
    return
  end
  if nil ~= self.TimeoutTimerEvent then
    self:StopTimeoutCheck()
  end
  self:MoveToNextStep_Base()
  self:DoCurrentStep()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:CoreTick(DeltaTime)
  if not self.WaitingFrameCount then
    self:DoCurrentStep()
  else
    if self.WaitingFrameCount > 0 then
      self.WaitingFrameCount = self.WaitingFrameCount - 1
      if 0 == self.WaitingFrameCount and type(self.WaitingCallback) == "function" then
        self.WaitingCallback(self)
      end
    end
    if self.CurrentTimerEvent ~= nil then
      self.CurrentTimerEvent:TickEvent(DeltaTime)
    end
    if nil ~= self.CurrentWaitingList then
      self.CurrentWaitingList:CheckAndExecuteWaitingList()
    end
    if nil ~= self.TimeoutTimerEvent then
      self.TimeoutTimerEvent:TickEvent(DeltaTime)
    end
  end
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_EnterWorldState()
  _SP.UIManager:DisableInput(string.format("SystemFunctionController_From_%s_To_%s", self.Context_From ~= nil and self.Context_From.SystemFunctionGroup or "None", nil ~= self.Context_To and self.Context_To.SystemFunctionGroup or "None"))
  self.ParentSystem:OnUpdateMouseCursor()
  if nil ~= self.Context_To and type(self.Context_To.SystemFunctionGroupConfig.TargetWorldState) == "number" then
    self.ParentSystem:EnterWorldState(self.Context_To.SystemFunctionGroupConfig.TargetWorldState)
  end
  self.ParentSystem:RequestGamePause(self.Context_To)
  self.ParentSystem:RequestUIBlur(self.Context_To)
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_CameraAnimation()
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_ContextTo_LoadSubModules()
  if not self:IsAlreadyFailed() and self.Context_To ~= nil and nil ~= self.NeedLoadList and #self.NeedLoadList > 0 then
    self.WaitingLoadSubModules = true
    if not self.CurrentMainModule:LoadSubModulesBySystemFunctionController(self.NeedLoadList, self.Context_To:GetSubModuleLoadSource(), self.Context_To.SwitcherHandle) then
      self.WaitingLoadSubModules = false
    end
  end
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:CheckAllSubModuleLoadFinished()
  if not self.WaitingLoadSubModules then
    return false
  end
  if self.NeedLoadList ~= nil and #self.NeedLoadList > 0 then
    return false
  end
  self:LogWithGFrameNumber("OnAllSubModuleLoadFinished")
  self.WaitingLoadSubModules = false
  self:CheckStepToSkip()
  return true
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:OnSubModuleLoadFinished(sub_module_name)
  self:LogWithGFrameNumber("OnSubModuleLoadFinished: %s", sub_module_name)
  if not self.WaitingLoadSubModules then
    return
  end
  if self.NeedLoadList ~= nil then
    for index, existing_sub_module_name in ipairs(self.NeedLoadList) do
      if existing_sub_module_name == sub_module_name then
        table.remove(self.NeedLoadList, index)
        self:CheckAllSubModuleLoadFinished()
        return
      end
    end
  end
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_ContextTo_StartControlSystemFunctionLoad()
  if self.Context_To ~= nil and not self:IsAlreadyFailed() and not self.ParentSystem:StartControlSystemFunctionLoad(self.Context_To, self:StartWaitingList(), true) then
    self:SetFailureReason(_SP.SystemFunctionController.Config.SwitchResult.SystemFunctionLoad)
  end
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_ContextTo_StartControlSystemFunctionLoad_Finish()
  self:StopWaitingList()
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_ContextFrom_StopControlSystemFunctionActive()
  if self.PlayFade then
    local FadeInDuration = _SP.ModuleManager.ModuleManagerConfig.BlackBoardFadeInTime
    if self.VerboseLog then
      self:LogWithGFrameNumber("SwitchStep_ContextFrom_StopControlSystemFunctionActive: Wait fade in for %s secs", tostring(FadeInDuration))
    end
    self.SwitchTransitionID = _SP.UIManager:StartTransition(self.TransitionStyleID, FadeInDuration, "SystemFunctionSubModuleGroupSwitcher_Normal:StartSwitch")
    if self.SwitchTransitionID ~= nil then
      self.WaitingFadeInToBlack = true
      _SP.UIManager:SetTransitionDelegate(self.SwitchTransitionID, self, self.SwitchStep_FadeInToBlack_Finish, self.SwitchStep_FadeOutBlack_Finish)
    end
  end
  if nil ~= self.Context_From then
    self.ParentSystem:StopControlSystemFunctionActive(self.Context_From, self.KeepActiveSystemTypes, true)
    if self.PlayFade or nil == self.Context_To then
      self.WaitingDeActiveSystemList = true
      if not self:CheckAllSystemFunctionDeActiveFinished() and self.Context_From.SystemFunctionGroupConfig.DeActiveTimeoutSeconds > 0 then
        self:StartTimeoutCheck(self.Context_From.SystemFunctionGroupConfig.DeActiveTimeoutSeconds, "SwitchStep_ContextFrom_SystemFunctionDeActiveFinish_Timeout")
      end
    end
  end
  self:Track_SystemLeave()
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_FadeInToBlack_Finish()
  if not self.WaitingFadeInToBlack then
    return
  end
  self:LogWithGFrameNumber("SwitchStep_FadeInToBlack_Finish")
  self.WaitingFadeInToBlack = nil
  self.ParentSystem:CollectGarbage()
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:CheckAllSystemFunctionDeActiveFinished()
  if not self.WaitingDeActiveSystemList then
    return false
  end
  if self.Context_From == nil then
    return false
  end
  local SystemFunctionTypeList = self.Context_From:IsBackground() and self.Context_From.SystemFunctionGroupConfig.EnterSystemTypeList or self.Context_From.CurrentActiveSystemList
  if #SystemFunctionTypeList > 0 then
    if nil == self.DeActiveSystemMap then
      return false
    end
    for _, SystemFunctionType in pairs(SystemFunctionTypeList) do
      if not self.DeActiveSystemMap[SystemFunctionType] then
        return false
      end
    end
  end
  self:LogWithGFrameNumber("OnAllSystemFunctionDeActiveFinished")
  self.WaitingDeActiveSystemList = nil
  self:Track_SystemLeave()
  self:CheckStepToSkip()
  return true
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_ContextFrom_SystemFunctionDeActiveFinish(SystemFunctionType)
  self:LogWithGFrameNumber("OnSystemFunctionDeActiveFinished: %s", self.ParentSystem.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
  if self.DeActiveSystemMap == nil then
    self.DeActiveSystemMap = {}
  end
  self.DeActiveSystemMap[SystemFunctionType] = true
  self:CheckAllSystemFunctionDeActiveFinished()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_ContextFrom_SystemFunctionDeActiveFinish_Timeout()
  if self.Context_From ~= nil then
    local TimeoutSystems = self.ParentSystem.SystemFunctionInfoCenter:BorrowTempTable()
    for _, SystemFunctionType in pairs(self.Context_From.CurrentActiveSystemList) do
      if nil == self.DeActiveSystemMap or not self.DeActiveSystemMap[SystemFunctionType] then
        TimeoutSystems[#TimeoutSystems + 1] = self.ParentSystem.ParentSubModule:GetSystemFunctionName(SystemFunctionType)
      end
    end
    _SP.Logger.LogWarn("[SystemFunctionController] SwitchStep_ContextFrom_SystemFunctionDeActiveFinish_Timeout: TimeoutSystem = { %s }, Context = %s", table.concat(TimeoutSystems, ", "), self.Context_From:ToString())
    self.ParentSystem.SystemFunctionInfoCenter:ReturnTempTable(TimeoutSystems)
  end
  self.WaitingFadeInToBlack = nil
  self.WaitingDeActiveSystemList = nil
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_ContextFrom_StopControlSystemFunctionLoad()
  if self.Context_From ~= nil then
    self.ParentSystem:StopControlSystemFunctionLoad(self.Context_From, true)
  end
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_ContextFrom_UnLoadSubModules()
  if self.Context_From ~= nil and nil ~= self.NeedUnloadList and #self.NeedUnloadList > 0 then
    self.WaitingUnloadSubModules = true
    if not self.CurrentMainModule:UnLoadSubModules(self.NeedUnloadList, self.Context_From:GetSubModuleLoadSource()) then
      self.WaitingUnloadSubModules = false
    end
  end
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:CheckAllSubModuleUnloadFinished()
  if not self.WaitingUnloadSubModules then
    return false
  end
  if self.NeedUnloadList ~= nil and #self.NeedUnloadList > 0 then
    return false
  end
  self:LogWithGFrameNumber("OnAllSubModuleUnloadFinished")
  self.WaitingUnloadSubModules = false
  self:CheckStepToSkip()
  return true
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:OnSubModuleUnLoadFinished(sub_module_name)
  self:LogWithGFrameNumber("OnSubModuleUnLoadFinished: %s", sub_module_name)
  if not self.WaitingUnloadSubModules then
    return
  end
  if self.NeedUnloadList ~= nil then
    for index, existing_sub_module_name in ipairs(self.NeedUnloadList) do
      if existing_sub_module_name == sub_module_name then
        table.remove(self.NeedUnloadList, index)
        self:CheckAllSubModuleUnloadFinished()
        return
      end
    end
  end
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_ContextTo_StartControlSystemFunctionActive()
  if self.PlayFade then
    local FadeOutDuration = _SP.ModuleManager.ModuleManagerConfig.BlackBoardFadeOutTime
    if self.VerboseLog then
      self:LogWithGFrameNumber("SwitchStep_ContextTo_StartControlSystemFunctionActive: Wait fade out for %s secs", tostring(FadeOutDuration))
    end
    if self.SwitchTransitionID ~= nil then
      self.WaitingFadeOutBlack = true
      _SP.UIManager:EndTransition(self.SwitchTransitionID, FadeOutDuration, "SystemFunctionSubModuleGroupSwitcher_Normal:FinishSwitch")
      self.SwitchTransitionID = nil
    end
  end
  self:Track_PreSystemEnter()
  if nil ~= self.Context_To and not self:IsAlreadyFailed() then
    local Result, Count = self.ParentSystem:StartControlSystemFunctionActive(self.Context_To)
    if Result then
      self.ParentSystem:SetSystemFunctionActive(self.Context_To, self.Context_To.CurrentActiveSystemList)
      self.WaitingActiveSystemList = true
      if not self:CheckAllSystemFunctionActiveFinished() and self.Context_To.SystemFunctionGroupConfig.ActiveTimeoutSeconds > 0 then
        self:StartTimeoutCheck(self.Context_To.SystemFunctionGroupConfig.ActiveTimeoutSeconds, "SwitchStep_ContextTo_SystemFunctionActiveFinish_Timeout")
      end
    else
      self:SetFailureReason(_SP.SystemFunctionController.Config.SwitchResult.SystemFunctionActive)
    end
  end
  self:Track_PostSystemEnter()
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_FadeOutBlack_Finish()
  if not self.WaitingFadeOutBlack then
    return
  end
  self:LogWithGFrameNumber("SwitchStep_FadeOutBlack_Finish")
  self.WaitingFadeOutBlack = nil
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:CheckAllSystemFunctionActiveFinished()
  if not self.WaitingActiveSystemList then
    return false
  end
  if self.Context_To == nil then
    return false
  end
  local SystemFunctionTypeList = self.Context_To:IsBackground() and self.Context_To.SystemFunctionGroupConfig.EnterSystemTypeList or self.Context_To.CurrentActiveSystemList
  if #SystemFunctionTypeList > 0 then
    if nil == self.ActiveSystemMap then
      return false
    end
    for _, SystemFunctionType in pairs(SystemFunctionTypeList) do
      if not self.ActiveSystemMap[SystemFunctionType] then
        return false
      end
    end
  end
  self:LogWithGFrameNumber("OnAllSystemFunctionActiveFinished")
  self.WaitingActiveSystemList = nil
  self:Track_PostSystemEnter()
  self:CheckStepToSkip()
  return true
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_ContextTo_SystemFunctionActiveFinish(SystemFunctionType)
  self:LogWithGFrameNumber("OnSystemFunctionActiveFinished: %s", self.ParentSystem.ParentSubModule:GetSystemFunctionName(SystemFunctionType))
  if self.ActiveSystemMap == nil then
    self.ActiveSystemMap = {}
  end
  self.ActiveSystemMap[SystemFunctionType] = true
  self:CheckAllSystemFunctionActiveFinished()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_ContextTo_SystemFunctionActiveFinish_Timeout()
  if self.Context_To ~= nil then
    local TimeoutSystems = self.ParentSystem.SystemFunctionInfoCenter:BorrowTempTable()
    for _, SystemFunctionType in pairs(self.Context_To.CurrentActiveSystemList) do
      if nil == self.ActiveSystemMap or not self.ActiveSystemMap[SystemFunctionType] then
        TimeoutSystems[#TimeoutSystems + 1] = self.ParentSystem.ParentSubModule:GetSystemFunctionName(SystemFunctionType)
      end
    end
    _SP.Logger.LogWarn("[SystemFunctionController] SwitchStep_ContextTo_SystemFunctionActiveFinish_Timeout: TimeoutSystem = { %s }, Context = %s", table.concat(TimeoutSystems, ", "), self.Context_To:ToString())
    self.ParentSystem.SystemFunctionInfoCenter:ReturnTempTable(TimeoutSystems)
  end
  self.WaitingFadeOutBlack = nil
  self.WaitingActiveSystemList = nil
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_LeaveWorldState()
  if self.Context_From ~= nil and type(self.Context_From.SystemFunctionGroupConfig.TargetWorldState) == "number" then
    self.ParentSystem:LeaveWorldState(self.Context_From.SystemFunctionGroupConfig.TargetWorldState)
  end
  self.ParentSystem:CancelGamePause(self.Context_From)
  _SP.UIManager:EnableInput(string.format("SystemFunctionController_From_%s_To_%s", self.Context_From ~= nil and self.Context_From.SystemFunctionGroup or "None", nil ~= self.Context_To and self.Context_To.SystemFunctionGroup or "None"))
  self.ParentSystem:CancelUIBlur(self.Context_From)
  self:CheckStepToSkip()
end

function lt_SystemFunctionSubModuleGroupSwitcher_Normal:SwitchStep_Finish()
  self:FinishSwitch()
end

return lt_SystemFunctionSubModuleGroupSwitcher_Normal
