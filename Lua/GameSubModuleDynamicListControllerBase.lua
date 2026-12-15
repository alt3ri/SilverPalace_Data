local GameSubModuleDynamicListControllerBase = _SP.MakeClass("Module/ModuleBase/GameSubModuleDynamicControllerBase")

function GameSubModuleDynamicListControllerBase:SetWidgetLuaBindingValueByIndex(Index, KeyName, Value)
  self.ViewModel:SetWidgetLuaBindingValue(self.ControllerID, KeyName, Value)
end

function GameSubModuleDynamicListControllerBase:SetWidgetLuaBindingLocalizedTextByIndex(Index, KeyName, LocalizeID, LocalizeMark, ...)
  self.ViewModel:SetWidgetLuaBindingLocalizedText(self.ControllerID, KeyName, LocalizeID, LocalizeMark, ...)
end

function GameSubModuleDynamicListControllerBase:SetWidgetLuaBindingScenarioLocalizedByIndex(Index, KeyName, ScenarioID)
  self.ViewModel:SetWidgetLuaBindingScenarioLocalized(self.ControllerID, KeyName, ScenarioID)
end

function GameSubModuleDynamicListControllerBase:BindWidgetLuaBindingKeyToTargetKeyByIndex(Index, Key, TargetKey)
  self.ViewModel:BindWidgetLuaBindingKeyToTargetKey(self.ControllerID, Key, TargetKey)
end

return GameSubModuleDynamicListControllerBase
