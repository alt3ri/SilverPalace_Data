local s_CSM_SWM_ScenarioWidgetSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SWM_ScenarioWidgetSystem:OnConstruct()
  self.RegisteredController = {}
  self.PendingAddToSceneWidget = {}
  self.OnAddToSceneWidgetDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_SWM_ScenarioWidgetSystem:OnInitialize()
end

function s_CSM_SWM_ScenarioWidgetSystem:OnUnInitialize()
end

function s_CSM_SWM_ScenarioWidgetSystem:AddChildToScenarioSceneWidget(SceneComponentId, Controller)
  _SP.Logger.Log(string.format("s_CSM_SWM_ScenarioWidgetSystem:AddChildToScenarioSceneWidget - SceneComponentId=%s", tostring(SceneComponentId)))
  if not Controller then
    return
  end
  if not self.RegisteredController[SceneComponentId] then
    _SP.Logger.Log(string.format("s_CSM_SWM_ScenarioWidgetSystem:AddChildToScenarioSceneWidget - Controller not registered Pending Add, SceneComponentId=%s", tostring(SceneComponentId)))
    self.PendingAddToSceneWidget[SceneComponentId] = Controller
    return
  end
  if Controller.WidgetBP then
    _SP.Logger.Log(string.format("s_CSM_SWM_ScenarioWidgetSystem:AddChildToScenarioSceneWidget - Add UserWidget to Overlay, SceneComponentId=%s", tostring(SceneComponentId)))
    self.RegisteredController[SceneComponentId]:AddUserWidgetToOverlay(Controller.WidgetBP)
    self.OnAddToSceneWidgetDelegate:Broadcast(SceneComponentId)
  end
end

function s_CSM_SWM_ScenarioWidgetSystem:GetRegisteredController(SceneComponentId)
  return self.RegisteredController[SceneComponentId]
end

function s_CSM_SWM_ScenarioWidgetSystem:CancelPendingAddToSceneWidget(SceneComponentId)
  self.PendingAddToSceneWidget[SceneComponentId] = nil
end

function s_CSM_SWM_ScenarioWidgetSystem:UnRegisterScenarioSceneWidgetController(SceneComponentId)
  self.RegisteredController[SceneComponentId] = nil
  self:CancelPendingAddToSceneWidget(SceneComponentId)
end

function s_CSM_SWM_ScenarioWidgetSystem:RegisterScenarioSceneWidgetController(SceneComponentId, Controller)
  self.RegisteredController[SceneComponentId] = Controller
end

function s_CSM_SWM_ScenarioWidgetSystem:CheckPendingAddToSceneWidget(SceneComponentId)
  _SP.Logger.Log(string.format("s_CSM_SWM_ScenarioWidgetSystem:CheckPendingAddToSceneWidget - SceneComponentId=%s", tostring(SceneComponentId)))
  local Controller = self.PendingAddToSceneWidget[SceneComponentId]
  if Controller then
    self:CancelPendingAddToSceneWidget(SceneComponentId)
    self:AddChildToScenarioSceneWidget(SceneComponentId, Controller)
  end
end

function s_CSM_SWM_ScenarioWidgetSystem:RegisterOnAddToSceneWidgetDelegate(LuaObject, CallBack)
  return self.OnAddToSceneWidgetDelegate:Register(LuaObject, CallBack)
end

function s_CSM_SWM_ScenarioWidgetSystem:UnRegisterOnAddToSceneWidgetDelegate(RegisterID)
  self.OnAddToSceneWidgetDelegate:UnRegister(RegisterID)
end

return s_CSM_SWM_ScenarioWidgetSystem
