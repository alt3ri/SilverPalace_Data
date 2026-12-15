local c_UMG_DungeonTestUI_InputBox = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_DungeonTestUI_InputBox:OnConstruct()
  self._text_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._text_committed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function c_UMG_DungeonTestUI_InputBox:OnInitialize()
  self._on_text_changed_bind_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.EditableText.OnTextChanged, self, self._OnTextChanged)
  self._on_text_committed_bind_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.EditableText.OnTextCommitted, self, self._OnTextCommitted)
end

function c_UMG_DungeonTestUI_InputBox:OnShow()
end

function c_UMG_DungeonTestUI_InputBox:OnHidden()
end

function c_UMG_DungeonTestUI_InputBox:OnUnInitialize()
  if self._on_text_changed_bind_id ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._on_text_changed_bind_id)
    self._on_text_changed_bind_id = nil
  end
  if nil ~= self._on_text_committed_bind_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._on_text_committed_bind_id)
    self._on_text_committed_bind_id = nil
  end
end

function c_UMG_DungeonTestUI_InputBox:_OnTextChanged(delegate_id, text)
  self._text_changed_delegate:Broadcast(self:GetText())
end

function c_UMG_DungeonTestUI_InputBox:_OnTextCommitted(delegate_id, text)
  self._text_committed_delegate:Broadcast(self:GetText())
end

function c_UMG_DungeonTestUI_InputBox:GetText()
  return self.WidgetBP.EditableText:GetText()
end

function c_UMG_DungeonTestUI_InputBox:SetText(text)
  self.WidgetBP.EditableText:SetText(text or "")
end

function c_UMG_DungeonTestUI_InputBox:RegisterTextChangedDelegate(lua_object, callback, ...)
  return self._text_changed_delegate:Register(lua_object, callback, ...)
end

function c_UMG_DungeonTestUI_InputBox:UnRegisterTextChangedDelegate(bind_id)
  self._text_changed_delegate:UnRegister(bind_id)
end

function c_UMG_DungeonTestUI_InputBox:RegisterTextCommittedDelegate(lua_object, callback, ...)
  return self._text_committed_delegate:Register(lua_object, callback, ...)
end

function c_UMG_DungeonTestUI_InputBox:UnRegisterTextCommittedDelegate(bind_id)
  self._text_committed_delegate:UnRegister(bind_id)
end

return c_UMG_DungeonTestUI_InputBox
