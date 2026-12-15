local SM_Common_OutsideAttribute = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_OutsideAttribute.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_OutsideAttribute/SMC_Common_OutsideAttribute"):New()
SM_Common_OutsideAttribute.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_OutsideAttribute/SL_Common_OutsideAttribute"):New()

function SM_Common_OutsideAttribute:OnConstruct(MainModuleConfig)
  self.Utility = self:GetSubModuleSystem("Utility")
end

function SM_Common_OutsideAttribute:OnInitialize(MainModuleConfig)
end

function SM_Common_OutsideAttribute:OnUnInitialize()
end

function SM_Common_OutsideAttribute:GetAttributeSourceEnum(name)
  return self.Utility:GetSourceEnum(name)
end

function SM_Common_OutsideAttribute:GetAttributeSourceName(attr_source)
  return self.Utility:GetSourceName(attr_source)
end

function SM_Common_OutsideAttribute:IsSourceValid(attr_source)
  return self.Utility:IsSourceValid(attr_source)
end

function SM_Common_OutsideAttribute:GetAttributeEnum(name)
  return self.Utility:GetAttrEnum(name)
end

function SM_Common_OutsideAttribute:GetAttributeName(any_attr_enum)
  return self.Utility:GetAttrName(any_attr_enum)
end

function SM_Common_OutsideAttribute:IsValidAttributeEnum(any_attr_enum)
  return self.Utility:IsAttrValid(any_attr_enum)
end

function SM_Common_OutsideAttribute:IsAttributeBaseEnum(attr_enum)
  return self.Utility:IsAttrBaseEnum(attr_enum)
end

function SM_Common_OutsideAttribute:GetAttributeBaseEnum(any_attr_enum)
  return self.Utility:GetAttrBaseEnum(any_attr_enum)
end

function SM_Common_OutsideAttribute:IsAttributeAddEnum(attr_add_enum)
  return self.Utility:IsAttrAddEnum(attr_add_enum)
end

function SM_Common_OutsideAttribute:GetAttributeAddEnum(attr_enum)
  return self.Utility:GetAttrAddEnum(attr_enum)
end

function SM_Common_OutsideAttribute:GetAttributeBaseEnumByAddEnum(attr_add_enum)
  return self.Utility:GetAttrBaseEnumByAddEnum(attr_add_enum)
end

function SM_Common_OutsideAttribute:IsAttributeMultiEnum(attr_multi_enum)
  return self.Utility:IsAttrMultiEnum(attr_multi_enum)
end

function SM_Common_OutsideAttribute:GetAttributeMultiEnum(attr_enum)
  return self.Utility:GetAttrMultiEnum(attr_enum)
end

function SM_Common_OutsideAttribute:GetAttributeBaseEnumByMultiEnum(attr_multi_enum)
  return self.Utility:GetAttrBaseEnumByMultiEnum(attr_multi_enum)
end

function SM_Common_OutsideAttribute:GetAttributeMinValue(attr_enum)
  return self.Utility:GetAttrMinValue(attr_enum)
end

function SM_Common_OutsideAttribute:GetAttributeMaxValue(attr_enum)
  return self.Utility:GetAttrMaxValue(attr_enum)
end

function SM_Common_OutsideAttribute:GetOutsideAttributeTable()
  return self.Utility:GetOutsideAttributeTable()
end

function SM_Common_OutsideAttribute:GetOutsideAttributeConfig(attr_enum)
  return self.Utility:GetOutsideAttributeConfig(attr_enum)
end

function SM_Common_OutsideAttribute:GetFixedAttributeTable()
  return self.Utility:GetFixedAttributeTable()
end

function SM_Common_OutsideAttribute:GetFixedAttributeConfig(fixed_attribute_id)
  return self.Utility:GetFixedAttributeConfig(fixed_attribute_id)
end

function SM_Common_OutsideAttribute:FillFixedAttributeToMap(fixed_attribute_id, attribute_data_map)
  self.Utility:FillFixedAttributeToMap(fixed_attribute_id, attribute_data_map)
end

function SM_Common_OutsideAttribute:MergeAttributeDataMap(target_attribute_map, source_attribute_map, attr_source)
  self.Utility:MergeAttributeDataMap(target_attribute_map, source_attribute_map, attr_source)
end

function SM_Common_OutsideAttribute:IsPercentageAttribute(any_attr_enum)
  return self.Utility:IsPercentageAttribute(any_attr_enum)
end

function SM_Common_OutsideAttribute:IsCurrentValueAttribute(attr_enum)
  return not not self.SubModuleConfig.CurrentValueAttributeMap[attr_enum]
