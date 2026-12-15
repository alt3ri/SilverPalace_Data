local s_CSM_PDD_CharacterOutsideAttribute = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PDD_CharacterOutsideAttribute:OnConstruct()
  self._character_data_source = _SP.DataManager.DataEnumTypeConfig.CharacterDataSource
  self._outside_attribute_module = self:GetOtherSubModule("OutsideAttribute")
  if self._outside_attribute_module == nil then
    _SP.Logger.LogERror("s_CSM_PDD_CharacterOutsideAttribute:OnConstruct: OutsideAttribute module not found !")
    return
  end
  self._server_attribute_system = self._outside_attribute_module:GetSubModuleSystem("CharacterOutsideAttribute")
  self._preview_attribute_system = self._outside_attribute_module:GetSubModuleSystem("PreviewCharacterOutsideAttribute")
  self._temp_attribute_system = self._outside_attribute_module:GetSubModuleSystem("TempCharacterOutsideAttribute")
  self._auto_fight_attribute_system = self._outside_attribute_module:GetSubModuleSystem("AutoFightCharacterOutsideAttribute")
end

function s_CSM_PDD_CharacterOutsideAttribute:OnInitialize()
end

function s_CSM_PDD_CharacterOutsideAttribute:OnUnInitialize()
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeSourceEnum(name)
  return self._outside_attribute_module:GetAttributeSourceEnum(name)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeSourceName(attr_source)
  return self._outside_attribute_module:GetAttributeSourceName(attr_source)
end

