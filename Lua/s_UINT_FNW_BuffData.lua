local s_UINT_FNW_BuffData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_BuffData:OnConstruct()
  self.P_OutsideBuffTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_OutsideBuffTable)
  if self.P_OutsideBuffTable == nil then
    _SP.Logger.LogCfgError("P_OutsideBuffTable", nil, nil, "s_UINT_FNW_BuffData:OnConstruct: P_OutsideBuffTable not found !")
  end
end

function s_UINT_FNW_BuffData:OnInitialize()
  local OutsideBuffModule = self:GetOtherSubModule("OutsideBuff")
  if nil ~= OutsideBuffModule then
    self.BuffDataSystem = OutsideBuffModule:GetSubModuleSystem("MainData")
  end
end

function s_UINT_FNW_BuffData:OnUnInitialize()
end

function s_UINT_FNW_BuffData:_BuildBuffData(buff_id, attach_time, left_time, left_battle)
  return {
    id = buff_id,
    attach_time = attach_time,
    left_time = left_time,
    left_battle = left_battle
  }
end

function s_UINT_FNW_BuffData:AddBuff(buff_id)
  if self.BuffDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_BuffData:AddBuff: System \"MainData\" not found !")
    return
  end
  if nil == self.P_OutsideBuffTable then
    _SP.Logger.LogWarn("s_UINT_FNW_BuffData:AddBuff: P_OutsideBuffTable not found !")
    return
  end
  local buff_cfg = self.P_OutsideBuffTable[buff_id]
  if nil == buff_cfg then
    _SP.Logger.LogWarn("s_UINT_FNW_BuffData:AddBuff: P_OutsideBuffTable row not found by id = %s", tostring(buff_id))
    return
  end
  local OnBuffAddNtf = rawget(self.BuffDataSystem, "OnBuffAddNtf")
  if type(OnBuffAddNtf) ~= "function" then
    _SP.Logger.LogWarn("s_UINT_FNW_BuffData:AddBuff: Function \"OnBuffAddNtf\" not found !")
    return
  end
  self.ParentSubModule:Call(self.BuffDataSystem, OnBuffAddNtf, {
    result = 0,
    data = self:_BuildBuffData(buff_id, os.time(), buff_cfg.DurationTime, buff_cfg.DurationBattle)
  })
end

return s_UINT_FNW_BuffData
