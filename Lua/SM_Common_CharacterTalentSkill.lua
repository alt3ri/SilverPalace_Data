local SM_Common_CharacterTalentSkill = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingModuleBase")
SM_Common_CharacterTalentSkill.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterTalentSkill/SMC_Common_CharacterTalentSkill"):New()
SM_Common_CharacterTalentSkill.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterTalentSkill/SL_Common_CharacterTalentSkill"):New()

function SM_Common_CharacterTalentSkill:OnConstruct(MainModuleConfig)
end

function SM_Common_CharacterTalentSkill:OnInitialize(MainModuleConfig)
end

function SM_Common_CharacterTalentSkill:OnTrainingTabOpen(character_data, training_func, training_func_before, params)
  self:ReportCharacterTalent(true, training_func, training_func_before)
  local DataSystem = self:GetSubModuleSystem("Data")
  if DataSystem then
    local bPreviewMaxLevel = self:GetIsPreviewMaxLevel()
    DataSystem:SetPreviewMaxLevel(bPreviewMaxLevel)
  end
end

function SM_Common_CharacterTalentSkill:OnTrainingTabClose(character_data, training_func_current, training_func_before, params)
  self:ReportCharacterTalent(false, training_func_current, training_func_before)
end

function SM_Common_CharacterTalentSkill:OnUnInitialize()
end

function SM_Common_CharacterTalentSkill:NeedAutoTickSystem()
  return true
end

function SM_Common_CharacterTalentSkill:GetIsPreviewMaxLevel()
  local CharacterIdentitySubModule = self:GetOtherSubModule("CharacterIdentity")
  if not CharacterIdentitySubModule then
    return false
  end
  return CharacterIdentitySubModule:GetIsPreviewMaxLevel()
end

function SM_Common_CharacterTalentSkill:SetIsPreviewMaxLevel(bPreviewMaxLevel)
  local CharacterIdentitySubModule = self:GetOtherSubModule("CharacterIdentity")
  if not CharacterIdentitySubModule then
    return
  end
  CharacterIdentitySubModule:SetIsPreviewMaxLevel(bPreviewMaxLevel)
  local DataSystem = self:GetSubModuleSystem("Data")
  if DataSystem then
    local bPreviewMaxLevel = self:GetIsPreviewMaxLevel()
    DataSystem:SetPreviewMaxLevel(bPreviewMaxLevel)
  end
end

function SM_Common_CharacterTalentSkill:ReportCharacterTalent(is_enter, training_func_current, training_func_before)
  local ignore_training_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Select
  if is_enter and training_func_before == ignore_training_func or not is_enter and training_func_current == ignore_training_func then
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:ReportCharacterTraining("Click", "Talent", is_enter and "Talent_Enter" or "Talent_Leave")
end

return SM_Common_CharacterTalentSkill
