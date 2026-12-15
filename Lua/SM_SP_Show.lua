local SM_SP_Show = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_SP_Show.SubModuleConfig = _SP.MakeClass("Module/MainModule_ScenarioPreview/SM_SP_Show/SMC_SP_Show"):New()
SM_SP_Show.SystemListConfig = _SP.MakeClass("Module/MainModule_ScenarioPreview/SM_SP_Show/SL_SP_Show"):New()

function SM_SP_Show:OnInitialize(MainModuleConfig)
  _SP.Logger.Log("============>SM_SP_Show:OnInitialize")
end

function SM_SP_Show:OnUnInitialize()
end

return SM_SP_Show
