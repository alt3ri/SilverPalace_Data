local s_UINT_FNW_BalatroEntrance = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_BalatroEntrance:OnConstruct()
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_QUERY_RSP.cmd, self, self.FakeResponse_Query)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_START_RSP.cmd, self, self.FakeResponse_Start)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_END_RSP.cmd, self, self.FakeResponse_End)
end

function s_UINT_FNW_BalatroEntrance:OnInitialize()
  self._passLevels = {1}
  self._bRunSettled = false
  self._curLevelId = 0
end

function s_UINT_FNW_BalatroEntrance:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_QUERY_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_START_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_END_RSP.cmd)
end

function s_UINT_FNW_BalatroEntrance:FakeResponse_Query(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_BalatroEntrance:FakeResponse_Query")
  local has_run = self._curLevelId > 0 and not self._bRunSettled
  local msg = {
    result = 0,
    has_run = has_run,
    run_info = has_run and self:_BuildMinimalRunInfo() or nil,
    pass_levels = self._passLevels
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_BalatroEntrance:FakeResponse_Start(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_BalatroEntrance:FakeResponse_Start")
  local level_id = body and body.level_id or 0
  if level_id <= 0 then
    _SP.Logger.LogWarn("s_UINT_FNW_BalatroEntrance:FakeResponse_Start invalid level_id")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  self._curLevelId = level_id
  self._bRunSettled = false
  local msg = {
    result = 0,
    run_info = self:_BuildMinimalRunInfo()
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_BalatroEntrance:FakeResponse_End(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_BalatroEntrance:FakeResponse_End")
  if self._curLevelId and self._curLevelId > 0 then
    local already = false
    for _, id in ipairs(self._passLevels) do
      if id == self._curLevelId then
        already = true
        break
      end
    end
    if not already then
      table.insert(self._passLevels, self._curLevelId)
    end
  end
  self._bRunSettled = true
  local msg = {
    result = 0,
    first_pass_rewards = {},
    repeated_rewards = {}
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_BalatroEntrance:_BuildMinimalRunInfo()
  local EnmBalatroRunStatus_PLAYING = 1
  return {
    run_status = EnmBalatroRunStatus_PLAYING,
    seed = 0,
    level_id = self._curLevelId,
    round_index = 1,
    blind_status = 1,
    gold = 0,
    inventory = {},
    client_snapshot = "",
    shop_items = {}
  }
end

return s_UINT_FNW_BalatroEntrance
