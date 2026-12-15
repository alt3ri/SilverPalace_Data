local SM_Common_CompendiumUIBook = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CompendiumUIBook.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CompendiumUI/SubModule_CompendiumUIBook/SM_Common_CompendiumUIBook/SMC_Common_CompendiumUIBook"):New()
SM_Common_CompendiumUIBook.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CompendiumUI/SubModule_CompendiumUIBook/SL_Common_CompendiumUIBook"):New()

function SM_Common_CompendiumUIBook:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CompendiumUIBook,
    WidgetName = "UMG_CompendiumUI_Book"
  })
end

function SM_Common_CompendiumUIBook:OnUnInitialize()
end

function SM_Common_CompendiumUIBook:JumpToRelatedCompendium(CompendiumID, CompendiumType)
  local SystemFunctionTypeList = self.SubModuleConfig.SystemTypeList[CompendiumType] and {
    self.SubModuleConfig.SystemTypeList[CompendiumType]
  } or nil
  if SystemFunctionTypeList then
    self.HandleProxy:SetSwitcherParams(SystemFunctionTypeList[1], {CompendiumID = CompendiumID})
    self.HandleProxy:SetSystemFunctionActive(SystemFunctionTypeList)
  end
end

return SM_Common_CompendiumUIBook
