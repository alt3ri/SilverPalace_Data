local s_UINT_FNW_Letter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local LetterState = ProtoCommMacroEnum.EnmLetterState

function s_UINT_FNW_Letter:OnConstruct()
  self._LetterList = {}
  self._LetterDataById = {}
  self.bHasOpenedPage = false
  self:_InitLetterData()
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_ALL_RSP.cmd, self, self.FakeResponse_LetterAll)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_READ_RSP.cmd, self, self.FakeResponse_LetterRead)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_REPLY_RSP.cmd, self, self.FakeResponse_LetterReply)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_GET_REWARD_RSP.cmd, self, self.FakeResponse_LetterGetReward)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_MARK_PAGE_OPENED_RSP.cmd, self, self.FakeResponse_LetterMarkPageOpened)
end

function s_UINT_FNW_Letter:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_ALL_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_READ_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_REPLY_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_GET_REWARD_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_LETTER_MARK_PAGE_OPENED_RSP.cmd)
  self._LetterList = nil
  self._LetterDataById = nil
end

function s_UINT_FNW_Letter:FakeResponse_LetterAll(lua_obj, callback)
  _SP.Logger.Log("s_UINT_FNW_Letter:FakeResponse_LetterAll")
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    letter_datas = _SP.DeepCopyTable(self._LetterList, {}),
    has_opened_page = self.bHasOpenedPage
  })
end

function s_UINT_FNW_Letter:FakeResponse_LetterRead(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Letter:FakeResponse_LetterRead")
  local LetterData = self:_FindLetterFromBody(body)
  if nil == LetterData then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if LetterData.state == LetterState.ENM_LETTER_STATE_UNREAD then
    LetterData.state = LetterState.ENM_LETTER_STATE_READ
    LetterData.read_time = self:_GetCurrentTime()
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    letter_id = LetterData.id
  })
end

function s_UINT_FNW_Letter:FakeResponse_LetterReply(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Letter:FakeResponse_LetterReply")
  local LetterData = self:_FindLetterFromBody(body)
  if nil == LetterData or type(body.option_id) ~= "number" or LetterData.state ~= LetterState.ENM_LETTER_STATE_READ then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  LetterData.state = LetterState.ENM_LETTER_STATE_REPLIED
  LetterData.reply_time = self:_GetCurrentTime()
  LetterData.option_id = body.option_id
  LetterData.commit_items = _SP.DeepCopyTable(body.commit_items or {}, {})
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    letter_id = LetterData.id,
    letter_data = _SP.DeepCopyTable(LetterData, {})
  })
end

function s_UINT_FNW_Letter:FakeResponse_LetterGetReward(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Letter:FakeResponse_LetterGetReward")
  local LetterData = self:_FindLetterFromBody(body)
  if nil == LetterData or LetterData.is_rewarded then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  LetterData.is_rewarded = true
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    letter_id = LetterData.id
  })
end

function s_UINT_FNW_Letter:FakeResponse_LetterMarkPageOpened(lua_obj, callback)
  _SP.Logger.Log("s_UINT_FNW_Letter:FakeResponse_LetterMarkPageOpened")
  self.bHasOpenedPage = true
  self.ParentSubModule:Call(lua_obj, callback, {result = 0})
end

function s_UINT_FNW_Letter:_InitLetterData()
  local CurrentTime = self:_GetCurrentTime()
  self:_AddLetter(31150001, LetterState.ENM_LETTER_STATE_UNREAD, CurrentTime - 60)
  self:_AddLetter(31150002, LetterState.ENM_LETTER_STATE_READ, CurrentTime - 120)
  self:_AddLetter(31150003, LetterState.ENM_LETTER_STATE_READ, CurrentTime - 180)
  self:_AddLetter(31150007, LetterState.ENM_LETTER_STATE_READ, CurrentTime - 240)
  self:_AddLetter(31150009, LetterState.ENM_LETTER_STATE_UNREAD, CurrentTime - 300)
  self:_AddLetter(31150013, LetterState.ENM_LETTER_STATE_UNREAD, CurrentTime - 360)
end

function s_UINT_FNW_Letter:_AddLetter(LetterId, State, RecvTime)
  local LetterData = {
    id = LetterId,
    state = State,
    recv_time = RecvTime,
    read_time = State == LetterState.ENM_LETTER_STATE_UNREAD and 0 or RecvTime + 30,
    reply_time = 0,
    option_id = 0,
    commit_items = {},
    is_rewarded = false
  }
  self._LetterList[#self._LetterList + 1] = LetterData
  self._LetterDataById[LetterId] = LetterData
end

function s_UINT_FNW_Letter:_FindLetterFromBody(body)
  if nil == body or type(body.letter_id) ~= "number" then
    return nil
  end
  return self._LetterDataById[body.letter_id]
end

function s_UINT_FNW_Letter:_GetCurrentTime()
  return math.floor(_SP.GameTimeClockSystem:GetCurrentTimeInZone())
end

return s_UINT_FNW_Letter
