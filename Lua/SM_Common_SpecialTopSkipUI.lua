local SM_Common_SpecialTopSkipUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_SpecialTopSkipUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SpecialTopSkipUI/SMC_Common_SpecialTopSkipUI"):New()
SM_Common_SpecialTopSkipUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SpecialTopSkipUI/SL_Common_SpecialTopSkipUI"):New()

function SM_Common_SpecialTopSkipUI:OnConstruct(MainModuleConfig)
end

function SM_Common_SpecialTopSkipUI:OnInitialize(MainModuleConfig)
end

function SM_Common_SpecialTopSkipUI:OnUnInitialize()
end

function SM_Common_SpecialTopSkipUI:GetSkipSystem()
  return self:GetSubModuleSystem("SpecialTopSkipUI")
end

function SM_Common_SpecialTopSkipUI:OverrideSkipCallback(LuaObject, CallBack)
  self:GetSkipSystem():OverrideSkipCallback(LuaObject, CallBack)
end

function SM_Common_SpecialTopSkipUI:ShowSkipUI()
  self:GetSkipSystem():ShowSkipWidget()
end

function SM_Common_SpecialTopSkipUI:HideSkipUI()
  self:GetSkipSystem():HideSkipWidget()
end

return SM_Common_SpecialTopSkipUI
