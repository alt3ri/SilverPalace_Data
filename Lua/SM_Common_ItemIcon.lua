local SM_Common_ItemIcon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_ItemIcon.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ItemIcon/SMC_Common_ItemIcon"):New()
SM_Common_ItemIcon.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ItemIcon/SL_Common_ItemIcon"):New()

function SM_Common_ItemIcon:OnInitialize(MainModuleConfig)
end

function SM_Common_ItemIcon:OnUnInitialize()
end

return SM_Common_ItemIcon
