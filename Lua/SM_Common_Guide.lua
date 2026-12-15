local SM_Common_Guide = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Guide.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Guide/SMC_Common_Guide"):New()
SM_Common_Guide.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Guide/SL_Common_Guide"):New()

function SM_Common_Guide:OnConstruct(MainModuleConfig)
end

function SM_Common_Guide:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.Guide
  })
  self.OnGuideTipsStartDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._RunningGuides = {}
  self._GuideQueueFrozen = false
  self._GuideStartBindID = self:RegisterGuideStartDelegate(self, self._OnGuideStartRefreshState)
  self._GuideStopBindID = self:RegisterGuideStopDelegate(self, self._OnGuideStopRefreshState)
  local dispatcher = self:GetGuideDispatcher()
  if dispatcher then
    self._GuidePendingEnterBindID = dispatcher:RegisterGuidePendingEnterDelegate(self, self._RefreshGuideState)
    self._GuidePendingExitBindID = dispatcher:RegisterGuidePendingExitDelegate(self, self._RefreshGuideState)
  end
  self.GuideDisabledForAutomationTest = false
end

function SM_Common_Guide:OnSystemFunctionActive(Params)
  _SP.Logger.LogWithGFrameNumber("[Guide] SM_Common_Guide:OnSystemFunctionActive")
  self.HandleProxy:OnSystemFunctionActiveFinish()
  self:ExitSystem()
end

function SM_Common_Guide:OnSystemFunctionDeActive(Params)
  self.HandleProxy:OnSystemFunctionDeActiveFinish()
end

function SM_Common_Guide:ExitSystem()
  _SP.Logger.LogWithGFrameNumber("[Guide] SM_Common_Guide:ExitSystem")
  self.HandleProxy:TryExitSystem()
end

function SM_Common_Guide:OnGuideStart_ForAutomationTest(func)
  self.OnGuideTipsStartDelegate:Broadcast(func)
end

function SM_Common_Guide:RegistOnGuideStart_ForAutomationTest(luaobject, callback, ...)
  return self.OnGuideTipsStartDelegate:Register(luaobject, callback, ...)
end

function SM_Common_Guide:GuideDisabled_ForAutomationTest()
  self.GuideDisabledForAutomationTest = true
  self:StopAllGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort)
end

function SM_Common_Guide:GuideEnabled_ForAutomationTest()
  self.GuideDisabledForAutomationTest = false
end

function SM_Common_Guide:GetGuideDisabled()
  return self.GuideDisabledForAutomationTest
end

function SM_Common_Guide:OnUnInitialize()
  self.OnGuideTipsStartDelegate:RemoveAll()
  if self._GuideStartBindID and self._GuideStartBindID > 0 then
    self:UnRegisterGuideStartDelegate(self._GuideStartBindID)
    self._GuideStartBindID = nil
  end
  if self._GuideStopBindID and self._GuideStopBindID > 0 then
    self:UnRegisterGuideStopDelegate(self._GuideStopBindID)
    self._GuideStopBindID = nil
  end
  local dispatcher = self:GetGuideDispatcher()
  if dispatcher then
    if self._GuidePendingEnterBindID then
      dispatcher:UnRegisterGuidePendingEnterDelegate(self._GuidePendingEnterBindID)
    end
    if self._GuidePendingExitBindID then
      dispatcher:UnRegisterGuidePendingExitDelegate(self._GuidePendingExitBindID)
    end
  end
  self._GuidePendingEnterBindID = nil
  self._GuidePendingExitBindID = nil
  if self._GuideQueueFrozen then
    local PopupQueue = self:GetOtherSubModule("PopupQueue")
    if PopupQueue then
      PopupQueue:ForceResume("Guide")
    end
  end
  self:_SetHomeKeyValid(true)
  self._GuideQueueFrozen = false
  self._RunningGuides = nil
end

function SM_Common_Guide:NeedAutoTickSystem()
  local IsForcedHighlight = self:IsForcedHighlight()
  local dispatcher = self:GetGuideDispatcher()
  local IsPending = nil ~= dispatcher and dispatcher:IsPending()
  local InputSubSystem = self:GetOtherSubModule("InputSystem")
  if InputSubSystem then
    InputSubSystem:SetNewPlayerGuideState(IsForcedHighlight and not IsPending)
  end
  return true
end

function SM_Common_Guide:GetGuideDispatcher()
  return self:GetSubModuleSystem("Dispatcher")
end

function SM_Common_Guide:StartGuide(guide_id)
  if self:IsGuiding(guide_id) or self:IsWaiting(guide_id) then
    _SP.Logger.LogWarn("[Guide] SM_Common_Guide:StartGuide guide_id=%s is already guiding", tostring(guide_id))
    return false
  end
  local launcher = self:GetGuideLauncher()
  if nil ~= launcher then
    launcher:ClearFinishGuide(guide_id)
  end
  local dispatcher = self:GetGuideDispatcher()
  return nil ~= dispatcher and dispatcher:StartGuide(guide_id)
