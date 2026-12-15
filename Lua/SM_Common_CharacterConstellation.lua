local SM_Common_CharacterConstellation = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingModuleBase")
SM_Common_CharacterConstellation.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterConstellation/SMC_Common_CharacterConstellation"):New()
SM_Common_CharacterConstellation.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterConstellation/SL_Common_CharacterConstellation"):New()

function SM_Common_CharacterConstellation:OnInitialize(MainModuleConfig)
end

function SM_Common_CharacterConstellation:OnTrainingTabOpen(character_data, training_func, training_func_before, params)
  self:ReportCharacterConstellation(true, training_func, training_func_before)
end

function SM_Common_CharacterConstellation:OnTrainingTabClose(character_data, training_func_current, training_func_before, params)
  self:ReportCharacterConstellation(false, training_func_current, training_func_before)
end

function SM_Common_CharacterConstellation:OnUnInitialize()
end

function SM_Common_CharacterConstellation:ShowCharacterConstellationDetails(AwakenLevel)
  local DataSystem = self:GetSubModuleSystem("Data")
  if DataSystem then
    DataSystem:ShowCharacterConstellationDetails(AwakenLevel)
  end
end

function SM_Common_CharacterConstellation:ReportCharacterConstellation(is_enter, training_func_current, training_func_before)
  local ignore_training_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Select
  if is_enter and training_func_before == ignore_training_func or not is_enter and training_func_current == ignore_training_func then
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:ReportCharacterTraining("Click", "Constellation", is_enter and "Constellation_Enter" or "Constellation_Leave")
end

return SM_Common_CharacterConstellation
