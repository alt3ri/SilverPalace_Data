local s_CSM_GCL_ConditionBase = {}

function s_CSM_GCL_ConditionBase:OnConstruct(CLGuideSystem, GuideID, ConditionType, RequireTimes)
  self.System = CLGuideSystem
  self.GuideItemID = GuideID
  self.ConditionType = ConditionType
  self.bTriggered = false
  self.OnTriggerDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.ExpireTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.ExpireTimer:Bind(self, self.OnTimeOut)
  self.RequireTimes = RequireTimes
  self.TriggerTimes = 0
  self:OnChildConstruct(CLGuideSystem, GuideID, ConditionType)
end

function s_CSM_GCL_ConditionBase:UnInit()
  self:OnUnInit()
  self:ResetTicker()
  self.System = nil
  self.OnTriggerDelegate:UnBind()
  self.OnTriggerDelegate = nil
  self.GuideItemID = nil
  self.ConditionType = nil
end

function s_CSM_GCL_ConditionBase:OnTimeOut()
  self.TriggerTimes = self.RequireTimes
  self:ResetTicker()
  self:Trigger()
end

function s_CSM_GCL_ConditionBase:Reset()
  self.bTriggered = false
end

function s_CSM_GCL_ConditionBase:IsTriggered()
  return self.bTriggered
end

function s_CSM_GCL_ConditionBase:ResetTicker()
  self.ExpireTimer:Reset()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function s_CSM_GCL_ConditionBase:OnCoreTick(DeltaTime)
  if self.ExpireTimer:IsStart() then
    self.ExpireTimer:TickEvent(DeltaTime)
  end
end

function s_CSM_GCL_ConditionBase:StartExpireTimer(Duration)
  if not Duration or Duration <= 0 then
    _SP.Logger.Log("s_CSM_GCL_System s_CSM_GCL_ConditionBase:StartExpireTimer failed, Duration is nil or 0")
    return
  end
  if self.OnCoreTickHandle then
    _SP.Logger.LogError("s_CSM_GCL_System s_CSM_GCL_ConditionBase:StartExpireTimer:StartExpireTimer failed, Already ticking")
    return
  end
  self.ExpireTimer:Start(false, Duration)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_CSM_GCL_ConditionBase:IsFinished()
  return self.TriggerTimes >= self.RequireTimes
end

function s_CSM_GCL_ConditionBase:RegisterDelegate(LuaObject, Callback, ...)
  self.OnTriggerDelegate:Bind(LuaObject, Callback, ...)
end

function s_CSM_GCL_ConditionBase:Trigger()
  if self.bTriggered then
    return
  end
  self.bTriggered = true
  self.TriggerTimes = self.TriggerTimes + 1
  self.OnTriggerDelegate:ExecuteIfBind(self.GuideItemID)
end

function s_CSM_GCL_ConditionBase:OnChildConstruct(CLGuideSystem, GuideID, ConditionType)
  _SP.Logger.LogError("s_CSM_GCL_System s_CSM_GCL_ConditionBase:OnChildConstruct - ConditionType: %s is not implemented", ConditionType)
end

function s_CSM_GCL_ConditionBase:OnCondition(Args)
  _SP.Logger.LogError("s_CSM_GCL_System s_CSM_GCL_ConditionBase:OnCondition - ConditionType: %s is not implemented", self.ConditionType)
end

function s_CSM_GCL_ConditionBase:OnUnInit()
  _SP.Logger.LogError("s_CSM_GCL_System s_CSM_GCL_ConditionBase:OnUnInit - ConditionType: %s is not implemented", self.ConditionType)
end

return _SP.LuaClass(s_CSM_GCL_ConditionBase)
