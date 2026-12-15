local SM_Common_HorseDataUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContentUI)
SM_Common_HorseDataUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_HorseDataUI/SMC_Common_HorseDataUI"):New()
SM_Common_HorseDataUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_HorseDataUI/SL_Common_HorseDataUI"):New()

function SM_Common_HorseDataUI:OnConstruct(MainModuleConfig)
end

function SM_Common_HorseDataUI:OnInitialize(MainModuleConfig)
  self:SetTabWidgetName("UMG_VehicleOverviewUI_Panel")
end

function SM_Common_HorseDataUI:OnUnInitialize()
end

function SM_Common_HorseDataUI:GetMainFrameModule()
  return self:GetTabContainer()
end

return SM_Common_HorseDataUI
