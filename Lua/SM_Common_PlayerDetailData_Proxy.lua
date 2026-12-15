local CharacterTrainingModuleProxyBase = require("Module/CommonSubModule/SubModule_CharacterTraining/ModuleProxy/CharacterTrainingModuleProxyBase")
local SM_Common_PlayerDetailData_Proxy = {}
SM_Common_PlayerDetailData_Proxy.__metatable = false

function SM_Common_PlayerDetailData_Proxy:__index(key)
  local value = SM_Common_PlayerDetailData_Proxy[key]
  if nil ~= value then
    return value
  end
  value = CharacterTrainingModuleProxyBase[key]
  if nil ~= value then
    return value
  end
  local target_module = rawget(self, "_target_module")
  return nil ~= target_module and target_module[key] or nil
end

SM_Common_PlayerDetailData_Proxy.__newindex = CharacterTrainingModuleProxyBase.__newindex

function SM_Common_PlayerDetailData_Proxy.New(data_system)
  local target_module = data_system:GetOtherSubModule("PlayerDetailDataModule")
  if nil == target_module then
    _SP.Logger.LogError("SM_Common_PlayerDetailData_Proxy.New: PlayerDetailData module not found !")
    return nil
  end
  return setmetatable({_data_system = data_system, _target_module = target_module}, SM_Common_PlayerDetailData_Proxy)
end

function SM_Common_PlayerDetailData_Proxy:GetCharacterData(inst_id, data_source, try, override_source)
  if nil == data_source and nil == override_source then
    local character_data = self._data_system:GetPresentationCharacterData(inst_id)
    if nil ~= character_data then
      return character_data
    end
  end
  return self._target_module:GetCharacterData(inst_id, data_source, try, override_source)
end

function SM_Common_PlayerDetailData_Proxy:GetCharacterLevel(inst_id, data_source, override_source)
  local character_data = nil == data_source and nil == override_source and self._data_system:GetPresentationCharacterData(inst_id) or nil
  return nil ~= character_data and character_data.level or self._target_module:GetCharacterLevel(inst_id, data_source, override_source)
end

function SM_Common_PlayerDetailData_Proxy:GetCharacterBreakLevel(inst_id, data_source, override_source)
  local character_data = nil == data_source and nil == override_source and self._data_system:GetPresentationCharacterData(inst_id) or nil
  return nil ~= character_data and character_data.break_level or self._target_module:GetCharacterBreakLevel(inst_id, data_source, override_source)
end

function SM_Common_PlayerDetailData_Proxy:GetCharacterCurrentMaxLevel(inst_id)
  local character_data = self._data_system:GetPresentationCharacterData(inst_id)
  if nil == character_data then
    return self._target_module:GetCharacterCurrentMaxLevel(inst_id)
  end
  return self._target_module.CharacterDataClass.GetMaxLevelByBreakLevel(character_data.break_level)
end

function SM_Common_PlayerDetailData_Proxy:GetTalentNodeLevel(inst_id, node_id, data_source, override_source)
  local aggregate_data = nil == data_source and nil == override_source and self._data_system:GetPresentationOverrideAggregateData(inst_id) or nil
  local talent_data = nil ~= aggregate_data and aggregate_data.talent_data or nil
  local node_data = nil ~= talent_data and (talent_data.SkillNodeMap[node_id] or talent_data.AttributeNodeMap[node_id]) or nil
  return nil ~= node_data and node_data.Level or self._target_module:GetTalentNodeLevel(inst_id, node_id, data_source, override_source)
end

function SM_Common_PlayerDetailData_Proxy:GetTalentNodeSkillLevel(inst_id, node_id, data_source, override_source)
  local aggregate_data = nil == data_source and nil == override_source and self._data_system:GetPresentationOverrideAggregateData(inst_id) or nil
  local talent_data = nil ~= aggregate_data and aggregate_data.talent_data or nil
  local node_data = nil ~= talent_data and talent_data.SkillNodeMap[node_id] or nil
  if nil == node_data then
    return self._target_module:GetTalentNodeSkillLevel(inst_id, node_id, data_source, override_source)
  end
  local skill_level, skill_level_max = self._target_module:GetTalentNodeSkillLevelFromTable(talent_data.CharacterID, node_id, node_data.Level)
  if nil == skill_level or nil == skill_level_max then
    return self._target_module:GetTalentNodeSkillLevel(inst_id, node_id, data_source, override_source)
  end
  return skill_level + node_data.ExtraLevel, skill_level_max + node_data.ExtraLevel
end

function SM_Common_PlayerDetailData_Proxy:GetCharacterSkillDataForBattle(inst_id, data_source, override_source)
  local aggregate_data = nil == data_source and nil == override_source and self._data_system:GetPresentationOverrideAggregateData(inst_id) or nil
  return nil ~= aggregate_data and aggregate_data.skill_data_list or self._target_module:GetCharacterSkillDataForBattle(inst_id, data_source, override_source)
end

