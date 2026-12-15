local SM_Common_FilterCharacterMotive = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_FilterCharacterMotive.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_FilterCharacterMotive/SMC_Common_FilterCharacterMotive"):New()
SM_Common_FilterCharacterMotive.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_FilterCharacterMotive/SL_Common_FilterCharacterMotive"):New()

function SM_Common_FilterCharacterMotive:OnInitialize(MainModuleConfig)
  self.DataSystem = self:GetSubModuleSystem("Data")
end

function SM_Common_FilterCharacterMotive:OnUnInitialize()
end

function SM_Common_FilterCharacterMotive:TryExitSystem()
  self.DataSystem:TryExitSystem()
end

function SM_Common_FilterCharacterMotive:OnGetCurInstID()
  return self.DataSystem:OnGetCurInstID()
end

function SM_Common_FilterCharacterMotive:OnGetLuaObject()
  return self.DataSystem:OnGetLuaObject()
end

function SM_Common_FilterCharacterMotive:OnGetIsBag()
  return self.DataSystem:OnGetIsBag()
end

function SM_Common_FilterCharacterMotive:OnGetFunction()
  return self.DataSystem:OnGetFunction()
end

return SM_Common_FilterCharacterMotive
