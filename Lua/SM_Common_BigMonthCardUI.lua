local SM_Common_BigMonthCardUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BigMonthCardUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BigMonthCardUI/SMC_Common_BigMonthCardUI"):New()
SM_Common_BigMonthCardUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BigMonthCardUI/SL_Common_BigMonthCardUI"):New()

function SM_Common_BigMonthCardUI:OnInitialize(MainModuleConfig)
end

function SM_Common_BigMonthCardUI:OnUnInitialize()
end

function SM_Common_BigMonthCardUI:GetBigMonthCardModule()
  if not self.BigMonthCardModule then
    self.BigMonthCardModule = self:GetOtherSubModule("BigMonthCard")
  end
  return self.BigMonthCardModule
end

return SM_Common_BigMonthCardUI