function SM_Common_PlayerDetailData_Proxy:GetMotiveData(motive_unique_id)
  local aggregate_data = self._data_system:GetPresentationOverrideAggregateData(self._data_system:GetCurrentCharacterInstID())
  local motive_data = nil ~= aggregate_data and aggregate_data.motive_data or nil
  return nil ~= motive_data and motive_data.UniqueID == motive_unique_id and motive_data or self._target_module:GetMotiveData(motive_unique_id)
end

function SM_Common_PlayerDetailData_Proxy:GetCharacterMotiveData(inst_id, data_source, override_source)
  local aggregate_data = nil == data_source and nil == override_source and self._data_system:GetPresentationOverrideAggregateData(inst_id) or nil
  return nil ~= aggregate_data and aggregate_data.motive_data or self._target_module:GetCharacterMotiveData(inst_id, data_source, override_source)
end

function SM_Common_PlayerDetailData_Proxy:GetCharacterEquipmentData(inst_id, data_source, override_source)
  local aggregate_data = nil == data_source and nil == override_source and self._data_system:GetPresentationOverrideAggregateData(inst_id) or nil
  return nil ~= aggregate_data and aggregate_data.equipment_data or self._target_module:GetCharacterEquipmentData(inst_id, data_source, override_source)
end

function SM_Common_PlayerDetailData_Proxy:GetCharacterConstellationLevel(inst_id, data_source, override_source)
  local aggregate_data = nil == data_source and nil == override_source and self._data_system:GetPresentationOverrideAggregateData(inst_id) or nil
  local constellation_data = nil ~= aggregate_data and aggregate_data.constellation_data or nil
  return nil ~= constellation_data and constellation_data.level or self._target_module:GetCharacterConstellationLevel(inst_id, data_source, override_source)
end

function SM_Common_PlayerDetailData_Proxy:GetConstellationState(inst_id, point, data_source, override_source)
  local aggregate_data = nil == data_source and nil == override_source and self._data_system:GetPresentationOverrideAggregateData(inst_id) or nil
  local constellation_data = nil ~= aggregate_data and aggregate_data.constellation_data or nil
  if nil == constellation_data then
    return self._target_module:GetConstellationState(inst_id, point, data_source, override_source)
  end
  return point <= constellation_data.level and UE.EConstellationState.Activated or UE.EConstellationState.Deactivated
end

function SM_Common_PlayerDetailData_Proxy:GetCharacterOutsideAttributeDataMap(inst_id, data_source)
  local character_data = nil == data_source and self._data_system:GetPresentationCharacterData(inst_id) or nil
  return nil ~= character_data and character_data.attribute_data_map or self._target_module:GetCharacterOutsideAttributeDataMap(inst_id, data_source)
end

function SM_Common_PlayerDetailData_Proxy:GetCharacterOutsideAttributeValueMap(inst_id, data_source, out_attribute_value_map)
  local attribute_data_map = nil == data_source and self:GetCharacterOutsideAttributeDataMap(inst_id) or nil
  if nil == attribute_data_map then
    return self._target_module:GetCharacterOutsideAttributeValueMap(inst_id, data_source, out_attribute_value_map)
  end
  out_attribute_value_map = out_attribute_value_map or {}
  for attr_enum, attribute_data in pairs(attribute_data_map) do
    out_attribute_value_map[attr_enum] = attribute_data:GetValue()
  end
  return out_attribute_value_map
end

function SM_Common_PlayerDetailData_Proxy:GetCharacterOutsideAttributeData(inst_id, attr_enum, data_source)
  local attribute_data_map = nil == data_source and self:GetCharacterOutsideAttributeDataMap(inst_id) or nil
  return nil ~= attribute_data_map and attribute_data_map[attr_enum] or self._target_module:GetCharacterOutsideAttributeData(inst_id, attr_enum, data_source)
end

function SM_Common_PlayerDetailData_Proxy:GetCharacterOutsideAttributeValue(inst_id, attr_enum, data_source)
  local attribute_data = nil == data_source and self:GetCharacterOutsideAttributeData(inst_id, attr_enum) or nil
  return nil ~= attribute_data and attribute_data:GetValue() or self._target_module:GetCharacterOutsideAttributeValue(inst_id, attr_enum, data_source)
end

function SM_Common_PlayerDetailData_Proxy:GetCharacterAttributes(inst_id_list, data_source, out_character_attribute_map)
  if nil ~= data_source then
    return self._target_module:GetCharacterAttributes(inst_id_list, data_source)
  end
  out_character_attribute_map = out_character_attribute_map or {}
  for _, inst_id in ipairs(inst_id_list) do
    if 0 ~= inst_id then
      out_character_attribute_map[inst_id] = self:GetCharacterOutsideAttributeDataMap(inst_id) or {}
    end
  end
  return out_character_attribute_map
end

function SM_Common_PlayerDetailData_Proxy:GetCharacterShowAttributes(inst_id, data_source)
  local attribute_data_map = nil == data_source and self:GetCharacterOutsideAttributeDataMap(inst_id) or nil
  return nil ~= attribute_data_map and self._target_module:BuildCharacterAttributeDisplayDataFullList(attribute_data_map) or self._target_module:GetCharacterShowAttributes(inst_id, data_source)
end

return SM_Common_PlayerDetailData_Proxy