end

function SM_Common_OutsideAttribute:GetAttributeValueString(any_attr_enum, value)
  return self.Utility:GetOutsideAttributeValueString(any_attr_enum, value)
end

function SM_Common_OutsideAttribute:GetAttributeValueFromConfigByName(attr_name, config_value)
  return self.Utility:GetAttributeValueFromConfigByName(attr_name, config_value)
end

function SM_Common_OutsideAttribute:GetAttributeConfigValueStringByName(attr_name, config_value)
  return self.Utility:GetAttributeConfigValueStringByName(attr_name, config_value)
end

function SM_Common_OutsideAttribute:GetAttributeDisplayTable()
  return self.Utility:GetAttributeDisplayTable()
end

function SM_Common_OutsideAttribute:GetAttributeDisplayConfig(any_attr_enum)
  return self.Utility:GetAttributeDisplayConfig(any_attr_enum)
end

function SM_Common_OutsideAttribute:GetAttributeDisplayConfigByName(attr_name)
  return self.Utility:GetAttributeDisplayConfigByName(attr_name)
end

function SM_Common_OutsideAttribute:GetAttributeShowName(any_attr_enum)
  return self.Utility:GetAttributeShowName(any_attr_enum)
end

function SM_Common_OutsideAttribute:GetAttributeShowNameByName(attr_name)
  return self.Utility:GetAttributeShowNameByName(attr_name)
end

function SM_Common_OutsideAttribute:GetAttributeIconPath(any_attr_enum)
  return self.Utility:GetAttributeIconPath(any_attr_enum)
end

function SM_Common_OutsideAttribute:GetAttributeIconPathByName(attr_name)
  return self.Utility:GetAttributeIconPathByName(attr_name)
end

function SM_Common_OutsideAttribute:GetAttributeDisplayEntryTable()
  return self.Utility:GetAttributeDisplayEntryTable()
end

function SM_Common_OutsideAttribute:GetAttributeDisplayEntryConfig(display_entry)
  return self.Utility:GetAttributeDisplayEntryConfig(display_entry)
end

function SM_Common_OutsideAttribute:GetAttributeDisplayEntryDetailsTable(display_entry, try)
  return self.Utility:GetAttributeDisplayEntryDetailsTable(display_entry, try)
end

function SM_Common_OutsideAttribute:GetAttributeDisplayEntryDetailsConfig(display_entry, attr_name, try)
  return self.Utility:GetAttributeDisplayEntryDetailsConfig(display_entry, attr_name, try)
end

function SM_Common_OutsideAttribute:GetAttributeDisplayGroupTable()
  return self.Utility:GetAttributeDisplayGroupTable()
end

function SM_Common_OutsideAttribute:GetOutsideAttributeGroupConfig(group_id)
  return self.Utility:GetOutsideAttributeGroupConfig(group_id)
end

function SM_Common_OutsideAttribute:GetOutsideAttributeContainerClass()
  return self.Utility:GetOutsideAttributeContainerClass()
end

function SM_Common_OutsideAttribute:GetOutsideAttributeDataClass()
  return self.Utility:GetOutsideAttributeDataClass()
end

function SM_Common_OutsideAttribute:GetOutsideAttributeBriefDataClass()
  return self.Utility:GetOutsideAttributeBriefDataClass()
end

function SM_Common_OutsideAttribute:GetOutsideAttributeDisplayDataClass()
  return self.Utility:GetOutsideAttributeDisplayDataClass()
end

function SM_Common_OutsideAttribute:GetOutsideAttributeDisplaySourceDataClass()
  return self.Utility:GetOutsideAttributeDisplaySourceDataClass()
end

function SM_Common_OutsideAttribute:GetOutsideAttributeDisplayGroupClass()
  return self.Utility:GetOutsideAttributeDisplayGroupClass()
end

function SM_Common_OutsideAttribute:Request_QueryDetails(inst_id, display_entry, lua_object, callback)
  local character_outside_attribute_system = self:GetSubModuleSystem("CharacterOutsideAttribute")
  return nil ~= character_outside_attribute_system and character_outside_attribute_system:Request_QueryDetails(inst_id, display_entry, lua_object, callback) or false
end

function SM_Common_OutsideAttribute:CancelRequest_QueryDetails(lua_object, callback)
  local character_outside_attribute_system = self:GetSubModuleSystem("CharacterOutsideAttribute")
  return nil ~= character_outside_attribute_system and character_outside_attribute_system:CancelRequest_QueryDetails(lua_object, callback) or false
end