end

function SM_Common_Guide:IsGuiding(guide_id)
  local dispatcher = self:GetGuideDispatcher()
  return nil ~= dispatcher and dispatcher:IsGuiding(guide_id)
end

function SM_Common_Guide:IsWaiting(guide_id)
  local dispatcher = self:GetGuideDispatcher()
  return nil ~= dispatcher and dispatcher:IsWaiting(guide_id)
end

function SM_Common_Guide:GetGuideLauncher()
  return self:GetSubModuleSystem("Launcher")
end

function SM_Common_Guide:PauseEventListening(reason)
  local condition_mgr = self:GetSubModuleSystem("ConditionMgr")
  if nil == condition_mgr then
    _SP.Logger.LogError("[Guide] SM_Common_Guide:PauseEventListening ConditionMgr not found")
    return
  end
  condition_mgr:PauseEventListening(reason)
end

function SM_Common_Guide:ResumeEventListening(reason)
  local condition_mgr = self:GetSubModuleSystem("ConditionMgr")
  if nil == condition_mgr then
    _SP.Logger.LogError("[Guide] SM_Common_Guide:ResumeEventListening ConditionMgr not found")
    return
  end
  condition_mgr:ResumeEventListening(reason)
end

function SM_Common_Guide:IsEventListeningPaused()
  local condition_mgr = self:GetSubModuleSystem("ConditionMgr")
  if nil == condition_mgr then
    _SP.Logger.LogError("[Guide] SM_Common_Guide:IsEventListeningPaused ConditionMgr not found")
    return false
  end
  return condition_mgr:IsEventListeningPaused()
end

function SM_Common_Guide:HoldGuideLaunch(reason)
  local dispatcher = self:GetGuideDispatcher()
  if nil == dispatcher then
    _SP.Logger.LogError("[Guide] SM_Common_Guide:HoldGuideLaunch Dispatcher not found")
    return
  end
  dispatcher:HoldGuideLaunch(reason)
end

function SM_Common_Guide:ReleaseGuideLaunch(reason)
  local dispatcher = self:GetGuideDispatcher()
  if nil == dispatcher then
    _SP.Logger.LogError("[Guide] SM_Common_Guide:ReleaseGuideLaunch Dispatcher not found")
    return
  end
  dispatcher:ReleaseGuideLaunch(reason)
end

function SM_Common_Guide:IsFinished(guide_id)
  local launcher = self:GetGuideLauncher()
  return nil ~= launcher and launcher:IsFinished(guide_id)
end

function SM_Common_Guide:IsGuideStepStarted(guide_id, step_id)
  if type(guide_id) ~= "number" or type(step_id) ~= "number" then
    return false
  end
  if self:IsFinished(guide_id) then
    return true
  end
  local dispatcher = self:GetGuideDispatcher()
  return nil ~= dispatcher and dispatcher:HasGuideStepStarted(guide_id, step_id)
end

function SM_Common_Guide:StopGuide(guide_id, reason, reason_param)
  local dispatcher = self:GetGuideDispatcher()
  return nil ~= dispatcher and dispatcher:StopGuide(guide_id, reason, reason_param)
end

function SM_Common_Guide:RequestGuidePermanentPending(guide_id, external_reason)
  local dispatcher = self:GetGuideDispatcher()
  if nil == dispatcher then
    return
  end
  dispatcher:RequestGuidePermanentPending(guide_id, external_reason)
end

function SM_Common_Guide:ReleaseGuidePermanentPending(guide_id, external_reason)
  local dispatcher = self:GetGuideDispatcher()
  if nil == dispatcher then
    return
  end
  dispatcher:ReleaseGuidePermanentPending(guide_id, external_reason)
end

function SM_Common_Guide:OnStepFinished(guide_step_id)
  local dispatcher = self:GetGuideDispatcher()
  return nil ~= dispatcher and dispatcher:OnStepFinished(guide_step_id)
end

function SM_Common_Guide:StopAllGuide(reason, reason_param)
  local dispatcher = self:GetGuideDispatcher()
  return nil ~= dispatcher and dispatcher:StopAllGuide(reason, reason_param)
end

function SM_Common_Guide:RegisterGuideStartDelegate(luaobject, callback, ...)
  local dispatcher = self:GetGuideDispatcher()
  return nil ~= dispatcher and dispatcher:RegisterGuideStepStartDelegate(luaobject, callback, ...) or -1
end

function SM_Common_Guide:UnRegisterGuideStartDelegate(bind_id)
  local dispatcher = self:GetGuideDispatcher()
  if nil ~= dispatcher then
    dispatcher:UnRegisterGuideStepStartDelegate(bind_id)
  end
end

