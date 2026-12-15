local SM_Common_CompendiumUIEquipment = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CompendiumUIEquipment.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CompendiumUI/SubModule_CompendiumUIEquipment/SMC_Common_CompendiumUIEquipment"):New()
SM_Common_CompendiumUIEquipment.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CompendiumUI/SubModule_CompendiumUIEquipment/SL_Common_CompendiumUIEquipment"):New()

function SM_Common_CompendiumUIEquipment:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CompendiumUIEquipment,
    WidgetName = "UMG_CompendiumUI_Equipment"
  })
end

function SM_Common_CompendiumUIEquipment:OnUnInitialize()
end

return SM_Common_CompendiumUIEquipment
