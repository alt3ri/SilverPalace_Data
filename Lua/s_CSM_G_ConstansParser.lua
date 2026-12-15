local s_CSM_G_ConstansParser = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_G_ConstansParser:OnConstruct()
  self._guide_constants_cache = {}
end

function s_CSM_G_ConstansParser:OnInitialize()
end

function s_CSM_G_ConstansParser:OnUnInitialize()
  self._guide_constants_cache = nil
end

function s_CSM_G_ConstansParser:_GetGuideConstantRow(constant_id)
  if type(constant_id) ~= "number" then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GuideConstantsConfig, constant_id)
end

function s_CSM_G_ConstansParser:_ParseGuideConstantValue(constant_row)
  if not constant_row then
    return nil
  end
  local constant_type = constant_row.ConstantsType
  if type(constant_type) == "string" then
    constant_type = _SP.DataManager.DataEnumTypeConfig.EguideConstantsType[constant_type]
  end
  local param = constant_row.Param
  if nil == param then
    return nil
  end
  if constant_type == _SP.DataManager.DataEnumTypeConfig.EguideConstantsType.Int then
    return tonumber(param)
  end
  return nil
end

function s_CSM_G_ConstansParser:GetGuideConstant(constant_id)
  if type(constant_id) ~= "number" or self._guide_constants_cache == nil then
    return nil
  end
  if self._guide_constants_cache[constant_id] ~= nil then
    return self._guide_constants_cache[constant_id]
  end
  local constant_row = self:_GetGuideConstantRow(constant_id)
  if not constant_row then
    return nil
  end
  local value = self:_ParseGuideConstantValue(constant_row)
  self._guide_constants_cache[constant_id] = value
  return value
end

return s_CSM_G_ConstansParser
