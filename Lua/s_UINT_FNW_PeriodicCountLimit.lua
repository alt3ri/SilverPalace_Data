local s_UINT_FNW_PeriodicCountLimit = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_PeriodicCountLimit:OnConstruct()
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_LIMIT_GROUP_RES.cmd, self, self.FakeResponse_LimitGroupData)
end

function s_UINT_FNW_PeriodicCountLimit:OnInitialize()
end

function s_UINT_FNW_PeriodicCountLimit:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_LIMIT_GROUP_RES.cmd)
end

function s_UINT_FNW_PeriodicCountLimit:FakeResponse_LimitGroupData(lua_obj, callback, body)
  local P_LimitGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_LimitGroupTable)
  if nil == P_LimitGroupTable then
    _SP.Logger.LogCfgError("P_LimitGroupTable", nil, nil, "s_UINT_FNW_PeriodicCountLimit:FakeResponse_LimitGroupData: P_LimitGroupTable not found")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local groups = {}
  for _, row in pairs(P_LimitGroupTable) do
    groups[#groups + 1] = {
      id = row.ID,
      count = 0
    }
  end
  self.ParentSubModule:Call(lua_obj, callback, {result = 0, groups = groups})
end

return s_UINT_FNW_PeriodicCountLimit
