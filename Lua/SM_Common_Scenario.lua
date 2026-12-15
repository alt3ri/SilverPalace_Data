local ScenarioSafeRect = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Utility/ScenarioSafeRect")
local SM_Common_Scenario = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_Scenario.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/SMC_Common_Scenario"):New()
SM_Common_Scenario.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/SL_Common_Scenario"):New()
SM_Common_Scenario.SafeRect = ScenarioSafeRect.New(SM_Common_Scenario.SubModuleConfig.ScenarioShowAspect, SM_Common_Scenario.SubModuleConfig.ScenarioSafeAspect)

function SM_Common_Scenario:OnInitialize(MainModuleConfig)
  _SP.Logger.Log("============>SM_Common_Scenario:OnInitialize")
end

function SM_Common_Scenario:NeedAutoTickSystem()
  return true
end

function SM_Common_Scenario:OnUnInitialize()
end

return SM_Common_Scenario
