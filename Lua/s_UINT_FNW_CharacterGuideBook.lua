local s_UINT_FNW_CharacterGuideBook = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_CharacterGuideBook:OnConstruct()
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_GUIDE_BOOK_RSP.cmd, self, self.FakeResponse_Data)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CHANGE_GUIDING_CHARACTER_RSP.cmd, self, self.FakeResponse_ChangeGuidingCharacter)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CHANGE_MATERIAL_SWITCH_RSP.cmd, self, self.FakeResponse_ChangeMaterialSwitchState)
end

function s_UINT_FNW_CharacterGuideBook:OnInitialize()
  self._CharacterID = 0
  self._MaterialSwitchState = false
end

function s_UINT_FNW_CharacterGuideBook:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_GUIDE_BOOK_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CHANGE_GUIDING_CHARACTER_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CHANGE_MATERIAL_SWITCH_RSP.cmd)
end

function s_UINT_FNW_CharacterGuideBook:FakeResponse_Data(lua_obj, callback, body)
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    character_id = self._CharacterID,
    material_switch_state = self._MaterialSwitchState
  })
end

function s_UINT_FNW_CharacterGuideBook:FakeResponse_ChangeGuidingCharacter(lua_obj, callback, body)
  if nil == body or type(body.character_id) ~= "number" then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterGuideBook:FakeResponse_ChangeGuidingCharacter invalid body")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  self._CharacterID = body.character_id
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    character_id = self._CharacterID
  })
end

function s_UINT_FNW_CharacterGuideBook:FakeResponse_ChangeMaterialSwitchState(lua_obj, callback, body)
  if nil == body or type(body.material_switch_state) ~= "boolean" then
    _SP.Logger.LogWarn("s_UINT_FNW_CharacterGuideBook:FakeResponse_ChangeMaterialSwitchState invalid body")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  self._MaterialSwitchState = body.material_switch_state
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    material_switch_state = self._MaterialSwitchState
  })
end

return s_UINT_FNW_CharacterGuideBook
