local s_CSM_SWM_ScenarioNPCWidgetSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SWM_ScenarioNPCWidgetSystem:OnConstruct()
end

function s_CSM_SWM_ScenarioNPCWidgetSystem:OnInitialize()
  self.RegisteredNPCBubbleWidgetController = {}
  if self.ParentSubModule.MainModule.SubModules.ScenarioModule then
    self.ScenarioSystem = self.ParentSubModule.MainModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  end
  self.bShowDPlayerWidget = true
end

function s_CSM_SWM_ScenarioNPCWidgetSystem:OnUnInitialize()
  self.RegisteredNPCBubbleWidgetController = nil
  self.ScenarioSystem = nil
end

function s_CSM_SWM_ScenarioNPCWidgetSystem:OnWorldStateEnterDialogue()
  self.bShowDPlayerWidget = false
  self:OnScenarioPlayUpdate()
end

function s_CSM_SWM_ScenarioNPCWidgetSystem:OnWorldStateLeaveDialogue()
  self.bShowDPlayerWidget = true
  self:OnScenarioPlayUpdate()
end

function s_CSM_SWM_ScenarioNPCWidgetSystem:OnScenarioPlayUpdate()
  if not self.RegisteredNPCBubbleWidgetController then
    return
  end
  for _, Controller in pairs(self.RegisteredNPCBubbleWidgetController) do
    if Controller.RefreshVisibility then
      Controller:RefreshVisibility()
    end
  end
end

function s_CSM_SWM_ScenarioNPCWidgetSystem:RegisterWidgetController(SceneWidgetComponentID, Controller)
  if not self.ScenarioSystem then
    return
  end
  if not Controller then
    return
  end
  self.RegisteredNPCBubbleWidgetController[SceneWidgetComponentID] = Controller
  self:RequestConstructContent(SceneWidgetComponentID)
end

function s_CSM_SWM_ScenarioNPCWidgetSystem:UnRegisterWidgetController(SceneWidgetComponentID)
  if not SceneWidgetComponentID then
    return
  end
  if self.RegisteredNPCBubbleWidgetController then
    self.RegisteredNPCBubbleWidgetController[SceneWidgetComponentID] = nil
  end
end

function s_CSM_SWM_ScenarioNPCWidgetSystem:OnDPlayerResume(SceneWidgetComponentID, bInstantly)
  local Controller = self.RegisteredNPCBubbleWidgetController[SceneWidgetComponentID]
  if not Controller then
    return
  end
  Controller:SetIsPause(false)
end

function s_CSM_SWM_ScenarioNPCWidgetSystem:OnDPlayerPause(SceneWidgetComponentID, bInstantly)
  local Controller = self.RegisteredNPCBubbleWidgetController[SceneWidgetComponentID]
  if not Controller then
    return
  end
  Controller:OnHideContent(bInstantly)
  Controller:SetIsPause(true)
end

function s_CSM_SWM_ScenarioNPCWidgetSystem:OnDContentNodeStart(SceneWidgetComponentID, Content)
  local Controller = self.RegisteredNPCBubbleWidgetController[SceneWidgetComponentID]
  if not Controller then
    return
  end
  Controller:OnShowContent(Content)
end

function s_CSM_SWM_ScenarioNPCWidgetSystem:OnDContentNodeEnd(SceneWidgetComponentID)
  local Controller = self.RegisteredNPCBubbleWidgetController[SceneWidgetComponentID]
  if not Controller then
    return
  end
  Controller:OnHideContent()
end

function s_CSM_SWM_ScenarioNPCWidgetSystem:RequestConstructContent(SceneWidgetComponentID)
  local Controller = self.RegisteredNPCBubbleWidgetController[SceneWidgetComponentID]
  if not Controller then
    return
  end
  local Content = self.ScenarioSystem:PullDWidgetComponentContent(SceneWidgetComponentID)
  if Content then
    Controller:OnConstructContent(true)
    Controller:OnShowContent(Content)
  else
    Controller:OnConstructContent(false)
  end
end

function s_CSM_SWM_ScenarioNPCWidgetSystem:RequestDestroyContent(SceneWidgetComponentID)
  local Controller = self.RegisteredNPCBubbleWidgetController[SceneWidgetComponentID]
  if not Controller then
    return
  end
  Controller:OnDestroyContent()
end

return s_CSM_SWM_ScenarioNPCWidgetSystem
