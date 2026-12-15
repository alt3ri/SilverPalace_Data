local SM_Common_HomesteadButlerSkillUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_HomesteadButlerSkillUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_HomesteadButlerSkillUI/SMC_Common_HomesteadButlerSkillUI"):New()
SM_Common_HomesteadButlerSkillUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_HomesteadButlerSkillUI/SL_Common_HomesteadButlerSkillUI"):New()

function SM_Common_HomesteadButlerSkillUI:OnInitialize(MainModuleConfig)
end

function SM_Common_HomesteadButlerSkillUI:OnUnInitialize()
end

return SM_Common_HomesteadButlerSkillUI
