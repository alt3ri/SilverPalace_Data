local s_CSM_OA_Utility = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_OA_Utility:OnConstruct()
  self.TempTablePool = require("Util/BusinessUtil/TempTablePool").New("OutsideAttributeUtility")
  self.OutsideAttributeContainerClass = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeContainer")
  self.OutsideAttributeDataClass = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeData")
  self.OutsideAttributeBriefDataClass = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeBriefData")
  self.OutsideAttributeDisplayDataClass = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeDisplayData")
  self.OutsideAttributeDisplaySourceDataClass = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeDisplaySourceData")
  self.OutsideAttributeDisplayGroupClass = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeDisplayGroup")
end

function s_CSM_OA_Utility:OnInitialize()
end

function s_CSM_OA_Utility:OnUnInitialize()
  self.TempTablePool:Clear(true)
end

function s_CSM_OA_Utility:GetSourceEnum(name)
  return self.OutsideAttributeDataClass.GetSourceEnum(name)
end

function s_CSM_OA_Utility:GetSourceName(attr_source)
  return self.OutsideAttributeDataClass.GetSourceName(attr_source)
end

function s_CSM_OA_Utility:IsSourceValid(attr_source)
  return self.OutsideAttributeDataClass.IsSourceValid(attr_source)
end

function s_CSM_OA_Utility:GetAttrEnum(name)
  return self.OutsideAttributeDataClass.GetAttrEnum(name)
end

function s_CSM_OA_Utility:GetAttrName(any_attr_enum)
  return self.OutsideAttributeDataClass.GetAttrName(any_attr_enum)
end

function s_CSM_OA_Utility:IsAttrValid(any_attr_enum)
  return self.OutsideAttributeDataClass.IsAttrValid(any_attr_enum)
end

function s_CSM_OA_Utility:IsAttrBaseEnum(attr_enum)
  return self.OutsideAttributeDataClass.IsAttrBaseEnum(attr_enum)
end

function s_CSM_OA_Utility:GetAttrBaseEnum(any_attr_enum)
  return self.OutsideAttributeDataClass.GetAttrBaseEnum(any_attr_enum)
end

function s_CSM_OA_Utility:IsAttrAddEnum(attr_add_enum)
  return self.OutsideAttributeDataClass.IsAttrAddEnum(attr_add_enum)
end

function s_CSM_OA_Utility:GetAttrAddEnum(attr_enum)
  return self.OutsideAttributeDataClass.GetAttrAddEnum(attr_enum)
end

function s_CSM_OA_Utility:GetAttrBaseEnumByAddEnum(attr_add_enum)
  return self.OutsideAttributeDataClass.GetAttrBaseEnumByAddEnum(attr_add_enum)
end

function s_CSM_OA_Utility:IsAttrMultiEnum(attr_multi_enum)
  return self.OutsideAttributeDataClass.IsAttrMultiEnum(attr_multi_enum)
end

function s_CSM_OA_Utility:GetAttrMultiEnum(attr_enum)
  return self.OutsideAttributeDataClass.GetAttrMultiEnum(attr_enum)
end

function s_CSM_OA_Utility:GetAttrBaseEnumByMultiEnum(attr_multi_enum)
  return self.OutsideAttributeDataClass.GetAttrBaseEnumByMultiEnum(attr_multi_enum)
end

function s_CSM_OA_Utility:GetAttrMinValue(attr_enum)
  return self.OutsideAttributeDataClass.GetAttrMinValue(attr_enum)
end

function s_CSM_OA_Utility:GetAttrMaxValue(attr_enum)
  return self.OutsideAttributeDataClass.GetAttrMaxValue(attr_enum)
end

function s_CSM_OA_Utility:GetOutsideAttributeTable()
  return self.OutsideAttributeDataClass.GetOutsideAttributeTable()
end

function s_CSM_OA_Utility:GetOutsideAttributeConfig(attr_enum)
  return self.OutsideAttributeDataClass.GetOutsideAttributeConfig(attr_enum)
end

function s_CSM_OA_Utility:GetFixedAttributeTable()
  return self.OutsideAttributeDataClass.GetFixedAttributeTable()
end

function s_CSM_OA_Utility:GetFixedAttributeConfig(fixed_attribute_id)
  return self.OutsideAttributeDataClass.GetFixedAttributeConfig(fixed_attribute_id)
end

function s_CSM_OA_Utility:FillFixedAttributeToMap(fixed_attribute_id, attribute_data_map)
  self.OutsideAttributeDataClass.FillFixedAttributeToMap(fixed_attribute_id, attribute_data_map)
end

function s_CSM_OA_Utility:MergeAttributeDataMap(target_attribute_map, source_attribute_map, attr_source)
  self.OutsideAttributeDataClass.MergeAttributeDataMap(target_attribute_map, source_attribute_map, attr_source)
end

function s_CSM_OA_Utility:FillSilverCreatureFixedAttributeToMap(fixed_attribute_id, attribute_data_map)
  if type(attribute_data_map) ~= "table" then
    _SP.Logger.LogWarn("[OutsideAttributeData] Invalid attribute_data_map = %s", tostring(attribute_data_map))
    return
  end
  local fixed_attribute_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SCInherentAttribute, fixed_attribute_id)
  if nil == fixed_attribute_cfg then
    _SP.Logger.LogCfgError("C_SCInherentAttribute", fixed_attribute_id, nil, "[OutsideAttributeData] C_SCInherentAttribute row not found by id = %s", tostring(fixed_attribute_id))
    return
  end
  local attr_source = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Init
  for column, value in pairs(fixed_attribute_cfg) do
    if "ID" ~= column and 0 ~= value then
      local attr_enum = self:GetAttrEnum(column)
      if nil ~= attr_enum then
        local outside_attribute_data = attribute_data_map[attr_enum]
        if nil == outside_attribute_data then
          outside_attribute_data = self:BuildAttributeData(attr_enum)
          if nil ~= outside_attribute_data then
            outside_attribute_data:SetModValueBase(attr_source, value)
            attribute_data_map[attr_enum] = outside_attribute_data
          end
        end
      else
        _SP.Logger.LogWarn("[OutsideAttributeData] C_SCInherentAttribute column [%s] is not Attr_Enum !", column)
      end
    end
  end
