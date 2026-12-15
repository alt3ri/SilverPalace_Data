local SM_Common_PlayerControl = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_PlayerControl.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_PlayerControl/SMC_Common_PlayerControl"):New()
SM_Common_PlayerControl.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_PlayerControl/SL_Common_PlayerControl"):New()

function SM_Common_PlayerControl:OnInitialize(MainModuleConfig)
end

function SM_Common_PlayerControl:OnUnInitialize()
end

return SM_Common_PlayerControl
