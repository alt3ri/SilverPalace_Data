local ge_ScriptBase = {}

function ge_ScriptBase:OnConstruct(guideLauncher, event_type)
  self.guideConditionMgr = guideLauncher
  self.event_type = event_type
  self.isActive = false
  self._event_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:OnInitialize()
end

function ge_ScriptBase:OnInitialize()
  self._event_delegate:RemoveAll()
end

function ge_ScriptBase:GetOtherSubModule(ModuleName)
  return self.guideConditionMgr and self.guideConditionMgr.ParentSubModule and self.guideConditionMgr.ParentSubModule:GetOtherSubModule(ModuleName)
end

function ge_ScriptBase:RegisterEventTriggerDelegate(luaobject, callback, ...)
  return self._event_delegate:Register(luaobject, callback, ...)
end

function ge_ScriptBase:Subscribe(subscription_id, table_cfg)
end

function ge_ScriptBase:UnSubscribe(subscription_id)
end

function ge_ScriptBase:GetSubscriptionGuideID(subscription_id)
  return subscription_id >> 32 & 4294967295
end

function ge_ScriptBase:GetSubscriptionConditionIndex(subscription_id)
  return subscription_id & 3
end

function ge_ScriptBase:GetSubscriptionSequence(subscription_id)
  return subscription_id >> 2 & 1073741823
end

function ge_ScriptBase:GetSubscriptionLogContext(subscription_id)
  return string.format("guide_id[%d] condition_index[%d] sequence[%d] subscription_id[%d]", self:GetSubscriptionGuideID(subscription_id), self:GetSubscriptionConditionIndex(subscription_id), self:GetSubscriptionSequence(subscription_id), subscription_id)
end

function ge_ScriptBase:Log(...)
  _SP.Logger.Log(string.format("[Guide][GE][%s] %s", self.event_type, ...))
end

function ge_ScriptBase:Warning(...)
  _SP.Logger.LogWarn(string.format("[Guide][GE][%s] %s", self.event_type, ...))
end

function ge_ScriptBase:Error(...)
  _SP.Logger.LogError(string.format("[Guide][GE][%s] %s", self.event_type, ...))
end

function ge_ScriptBase:OnActivate()
  self.isActive = true
end

function ge_ScriptBase:OnDeactivate()
  self.isActive = false
end

function ge_ScriptBase:NotifyListeners(subscription_id)
  if not self.isActive then
    _SP.Logger.LogWarn("ge_ScriptBase", string.format("NotifyListeners failed: event_type[%s] subscription_id[%d]", tostring(self.event_type), subscription_id))
    return
  end
  self._event_delegate:Broadcast(self.event_type, subscription_id)
end

function ge_ScriptBase:Cleanup()
  self:OnDeactivate()
  self.guideConditionMgr = nil
  _SP.Logger.Log("ge_ScriptBase", string.format("Cleanup: %s", self.event_type))
end

return ge_ScriptBase
