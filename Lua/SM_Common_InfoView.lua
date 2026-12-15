local SM_Common_InfoView = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_InfoView.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_InfoView/SMC_Common_InfoView"):New()
SM_Common_InfoView.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_InfoView/SL_Common_InfoView"):New()

function SM_Common_InfoView:OnConstruct(MainModuleConfig)
end

function SM_Common_InfoView:OnInitialize(MainModuleConfig)
end

function SM_Common_InfoView:OnUnInitialize()
end

return SM_Common_InfoView
