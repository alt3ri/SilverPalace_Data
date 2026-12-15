local SM_Common_FilterGem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_FilterGem.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FilterGem/SMC_Common_FilterGem"):New()
SM_Common_FilterGem.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FilterGem/SL_Common_FilterGem"):New()

function SM_Common_FilterGem:OnInitialize(MainModuleConfig)
  self.DataSystem = self:GetSubModuleSystem("FilterGem")
end

function SM_Common_FilterGem:OnUnInitialize()
end

function SM_Common_FilterGem:TryExitSystem()
  self.DataSystem:TryExitSystem()
end

function SM_Common_FilterGem:GetArgs()
  return self.DataSystem:GetArgs()
end

return SM_Common_FilterGem
