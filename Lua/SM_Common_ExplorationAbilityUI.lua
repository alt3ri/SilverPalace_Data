local SM_Common_ExplorationAbilityUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ExplorationAbilityUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ExplorationAbilityUI/SMC_Common_ExplorationAbilityUI"):New()
SM_Common_ExplorationAbilityUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ExplorationAbilityUI/SL_Common_ExplorationAbilityUI"):New()

function SM_Common_ExplorationAbilityUI:OnInitialize(MainModuleConfig)
  self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ExplorationAbilityUI,
    WidgetName = "UMG_ExplorationAbility_Main"
  })
end

function SM_Common_ExplorationAbilityUI:OnUnInitialize()
end

return SM_Common_ExplorationAbilityUI
