local SM_Common_SkipUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_SkipUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_SkipUI/SMC_Common_SkipUI"):New()
SM_Common_SkipUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_SkipUI/SL_Common_SkipUI"):New()

function SM_Common_SkipUI:OnConstruct(MainModuleConfig)
end

function SM_Common_SkipUI:OnInitialize(MainModuleConfig)
end

function SM_Common_SkipUI:OnUnInitialize()
end

function SM_Common_SkipUI:GetSkipSystem()
  return self:GetSubModuleSystem("SkipUI")
end

return SM_Common_SkipUI