function s_CSM_PDD_CharacterOutsideAttribute:IsSourceValid(attr_source)
  return self._outside_attribute_module:IsSourceValid(attr_source)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeEnum(name)
  return self._outside_attribute_module:GetAttributeEnum(name)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeName(attr_enum)
  return self._outside_attribute_module:GetAttributeName(attr_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeAllConfigNames(attr_enum)
  local attr_add_enum = self._outside_attribute_module:GetAttributeAddEnum(attr_enum)
  local attr_multi_enum = self._outside_attribute_module:GetAttributeMultiEnum(attr_enum)
  return self._outside_attribute_module:GetAttributeName(attr_enum), nil ~= attr_add_enum and self._outside_attribute_module:GetAttributeName(attr_add_enum) or nil, nil ~= attr_multi_enum and self._outside_attribute_module:GetAttributeName(attr_multi_enum) or nil
end

function s_CSM_PDD_CharacterOutsideAttribute:IsValidAttributeEnum(attr_enum)
  return self._outside_attribute_module:IsValidAttributeEnum(attr_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:IsAttributeBaseEnum(attr_enum)
  return self._outside_attribute_module:IsAttributeBaseEnum(attr_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeBaseEnum(any_attr_enum)
  return self._outside_attribute_module:GetAttributeBaseEnum(any_attr_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:IsAttributeAddEnum(attr_add_enum)
  return self._outside_attribute_module:IsAttributeAddEnum(attr_add_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeAddEnum(attr_enum)
  return self._outside_attribute_module:GetAttributeAddEnum(attr_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeBaseEnumByAddEnum(attr_add_enum)
  return self._outside_attribute_module:GetAttributeBaseEnumByAddEnum(attr_add_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:IsAttributeMultiEnum(attr_multi_enum)
  return self._outside_attribute_module:IsAttributeMultiEnum(attr_multi_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeMultiEnum(attr_enum)
  return self._outside_attribute_module:GetAttributeMultiEnum(attr_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeBaseEnumByMultiEnum(attr_multi_enum)
  return self._outside_attribute_module:GetAttributeBaseEnumByMultiEnum(attr_multi_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeMinValue(attr_enum)
  return self._outside_attribute_module:GetAttributeMinValue(attr_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeMaxValue(attr_enum)
  return self._outside_attribute_module:GetAttributeMaxValue(attr_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:IsPercentageAttribute(any_attr_enum)
  return self._outside_attribute_module:IsPercentageAttribute(any_attr_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetOutsideAttributeTable()
  return self._outside_attribute_module:GetOutsideAttributeTable()
end

function s_CSM_PDD_CharacterOutsideAttribute:GetOutsideAttributeConfig(attr_enum)
  return self._outside_attribute_module:GetOutsideAttributeConfig(attr_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetFixedAttributeTable()
  return self._outside_attribute_module:GetFixedAttributeTable()
end

function s_CSM_PDD_CharacterOutsideAttribute:GetFixedAttributeConfig(fixed_attribute_id)
  return self._outside_attribute_module:GetFixedAttributeConfig(fixed_attribute_id)
end

function s_CSM_PDD_CharacterOutsideAttribute:FillFixedAttributeToMap(fixed_attribute_id, attribute_data_map)
  self._outside_attribute_module:FillFixedAttributeToMap(fixed_attribute_id, attribute_data_map)
end

function s_CSM_PDD_CharacterOutsideAttribute:MergeAttributeDataMap(target_attribute_map, source_attribute_map, attr_source)
  self._outside_attribute_module:MergeAttributeDataMap(target_attribute_map, source_attribute_map, attr_source)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeDisplayTable()
  return self._outside_attribute_module:GetAttributeDisplayTable()
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeDisplayConfig(attr_enum)
  return self._outside_attribute_module:GetAttributeDisplayConfig(attr_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeDisplayConfigByName(attr_name)
  return self._outside_attribute_module:GetAttributeDisplayConfigByName(attr_name)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeShowName(attr_enum)
  return self._outside_attribute_module:GetAttributeShowName(attr_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeShowNameByName(attr_name)
  return self._outside_attribute_module:GetAttributeShowNameByName(attr_name)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeIconPath(attr_enum)
  return self._outside_attribute_module:GetAttributeIconPath(attr_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeIconPathByName(attr_name)
  return self._outside_attribute_module:GetAttributeIconPathByName(attr_name)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeDisplayEntryTable()
  return self._outside_attribute_module:GetAttributeDisplayEntryTable()
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeDisplayEntryConfig(display_entry)
  return self._outside_attribute_module:GetAttributeDisplayEntryConfig(display_entry)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeDisplayEntryDetailsTable(display_entry)
  return self._outside_attribute_module:GetAttributeDisplayEntryDetailsTable(display_entry)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeDisplayEntryDetailsConfig(display_entry, attr_name)
  return self._outside_attribute_module:GetAttributeDisplayEntryDetailsConfig(display_entry, attr_name)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetAttributeDisplayGroupTable()
  return self._outside_attribute_module:GetAttributeDisplayGroupTable()
end

function s_CSM_PDD_CharacterOutsideAttribute:GetOutsideAttributeGroupConfig(group_id)
  return self._outside_attribute_module:GetOutsideAttributeGroupConfig(group_id)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetOutsideAttributeContainerClass()
  return self._outside_attribute_module:GetOutsideAttributeContainerClass()
end

function s_CSM_PDD_CharacterOutsideAttribute:GetOutsideAttributeDataClass()
  return self._outside_attribute_module:GetOutsideAttributeDataClass()
end

function s_CSM_PDD_CharacterOutsideAttribute:GetOutsideAttributeBriefDataClass()
  return self._outside_attribute_module:GetOutsideAttributeBriefDataClass()
end

function s_CSM_PDD_CharacterOutsideAttribute:GetOutsideAttributeDisplayDataClass()
  return self._outside_attribute_module:GetOutsideAttributeDisplayDataClass()
end

function s_CSM_PDD_CharacterOutsideAttribute:GetOutsideAttributeDisplayGroupClass()
  return self._outside_attribute_module:GetOutsideAttributeDisplayGroupClass()
end

function s_CSM_PDD_CharacterOutsideAttribute:BuildAttributeData(attr_enum)
  return self._outside_attribute_module.Utility:BuildAttributeData(attr_enum)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetCharacterOutsideAttributeDataMap(inst_id, data_source)
  local explicit_data_source = nil ~= data_source
  if nil == data_source then
    data_source = self.ParentSubModule:GuessCharacterDataSource(inst_id)
    if nil == data_source then
      return nil
    end
  end
  if data_source == self._character_data_source.Server then
    if explicit_data_source then
      return self._server_attribute_system:GetFormalAttributeDataMap(inst_id, true)
    end
    return self._outside_attribute_module:GetCharacterAttributeDataMap(inst_id)
  elseif data_source == self._character_data_source.Override then
    return self._server_attribute_system:GetAttributeDataMap(inst_id)
  elseif data_source == self._character_data_source.Preview then
    return self._outside_attribute_module:GetPreviewCharacterAttributeDataMap(inst_id)
  elseif data_source == self._character_data_source.Trial then
    return self._outside_attribute_module:GetTempCharacterAttributeDataMap(inst_id)
  elseif data_source == self._character_data_source.AutoFight then
    return self._outside_attribute_module:GetAutoFightCharacterAttributeDataMap(inst_id)
  else
    _SP.Logger.LogWarn("s_CSM_PDD_CharacterOutsideAttribute:GetCharacterOutsideAttributeDataMap: Unsupported character data source = %s !", tostring(data_source))
  end
  return nil
end

function s_CSM_PDD_CharacterOutsideAttribute:GetCharacterOutsideAttributeValueMap(inst_id, data_source)
  local attribute_data_map = self:GetCharacterOutsideAttributeDataMap(inst_id, data_source)
  if nil == attribute_data_map then
    return nil
  end
  local attribute_value_map = {}
  for attr_enum, attribute_data in pairs(attribute_data_map) do
    attribute_value_map[attr_enum] = attribute_data:GetValue()
  end
  return attribute_value_map
end

function s_CSM_PDD_CharacterOutsideAttribute:GetCharacterOutsideAttributeData(inst_id, attr_enum, data_source)
  local attribute_data_map = self:GetCharacterOutsideAttributeDataMap(inst_id, data_source)
  return nil ~= attribute_data_map and attribute_data_map[attr_enum] or nil
end

function s_CSM_PDD_CharacterOutsideAttribute:GetCharacterOutsideAttributeValue(inst_id, attr_enum, data_source)
  local attribute_data = self:GetCharacterOutsideAttributeData(inst_id, attr_enum, data_source)
  return nil ~= attribute_data and attribute_data:GetValue() or 0
end

function s_CSM_PDD_CharacterOutsideAttribute:GetCharacterAttributes(inst_id_list, data_source)
  local character_attribute_map = {}
  for _, inst_id in ipairs(inst_id_list) do
    if 0 ~= inst_id then
      character_attribute_map[inst_id] = self:GetCharacterOutsideAttributeDataMap(inst_id, data_source) or {}
    end
  end
  return character_attribute_map
end

function s_CSM_PDD_CharacterOutsideAttribute:RegisterCharacterAttributeChangedDelegate(lua_object, callback, ...)
  return self._outside_attribute_module:RegisterCharacterAttributeChangedDelegate(lua_object, callback, ...)
end

function s_CSM_PDD_CharacterOutsideAttribute:UnRegisterCharacterAttributeChangedDelegate(bind_id)
  self._outside_attribute_module:UnRegisterCharacterAttributeChangedDelegate(bind_id)
end

function s_CSM_PDD_CharacterOutsideAttribute:GetCharacterShowAttributes(inst_id, data_source)
  if nil == data_source then
    data_source = self.ParentSubModule:GuessCharacterDataSource(inst_id)
    if nil == data_source then
      return nil
    end
  end
  if data_source == self._character_data_source.Server then
    return self.ParentSubModule.CharacterDataSystem:GetCharacterShowAttributes(inst_id)
  elseif data_source == self._character_data_source.Preview then
    return self.ParentSubModule.CharacterPreviewDataSystem:GetCharacterShowAttributes(inst_id)
  elseif data_source == self._character_data_source.Trial then
    return self.ParentSubModule.CharacterTempDataSystem:GetCharacterShowAttributes(inst_id)
  elseif data_source == self._character_data_source.AutoFight then
    return nil
  else
    _SP.Logger.LogWarn("s_CSM_PDD_CharacterOutsideAttribute:GetCharacterShowAttributes: Unsupported character data source = %s !", tostring(data_source))
  end
  return nil
end

function s_CSM_PDD_CharacterOutsideAttribute:BuildAttributeDisplayDataFullList(attribute_data_map, display_entry, no_sort)
  return self._outside_attribute_module.Utility:BuildAttributeDisplayDataFullList(attribute_data_map, display_entry, no_sort)
end

function s_CSM_PDD_CharacterOutsideAttribute:SetAttributeDataMap(inst_id, attr_source, attr_enum_to_data_map)
  local data_source = self.ParentSubModule:GuessCharacterDataSource(inst_id)
  if data_source == self._character_data_source.Server then
    self._server_attribute_system:SetLocalAttributeDataMap(inst_id, attr_source, attr_enum_to_data_map)
  elseif data_source == self._character_data_source.Trial then
    self._temp_attribute_system:SetLocalAttributeDataMap(inst_id, attr_source, attr_enum_to_data_map)
  elseif data_source == self._character_data_source.AutoFight then
    self._auto_fight_attribute_system:SetLocalAttributeDataMap(inst_id, attr_source, attr_enum_to_data_map)
  end
end

function s_CSM_PDD_CharacterOutsideAttribute:SetAttributeValueMap(inst_id, attr_source, attr_enum_to_value_map)
  local data_source = self.ParentSubModule:GuessCharacterDataSource(inst_id)
  if data_source == self._character_data_source.Server then
    self._server_attribute_system:SetLocalAttributeValueMap(inst_id, attr_source, attr_enum_to_value_map)
  elseif data_source == self._character_data_source.Trial then
    self._temp_attribute_system:SetLocalAttributeValueMap(inst_id, attr_source, attr_enum_to_value_map)
  elseif data_source == self._character_data_source.AutoFight then
    self._auto_fight_attribute_system:SetLocalAttributeValueMap(inst_id, attr_source, attr_enum_to_value_map)
  end
end

return s_CSM_PDD_CharacterOutsideAttribute
