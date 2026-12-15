local lc_B_LongPressBtn = {}

function lc_B_LongPressBtn:OnConstruct(owner_controller)
  self._owner = owner_controller
  self._timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._timer:Bind(self, self._OnTimer)
  self._long_press_secs = 0.5
  self._long_press_delegate = _SP.DeclarationUtil.LuaDelegate()
end

function lc_B_LongPressBtn:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("lc_B_LongPressBtn:Attach: Parameter widget is nil !")
    return false
  end
  if nil ~= self._widget then
    _SP.Logger.LogWarn("lc_B_LongPressBtn:Attach: Already attached !")
    return false
  end
  self._widget = widget
  if nil ~= self._pressed_delegate_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._pressed_delegate_id)
    self._pressed_delegate_id = nil
  end
  self._pressed_delegate_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.OnPressed, self, self._OnBtnPressed)
  if nil ~= self._released_delegate_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._released_delegate_id)
    self._released_delegate_id = nil
  end
  self._released_delegate_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.OnReleased, self, self._OnBtnReleased)
  return true
end

function lc_B_LongPressBtn:Detach()
  if self._widget == nil then
    return false
  end
  self._timer:Reset()
  self._widget = nil
  if nil ~= self._pressed_delegate_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._pressed_delegate_id)
    self._pressed_delegate_id = nil
  end
  if nil ~= self._released_delegate_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._released_delegate_id)
    self._released_delegate_id = nil
  end
  return true
end

function lc_B_LongPressBtn:OnTick(delta_time)
  if self._widget == nil then
    return
  end
  self._timer:TickEvent(delta_time)
end

function lc_B_LongPressBtn:GetWidget()
  return self._widget
end

function lc_B_LongPressBtn:SetLongPressSecs(secs)
  self._long_press_secs = secs
end

function lc_B_LongPressBtn:BindLongPressCallback(lua_object, callback, ...)
  self._long_press_delegate:Bind(lua_object, callback, ...)
end

function lc_B_LongPressBtn:UnBindLongPressCallback()
  self._long_press_delegate:UnBind()
end

function lc_B_LongPressBtn:_OnBtnPressed(delegate_id)
  self._timer:Start(false, self._long_press_secs)
end

function lc_B_LongPressBtn:_OnBtnReleased(delegate_id)
  self._timer:Reset()
end

function lc_B_LongPressBtn:_OnTimer()
  self._long_press_delegate:ExecuteIfBind()
end

return lc_B_LongPressBtn
