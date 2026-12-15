local CharacterTrainingSystemBase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function CharacterTrainingSystemBase:GetOtherSubModule(sub_module_name)
  local training_module = self:GetTrainingModule()
  local data_system = nil ~= training_module and training_module:GetSubModuleSystem("Data") or nil
  local module_proxy = nil ~= data_system and data_system:GetModuleProxy(sub_module_name) or nil
  return module_proxy or CharacterTrainingSystemBase.Super.GetOtherSubModule(self, sub_module_name)
end

function CharacterTrainingSystemBase:GetTrainingModule()
  return self.ParentSubModule ~= nil and nil ~= self.ParentSubModule.GetTrainingModule and self.ParentSubModule:GetTrainingModule() or CharacterTrainingSystemBase.Super.GetOtherSubModule(self, "CharacterTraining")
end

function CharacterTrainingSystemBase:GetCurrentCharacterData()
  return self.ParentSubModule:GetCurrentCharacterData()
end

function CharacterTrainingSystemBase:GetCurrentCharacterInstID()
  return self.ParentSubModule:GetCurrentCharacterInstID()
end

function CharacterTrainingSystemBase:GetCurrentCharacterTableID()
  return self.ParentSubModule:GetCurrentCharacterTableID()
end

function CharacterTrainingSystemBase:GetCurrentCharacterIndex()
  return self.ParentSubModule:GetCurrentCharacterIndex()
end

function CharacterTrainingSystemBase:SwitchCharacter(inst_id, params)
  return self.ParentSubModule:SwitchCharacter(inst_id, params)
end

function CharacterTrainingSystemBase:SwitchFunction(training_func, params)
  return self.ParentSubModule:SwitchFunction(training_func, params)
end

function CharacterTrainingSystemBase:SwitchLastFunction(default_training_func, params)
  return self.ParentSubModule:SwitchLastFunction(default_training_func, params)
end

function CharacterTrainingSystemBase:SwitchCharacterAndFunction(inst_id, training_func, params)
  return self.ParentSubModule:SwitchCharacterAndFunction(inst_id, training_func, params)
end

function CharacterTrainingSystemBase:SwitchTab(training_tab, params)
  return self.ParentSubModule:SwitchTab(training_tab, params)
end

function CharacterTrainingSystemBase:OnTrainingTabOpen(character_data, training_func_current, training_func_before, params)
end

function CharacterTrainingSystemBase:OnCurrentCharacterChanged(character_data_current, character_data_before, params)
end

function CharacterTrainingSystemBase:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
end

function CharacterTrainingSystemBase:OnTrainingTabClose(character_data, training_func_current, training_func_before, params)
end

function CharacterTrainingSystemBase:OnRootSwitchPending(inst_id, training_func, params)
end

function CharacterTrainingSystemBase:OnRootSwitchPendingFinish(is_match, inst_id, training_func, params)
end

function CharacterTrainingSystemBase:OnTrainingTabPending(character_data, training_func_current, training_func_before, params)
end

function CharacterTrainingSystemBase:OnTrainingTabOpen_Base(character_data, training_func_current, training_func_before, params)
  self:OnTrainingTabOpen(character_data, training_func_current, training_func_before, params)
end

function CharacterTrainingSystemBase:OnCurrentCharacterChanged_Base(character_data_current, character_data_before, params)
  self:OnCurrentCharacterChanged(character_data_current, character_data_before, params)
end

function CharacterTrainingSystemBase:OnCurrentFunctionChanged_Base(training_func_current, training_func_before, params)
  self:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
end

function CharacterTrainingSystemBase:OnTrainingTabClose_Base(character_data, training_func_current, training_func_before, params)
  self:OnTrainingTabClose(character_data, training_func_current, training_func_before, params)
end

function CharacterTrainingSystemBase:OnRootSwitchPending_Base(inst_id, training_func, params)
  self:OnRootSwitchPending(inst_id, training_func, params)
end

function CharacterTrainingSystemBase:OnRootSwitchPendingFinish_Base(is_match, inst_id, training_func, params)
  self:OnRootSwitchPendingFinish(is_match, inst_id, training_func, params)
end

function CharacterTrainingSystemBase:OnTrainingTabPending_Base(character_data, training_func_current, training_func_before, params)
  self:OnTrainingTabPending(character_data, training_func_current, training_func_before, params)
end

return CharacterTrainingSystemBase
