local SM_Common_GameSettingCenter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_GameSettingCenter.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GameSettingCenter/SMC_Common_GameSettingCenter"):New()
SM_Common_GameSettingCenter.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GameSettingCenter/SL_Common_GameSettingCenter"):New()

function SM_Common_GameSettingCenter:OnConstruct()
end

function SM_Common_GameSettingCenter:OnInitialize(MainModuleConfig)
end

function SM_Common_GameSettingCenter:OnUnInitialize()
end

return SM_Common_GameSettingCenter
