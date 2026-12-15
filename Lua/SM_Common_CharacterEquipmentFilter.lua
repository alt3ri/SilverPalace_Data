local SM_Common_CharacterEquipmentFilter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CharacterEquipmentFilter.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterEquipmentFilter/SMC_Common_CharacterEquipmentFilter"):New()
SM_Common_CharacterEquipmentFilter.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterEquipmentFilter/SL_Common_CharacterEquipmentFilter"):New()

function SM_Common_CharacterEquipmentFilter:OnInitialize(MainModuleConfig)
end

function SM_Common_CharacterEquipmentFilter:OnUnInitialize()
end

function SM_Common_CharacterEquipmentFilter:CreateEquipmentFilterData()
  return {
    is_lock = nil,
    sub_attribute_exclude = false,
    has_owner = nil,
    suit_id_list = nil,
    rare_list = nil,
    main_attribute_list = nil,
    sub_attribute_list = nil,
    sub_attribute_include_count = 1,
    enchant_affix_none = false,
    enchant_affix_suitable_character_id_list = nil
  }
end

function SM_Common_CharacterEquipmentFilter:IsDefaultEquipmentFilterData(data)
  if not data then
    return true
  end
  if data.is_lock ~= nil then
    return false
  end
  if data.sub_attribute_exclude then
    return false
  end
  if nil ~= data.has_owner then
    return false
  end
  if data.suit_id_list and #data.suit_id_list > 0 then
    return false
  end
  if data.rare_list and #data.rare_list > 0 then
    return false
  end
  if data.main_attribute_list and #data.main_attribute_list > 0 then
    return false
  end
  if data.sub_attribute_list and #data.sub_attribute_list > 0 then
    return false
  end
  if 1 ~= data.sub_attribute_include_count then
    return false
  end
  if data.enchant_affix_none then
    return false
  end
  if data.enchant_affix_suitable_character_id_list and #data.enchant_affix_suitable_character_id_list > 0 then
    return false
  end
  return true
end

return SM_Common_CharacterEquipmentFilter
