local s_CSM_PDD_CharacterPreviewData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PDD_CharacterPreviewData:OnConstruct()
  self._character_data_map = {}
end

function s_CSM_PDD_CharacterPreviewData:OnInitialize()
end

function s_CSM_PDD_CharacterPreviewData:OnUnInitialize()
end

function s_CSM_PDD_CharacterPreviewData:_BuildCharacterData(character_id, level)
  local CharacterDataClass = self.ParentSubModule.CharacterDataClass
  local CharacterDataSystem = self:GetSubModuleOtherSystem("CharacterData")
  local character_data, attribute_data_map = CharacterDataSystem:BuildCharacterDataByLevel(character_id, level or CharacterDataClass.MIN_LEVEL, character_id, _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Preview)
  if nil == character_data then
    return nil
  end
  if nil ~= attribute_data_map then
    CharacterDataSystem:FinalizeCharacterAttributeDataMap(character_id, attribute_data_map)
    character_data:SetAttributeDataMap(_SP.SPUtil.MakeDeepConst(attribute_data_map))
  end
  return character_data
end

function s_CSM_PDD_CharacterPreviewData:GetCharacterData(character_id, level)
  if type(character_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_CharacterPreviewData:GetCharacterData: Invalid character_id = %s", tostring(character_id))
    return nil
  end
  local CharacterDataClass = self.ParentSubModule.CharacterDataClass
  local actual_level = type(level) == "number" and level or CharacterDataClass.MIN_LEVEL
  local level_map = self._character_data_map[character_id]
  if nil == level_map then
    level_map = {}
    self._character_data_map[character_id] = level_map
  end
  local character_data = level_map[actual_level]
  if nil == character_data then
    character_data = self:_BuildCharacterData(character_id, actual_level)
    level_map[actual_level] = character_data
  end
  return nil ~= character_data and character_data:Const() or nil
end

function s_CSM_PDD_CharacterPreviewData:GetCharacterAttributes(character_id, level)
  local character_data = self:GetCharacterData(character_id, level)
  if nil == character_data then
    return nil
  end
  return character_data:Const().attribute_data_map
end

function s_CSM_PDD_CharacterPreviewData:GetCharacterShowAttributes(character_id)
  return self.ParentSubModule.OutsideAttribute:GetPreviewCharacterAttributeDisplayDataFullList(character_id)
end

function s_CSM_PDD_CharacterPreviewData:GetCharacterShowAttributesAtLevel(character_id, level)
  if type(level) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PDD_CharacterPreviewData:GetCharacterShowAttributesAtLevel: Invalid level = %s", tostring(level))
    return nil
  end
  local character_data = self:GetCharacterData(character_id, level)
  if nil == character_data then
    return nil
  end
  return self.ParentSubModule.CharacterOutsideAttribute:BuildAttributeDisplayDataFullList(character_data.attribute_data_map, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

return s_CSM_PDD_CharacterPreviewData
