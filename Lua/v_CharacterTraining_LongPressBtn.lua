local v_CharacterTraining_LongPressBtn = {}

function v_CharacterTraining_LongPressBtn:OnConstruct(owner_controller)
  self._owner = owner_controller
  self._timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._timer:Bind(self, self._OnTimer)
  self._long_press_secs = 0.5
  self._long_press_delegate = _SP.DeclarationUtil.LuaDelegate()
end

function v_CharacterTraining_LongPressBtn:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTraining_LongPressBtn:Attach: Parameter widget is nil !")
    return false
  end
  if nil ~= self._widget then
    _SP.Logger.LogWarn("v_CharacterTraining_LongPressBtn:Attach: Already attached !")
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

function v_CharacterTraining_LongPressBtn:Detach()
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

function v_CharacterTraining_LongPressBtn:OnTick(delta_time)
  if self._widget == nil then
    return
  end
  self._timer:TickEvent(delta_time)
end

function v_CharacterTraining_LongPressBtn:GetWidget()
  return self._widget
end

function v_CharacterTraining_LongPressBtn:SetLongPressSecs(secs)
  self._long_press_secs = secs
end

function v_CharacterTraining_LongPressBtn:BindLongPressCallback(lua_object, callback, ...)
  self._long_press_delegate:Bind(lua_object, callback, ...)
end

function v_CharacterTraining_LongPressBtn:UnBindLongPressCallback()
  self._long_press_delegate:UnBind()
end

function v_CharacterTraining_LongPressBtn:_OnBtnPressed(delegate_id)
  self._timer:Start(false, self._long_press_secs)
end

function v_CharacterTraining_LongPressBtn:_OnBtnReleased(delegate_id)
  self._timer:Reset()
end

function v_CharacterTraining_LongPressBtn:_OnTimer()
  self._long_press_delegate:ExecuteIfBind()
end

return v_CharacterTraining_LongPressBtn
