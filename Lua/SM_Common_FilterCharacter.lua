local SM_Common_FilterCharacter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_FilterCharacter.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FilterCharacter/SMC_Common_FilterCharacter"):New()
SM_Common_FilterCharacter.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FilterCharacter/SL_Common_FilterCharacter"):New()

function SM_Common_FilterCharacter:OnInitialize(MainModuleConfig)
  self.DataSystem = self:GetSubModuleSystem("FilterCharacter")
end

function SM_Common_FilterCharacter:OnUnInitialize()
end

function SM_Common_FilterCharacter:TryExitSystem()
  self.DataSystem:TryExitSystem()
end

function SM_Common_FilterCharacter:OnGetLuaObject()
  return self.DataSystem:OnGetLuaObject()
end

function SM_Common_FilterCharacter:OnGetEntryType()
  return self.DataSystem:OnGetEntryType()
end

function SM_Common_FilterCharacter:OnGetFunction()
  return self.DataSystem:OnGetFunction()
end

return SM_Common_FilterCharacter
