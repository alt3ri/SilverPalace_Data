local s_CSM_BillboardInfoWidgetSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BillboardInfoWidgetSystem:OnConstruct(waitingList)
end

function s_CSM_BillboardInfoWidgetSystem:OnInitialize(waitingList)
  local FunctionalNPCModule = self.ParentSubModule:GetOtherSubModule("FunctionalNPCModule")
  self.FunctionalNPCSystem = FunctionalNPCModule and FunctionalNPCModule:GetSubModuleSystem("FunctionalNPC")
end

function s_CSM_BillboardInfoWidgetSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_BillboardInfoWidgetSystem:OnActive()
end

function s_CSM_BillboardInfoWidgetSystem:OnClear(waitingList)
end

function s_CSM_BillboardInfoWidgetSystem:OnUnInitialize()
end

function s_CSM_BillboardInfoWidgetSystem:GetInfo(InSceneCompID)
  local FunctionalNPCInstance = self.FunctionalNPCSystem:GetFunctionalNpcInstanceByWidgetCompID(InSceneCompID)
  return FunctionalNPCInstance and FunctionalNPCInstance.TemplateData
end

function s_CSM_BillboardInfoWidgetSystem:RegisterWidgetController(SceneWidgetComponentID, Controller)
  if not SceneWidgetComponentID or not Controller then
    return
  end
  self.WidgetControllerMap[SceneWidgetComponentID] = Controller
end

function s_CSM_BillboardInfoWidgetSystem:UnRegisterWidgetController(SceneWidgetComponentID)
  if not SceneWidgetComponentID then
    return
  end
  self.WidgetControllerMap[SceneWidgetComponentID] = nil
end

return s_CSM_BillboardInfoWidgetSystem
