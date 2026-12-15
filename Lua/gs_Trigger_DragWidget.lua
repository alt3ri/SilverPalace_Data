local gs_Trigger_DragWidget = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_DragWidget:Initialize(param, widget_finder)
  self._param = param
  self._widget_finder = widget_finder
  self._receiver = nil
  self._bind_handle = nil
  self:_TryBindReceiver()
end

function gs_Trigger_DragWidget:UnInitialize()
  self:_UnbindReceiver()
  self._param = nil
  self._widget_finder = nil
end

function gs_Trigger_DragWidget:OnCoreTick_Derived(_)
  if self._triggered then
    return
  end
  if self._receiver and UE.UKismetSystemLibrary.IsValid(self._receiver) ~= true then
    self:_UnbindReceiver()
  end
  if not self._bind_handle then
    self:_TryBindReceiver()
  end
end

function gs_Trigger_DragWidget:_TryBindReceiver()
  if not (not self._bind_handle and self._widget_finder) or not self._param then
    return
  end
  local _, ReceiverWidget = self._widget_finder:ResolveDragWidgetParam(self._param)
  if not ReceiverWidget or not ReceiverWidget.OnDragWidgetDragDrop then
    return
  end
  local Handle = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(ReceiverWidget.OnDragWidgetDragDrop, self, self._OnReceiverDrop)
  if not Handle then
    return
  end
  self._receiver = ReceiverWidget
  self._bind_handle = Handle
end

function gs_Trigger_DragWidget:_UnbindReceiver()
  if self._bind_handle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._bind_handle)
  end
  self._bind_handle = nil
  self._receiver = nil
end

function gs_Trigger_DragWidget:_OnReceiverDrop()
  _SP.Logger.LogWithGFrameNumber("[Guide] gs_Trigger_DragWidget:_OnReceiverDrop")
  self:OnTriggered()
end

return gs_Trigger_DragWidget