function SM_Common_Guide:RegisterGuideStopDelegate(luaobject, callback, ...)
  local dispatcher = self:GetGuideDispatcher()
  return nil ~= dispatcher and dispatcher:RegisterGuideStepStopDelegate(luaobject, callback, ...) or -1
end

function SM_Common_Guide:UnRegisterGuideStopDelegate(bind_id)
  local dispatcher = self:GetGuideDispatcher()
  if nil ~= dispatcher then
    dispatcher:UnRegisterGuideStepStopDelegate(bind_id)
  end
end

function SM_Common_Guide:RegisterGuideGroupStopDelegate(luaobject, callback, ...)
  local dispatcher = self:GetGuideDispatcher()
  return nil ~= dispatcher and dispatcher:RegisterGuideGroupStopDelegate(luaobject, callback, ...) or -1
end

function SM_Common_Guide:UnRegisterGuideGroupStopDelegate(bind_id)
  local dispatcher = self:GetGuideDispatcher()
  if nil ~= dispatcher then
    dispatcher:UnRegisterGuideGroupStopDelegate(bind_id)
  end
end

function SM_Common_Guide:RegisterGuideTickDelegate(luaobject, callback, ...)
  local dispatcher = self:GetGuideDispatcher()
  if dispatcher then
    return dispatcher:RegisterGuideTickDelegate(luaobject, callback, ...)
  end
  return -1
end

function SM_Common_Guide:UnRegisterGuideTickDelegate(bind_id)
  local dispatcher = self:GetGuideDispatcher()
  if dispatcher then
    dispatcher:UnRegisterGuideTickDelegate(bind_id)
  end
end

function SM_Common_Guide:RegisterGuideInputSwitchBlockedDelegate(luaobject, callback, ...)
  local dispatcher = self:GetGuideDispatcher()
  return nil ~= dispatcher and dispatcher:RegisterGuideInputSwitchBlockedDelegate(luaobject, callback, ...) or -1
end

function SM_Common_Guide:UnRegisterGuideInputSwitchBlockedDelegate(bind_id)
  local dispatcher = self:GetGuideDispatcher()
  if nil ~= dispatcher then
    dispatcher:UnRegisterGuideInputSwitchBlockedDelegate(bind_id)
  end
end

function SM_Common_Guide:RegisterGuideInputSwitchRecoveredDelegate(luaobject, callback, ...)
  local dispatcher = self:GetGuideDispatcher()
  return nil ~= dispatcher and dispatcher:RegisterGuideInputSwitchRecoveredDelegate(luaobject, callback, ...) or -1
end

function SM_Common_Guide:UnRegisterGuideInputSwitchRecoveredDelegate(bind_id)
  local dispatcher = self:GetGuideDispatcher()
  if nil ~= dispatcher then
    dispatcher:UnRegisterGuideInputSwitchRecoveredDelegate(bind_id)
  end
end

function SM_Common_Guide:IsForcedHighlight()
  local dispatcher = self:GetGuideDispatcher()
  return nil ~= dispatcher and dispatcher:IsForced()
end

function SM_Common_Guide:_SetHomeKeyValid(is_valid)
  if is_valid then
    if not self._GuideHomeKeyBlocked then
      return
    end
  elseif not self:IsForcedHighlight() or self._GuideHomeKeyBlocked then
    return
  end
  _SP.UIManager:SetHomeKeyValid(is_valid)
  self._GuideHomeKeyBlocked = not is_valid
end

function SM_Common_Guide:_RefreshGuideState()
  local dispatcher = self:GetGuideDispatcher()
  local is_pending = nil ~= dispatcher and dispatcher:IsPending()
  local should_freeze = nil ~= self._RunningGuides and nil ~= next(self._RunningGuides) and not is_pending
  self:_SetHomeKeyValid(not should_freeze)
  self:_RefreshGuideQueueFreeze(should_freeze)
end

function SM_Common_Guide:_RefreshGuideQueueFreeze(should_freeze)
  if should_freeze == self._GuideQueueFrozen then
    return
  end
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    return
  end
  self._GuideQueueFrozen = should_freeze
  if should_freeze then
    PopupQueue:ForcePause("Guide")
  else
    PopupQueue:ForceResume("Guide")
  end
end

function SM_Common_Guide:_OnGuideStartRefreshState(guide_id, sub_guide_cfg, step_type, guide_group_id)
  if not self._RunningGuides then
    self._RunningGuides = {}
  end
  self._RunningGuides[guide_id] = true
  self:_RefreshGuideState()
end

function SM_Common_Guide:_OnGuideStopRefreshState(guide_id, reason, reason_param, step_type, guide_group_id)
  if not self._RunningGuides then
    return
  end
  if not self._RunningGuides[guide_id] then
    return
  end
  self._RunningGuides[guide_id] = nil
  self:_RefreshGuideState()
end

return SM_Common_Guide
