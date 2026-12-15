local s_CSM_PUI_GenerateWidgetController = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PUI_GenerateWidgetController:OnConstruct(waitingList)
  self.ControllerID = 1
  self.WidgetControllerMap = {}
end

function s_CSM_PUI_GenerateWidgetController:OnInitialize(waitingList)
  self.IconLoader = _SP.UIManager:CreateIconLoader("GenerateWidgetController")
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function s_CSM_PUI_GenerateWidgetController:OnUnInitialize()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
  self:ClearAllController()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function s_CSM_PUI_GenerateWidgetController:OnActive()
end

function s_CSM_PUI_GenerateWidgetController:OnClear(waitingList)
end

function s_CSM_PUI_GenerateWidgetController:OnInputDeviceChanged(InInputDeviceType)
  for _, Controller in pairs(self.WidgetControllerMap) do
    if Controller.bNeedCheckInputDevice then
      Controller:OnInputDeviceChanged(InInputDeviceType)
    end
  end
end

function s_CSM_PUI_GenerateWidgetController:ClearAllController()
  for ControllerID, Controller in pairs(self.WidgetControllerMap) do
    self:ClearControllerByID(ControllerID)
  end
end

function s_CSM_PUI_GenerateWidgetController:ClearControllerByID(ControllerID)
  local Controller = self.WidgetControllerMap[ControllerID]
  if Controller then
    Controller:OnDestruct()
    self.WidgetControllerMap[ControllerID] = nil
  end
end

function s_CSM_PUI_GenerateWidgetController:GetWidgetController(WidgetTypeName, WidgetBP, ...)
  local Config = self.SubModuleConfig.WidgetControllerConfig[WidgetTypeName]
  if not Config then
    _SP.Logger.LogWarn("s_CSM_PUI_GenerateWidgetController:GetWidgetController Config is nil", WidgetTypeName)
    return nil
  end
  if not WidgetBP then
    _SP.Logger.LogWarn("s_CSM_PUI_GenerateWidgetController:GetWidgetController WidgetBP is nil", WidgetTypeName)
    return nil
  end
  local ControllerID = self.ControllerID
  self.ControllerID = self.ControllerID + 1
  local Controller = _SP.MakeClass(Config.LuaFilePath).New(ControllerID, WidgetBP, self, ...)
  if Controller and Controller.bNeedCheckInputDevice then
    Controller:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  end
  self.WidgetControllerMap[ControllerID] = Controller
  return Controller
end

function s_CSM_PUI_GenerateWidgetController:LoadIcon(IconPath, LuaObject, Callback, ...)
  return self.IconLoader:LoadIcon(IconPath, LuaObject, Callback, ...)
end

function s_CSM_PUI_GenerateWidgetController:LoadIconList(IconPathList, LuaObject, Callback, ...)
  return self.IconLoader:LoadIconList(IconPathList, LuaObject, Callback, ...)
end

function s_CSM_PUI_GenerateWidgetController:ReleaseHandle(Handle)
  self.IconLoader:ReleaseHandle(Handle)
end

return s_CSM_PUI_GenerateWidgetController
