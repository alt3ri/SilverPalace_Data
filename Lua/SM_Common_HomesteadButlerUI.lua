local SM_Common_HomesteadButlerUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_HomesteadButlerUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_HomesteadButlerUI/SMC_Common_HomesteadButlerUI"):New()
SM_Common_HomesteadButlerUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_HomesteadButlerUI/SL_Common_HomesteadButlerUI"):New()

function SM_Common_HomesteadButlerUI:OnConstruct()
  self.SysHBUI = self:GetSubModuleSystem("SysButlerUI")
end

function SM_Common_HomesteadButlerUI:OnInitialize(MainModuleConfig)
end

function SM_Common_HomesteadButlerUI:OnUnInitialize()
end

return SM_Common_HomesteadButlerUI
