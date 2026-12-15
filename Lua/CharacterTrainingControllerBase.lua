local CharacterTrainingControllerBase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function CharacterTrainingControllerBase:OnExitKeyExecute(bExitFromKey)
  if nil ~= bExitFromKey then
    self.bExitFromKey = bExitFromKey
  else
    self.bExitFromKey = true
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return true
  end
  if training_module:IsCurrentRootTrainingFunction() then
    local controller = training_module.ViewModel:GetWidgetLuaObject(training_module:GetMainFrameWidgetName())
    if nil ~= controller then
      controller:OnExitKeyExecute()
    end
  else
    training_module:SwitchLastFunction()
  end
  return true
end

function CharacterTrainingControllerBase:GetOtherSubModule(sub_module_name)
  local training_module = self:GetTrainingModule()
  local data_system = nil ~= training_module and training_module:GetSubModuleSystem("Data") or nil
  local module_proxy = nil ~= data_system and data_system:GetModuleProxy(sub_module_name) or nil
  return module_proxy or CharacterTrainingControllerBase.Super.GetOtherSubModule(self, sub_module_name)
end

function CharacterTrainingControllerBase:GetTrainingModule()
  return self.ParentSubModule ~= nil and nil ~= self.ParentSubModule.GetTrainingModule and self.ParentSubModule:GetTrainingModule() or CharacterTrainingControllerBase.Super.GetOtherSubModule(self, "CharacterTraining")
end

function CharacterTrainingControllerBase:GetCurrentCharacterData()
  return self.ParentSubModule:GetCurrentCharacterData()
end

function CharacterTrainingControllerBase:GetCurrentCharacterInstID()
  return self.ParentSubModule:GetCurrentCharacterInstID()
end

function CharacterTrainingControllerBase:GetCurrentCharacterTableID()
  return self.ParentSubModule:GetCurrentCharacterTableID()
end

function CharacterTrainingControllerBase:GetCurrentCharacterIndex()
  return self.ParentSubModule:GetCurrentCharacterIndex()
end

function CharacterTrainingControllerBase:SwitchCharacter(inst_id, params)
  return self.ParentSubModule:SwitchCharacter(inst_id, params)
end

function CharacterTrainingControllerBase:SwitchFunction(training_func, params)
  return self.ParentSubModule:SwitchFunction(training_func, params)
end

function CharacterTrainingControllerBase:SwitchLastFunction(default_training_func, params)
  return self.ParentSubModule:SwitchLastFunction(default_training_func, params)
end

function CharacterTrainingControllerBase:SwitchCharacterAndFunction(inst_id, training_func, params)
  return self.ParentSubModule:SwitchCharacterAndFunction(inst_id, training_func, params)
end

function CharacterTrainingControllerBase:SwitchTab(training_tab, params)
  return self.ParentSubModule:SwitchTab(training_tab, params)
end

function CharacterTrainingControllerBase:OnTrainingTabOpen(character_data, training_func_current, training_func_before, params)
end

function CharacterTrainingControllerBase:OnCurrentCharacterChanged(character_data_current, character_data_before, params)
end

function CharacterTrainingControllerBase:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
end

function CharacterTrainingControllerBase:OnTrainingTabClose(character_data, training_func_current, training_func_before, params)
end

function CharacterTrainingControllerBase:OnRootSwitchPending(inst_id, training_func, params)
end

function CharacterTrainingControllerBase:OnRootSwitchPendingFinish(is_match, inst_id, training_func, params)
end

function CharacterTrainingControllerBase:OnTrainingTabPending(character_data, training_func_current, training_func_before, params)
end

function CharacterTrainingControllerBase:OnTrainingTabOpen_Base(character_data, training_func_current, training_func_before, params)
  self:OnTrainingTabOpen(character_data, training_func_current, training_func_before, params)
end

function CharacterTrainingControllerBase:OnCurrentCharacterChanged_Base(character_data_current, character_data_before, params)
  self:OnCurrentCharacterChanged(character_data_current, character_data_before, params)
end

function CharacterTrainingControllerBase:OnCurrentFunctionChanged_Base(training_func_current, training_func_before, params)
  self:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
end

function CharacterTrainingControllerBase:OnTrainingTabClose_Base(character_data, training_func_current, training_func_before, params)
  self:OnTrainingTabClose(character_data, training_func_current, training_func_before, params)
end

function CharacterTrainingControllerBase:OnRootSwitchPending_Base(inst_id, training_func, params)
  self:OnRootSwitchPending(inst_id, training_func, params)
end

function CharacterTrainingControllerBase:OnRootSwitchPendingFinish_Base(is_match, inst_id, training_func, params)
  self:OnRootSwitchPendingFinish(is_match, inst_id, training_func, params)
end

function CharacterTrainingControllerBase:OnTrainingTabPending_Base(character_data, training_func_current, training_func_before, params)
  self:OnTrainingTabPending(character_data, training_func_current, training_func_before, params)
end

return CharacterTrainingControllerBase