end

function s_CSM_OA_Utility:IsPercentageAttribute(any_attr_enum)
  return self.OutsideAttributeDataClass.IsPercentageAttribute(any_attr_enum)
end

function s_CSM_OA_Utility:GetOutsideAttributeValueString(any_attr_enum, value)
  return self.OutsideAttributeDataClass.GetOutsideAttributeValueString(any_attr_enum, value)
end

function s_CSM_OA_Utility:GetAttributeValueFromConfigByName(attr_name, config_value)
  if type(config_value) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_OA_Utility:GetAttributeValueFromConfigByName: Invalid config_value = %s", tostring(config_value))
    return nil
  end
  local attr_enum = self:GetAttrEnum(attr_name)
  if nil == attr_enum then
    _SP.Logger.LogWarn("s_CSM_OA_Utility:GetAttributeValueFromConfigByName: Attribute not found by attr_name = %s", tostring(attr_name))
    return nil
  end
  return self:IsPercentageAttribute(attr_enum) and config_value or config_value * 10000
end

function s_CSM_OA_Utility:GetAttributeConfigValueStringByName(attr_name, config_value)
  local attr_enum = self:GetAttrEnum(attr_name)
  if nil == attr_enum then
    _SP.Logger.LogWarn("s_CSM_OA_Utility:GetAttributeConfigValueStringByName: Attribute not found by attr_name = %s", tostring(attr_name))
    return nil
  end
  local attr_value = self:GetAttributeValueFromConfigByName(attr_name, config_value)
  return nil ~= attr_value and self:GetOutsideAttributeValueString(attr_enum, attr_value * 1.0E-4) or nil
end

function s_CSM_OA_Utility:GetAttributeDisplayTable()
  return self.OutsideAttributeDisplayDataClass.GetOutsideAttributeDisplayTable()
end

function s_CSM_OA_Utility:GetAttributeDisplayConfig(any_attr_enum)
  local attr_name = self:GetAttrName(any_attr_enum)
  return nil ~= attr_name and self:GetAttributeDisplayConfigByName(attr_name) or nil
end

function s_CSM_OA_Utility:GetAttributeDisplayConfigByName(attr_name)
  return self.OutsideAttributeDataClass.GetOutsideAttributeDisplayConfigByName(attr_name)
end

function s_CSM_OA_Utility:GetAttributeShowName(any_attr_enum)
  local attr_name = self:GetAttrName(any_attr_enum)
  return nil ~= attr_name and self:GetAttributeShowNameByName(attr_name) or nil
end

function s_CSM_OA_Utility:GetAttributeShowNameByName(attr_name)
  local display_cfg = self:GetAttributeDisplayConfigByName(attr_name)
  if nil == display_cfg then
    return nil
  end
  if type(display_cfg.Name) ~= "number" then
    return nil
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(display_cfg.Name)
end

function s_CSM_OA_Utility:GetAttributeIconPath(any_attr_enum)
  local attr_name = self:GetAttrName(any_attr_enum)
  return nil ~= attr_name and self:GetAttributeIconPathByName(attr_name) or nil
end

function s_CSM_OA_Utility:GetAttributeIconPathByName(attr_name)
  local display_cfg = self:GetAttributeDisplayConfigByName(attr_name)
  if nil == display_cfg then
    return nil
  end
  local icon_name = display_cfg.Icon
  if _SP.SPUtil.IsNullOrEmpty(icon_name) then
    return nil
  end
  local icon_directory = self.OutsideAttributeDisplayDataClass.GetOutsideAttributeIconPathBase()
  if nil == icon_directory then
    return nil
  end
  return string.format("%s%s.%s", icon_directory, icon_name, icon_name)
end

function s_CSM_OA_Utility:GetAttributeDisplayEntryTable()
  return self.OutsideAttributeDisplayDataClass.GetOutsideAttributeEntryTable()
end

function s_CSM_OA_Utility:GetAttributeDisplayEntryConfig(display_entry)
  return self.OutsideAttributeDisplayDataClass.GetOutsideAttributeEntryConfig(display_entry)
end

function s_CSM_OA_Utility:GetAttributeDisplayEntryDetailsTable(display_entry, try)
  return self.OutsideAttributeDisplayDataClass.GetOutsideAttributeEntryDetailsTable(display_entry, try)
end

function s_CSM_OA_Utility:GetAttributeDisplayEntryDetailsConfig(display_entry, attr_name, try)
  return self.OutsideAttributeDisplayDataClass.GetOutsideAttributeEntryDetailsConfig(display_entry, attr_name, try)
end

function s_CSM_OA_Utility:GetAttributeDisplayGroupTable()
  return self.OutsideAttributeDisplayGroupClass.GetOutsideAttributeGroupTable()
end

function s_CSM_OA_Utility:GetOutsideAttributeGroupConfig(group_id)
  return self.OutsideAttributeDisplayGroupClass.GetOutsideAttributeGroupConfig(group_id)
end

function s_CSM_OA_Utility:GetOutsideAttributeContainerClass()
  return self.OutsideAttributeContainerClass
end

