local SM_Common_BalatroEntranceUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BalatroEntranceUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BalatroEntranceUI/SMC_Common_BalatroEntranceUI"):New()
SM_Common_BalatroEntranceUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BalatroEntranceUI/SL_Common_BalatroEntranceUI"):New()

function SM_Common_BalatroEntranceUI:OnConstruct(MainModuleConfig)
end

function SM_Common_BalatroEntranceUI:OnInitialize(MainModuleConfig)
  self.BalatroEntranceUISystem = self:GetSubModuleSystem("BalatroEntranceUI")
end

function SM_Common_BalatroEntranceUI:OnUnInitialize()
end

function SM_Common_BalatroEntranceUI:GetBalatroEntranceUISystem()
  return self.BalatroEntranceUISystem
end

return SM_Common_BalatroEntranceUI
