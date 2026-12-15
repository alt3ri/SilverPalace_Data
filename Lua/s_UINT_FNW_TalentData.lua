local s_UINT_FNW_TalentData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_TalentData:OnConstruct()
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_TALENT_LEVEL_UP.cmd, self, self.FakeResponse_Talent_LevelUp)
end

function s_UINT_FNW_TalentData:OnInitialize()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    self.TalentDataSystem = PlayerDetailDataModule:GetSubModuleSystem("TalentData")
  end
end

function s_UINT_FNW_TalentData:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_TALENT_LEVEL_UP.cmd)
end

function s_UINT_FNW_TalentData:FakeResponse_Talent_LevelUp(lua_obj, callback, body)
  if self.TalentDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_TalentData:FakeResponse_Talent_LevelUp: System \"TalentData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if self.TalentDataSystem:IsNodeMaxLevel(body.inst_id, body.node_id) then
    _SP.Logger.LogWarn("s_UINT_FNW_TalentData:FakeResponse_Talent_LevelUp: Character(%s)'s node(%s) is max level", tostring(body.inst_id), tostring(body.node_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    inst_id = body.inst_id,
    node_info = {
      node_id = body.node_id,
      level = self.TalentDataSystem:GetNodeLevel(body.inst_id, body.node_id) + 1,
      extra_level = 0
    }
  })
end

return s_UINT_FNW_TalentData