function s_CSM_OA_Utility:GetOutsideAttributeDataClass()
  return self.OutsideAttributeDataClass
end

function s_CSM_OA_Utility:GetOutsideAttributeBriefDataClass()
  return self.OutsideAttributeBriefDataClass
end

function s_CSM_OA_Utility:GetOutsideAttributeDisplayDataClass()
  return self.OutsideAttributeDisplayDataClass
end

function s_CSM_OA_Utility:GetOutsideAttributeDisplaySourceDataClass()
  return self.OutsideAttributeDisplaySourceDataClass
end

function s_CSM_OA_Utility:GetOutsideAttributeDisplayGroupClass()
  return self.OutsideAttributeDisplayGroupClass
end

function s_CSM_OA_Utility:BuildAttributeContainer(id)
  return self.OutsideAttributeContainerClass.New(id)
end

function s_CSM_OA_Utility:BuildAttributeContainerFromProtocol(protocol_data)
  return self.OutsideAttributeContainerClass.NewFromProtocolData(protocol_data)
end

function s_CSM_OA_Utility:BuildAttributeData(any_attr_enum)
  return self.OutsideAttributeDataClass.New(any_attr_enum)
end

function s_CSM_OA_Utility:BuildAttributeDataFromInstance(instance)
  return self.OutsideAttributeDataClass.NewFromInstance(instance)
end

function s_CSM_OA_Utility:BuildAttributeDataFromBriefData(outside_attribute_brief_data)
  return self.OutsideAttributeDataClass.NewFromBriefData(outside_attribute_brief_data)
end

function s_CSM_OA_Utility:BuildAttributeDataFromProtocol(protocol_data)
  return self.OutsideAttributeDataClass.NewFromProtocolData(protocol_data)
end

function s_CSM_OA_Utility:BuildAttributeBriefData(any_attr_enum, attr_value)
  local attr_name = self:GetAttrName(any_attr_enum)
  return nil ~= attr_name and self.OutsideAttributeBriefDataClass.New(attr_name, attr_value) or nil
end

function s_CSM_OA_Utility:BuildAttributeDisplayData(display_entry, any_attr_enum, attr_value, attr_base_value, attr_extra_value)
  return self.OutsideAttributeDisplayDataClass.New(display_entry, any_attr_enum, attr_value, attr_base_value, attr_extra_value)
end

function s_CSM_OA_Utility:BuildAttributeDisplaySourceData(attr_enum, attr_source, base_value_no_ratio, extra_value_no_ratio)
  return self.OutsideAttributeDisplaySourceDataClass.New(attr_enum, attr_source, base_value_no_ratio, extra_value_no_ratio)
end

function s_CSM_OA_Utility:BuildAttributeDisplayDataFromData(display_entry, outside_attribute_data)
  return self.OutsideAttributeDisplayDataClass.NewFromData(display_entry, outside_attribute_data)
end

function s_CSM_OA_Utility:BuildAttributeDisplayDataFromBriefData(display_entry, outside_attribute_brief_data)
  return self.OutsideAttributeDisplayDataClass.NewFromBriefData(display_entry, outside_attribute_brief_data)
end

function s_CSM_OA_Utility:BuildAttributeDisplayGroup(group_id)
  return self.OutsideAttributeDisplayGroupClass.New(group_id)
end

function s_CSM_OA_Utility:BuildAttributeDisplayDataMap(attribute_data_map, display_entry)
  local outside_attribute_display_data_map = {}
  if nil ~= attribute_data_map then
    for _, outside_attribute_data in pairs(attribute_data_map) do
      outside_attribute_display_data_map[outside_attribute_data:GetEnum()] = self:BuildAttributeDisplayDataFromData(display_entry, outside_attribute_data)
    end
  end
  return outside_attribute_display_data_map
end

function s_CSM_OA_Utility:BuildAttributeDisplayDataMap_Brief(attribute_brief_data_map, display_entry)
  local outside_attribute_display_data_map = {}
  if nil ~= attribute_brief_data_map then
    for _, outside_attribute_brief_data in pairs(attribute_brief_data_map) do
      outside_attribute_display_data_map[outside_attribute_brief_data:GetEnum()] = self:BuildAttributeDisplayDataFromBriefData(display_entry, outside_attribute_brief_data)
    end
  end
  return outside_attribute_display_data_map
end

