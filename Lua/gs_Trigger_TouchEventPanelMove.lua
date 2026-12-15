local gs_Trigger_TouchEventPanelMove = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_TouchEventPanelMove:Initialize(param, widget_finder)
  self._param = param
  self._widget_finder = widget_finder
  self._widget = nil
  self._bind_handle = nil
  self:_TryBindWidget()
end

function gs_Trigger_TouchEventPanelMove:UnInitialize()
  self:_UnbindWidget()
  self._param = nil
  self._widget_finder = nil
end

function gs_Trigger_TouchEventPanelMove:OnCoreTick_Derived(_)
  if self._triggered then
    return
  end
  if self._widget and UE.UKismetSystemLibrary.IsValid(self._widget) ~= true then
    self:_UnbindWidget()
  end
  if not self._bind_handle then
    self:_TryBindWidget()
  end
end

function gs_Trigger_TouchEventPanelMove:_TryBindWidget()
  if not (not self._bind_handle and self._widget_finder) or not self._param then
    return
  end
  local Widget = self._widget_finder:ResolveWidgetFindParam(self._param)
  if not Widget or not Widget.OnTouchedMove then
    return
  end
  local Handle = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(Widget.OnTouchedMove, self, self._OnTouchedMove)
  if not Handle then
    return
  end
  self._widget = Widget
  self._bind_handle = Handle
end

function gs_Trigger_TouchEventPanelMove:_UnbindWidget()
  if self._bind_handle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._bind_handle)
  end
  self._bind_handle = nil
  self._widget = nil
end

function gs_Trigger_TouchEventPanelMove:_OnTouchedMove()
  _SP.Logger.LogWithGFrameNumber("[Guide] gs_Trigger_TouchEventPanelMove:_OnTouchedMove")
  self:OnTriggered()
end

return gs_Trigger_TouchEventPanelMove