function SM_Common_OutsideAttribute:GetCharacterAttributeDataMap(id)
  return self.Utility:GetAttributeDataMap("CharacterOutsideAttribute", id)
end

function SM_Common_OutsideAttribute:GetCharacterAttributeValueMap(id)
  return self.Utility:GetAttributeValueMap("CharacterOutsideAttribute", id)
end

function SM_Common_OutsideAttribute:GetCharacterAttributeData(id, attr_enum)
  return self.Utility:GetAttributeData("CharacterOutsideAttribute", id, attr_enum)
end

function SM_Common_OutsideAttribute:GetCharacterAttributeValue(id, attr_enum)
  return self.Utility:GetAttributeValue("CharacterOutsideAttribute", id, attr_enum)
end

function SM_Common_OutsideAttribute:GetCharacterAttributeDisplayDataMap(id)
  return self.Utility:GetAttributeDisplayDataMap("CharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetCharacterAttributeDisplayDataList(id)
  return self.Utility:GetAttributeDisplayDataList("CharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetCharacterAttributeDisplayDataFullList(id)
  return self.Utility:GetAttributeDisplayDataFullList("CharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetCharacterAttributeDisplayData(id, attr_enum)
  return self.Utility:GetAttributeDisplayData("CharacterOutsideAttribute", id, attr_enum, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetCharacterAttributeDisplayGroupMap(id)
  return self.Utility:GetAttributeDisplayGroupMap("CharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetCharacterAttributeDisplayGroupList(id)
  return self.Utility:GetAttributeDisplayGroupList("CharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetCharacterAttributeDisplayGroupFullList(id)
  return self.Utility:GetAttributeDisplayGroupFullList("CharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:RegisterCharacterAttributeChangedDelegate(lua_object, callback, ...)
  return self.Utility:RegisterAttributeChangedDelegate("CharacterOutsideAttribute", lua_object, callback, ...)
end

function SM_Common_OutsideAttribute:UnRegisterCharacterAttributeChangedDelegate(bind_id)
  self.Utility:UnRegisterAttributeChangedDelegate("CharacterOutsideAttribute", bind_id)
end

function SM_Common_OutsideAttribute:GetPreviewCharacterAttributeDataMap(id)
  return self.Utility:GetAttributeDataMap("PreviewCharacterOutsideAttribute", id)
end

function SM_Common_OutsideAttribute:GetPreviewCharacterAttributeValueMap(id)
  return self.Utility:GetAttributeValueMap("PreviewCharacterOutsideAttribute", id)
end

function SM_Common_OutsideAttribute:GetPreviewCharacterAttributeData(id, attr_enum)
  return self.Utility:GetAttributeData("PreviewCharacterOutsideAttribute", id, attr_enum)
end

function SM_Common_OutsideAttribute:GetPreviewCharacterAttributeValue(id, attr_enum)
  return self.Utility:GetAttributeValue("PreviewCharacterOutsideAttribute", id, attr_enum)
end

function SM_Common_OutsideAttribute:GetPreviewCharacterAttributeDisplayDataMap(id)
  return self.Utility:GetAttributeDisplayDataMap("PreviewCharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetPreviewCharacterAttributeDisplayDataList(id)
  return self.Utility:GetAttributeDisplayDataList("PreviewCharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetPreviewCharacterAttributeDisplayDataFullList(id)
  return self.Utility:GetAttributeDisplayDataFullList("PreviewCharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetPreviewCharacterAttributeDisplayData(id, attr_enum)
  return self.Utility:GetAttributeDisplayData("PreviewCharacterOutsideAttribute", id, attr_enum, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetPreviewCharacterAttributeDisplayGroupMap(id)
  return self.Utility:GetAttributeDisplayGroupMap("PreviewCharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetPreviewCharacterAttributeDisplayGroupList(id)
  return self.Utility:GetAttributeDisplayGroupList("PreviewCharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetPreviewCharacterAttributeDisplayGroupFullList(id)
  return self.Utility:GetAttributeDisplayGroupFullList("PreviewCharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetTempCharacterAttributeDataMap(id)
  return self.Utility:GetAttributeDataMap("TempCharacterOutsideAttribute", id)
end

function SM_Common_OutsideAttribute:GetTempCharacterAttributeValueMap(id)
  return self.Utility:GetAttributeValueMap("TempCharacterOutsideAttribute", id)
end

function SM_Common_OutsideAttribute:GetTempCharacterAttributeData(id, attr_enum)
  return self.Utility:GetAttributeData("TempCharacterOutsideAttribute", id, attr_enum)
end

function SM_Common_OutsideAttribute:GetTempCharacterAttributeValue(id, attr_enum)
  return self.Utility:GetAttributeValue("TempCharacterOutsideAttribute", id, attr_enum)
end

function SM_Common_OutsideAttribute:GetTempCharacterAttributeDisplayDataMap(id)
  return self.Utility:GetAttributeDisplayDataMap("TempCharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetTempCharacterAttributeDisplayDataList(id)
  return self.Utility:GetAttributeDisplayDataList("TempCharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetTempCharacterAttributeDisplayDataFullList(id)
  return self.Utility:GetAttributeDisplayDataFullList("TempCharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetTempCharacterAttributeDisplayData(id, attr_enum)
  return self.Utility:GetAttributeDisplayData("TempCharacterOutsideAttribute", id, attr_enum, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetTempCharacterAttributeDisplayGroupMap(id)
  return self.Utility:GetAttributeDisplayGroupMap("TempCharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetTempCharacterAttributeDisplayGroupList(id)
  return self.Utility:GetAttributeDisplayGroupList("TempCharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:GetTempCharacterAttributeDisplayGroupFullList(id)
  return self.Utility:GetAttributeDisplayGroupFullList("TempCharacterOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal)
end

function SM_Common_OutsideAttribute:RegisterTempCharacterAttributeChangedDelegate(lua_object, callback, ...)
  return self.Utility:RegisterAttributeChangedDelegate("TempCharacterOutsideAttribute", lua_object, callback, ...)
end

function SM_Common_OutsideAttribute:UnRegisterTempCharacterAttributeChangedDelegate(bind_id)
  self.Utility:UnRegisterAttributeChangedDelegate("TempCharacterOutsideAttribute", bind_id)
end

function SM_Common_OutsideAttribute:GetSilverCreatureAttributeDataMap(id)
  return self.Utility:GetAttributeDataMap("SilverCreatureOutsideAttribute", id)
end

function SM_Common_OutsideAttribute:GetSilverCreatureAttributeValueMap(id)
  return self.Utility:GetAttributeValueMap("SilverCreatureOutsideAttribute", id)
end

function SM_Common_OutsideAttribute:GetSilverCreatureAttributeData(id, attr_enum)
  return self.Utility:GetAttributeData("SilverCreatureOutsideAttribute", id, attr_enum)
end

function SM_Common_OutsideAttribute:GetSilverCreatureAttributeValue(id, attr_enum)
  return self.Utility:GetAttributeValue("SilverCreatureOutsideAttribute", id, attr_enum)
end

function SM_Common_OutsideAttribute:GetSilverCreatureAttributeDisplayDataMap(id)
  return self.Utility:GetAttributeDisplayDataMap("SilverCreatureOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.SilverCreatureTotal)
end

function SM_Common_OutsideAttribute:GetSilverCreatureAttributeDisplayDataList(id)
  return self.Utility:GetAttributeDisplayDataList("SilverCreatureOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.SilverCreatureTotal)
end

function SM_Common_OutsideAttribute:GetSilverCreatureAttributeDisplayDataFullList(id)
  return self.Utility:GetAttributeDisplayDataFullList("SilverCreatureOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.SilverCreatureTotal)
end

function SM_Common_OutsideAttribute:GetSilverCreatureAttributeDisplayData(id, attr_enum)
  return self.Utility:GetAttributeDisplayData("SilverCreatureOutsideAttribute", id, attr_enum, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.SilverCreatureTotal)
end

function SM_Common_OutsideAttribute:GetSilverCreatureAttributeDisplayGroupMap(id)
  return self.Utility:GetAttributeDisplayGroupMap("SilverCreatureOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.SilverCreatureTotal)
end

function SM_Common_OutsideAttribute:GetSilverCreatureAttributeDisplayGroupList(id)
  return self.Utility:GetAttributeDisplayGroupList("SilverCreatureOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.SilverCreatureTotal)
end

function SM_Common_OutsideAttribute:GetSilverCreatureAttributeDisplayDataFullList(id)
  return self.Utility:GetAttributeDisplayGroupFullList("SilverCreatureOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.SilverCreatureTotal)
end

function SM_Common_OutsideAttribute:RegisterSilverCreatureAttributeChangedDelegate(lua_object, callback, ...)
  return self.Utility:RegisterAttributeChangedDelegate("SilverCreatureOutsideAttribute", lua_object, callback, ...)
end

function SM_Common_OutsideAttribute:UnRegisterSilverCreatureAttributeChangedDelegate(bind_id)
  self.Utility:UnRegisterAttributeChangedDelegate("SilverCreatureOutsideAttribute", bind_id)
end

function SM_Common_OutsideAttribute:GetWantedSilverCreatureAttributeDataMap(id)
  return self.Utility:GetAttributeDataMap("WantedSilverCreatureOutsideAttribute", id)
end

function SM_Common_OutsideAttribute:GetWantedSilverCreatureAttributeValueMap(id)
  return self.Utility:GetAttributeValueMap("WantedSilverCreatureOutsideAttribute", id)
end

function SM_Common_OutsideAttribute:GetWantedSilverCreatureAttributeData(id, attr_enum)
  return self.Utility:GetAttributeData("WantedSilverCreatureOutsideAttribute", id, attr_enum)
end

function SM_Common_OutsideAttribute:GetWantedSilverCreatureAttributeValue(id, attr_enum)
  return self.Utility:GetAttributeValue("WantedSilverCreatureOutsideAttribute", id, attr_enum)
end

function SM_Common_OutsideAttribute:GetWantedSilverCreatureAttributeDisplayDataMap(id)
  return self.Utility:GetAttributeDisplayDataMap("WantedSilverCreatureOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.SilverCreatureTotal)
end

function SM_Common_OutsideAttribute:GetWantedSilverCreatureAttributeDisplayDataList(id)
  return self.Utility:GetAttributeDisplayDataList("WantedSilverCreatureOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.SilverCreatureTotal)
end

function SM_Common_OutsideAttribute:GetWantedSilverCreatureAttributeDisplayDataFullList(id)
  return self.Utility:GetAttributeDisplayDataFullList("WantedSilverCreatureOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.SilverCreatureTotal)
end

function SM_Common_OutsideAttribute:GetWantedSilverCreatureAttributeDisplayData(id, attr_enum)
  return self.Utility:GetAttributeDisplayData("WantedSilverCreatureOutsideAttribute", id, attr_enum, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.SilverCreatureTotal)
end

function SM_Common_OutsideAttribute:GetWantedSilverCreatureAttributeDisplayGroupMap(id)
  return self.Utility:GetAttributeDisplayGroupMap("WantedSilverCreatureOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.SilverCreatureTotal)
end

function SM_Common_OutsideAttribute:GetWantedSilverCreatureAttributeDisplayGroupList(id)
  return self.Utility:GetAttributeDisplayGroupList("WantedSilverCreatureOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.SilverCreatureTotal)
end

function SM_Common_OutsideAttribute:GetWantedSilverCreatureAttributeDisplayDataFullList(id)
  return self.Utility:GetAttributeDisplayGroupFullList("WantedSilverCreatureOutsideAttribute", id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.SilverCreatureTotal)
end

function SM_Common_OutsideAttribute:RegisterWantedSilverCreatureAttributeChangedDelegate(lua_object, callback, ...)
  return self.Utility:RegisterAttributeChangedDelegate("WantedSilverCreatureOutsideAttribute", lua_object, callback, ...)
end

function SM_Common_OutsideAttribute:UnRegisterWantedSilverCreatureAttributeChangedDelegate(bind_id)
  self.Utility:UnRegisterAttributeChangedDelegate("WantedSilverCreatureOutsideAttribute", bind_id)
end

function SM_Common_OutsideAttribute:GetAutoFightCharacterAttributeDataMap(id)
  return self.Utility:GetAttributeDataMap("AutoFightCharacterOutsideAttribute", id)
end

function SM_Common_OutsideAttribute:GetAutoFightCharacterAttributeValueMap(id)
  return self.Utility:GetAttributeValueMap("AutoFightCharacterOutsideAttribute", id)
end

function SM_Common_OutsideAttribute:GetAutoFightCharacterAttributeData(id, attr_enum)
  return self.Utility:GetAttributeData("AutoFightCharacterOutsideAttribute", id, attr_enum)
end

function SM_Common_OutsideAttribute:GetAutoFightCharacterAttributeValue(id, attr_enum)
  return self.Utility:GetAttributeValue("AutoFightCharacterOutsideAttribute", id, attr_enum)
end

function SM_Common_OutsideAttribute:RegisterAutoFightCharacterAttributeChangedDelegate(lua_object, callback, ...)
  return self.Utility:RegisterAttributeChangedDelegate("AutoFightCharacterOutsideAttribute", lua_object, callback, ...)
end

function SM_Common_OutsideAttribute:UnRegisterAutoFightCharacterAttributeChangedDelegate(bind_id)
  self.Utility:UnRegisterAttributeChangedDelegate("AutoFightCharacterOutsideAttribute", bind_id)
end

return SM_Common_OutsideAttribute