function s_CSM_OA_Utility:BuildAttributeDisplayDataList(attribute_data_map, display_entry, no_sort)
  local outside_attribute_display_data_list = {}
  if nil ~= attribute_data_map then
    for _, outside_attribute_data in pairs(attribute_data_map) do
      outside_attribute_display_data_list[#outside_attribute_display_data_list + 1] = self:BuildAttributeDisplayDataFromData(display_entry, outside_attribute_data)
    end
    if not no_sort then
      _SP.SPUtil.SortByField(outside_attribute_display_data_list, "Order", true)
    end
  end
  return outside_attribute_display_data_list
end

function s_CSM_OA_Utility:BuildAttributeDisplayDataList_Brief(attribute_brief_data_map, display_entry, no_sort)
  local outside_attribute_display_data_list = {}
  if nil ~= attribute_brief_data_map then
    for _, outside_attribute_brief_data in pairs(attribute_brief_data_map) do
      outside_attribute_display_data_list[#outside_attribute_display_data_list + 1] = self:BuildAttributeDisplayDataFromBriefData(display_entry, outside_attribute_brief_data)
    end
    if not no_sort then
      _SP.SPUtil.SortByField(outside_attribute_display_data_list, "Order", true)
    end
  end
  return outside_attribute_display_data_list
end

function s_CSM_OA_Utility:BuildAttributeDisplayDataFullList(attribute_data_map, display_entry, no_sort)
  local outside_attribute_display_data_list = {}
  if nil == attribute_data_map then
    return outside_attribute_display_data_list
  end
  local entry_details_table = self:GetAttributeDisplayEntryDetailsTable(display_entry)
  if nil == entry_details_table then
    return outside_attribute_display_data_list
  end
  for _, entry_details_cfg in pairs(entry_details_table) do
    local attr_enum = self:GetAttrEnum(entry_details_cfg.Attribute)
    if nil ~= attr_enum then
      local outside_attribute_data = attribute_data_map[attr_enum]
      if nil ~= outside_attribute_data then
        outside_attribute_display_data_list[#outside_attribute_display_data_list + 1] = self:BuildAttributeDisplayDataFromData(display_entry, outside_attribute_data)
      else
        outside_attribute_display_data_list[#outside_attribute_display_data_list + 1] = self:BuildAttributeDisplayData(display_entry, attr_enum, 0)
      end
    else
      _SP.Logger.LogWarn("[OutsideAttribute] Invalid Attribute = %s found by display entry = %s !", tostring(entry_details_cfg.Attribute), tostring(display_entry))
    end
  end
  if not no_sort then
    _SP.SPUtil.SortByField(outside_attribute_display_data_list, "Order", true)
  end
  return outside_attribute_display_data_list
end

function s_CSM_OA_Utility:BuildAttributeDisplayDataFullList_Brief(attribute_brief_data_map, display_entry, no_sort)
  local outside_attribute_display_data_list = {}
  if nil == attribute_brief_data_map then
    return outside_attribute_display_data_list
  end
  local entry_details_table = self:GetAttributeDisplayEntryDetailsTable(display_entry)
  if nil == entry_details_table then
    return outside_attribute_display_data_list
  end
  for _, entry_details_cfg in pairs(entry_details_table) do
    local attr_enum = self:GetAttrEnum(entry_details_cfg.Attribute)
    if nil ~= attr_enum then
      local outside_attribute_brief_data = attribute_brief_data_map[attr_enum]
      if nil ~= outside_attribute_brief_data then
        outside_attribute_display_data_list[#outside_attribute_display_data_list + 1] = self:BuildAttributeDisplayDataFromBriefData(display_entry, outside_attribute_brief_data)
      else
        outside_attribute_display_data_list[#outside_attribute_display_data_list + 1] = self:BuildAttributeDisplayData(display_entry, attr_enum, 0)
      end
    else
      _SP.Logger.LogWarn("[OutsideAttribute] Invalid Attribute = %s found by display entry = %s !", tostring(entry_details_cfg.Attribute), tostring(display_entry))
    end
  end
  if not no_sort then
    _SP.SPUtil.SortByField(outside_attribute_display_data_list, "Order", true)
  end
  return outside_attribute_display_data_list
end

function s_CSM_OA_Utility:BuildAttributeDisplayGroupMap(attribute_data_map, display_entry)
  local outside_attribute_display_group_map = {}
  if nil == attribute_data_map then
    return outside_attribute_display_group_map
  end
  for _, outside_attribute_data in pairs(attribute_data_map) do
    local entry_details_cfg = outside_attribute_data:IsBaseEnum() and self:GetAttributeDisplayEntryDetailsConfig(display_entry, outside_attribute_data:GetName()) or nil
    if nil ~= entry_details_cfg then
      local outside_attribute_display_group = outside_attribute_display_group_map[entry_details_cfg.GroupID]
      if nil == outside_attribute_display_group then
        outside_attribute_display_group = self:BuildAttributeDisplayGroup(entry_details_cfg.GroupID)
        outside_attribute_display_group_map[entry_details_cfg.GroupID] = outside_attribute_display_group
      end
      if nil ~= outside_attribute_display_group then
        outside_attribute_display_group.AttributeList[#outside_attribute_display_group.AttributeList + 1] = self:BuildAttributeDisplayDataFromData(display_entry, outside_attribute_data)
      end
    end
  end
  return outside_attribute_display_group_map
end

function s_CSM_OA_Utility:BuildAttributeDisplayGroupMap_Brief(attribute_brief_data_map, display_entry)
  local outside_attribute_display_group_map = {}
  if nil == attribute_brief_data_map then
    return outside_attribute_display_group_map
  end
  for _, outside_attribute_brief_data in pairs(attribute_brief_data_map) do
    local entry_details_cfg = outside_attribute_brief_data:IsBaseEnum() and self:GetAttributeDisplayEntryDetailsConfig(display_entry, outside_attribute_brief_data:GetName()) or nil
    if nil ~= entry_details_cfg then
      local outside_attribute_display_group = outside_attribute_display_group_map[entry_details_cfg.GroupID]
      if nil == outside_attribute_display_group then
        outside_attribute_display_group = self:BuildAttributeDisplayGroup(entry_details_cfg.GroupID)
        outside_attribute_display_group_map[entry_details_cfg.GroupID] = outside_attribute_display_group
      end
      if nil ~= outside_attribute_display_group then
        outside_attribute_display_group.AttributeList[#outside_attribute_display_group.AttributeList + 1] = self:BuildAttributeDisplayDataFromBriefData(display_entry, outside_attribute_brief_data)
      end
    end
  end
  return outside_attribute_display_group_map
end

function s_CSM_OA_Utility:BuildAttributeDisplayGroupList(attribute_data_map, display_entry, no_sort)
  local outside_attribute_display_group_list = {}
  if nil == attribute_data_map then
    return outside_attribute_display_group_list
  end
  for _, outside_attribute_data in pairs(attribute_data_map) do
    local entry_details_cfg = outside_attribute_data:IsBaseEnum() and self:GetAttributeDisplayEntryDetailsConfig(display_entry, outside_attribute_data:GetName()) or nil
    if nil ~= entry_details_cfg then
      local outside_attribute_display_group
      for _, existing_group in ipairs(outside_attribute_display_group_list) do
        if existing_group.ID == entry_details_cfg.GroupID then
          outside_attribute_display_group = existing_group
          break
        end
      end
      if nil == outside_attribute_display_group then
        outside_attribute_display_group = self:BuildAttributeDisplayGroup(entry_details_cfg.GroupID)
        outside_attribute_display_group_list[#outside_attribute_display_group_list + 1] = outside_attribute_display_group
      end
      if nil ~= outside_attribute_display_group then
        outside_attribute_display_group.AttributeList[#outside_attribute_display_group.AttributeList + 1] = self:BuildAttributeDisplayDataFromData(display_entry, outside_attribute_data)
      end
    end
  end
  if not no_sort then
    _SP.SPUtil.SortByField(outside_attribute_display_group_list, "Order", true)
    for _, outside_attribute_display_group in ipairs(outside_attribute_display_group_list) do
      _SP.SPUtil.SortByField(outside_attribute_display_group.AttributeList, "Order", true)
    end
  end
  return outside_attribute_display_group_list
end

function s_CSM_OA_Utility:BuildAttributeDisplayGroupList_Brief(attribute_brief_data_map, display_entry, no_sort)
  local outside_attribute_display_group_list = {}
  if nil == attribute_brief_data_map then
    return outside_attribute_display_group_list
  end
  for _, outside_attribute_brief_data in pairs(attribute_brief_data_map) do
    local entry_details_cfg = outside_attribute_brief_data:IsBaseEnum() and self:GetAttributeDisplayEntryDetailsConfig(display_entry, outside_attribute_brief_data:GetName()) or nil
    if nil ~= entry_details_cfg then
      local outside_attribute_display_group
      for _, existing_group in ipairs(outside_attribute_display_group_list) do
        if existing_group.ID == entry_details_cfg.GroupID then
          outside_attribute_display_group = existing_group
          break
        end
      end
      if nil == outside_attribute_display_group then
        outside_attribute_display_group = self:BuildAttributeDisplayGroup(entry_details_cfg.GroupID)
        outside_attribute_display_group_list[#outside_attribute_display_group_list + 1] = outside_attribute_display_group
      end
      if nil ~= outside_attribute_display_group then
        outside_attribute_display_group.AttributeList[#outside_attribute_display_group.AttributeList + 1] = self:BuildAttributeDisplayDataFromBriefData(display_entry, outside_attribute_brief_data)
      end
    end
  end
  if not no_sort then
    _SP.SPUtil.SortByField(outside_attribute_display_group_list, "Order", true)
    for _, outside_attribute_display_group in ipairs(outside_attribute_display_group_list) do
      _SP.SPUtil.SortByField(outside_attribute_display_group.AttributeList, "Order", true)
    end
  end
  return outside_attribute_display_group_list
end

function s_CSM_OA_Utility:BuildAttributeDisplayGroupListFromDetailsProtocol(protocol_data_list, display_entry)
  local outside_attribute_display_group_list = {}
  if type(protocol_data_list) ~= "table" then
    return outside_attribute_display_group_list
  end
  local outside_attribute_display_group_map = self.TempTablePool:BorrowTempTable(true)
  for _, protocol_data in ipairs(protocol_data_list) do
    local attr_enum = protocol_data.attrib_type
    local attr_name = self:GetAttrName(attr_enum)
    local entry_details_config = nil ~= attr_name and self:GetAttributeDisplayEntryDetailsConfig(display_entry, attr_name, true) or nil
    if nil ~= entry_details_config then
      local total_base_no_ratio = 0
      local protocol_source_list = protocol_data.sources
      if type(protocol_source_list) == "table" then
        for _, protocol_source in ipairs(protocol_source_list) do
          total_base_no_ratio = total_base_no_ratio + (protocol_source.total_base or 0)
        end
      end
      local total_extra_no_ratio = 0
      local outside_attribute_display_source_list = {}
      if type(protocol_source_list) == "table" then
        for _, protocol_source in ipairs(protocol_source_list) do
          local source_base_no_ratio = protocol_source.total_base or 0
          local source_extra_no_ratio = total_base_no_ratio * (protocol_source.total_multi or 0) * 1.0E-4 + (protocol_source.total_add or 0)
          total_extra_no_ratio = total_extra_no_ratio + source_extra_no_ratio
          local floored_source_base_value = math.floor(source_base_no_ratio)
          local floored_source_extra_value = math.floor(source_extra_no_ratio)
          if 0 ~= floored_source_base_value or 0 ~= floored_source_extra_value then
            local outside_attribute_display_source_data = self:BuildAttributeDisplaySourceData(attr_enum, protocol_source.attrib_source, floored_source_base_value, floored_source_extra_value)
            if nil ~= outside_attribute_display_source_data then
              outside_attribute_display_source_list[#outside_attribute_display_source_list + 1] = outside_attribute_display_source_data:Const()
            end
          end
        end
      end
      _SP.SPUtil.SortByField(outside_attribute_display_source_list, "Order", true)
      local base_value_no_ratio = math.floor(total_base_no_ratio)
      local extra_value_no_ratio = math.floor(total_extra_no_ratio)
      local value_no_ratio = math.floor(total_base_no_ratio + total_extra_no_ratio)
      local attr_common_ratio = 1.0E-4
      local source_list = #outside_attribute_display_source_list > 0 and outside_attribute_display_source_list or nil
      local outside_attribute_display_data = self.OutsideAttributeDisplayDataClass.New(display_entry, attr_enum, value_no_ratio * attr_common_ratio, base_value_no_ratio * attr_common_ratio, extra_value_no_ratio * attr_common_ratio, source_list)
      if nil ~= outside_attribute_display_data then
        local group_id = entry_details_config.GroupID
        local outside_attribute_display_group = outside_attribute_display_group_map[group_id]
        if nil == outside_attribute_display_group then
          outside_attribute_display_group = self:BuildAttributeDisplayGroup(group_id)
          if nil ~= outside_attribute_display_group then
            outside_attribute_display_group_map[group_id] = outside_attribute_display_group
            outside_attribute_display_group_list[#outside_attribute_display_group_list + 1] = outside_attribute_display_group
          end
        end
        if nil ~= outside_attribute_display_group then
          outside_attribute_display_group.AttributeList[#outside_attribute_display_group.AttributeList + 1] = outside_attribute_display_data
        end
      end
    end
  end
  self.TempTablePool:ReturnTempTable(outside_attribute_display_group_map, true)
  _SP.SPUtil.SortByField(outside_attribute_display_group_list, "Order", true)
  for _, outside_attribute_display_group in ipairs(outside_attribute_display_group_list) do
    _SP.SPUtil.SortByField(outside_attribute_display_group.AttributeList, "Order", true)
  end
  return outside_attribute_display_group_list
end

function s_CSM_OA_Utility:BuildAttributeDisplayGroupFullListFromDetailsProtocol(protocol_data_list, display_entry)
  local outside_attribute_display_group_list = self:BuildAttributeDisplayGroupListFromDetailsProtocol(protocol_data_list, display_entry)
  local entry_details_table = self:GetAttributeDisplayEntryDetailsTable(display_entry, true)
  if nil == entry_details_table then
    return outside_attribute_display_group_list
  end
  local outside_attribute_display_group_map = self.TempTablePool:BorrowTempTable(true)
  local outside_attribute_display_data_map = self.TempTablePool:BorrowTempTable(true)
  for _, outside_attribute_display_group in ipairs(outside_attribute_display_group_list) do
    outside_attribute_display_group_map[outside_attribute_display_group.ID] = outside_attribute_display_group
    for _, outside_attribute_display_data in ipairs(outside_attribute_display_group.AttributeList) do
      outside_attribute_display_data_map[outside_attribute_display_data.ID] = outside_attribute_display_data
    end
  end
  for _, entry_details_config in pairs(entry_details_table) do
    local attr_enum = self:GetAttrEnum(entry_details_config.Attribute)
    if nil ~= attr_enum and nil == outside_attribute_display_data_map[attr_enum] then
      local group_id = entry_details_config.GroupID
      local outside_attribute_display_group = outside_attribute_display_group_map[group_id]
      if nil == outside_attribute_display_group then
        outside_attribute_display_group = self:BuildAttributeDisplayGroup(group_id)
        if nil ~= outside_attribute_display_group then
          outside_attribute_display_group_map[group_id] = outside_attribute_display_group
          outside_attribute_display_group_list[#outside_attribute_display_group_list + 1] = outside_attribute_display_group
        end
      end
      if nil ~= outside_attribute_display_group then
        local outside_attribute_display_data = self:BuildAttributeDisplayData(display_entry, attr_enum, 0, 0, 0)
        if nil ~= outside_attribute_display_data then
          outside_attribute_display_data_map[attr_enum] = outside_attribute_display_data
          outside_attribute_display_group.AttributeList[#outside_attribute_display_group.AttributeList + 1] = outside_attribute_display_data
        end
      end
    end
  end
  self.TempTablePool:ReturnTempTable(outside_attribute_display_data_map, true)
  self.TempTablePool:ReturnTempTable(outside_attribute_display_group_map, true)
  _SP.SPUtil.SortByField(outside_attribute_display_group_list, "Order", true)
  for _, outside_attribute_display_group in ipairs(outside_attribute_display_group_list) do
    _SP.SPUtil.SortByField(outside_attribute_display_group.AttributeList, "Order", true)
  end
  return outside_attribute_display_group_list
end

function s_CSM_OA_Utility:BuildAttributeDisplayGroupFullList(attribute_data_map, display_entry, no_sort)
  local outside_attribute_display_group_list = {}
  if nil == attribute_data_map then
    return outside_attribute_display_group_list
  end
  local entry_details_table = self:GetAttributeDisplayEntryDetailsTable(display_entry)
  if nil == entry_details_table then
    return outside_attribute_display_group_list
  end
  for _, entry_details_cfg in pairs(entry_details_table) do
    local attr_enum = self:GetAttrEnum(entry_details_cfg.Attribute)
    if nil ~= attr_enum then
      local outside_attribute_display_group
      for _, existing_group in ipairs(outside_attribute_display_group_list) do
        if existing_group.ID == entry_details_cfg.GroupID then
          outside_attribute_display_group = existing_group
          break
        end
      end
      if nil == outside_attribute_display_group then
        outside_attribute_display_group = self:BuildAttributeDisplayGroup(entry_details_cfg.GroupID)
        outside_attribute_display_group_list[#outside_attribute_display_group_list + 1] = outside_attribute_display_group
      end
      if nil ~= outside_attribute_display_group then
        local outside_attribute_data = attribute_data_map[attr_enum]
        if nil ~= outside_attribute_data then
          outside_attribute_display_group.AttributeList[#outside_attribute_display_group.AttributeList + 1] = self:BuildAttributeDisplayDataFromData(display_entry, outside_attribute_data)
        else
          outside_attribute_display_group.AttributeList[#outside_attribute_display_group.AttributeList + 1] = self:BuildAttributeDisplayData(display_entry, attr_enum, 0)
        end
      end
    else
      _SP.Logger.LogWarn("[OutsideAttribute] Invalid Attribute = %s found by display entry = %s !", tostring(entry_details_cfg.Attribute), tostring(display_entry))
    end
  end
  if not no_sort then
    _SP.SPUtil.SortByField(outside_attribute_display_group_list, "Order", true)
    for _, outside_attribute_display_group in ipairs(outside_attribute_display_group_list) do
      _SP.SPUtil.SortByField(outside_attribute_display_group.AttributeList, "Order", true)
    end
  end
  return outside_attribute_display_group_list
end

function s_CSM_OA_Utility:BuildAttributeDisplayGroupFullList_Brief(attribute_brief_data_map, display_entry, no_sort)
  local outside_attribute_display_group_list = {}
  if nil == attribute_brief_data_map then
    return outside_attribute_display_group_list
  end
  local entry_details_table = self:GetAttributeDisplayEntryDetailsTable(display_entry)
  if nil == entry_details_table then
    return outside_attribute_display_group_list
  end
  for _, entry_details_cfg in pairs(entry_details_table) do
    local attr_enum = self:GetAttrEnum(entry_details_cfg.Attribute)
    if nil ~= attr_enum then
      local outside_attribute_display_group
      for _, existing_group in ipairs(outside_attribute_display_group_list) do
        if existing_group.ID == entry_details_cfg.GroupID then
          outside_attribute_display_group = existing_group
          break
        end
      end
      if nil == outside_attribute_display_group then
        outside_attribute_display_group = self:BuildAttributeDisplayGroup(entry_details_cfg.GroupID)
        outside_attribute_display_group_list[#outside_attribute_display_group_list + 1] = outside_attribute_display_group
      end
      if nil ~= outside_attribute_display_group then
        local outside_attribute_brief_data = attribute_brief_data_map[attr_enum]
        if nil ~= outside_attribute_brief_data then
          outside_attribute_display_group.AttributeList[#outside_attribute_display_group.AttributeList + 1] = self:BuildAttributeDisplayDataFromBriefData(display_entry, outside_attribute_brief_data)
        else
          outside_attribute_display_group.AttributeList[#outside_attribute_display_group.AttributeList + 1] = self:BuildAttributeDisplayData(display_entry, attr_enum, 0)
        end
      end
    else
      _SP.Logger.LogWarn("[OutsideAttribute] Invalid Attribute = %s found by display entry = %s !", tostring(entry_details_cfg.Attribute), tostring(display_entry))
    end
  end
  if not no_sort then
    _SP.SPUtil.SortByField(outside_attribute_display_group_list, "Order", true)
    for _, outside_attribute_display_group in ipairs(outside_attribute_display_group_list) do
      _SP.SPUtil.SortByField(outside_attribute_display_group.AttributeList, "Order", true)
    end
  end
  return outside_attribute_display_group_list
end

function s_CSM_OA_Utility:BuildFSPAttributeInitDatas(inst_id, pawn_id, character_id, attribute_data_map)
  if type(attribute_data_map) ~= "table" or next(attribute_data_map) == nil then
    return nil
  end
  local InitData = UE.TArray(UE.FSP_AttributeInitData)
  for _, attribute_data in pairs(attribute_data_map) do
    local FSP_AttributeInitData = UE.FSP_AttributeInitData()
    FSP_AttributeInitData.AttributeType = attribute_data.Attr_Enum
    FSP_AttributeInitData.InitValue = attribute_data.BaseValue_NoRatio
    FSP_AttributeInitData.ModValue_Add = attribute_data.ExtraValue_Add_NoRatio
    FSP_AttributeInitData.ModValue_Multi = attribute_data.ExtraValue_Multi_NoRatio
    InitData:Add(FSP_AttributeInitData)
  end
  local FSP_AttributeInitDatas = UE.FSP_AttributeInitDatas()
  FSP_AttributeInitDatas.InstID = inst_id
  FSP_AttributeInitDatas.PawnID = pawn_id
  FSP_AttributeInitDatas.CharacterID = character_id
  FSP_AttributeInitDatas.InitData = InitData
  return FSP_AttributeInitDatas
end

function s_CSM_OA_Utility:GetAttributeContainer(system_name, id)
  local system = self:GetSubModuleOtherSystem(system_name)
  if nil == system then
    _SP.Logger.LogError("[OutsideAttribute] System \"%s\" not found !", system_name)
    return nil
  end
  if type(system.GetAttributeContainer) ~= "function" then
    _SP.Logger.LogError("[OutsideAttribute] System \"%s\" does not support the method \"GetAttributeContainer\" !", system_name)
    return nil
  end
  return system:GetAttributeContainer(id)
end

function s_CSM_OA_Utility:GetAttributeDataMap(system_name, id)
  local attribute_container = self:GetAttributeContainer(system_name, id)
  if nil == attribute_container then
    _SP.Logger.LogWarn("[OutsideAttribute] Attribute container not found by id = %s in system \"%s\" !", id, system_name)
    return nil
  end
  return attribute_container.AttributeDataMap
end

function s_CSM_OA_Utility:GetAttributeValueMap(system_name, id)
  local attribute_data_map = self:GetAttributeDataMap(system_name, id)
  if nil == attribute_data_map then
    return nil
  end
  local attribute_value_map = {}
  for _, attribute_data in pairs(attribute_data_map) do
    attribute_value_map[attribute_data:GetEnum()] = attribute_data:GetValue()
  end
  return attribute_value_map
end

function s_CSM_OA_Utility:GetAttributeData(system_name, id, attr_enum)
  local attribute_data_map = self:GetAttributeDataMap(system_name, id)
  return nil ~= attribute_data_map and attribute_data_map[attr_enum] or nil
end

function s_CSM_OA_Utility:GetAttributeValue(system_name, id, attr_enum)
  local attribute_data = self:GetAttributeData(system_name, id, attr_enum)
  return nil ~= attribute_data and attribute_data:GetValue() or 0
end

function s_CSM_OA_Utility:GetAttributeDisplayDataMap(system_name, id, display_entry)
  local attribute_container = self:GetAttributeContainer(system_name, id)
  return nil ~= attribute_container and self:BuildAttributeDisplayDataMap(attribute_container.AttributeDataMap, display_entry) or nil
end

function s_CSM_OA_Utility:GetAttributeDisplayDataList(system_name, id, display_entry, no_sort)
  local attribute_container = self:GetAttributeContainer(system_name, id)
  return nil ~= attribute_container and self:BuildAttributeDisplayDataList(attribute_container.AttributeDataMap, display_entry, no_sort) or nil
end

function s_CSM_OA_Utility:GetAttributeDisplayDataFullList(system_name, id, display_entry, no_sort)
  local attribute_container = self:GetAttributeContainer(system_name, id)
  return nil ~= attribute_container and self:BuildAttributeDisplayDataFullList(attribute_container.AttributeDataMap, display_entry, no_sort) or nil
end

function s_CSM_OA_Utility:GetAttributeDisplayData(system_name, id, attr_enum, display_entry)
  local attribute_data = self:GetAttributeData(system_name, id, attr_enum)
  return nil ~= attribute_data and self:BuildAttributeDisplayData(display_entry, attribute_data:GetEnum(), attribute_data:GetValue(), attribute_data:GetBaseValue(), attribute_data:GetExtraValue()) or nil
end

function s_CSM_OA_Utility:GetAttributeDisplayGroupMap(system_name, id, display_entry)
  local attribute_container = self:GetAttributeContainer(system_name, id)
  return nil ~= attribute_container and self:BuildAttributeDisplayGroupMap(attribute_container.AttributeDataMap, display_entry) or nil
end

function s_CSM_OA_Utility:GetAttributeDisplayGroupList(system_name, id, display_entry, no_sort)
  local attribute_container = self:GetAttributeContainer(system_name, id)
  return nil ~= attribute_container and self:BuildAttributeDisplayGroupList(attribute_container.AttributeDataMap, display_entry, no_sort) or nil
end

function s_CSM_OA_Utility:GetAttributeDisplayGroupFullList(system_name, id, display_entry, no_sort)
  local attribute_container = self:GetAttributeContainer(system_name, id)
  return nil ~= attribute_container and self:BuildAttributeDisplayGroupFullList(attribute_container.AttributeDataMap, display_entry, no_sort) or nil
end

function s_CSM_OA_Utility:RegisterAttributeChangedDelegate(system_name, lua_object, callback, ...)
  local system = self:GetSubModuleOtherSystem(system_name)
  if nil == system then
    _SP.Logger.LogError("[OutsideAttribute] System \"%s\" not found !", system_name)
    return -1
  end
  if type(system.RegisterAttributeChangedDelegate) ~= "function" then
    _SP.Logger.LogError("[OutsideAttribute] System \"%s\" does not support the method \"RegisterAttributeChangedDelegate\" !", system_name)
    return -1
  end
  return system:RegisterAttributeChangedDelegate(lua_object, callback, ...)
end

function s_CSM_OA_Utility:UnRegisterAttributeChangedDelegate(system_name, bind_id)
  local system = self:GetSubModuleOtherSystem(system_name)
  if nil == system then
    _SP.Logger.LogError("[OutsideAttribute] System \"%s\" not found !", system_name)
    return
  end
  if type(system.UnRegisterAttributeChangedDelegate) ~= "function" then
    _SP.Logger.LogError("[OutsideAttribute] System \"%s\" does not support the method \"UnRegisterAttributeChangedDelegate\" !", system_name)
    return
  end
  system:UnRegisterAttributeChangedDelegate(bind_id)
end

function s_CSM_OA_Utility:PrintAttributeContainer(outside_attribute_container, verbose)
  if not verbose or next(outside_attribute_container.AttributeDataMap) == nil then
    _SP.Logger.LogFormat("[OutsideAttribute] %s", outside_attribute_container:ToDetailsString())
    return
  end
  local attribute_data_list = outside_attribute_container:GetAttributeDataList(function(left, right)
    return left.ID < right.ID
  end)
  local section_list = {}
  section_list[#section_list + 1] = string.format("ID: %d", self.ID)
  for _, attribute_data in ipairs(attribute_data_list) do
    section_list[#section_list + 1] = "------------------------------"
    section_list[#section_list + 1] = attribute_data:ToDetailsString()
  end
  _SP.Logger.LogFormat("[OutsideAttribute] %s", table.concat(section_list, "\r\n"))
end

function s_CSM_OA_Utility:PrintAttributeData(outside_attribute_data, verbose)
  if not verbose then
    _SP.Logger.LogFormat("[OutsideAttribute] %s", outside_attribute_data:ToString())
  else
    _SP.Logger.LogFormat("[OutsideAttribute] %s", outside_attribute_data:ToDetailsString())
  end
end

function s_CSM_OA_Utility:OnProtocolErrorCode(error_text, error_code)
  _SP.Logger.LogError("%s: %s", type(error_text) == "string" and error_text or "OnProtocolErrorCode", _SP.NetWork:GetErrorMessage(error_code))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowErrorCodeToast(error_code)
  end
end

return s_CSM_OA_Utility
