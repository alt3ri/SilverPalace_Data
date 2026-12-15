local SM_Common_ConfirmAndPauseUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_ConfirmAndPauseUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ConfirmAndPauseUI/SMC_Common_ConfirmAndPauseUI"):New()
SM_Common_ConfirmAndPauseUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ConfirmAndPauseUI/SL_Common_ConfirmAndPauseUI"):New()

function SM_Common_ConfirmAndPauseUI:OnConstruct(MainModuleConfig)
end

function SM_Common_ConfirmAndPauseUI:OnInitialize(MainModuleConfig)
end

function SM_Common_ConfirmAndPauseUI:OnUnInitialize()
end

return SM_Common_ConfirmAndPauseUI
