local IntelSettlementStepBase = {}

function IntelSettlementStepBase:OnConstruct(root_widget_name)
  self._root_widget_name = root_widget_name or ""
  self:_InstallProxyLookup()
end

function IntelSettlementStepBase:OnStepInitialize(settlement_flow, proxy, index)
  self._settlement_flow = settlement_flow
  self._proxy = proxy
  self._index = index
end

function IntelSettlementStepBase:_InstallProxyLookup()
  local class_meta = getmetatable(self)
  if nil == class_meta or rawget(class_meta, "__intel_settlement_proxy_lookup") then
    return
  end
  local instance_meta = {Super = class_meta, __intel_settlement_proxy_lookup = true}
  
  function instance_meta.__newindex(instance, key, value)
    rawset(instance, key, value)
  end
  
  function instance_meta.__index(instance, key)
    local class = class_meta
    while nil ~= class do
      local value = rawget(class, key)
      if nil ~= value then
        rawset(instance, key, value)
        return value
      end
      class = rawget(class, "Super")
    end
    local proxy = rawget(instance, "_proxy")
    if nil ~= proxy then
      local proxy_value = proxy[key]
      if nil ~= proxy_value and type(proxy_value) ~= "function" then
        return proxy_value
      end
    end
    return function(_, ...)
      return instance:TryProxyCall(key, ...)
    end
  end
  
  setmetatable(self, instance_meta)
end

function IntelSettlementStepBase:GetRootWidgetName()
  return self._root_widget_name
end

function IntelSettlementStepBase:GetIndex()
  return self._index
end

function IntelSettlementStepBase:GetProxy()
  return self._proxy
end

function IntelSettlementStepBase:GetSettlementFlowSystem()
  return self._settlement_flow
end

function IntelSettlementStepBase:GetController()
  return self._controller
end

function IntelSettlementStepBase:SetController(controller)
  self._controller = controller
end

function IntelSettlementStepBase:HasStepFunction(function_name)
  local class = getmetatable(self)
  while nil ~= class do
    if type(rawget(class, function_name)) == "function" then
      return true
    end
    class = rawget(class, "Super")
  end
  return false
end

function IntelSettlementStepBase:TryProxyCall(function_name, ...)
  local proxy = self._proxy
  local proxy_function = nil ~= proxy and proxy[function_name] or nil
  if type(proxy_function) ~= "function" then
    local message = string.format("Settlement Proxy function not found: %s", tostring(function_name))
    if nil ~= self._settlement_flow then
      self._settlement_flow:ReportConfigurationError(message, false)
    else
      _SP.Logger.LogError("[IntelSettlementStepBase:TryProxyCall] %s", message)
    end
    return nil
  end
  return proxy_function(proxy, ...)
end

function IntelSettlementStepBase:OpenWidget()
  return self._settlement_flow ~= nil and self._settlement_flow:OpenStepWidget(self) or false
end

function IntelSettlementStepBase:CloseWidget(next_step)
  return self._settlement_flow ~= nil and self._settlement_flow:CloseStepWidget(self, next_step) or false
end

function IntelSettlementStepBase:_CommitCloseWidget()
  if self._settlement_flow ~= nil then
    self._settlement_flow:CommitStepWidgetDeActive(self)
  end
end

function IntelSettlementStepBase:OnStepActive_Base()
  if self._settlement_flow ~= nil then
    self._settlement_flow:OnStepActive(self)
  end
  self:OnStepActive()
end

function IntelSettlementStepBase:OnStepActiveFinish_Base()
  if self._settlement_flow ~= nil then
    self._settlement_flow:OnStepActiveFinish(self)
  end
  self:OnStepActiveFinish()
end

function IntelSettlementStepBase:OnStepDeActive_Base()
  if self._settlement_flow ~= nil then
    self._settlement_flow:OnStepDeActive(self)
  end
  self:OnStepDeActive()
  self:_CommitCloseWidget()
end

function IntelSettlementStepBase:OnStepDeActiveFinish_Base()
  if self._settlement_flow ~= nil then
    self._settlement_flow:OnStepDeActiveFinish(self)
  end
  self:OnStepDeActiveFinish()
end

function IntelSettlementStepBase:OnStepActive()
end

function IntelSettlementStepBase:OnStepActiveFinish()
end

function IntelSettlementStepBase:OnStepDeActive()
end

function IntelSettlementStepBase:OnStepDeActiveFinish()
end

return IntelSettlementStepBase
