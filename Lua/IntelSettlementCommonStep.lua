local IntelSettlementCommonStep = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SettlementStep/IntelSettlementStepBase")

function IntelSettlementCommonStep:OnConstruct(config, common_frame_widget_name, slot_bindings)
  IntelSettlementCommonStep.Super.OnConstruct(self, common_frame_widget_name)
  self._config = config
  self._slot_bindings = slot_bindings
  self._slot_widget_map = {}
  if nil ~= config and nil ~= slot_bindings then
    for _, binding in ipairs(slot_bindings) do
      local widget_name = config[binding.Field]
      if type(widget_name) == "string" then
        self._slot_widget_map[binding.Slot] = widget_name
      end
    end
  end
end

function IntelSettlementCommonStep:GetConfigID()
  return self._config.ID
end

function IntelSettlementCommonStep:GetConfig()
  return self._config
end

function IntelSettlementCommonStep:GetSlotWidgetMap()
  return self._slot_widget_map
end

function IntelSettlementCommonStep:OpenWidget()
  local flow = self._settlement_flow
  if nil == flow then
    return false
  end
  local controller = flow:ResolveStepWidget(self)
  if nil == controller then
    return false
  end
  if type(controller._BeginStepActive) ~= "function" then
    flow:ReportConfigurationError("Settlement CommonFrame controller does not implement _BeginStepActive", false)
    return false
  end
  local include_root = controller.bIsShow ~= true
  if not controller:_BeginStepActive(self, include_root) then
    return false
  end
  return true
end

function IntelSettlementCommonStep:CloseWidget(next_step)
  local flow = self._settlement_flow
  local controller = self:GetController()
  if nil == flow or nil == controller then
    return IntelSettlementCommonStep.Super.CloseWidget(self, next_step)
  end
  if nil ~= next_step and next_step:GetRootWidgetName() == self:GetRootWidgetName() then
    if type(controller._BeginStepDeActive) ~= "function" then
      flow:ReportConfigurationError("Settlement CommonFrame controller does not implement _BeginStepDeActive", false)
      return false
    end
    controller:_BeginStepDeActive(self, next_step)
    return true
  end
  if "function" ~= type(controller._BeginFinalStepDeActive) then
    flow:ReportConfigurationError("Settlement CommonFrame controller does not implement _BeginFinalStepDeActive", false)
    return false
  end
  controller:_BeginFinalStepDeActive(self)
  return flow:CloseResolvedStepWidget(self)
end

function IntelSettlementCommonStep:_CommitCloseWidget()
  local controller = self:GetController()
  if nil ~= controller and type(controller._CommitStepDeActive) == "function" then
    controller:_CommitStepDeActive()
    return
  end
  IntelSettlementCommonStep.Super._CommitCloseWidget(self)
end

function IntelSettlementCommonStep:_GetProxyCurrencyInfoList()
  if self._proxy ~= nil and type(self._proxy.GetSettlementCurrencyInfoList) == "function" then
    return self._proxy:GetSettlementCurrencyInfoList(self)
  end
  return nil
end

function IntelSettlementCommonStep:GetCurrencyInfoList()
  return self:_GetProxyCurrencyInfoList() or {}
end

function IntelSettlementCommonStep:IsButtonVisible(button_name)
  if self._proxy ~= nil and type(self._proxy.GetSettlementButtonVisible) == "function" then
    local override_value = self._proxy:GetSettlementButtonVisible(self, button_name)
    if nil ~= override_value then
      return true == override_value
    end
  end
  if "Dark_1" == button_name then
    return true
  end
  if "Dark_2" == button_name then
    return self._proxy ~= nil and "function" == type(self._proxy.Replay)
  end
  return false
end

function IntelSettlementCommonStep:GetButtonText(button_name)
  if self._proxy ~= nil and type(self._proxy.GetSettlementButtonText) == "function" then
    local override_value = self._proxy:GetSettlementButtonText(self, button_name)
    if nil ~= override_value then
      return override_value
    end
  end
  local flow = self._settlement_flow
  if nil == flow then
    return nil
  end
  if "Dark_1" == button_name then
    return flow:GetLocID(flow:HasNextStep() and "BtnLeft_Skip" or "BtnRight_Exit")
  end
  if "Dark_2" == button_name and self:IsButtonVisible(button_name) then
    return flow:GetLocID("BtnLeft_Restart")
  end
  if "Light_1" == button_name and self:IsButtonVisible(button_name) then
    return flow:GetLocID("BtnRight_Claim")
  end
  return nil
end

function IntelSettlementCommonStep:OnButtonClicked(button_name)
  if self._settlement_flow == nil or self._settlement_flow:IsTransitioning() then
    return false
  end
  if nil ~= self._proxy and type(self._proxy.OnSettlementButtonClicked) == "function" and self._proxy:OnSettlementButtonClicked(self, button_name) then
    return true
  end
  if "Dark_1" == button_name or "Close" == button_name then
    return self._settlement_flow:GotoNextStep()
  end
  if "Dark_2" == button_name and self:IsButtonVisible(button_name) then
    self:TryProxyCall("Replay")
    return self._settlement_flow:ExitSettlementFlow()
  end
  return false
end

return IntelSettlementCommonStep
