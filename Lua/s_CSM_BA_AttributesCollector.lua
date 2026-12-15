local s_CSM_BA_AttributesCollector = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BA_AttributesCollector:CollectTeamAttributesModify()
  return {}
end

function s_CSM_BA_AttributesCollector:CollectCharactersAttributes(character_inst_id_list)
  local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PDDModule then
    _SP.Logger.LogError("SubModule_BattleAttribute.s_CSM_BA_AttributesCollector:PlayerDetailDataModule is nil, make sure the module is loaded before this module start to initialize")
    return {}
  end
  local result = {}
  local characterAttributes = PDDModule:GetCharacterAttributes(character_inst_id_list)
  for _, inst_id in pairs(character_inst_id_list) do
    if 0 ~= inst_id then
      result[inst_id] = {}
      if characterAttributes and nil ~= characterAttributes[inst_id] then
        result[inst_id].battleAttributeData = characterAttributes[inst_id]
      else
        _SP.Logger.LogWarn("SubModule_BattleAttribute.s_CSM_BA_AttributesCollector:CharacterAttributes is nil, characterID: %q", inst_id)
      end
    end
  end
  for _, inst_id in pairs(character_inst_id_list) do
    if 0 ~= inst_id then
      local skillGrowthData = PDDModule:GetCharacterSkillDataForBattle(inst_id)
      if nil == result[inst_id] then
        result[inst_id] = {}
      end
      result[inst_id].skillGrowthData = skillGrowthData
    end
  end
  return result
end

function s_CSM_BA_AttributesCollector:OnConstruct(waitingList)
end

function s_CSM_BA_AttributesCollector:OnInitialize(waitingList)
  local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PDDModule then
    _SP.Logger.LogError("SubModule_BattleAttribute.s_CSM_BA_AttributesCollector:PlayerDetailDataModule is nil, make sure the module is loaded before this module start to initialize")
    return
  end
  self.CharacterDataSystem = PDDModule:GetSubModuleSystem("CharacterData")
  if nil == self.CharacterDataSystem then
    _SP.Logger.LogWarn("SubModule_BattleAttribute.s_CSM_BA_AttributesCollector:CharacterDataSystem is nil.")
  end
end

function s_CSM_BA_AttributesCollector:OnInitializeNetworkData(waitingList)
end

function s_CSM_BA_AttributesCollector:OnActive()
end

function s_CSM_BA_AttributesCollector:OnClear(waitingList)
end

function s_CSM_BA_AttributesCollector:OnUnInitialize()
end

function s_CSM_BA_AttributesCollector:CalculateAttributeAddition(BaseAttributeInfo, StatFormulaType)
  if StatFormulaType == _SP.DataManager.DataEnumTypeConfig.CharacterAttributeStatFormulaEnumeration.base_attribute_out_of_combat_formula or StatFormulaType == _SP.DataManager.DataEnumTypeConfig.CharacterAttributeStatFormulaEnumeration.base_attribute_in_combat_formula then
  elseif StatFormulaType == _SP.DataManager.DataEnumTypeConfig.CharacterAttributeStatFormulaEnumeration.point_value_bonus_attribute_formula then
  elseif StatFormulaType == _SP.DataManager.DataEnumTypeConfig.CharacterAttributeStatFormulaEnumeration.point_and_percentage_bonus_attribute_formula then
  elseif StatFormulaType == _SP.DataManager.DataEnumTypeConfig.CharacterAttributeStatFormulaEnumeration.Accumulated then
  end
  return InitData
end

return s_CSM_BA_AttributesCollector
