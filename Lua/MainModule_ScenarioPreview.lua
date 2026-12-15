local MainModule_ScenarioPreview = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_ScenarioPreview.MainModuleConfig = _SP.MakeClass("Module/MainModule_ScenarioPreview/MainModuleConfig_ScenarioPreview"):New()
MainModule_ScenarioPreview.SubModuleListConfig = _SP.MakeClass("Module/MainModule_ScenarioPreview/SubModuleList_ScenarioPreview"):New()

function MainModule_ScenarioPreview:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_ScenarioPreview:OnConstruct()
end

function MainModule_ScenarioPreview:OnInitialize(FromModule, ToModule)
end

function MainModule_ScenarioPreview:OnUnInitialize()
end

return MainModule_ScenarioPreview
