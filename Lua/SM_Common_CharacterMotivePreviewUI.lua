local SM_Common_CharacterMotivePreviewUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CharacterMotivePreviewUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterMotivePreviewUI/SMC_Common_CharacterMotivePreviewUI"):New()
SM_Common_CharacterMotivePreviewUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterMotivePreviewUI/SL_Common_CharacterMotivePreviewUI"):New()

function SM_Common_CharacterMotivePreviewUI:OnInitialize(MainModuleConfig)
end

function SM_Common_CharacterMotivePreviewUI:OnUnInitialize()
end

return SM_Common_CharacterMotivePreviewUI
