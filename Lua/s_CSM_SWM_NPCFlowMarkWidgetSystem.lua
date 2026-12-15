local s_CSM_SWM_NPCFlowMarkWidgetSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SWM_NPCFlowMarkWidgetSystem:OnConstruct()
end

function s_CSM_SWM_NPCFlowMarkWidgetSystem:OnInitialize()
  local NPCModule = self.ParentSubModule:GetOtherSubModule("NPCFlow")
  if NPCModule then
    self.NPCFlowManager = NPCModule:GetSubModuleSystem("NPCFlowManager")
  end
  self.RegisteredNPCBubbleWidgetController = {}
end

function s_CSM_SWM_NPCFlowMarkWidgetSystem:OnUnInitialize()
  self.RegisteredNPCBubbleWidgetController = nil
  self.NPCFlowManager = nil
end

function s_CSM_SWM_NPCFlowMarkWidgetSystem:RegisterWidgetController(SceneWidgetComponentID, Controller)
  if not self.NPCFlowManager then
    return
  end
  if not Controller then
    return
  end
  self.RegisteredNPCBubbleWidgetController[SceneWidgetComponentID] = Controller
  local MarkType = self.NPCFlowManager:GetNPCMarkTypeFromWidgetComponent(SceneWidgetComponentID)
  if MarkType then
    Controller:UpdateWalkerIcon(MarkType)
  else
  end
end

function s_CSM_SWM_NPCFlowMarkWidgetSystem:UnRegisterWidgetController(SceneWidgetComponentID)
  if not SceneWidgetComponentID then
    return
  end
  if not self.RegisteredNPCBubbleWidgetController then
    return
  end
  self.RegisteredNPCBubbleWidgetController[SceneWidgetComponentID] = nil
end

function s_CSM_SWM_NPCFlowMarkWidgetSystem:OnSetMarkType(SceneWidgetComponentID, MarkType)
  local Controller = self.RegisteredNPCBubbleWidgetController[SceneWidgetComponentID]
  if not Controller then
    return
  end
  if MarkType then
    Controller:UpdateWalkerIcon(MarkType)
  else
  end
end

function s_CSM_SWM_NPCFlowMarkWidgetSystem:SetVisibility(SceneWidgetComponentID, Visibility)
  local Controller = self.RegisteredNPCBubbleWidgetController[SceneWidgetComponentID]
  if not Controller then
    return
  end
  Controller:UpdateVisibility(Visibility)
end

return s_CSM_SWM_NPCFlowMarkWidgetSystem
