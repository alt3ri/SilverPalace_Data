local DynamicUITest = _SP.LuaClass()

function DynamicUITest:OnConstruct(Module)
  self.Module = Module
end

function DynamicUITest:LoadUserWidgets(WidgetPanelList)
  self.Module.DynamicUITester = self
  self.UIWidgetAssetHandleList = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.Module, WidgetPanelList, self.Module.SubModulePath, self, self.OnUserWidgetLoadFinish)
end

function DynamicUITest:OnUserWidgetLoadFinish()
  self:CreateUserWidget()
end

function DynamicUITest:CreateUserWidget()
  self.UIControllerIDs = _SP.UIManager.UILoader:CreateUserWidget_Dynamic(self.UIWidgetAssetHandleList, true, self.Module, self.Module.ViewModelID, self, self.OnUserWidgetCreateFinish)
end

function DynamicUITest:OnUserWidgetCreateFinish()
end

function DynamicUITest:DestroyCreatedUserWidget()
  for _, ControllerID in pairs(self.UIControllerIDs) do
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID)
  end
end

return DynamicUITest
