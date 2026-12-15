local s_CSM_SWM_NavigationPOIWidgetSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SWM_NavigationPOIWidgetSystem:OnConstruct()
  self.RegisteredControllerMap = {}
  self.IconPathBySceneWidgetComponentID = {}
end

function s_CSM_SWM_NavigationPOIWidgetSystem:OnInitialize()
end

function s_CSM_SWM_NavigationPOIWidgetSystem:OnUnInitialize()
end

function s_CSM_SWM_NavigationPOIWidgetSystem:RegisterController(SceneWidgetComponentID, Controller)
  self.RegisteredControllerMap[SceneWidgetComponentID] = Controller
end

function s_CSM_SWM_NavigationPOIWidgetSystem:UnregisterController(SceneWidgetComponentID)
  self.RegisteredControllerMap[SceneWidgetComponentID] = nil
end

function s_CSM_SWM_NavigationPOIWidgetSystem:UpdateIcon(SceneWidgetComponentID, IconPath)
  if self.RegisteredControllerMap[SceneWidgetComponentID] then
    self.RegisteredControllerMap[SceneWidgetComponentID]:SetIcon(IconPath)
  end
  self.IconPathBySceneWidgetComponentID[SceneWidgetComponentID] = IconPath
end

function s_CSM_SWM_NavigationPOIWidgetSystem:UpdateVisibleByAnimation(SceneWidgetComponentID, bVisible)
  if self.RegisteredControllerMap[SceneWidgetComponentID] then
    self.RegisteredControllerMap[SceneWidgetComponentID]:SetVisibleByAnimation(bVisible)
  end
end

function s_CSM_SWM_NavigationPOIWidgetSystem:GetIconPath(SceneWidgetComponentID)
  return self.IconPathBySceneWidgetComponentID[SceneWidgetComponentID]
end

return s_CSM_SWM_NavigationPOIWidgetSystem
