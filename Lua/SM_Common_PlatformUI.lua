local SM_Common_PlatformUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_PlatformUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PlatformUI/SMC_Common_PlatformUI"):New()
SM_Common_PlatformUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PlatformUI/SL_Common_PlatformUI"):New()

function SM_Common_PlatformUI:OnInitialize(MainModuleConfig)
end

function SM_Common_PlatformUI:OnUnInitialize()
end

function SM_Common_PlatformUI:RequestOperationUIController(OperationUIName, LuaObject, Callback, ...)
  local OperationTipSystem = self:GetSubModuleSystem("OperationTip")
  if OperationTipSystem then
    OperationTipSystem:RequestOperationUIController(OperationUIName, LuaObject, Callback, ...)
  end
end

function SM_Common_PlatformUI:RequestTabUIController(TabUIConfigName, LuaObject, Callback, ...)
  local TabSystem = self:GetSubModuleSystem("Tab")
  if TabSystem then
    TabSystem:RequestTabUIController(TabUIConfigName, LuaObject, Callback, ...)
  end
end

function SM_Common_PlatformUI:GetWidgetController(WidgetTypeName, WidgetBP, ...)
  local GenerateWidgetControllerSystem = self:GetSubModuleSystem("GenerateWidgetController")
  if GenerateWidgetControllerSystem then
    return GenerateWidgetControllerSystem:GetWidgetController(WidgetTypeName, WidgetBP, ...)
  end
end

function SM_Common_PlatformUI:GetActivityTitleCountdownColor()
  return self.SubModuleConfig.CountdownColor
end

return SM_Common_PlatformUI
