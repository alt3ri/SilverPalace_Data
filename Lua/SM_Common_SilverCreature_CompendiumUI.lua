local SM_Common_SilverCreature_CompendiumUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_SilverCreature_CompendiumUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_SilverCreature_CompendiumUI/SMC_Common_SilverCreature_CompendiumUI"):New()
SM_Common_SilverCreature_CompendiumUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_SilverCreature_CompendiumUI/SL_Common_SilverCreature_CompendiumUI"):New()

function SM_Common_SilverCreature_CompendiumUI:OnConstruct(MainModuleConfig)
end

function SM_Common_SilverCreature_CompendiumUI:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SilverCreatureCompendiumUI,
    WidgetName = "UMG_CompendiumUI_Information"
  })
end

function SM_Common_SilverCreature_CompendiumUI:OnUnInitialize()
end

return SM_Common_SilverCreature_CompendiumUI
