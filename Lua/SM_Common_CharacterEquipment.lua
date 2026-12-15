local SM_Common_CharacterEquipment = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingModuleBase")
SM_Common_CharacterEquipment.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterEquipment/SMC_Common_CharacterEquipment"):New()
SM_Common_CharacterEquipment.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterEquipment/SL_Common_CharacterEquipment"):New()

function SM_Common_CharacterEquipment:OnConstruct(MainModuleConfig)
  self:SetTabWidgetName("UMG_CharacterEquipment")
end

function SM_Common_CharacterEquipment:OnInitialize(MainModuleConfig)
  self._ceDataSystem = self:GetSubModuleSystem("CEData")
end

function SM_Common_CharacterEquipment:OnTrainingTabOpen(character_data, training_func, training_func_before, params)
  self:ReportCharacterEquipment(true, training_func, training_func_before)
  if type(params) == "number" then
    self._ceDataSystem:SetSelectEquipmentUid(params)
  end
end

function SM_Common_CharacterEquipment:OnTrainingTabClose(character_data, training_func_current, training_func_before, params)
  self:ReportCharacterEquipment(false, training_func_current, training_func_before)
end

function SM_Common_CharacterEquipment:OnUnInitialize()
end

function SM_Common_CharacterEquipment:GetAttributeIconPath()
  return self.SubModuleConfig.IconPath.AttributeIconPath
end

function SM_Common_CharacterEquipment:OnGetIdentityData(IdentityID)
  return self._ceDataSystem:OnGetIdentityData(IdentityID)
end

function SM_Common_CharacterEquipment:OnGetSuitList()
  return self._ceDataSystem:OnGetSuitList()
end

function SM_Common_CharacterEquipment:OnGetSelectEquipmentUid()
  return self._ceDataSystem:GetSelectEquipmentUid()
end

function SM_Common_CharacterEquipment:OnSetSelectEquipmentUid(SuitID)
  self._ceDataSystem:SetSelectEquipmentUid(SuitID)
end

function SM_Common_CharacterEquipment:OnBuildAttributeData(OutAttributeBriefData)
  return self._ceDataSystem:OnBuildAttributeData(OutAttributeBriefData)
end

function SM_Common_CharacterEquipment:GetEquipEnhanceMatItemList()
  return self._ceDataSystem:GetEquipEnhanceMatItemList()
end

function SM_Common_CharacterEquipment:RegisterEquipRefineListChangedDelegate(lua_object, callback, ...)
  return self._ceDataSystem:RegisterEquipRefineListChangedDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterEquipment:UnRegisterEquipRefineListChangedDelegate(bind_id)
  self._ceDataSystem:UnRegisterEquipRefineListChangedDelegate(bind_id)
end

function SM_Common_CharacterEquipment:SetChooseItemList(itemList)
  self._ceDataSystem:SetChooseItemList(itemList)
end

function SM_Common_CharacterEquipment:SetAutoInsertItemList(itemList)
  self._ceDataSystem:SetAutoInsertItemList(itemList)
end

function SM_Common_CharacterEquipment:GetMaterialCostList()
  return self._ceDataSystem:GetMaterialCostList()
end

function SM_Common_CharacterEquipment:RegisterEquipCostListVisChangedDelegate(lua_object, callback, ...)
  return self._ceDataSystem:RegisterEquipCostListVisChangedDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterEquipment:UnRegisterEquipCostListVisChangedDelegate(bind_id)
  self._ceDataSystem:UnRegisterEquipCostListVisChangedDelegate(bind_id)
end

function SM_Common_CharacterEquipment:OnShowEquipRefineCostList(isShow)
  return self._ceDataSystem:OnShowEquipRefineCostList(isShow)
end

function SM_Common_CharacterEquipment:ReportCharacterEquipment(is_enter, training_func_current, training_func_before)
  local ignore_training_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Select
  if is_enter and training_func_before == ignore_training_func or not is_enter and training_func_current == ignore_training_func then
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:ReportCharacterTraining("Click", "Equipment_System", is_enter and "Equipment_Enter" or "Equipment_Leave")
end

return SM_Common_CharacterEquipment
