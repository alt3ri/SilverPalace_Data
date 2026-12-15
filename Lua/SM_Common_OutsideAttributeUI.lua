local SM_Common_OutsideAttributeUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_OutsideAttributeUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_OutsideAttributeUI/SMC_Common_OutsideAttributeUI"):New()
SM_Common_OutsideAttributeUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_OutsideAttributeUI/SL_Common_OutsideAttributeUI"):New()

function SM_Common_OutsideAttributeUI:OnConstruct(MainModuleConfig)
end

function SM_Common_OutsideAttributeUI:OnInitialize(MainModuleConfig)
end

function SM_Common_OutsideAttributeUI:OnUnInitialize()
end

return SM_Common_OutsideAttributeUI
