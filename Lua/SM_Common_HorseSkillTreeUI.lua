local SM_Common_HorseSkillTreeUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContentUI)
SM_Common_HorseSkillTreeUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_HorseSkillTreeUI/SMC_Common_HorseSkillTreeUI"):New()
SM_Common_HorseSkillTreeUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_HorseSkillTreeUI/SL_Common_HorseSkillTreeUI"):New()

function SM_Common_HorseSkillTreeUI:OnConstruct(MainModuleConfig)
end

function SM_Common_HorseSkillTreeUI:OnInitialize(MainModuleConfig)
  self:SetTabWidgetName("UMG_VehicleTalTreeUI_InfoPlane")
end

function SM_Common_HorseSkillTreeUI:OnUnInitialize()
end

function SM_Common_HorseSkillTreeUI:GetMainFrameModule()
  return self:GetTabContainer()
end

return SM_Common_HorseSkillTreeUI
