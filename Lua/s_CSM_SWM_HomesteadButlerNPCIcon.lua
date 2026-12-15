local s_CSM_SWM_HomesteadButlerNPCIcon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SWM_HomesteadButlerNPCIcon:OnConstruct(waitingList)
  self.WidgetControllers = {}
end

function s_CSM_SWM_HomesteadButlerNPCIcon:OnInitialize(waitingList)
end

function s_CSM_SWM_HomesteadButlerNPCIcon:OnInitializeNetworkData(waitingList)
end

function s_CSM_SWM_HomesteadButlerNPCIcon:OnActive()
end

function s_CSM_SWM_HomesteadButlerNPCIcon:OnClear(waitingList)
end

function s_CSM_SWM_HomesteadButlerNPCIcon:OnUnInitialize()
end

function s_CSM_SWM_HomesteadButlerNPCIcon:RegisterController(SceneWidgetComponentID, Controller)
  if self.WidgetControllers[SceneWidgetComponentID] ~= nil then
    _SP.Logger.LogWarn("Controller already exist, actor id: %d, widget path: %d", SceneWidgetComponentID, Controller.WidgetPath)
  end
  self.WidgetControllers[SceneWidgetComponentID] = Controller
end

function s_CSM_SWM_HomesteadButlerNPCIcon:UnregisterController(SceneWidgetComponentID)
  local WidgetControl = self.WidgetControllers[SceneWidgetComponentID]
  if WidgetControl then
    self.WidgetControllers[SceneWidgetComponentID] = nil
  end
end

function s_CSM_SWM_HomesteadButlerNPCIcon:SetAllControllersVisibleState(bVisible)
  for SceneWidgetComponentID, WidgetControl in pairs(self.WidgetControllers) do
    if WidgetControl.SetIconAndTextVisible then
      WidgetControl:SetIconAndTextVisible(bVisible)
    end
  end
end

return s_CSM_SWM_HomesteadButlerNPCIcon
