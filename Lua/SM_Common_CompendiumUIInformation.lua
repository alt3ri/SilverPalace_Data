local SM_Common_CompendiumUIInformation = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CompendiumUIInformation.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CompendiumUI/SubModule_CompendiumUIInformation/SMC_Common_CompendiumUIInformation"):New()
SM_Common_CompendiumUIInformation.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CompendiumUI/SubModule_CompendiumUIInformation/SL_Common_CompendiumUIInformation"):New()

function SM_Common_CompendiumUIInformation:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CompendiumUIInformation,
    WidgetName = "UMG_CompendiumUI_Information"
  })
end

function SM_Common_CompendiumUIInformation:OnUnInitialize()
end

function SM_Common_CompendiumUIInformation:OnSystemFunctionActive(Params, SystemFunctionType)
  local SwitcherParams = Params.SwitcherParams
  local CompendiumID = SwitcherParams and SwitcherParams.CompendiumID or nil
  local CompendiumUIInformationSystem = self:GetSubModuleSystem("CompendiumUIInformationSystem")
  if CompendiumUIInformationSystem then
    CompendiumUIInformationSystem:SetPriorityCompendiumID(CompendiumID)
    CompendiumUIInformationSystem:BuildInformationDataList()
    self:OpenWidget("UMG_CompendiumUI_Information")
  end
end

return SM_Common_CompendiumUIInformation
