local s_CSM_SWM_CollectionObjectWidgetSystem = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/ModuleSystem/s_CSM_SWM_HeadIconWidgetSystem")

function s_CSM_SWM_CollectionObjectWidgetSystem:OnConstruct(WaitingList)
  s_CSM_SWM_CollectionObjectWidgetSystem.Super.OnConstruct(self, WaitingList)
  self.CollectionObjectModule = nil
end

function s_CSM_SWM_CollectionObjectWidgetSystem:OnInitialize(WaitingList)
  s_CSM_SWM_CollectionObjectWidgetSystem.Super.OnInitialize(self, WaitingList)
  self.CollectionObjectModule = self.ParentSubModule:GetOtherSubModule("CollectionObjectSystem")
end

function s_CSM_SWM_CollectionObjectWidgetSystem:OnUnInitialize()
  s_CSM_SWM_CollectionObjectWidgetSystem.Super.OnUnInitialize(self)
end

function s_CSM_SWM_CollectionObjectWidgetSystem:RegisterController(SceneWidgetComponentID, Controller)
  s_CSM_SWM_CollectionObjectWidgetSystem.Super.RegisterController(self, SceneWidgetComponentID, Controller)
  if self.CollectionObjectModule then
    local ObjectHandle = self.CollectionObjectModule:GetObjectHandleByWidgetCompID(SceneWidgetComponentID)
    if ObjectHandle then
      self:RegisterInteractingObject(SceneWidgetComponentID, ObjectHandle)
    end
  end
end

function s_CSM_SWM_CollectionObjectWidgetSystem:UnregisterController(SceneWidgetComponentID)
  s_CSM_SWM_CollectionObjectWidgetSystem.Super.UnregisterController(self, SceneWidgetComponentID)
end

function s_CSM_SWM_CollectionObjectWidgetSystem:GetHeadIconInfo(SceneWidgetComponentID)
  local HeadIconInfo = self.HeadIconInfoLUT[SceneWidgetComponentID]
  if not HeadIconInfo and self.CollectionObjectModule then
    local IconInfo = self.CollectionObjectModule:GetIconInfoByComponentID(SceneWidgetComponentID)
    if IconInfo then
      HeadIconInfo = {}
      HeadIconInfo.IconType = IconInfo.IconType
      HeadIconInfo.IconPath = IconInfo.IconPath
      HeadIconInfo.IconNameID = IconInfo.IconNameID
      HeadIconInfo.IconFuncNameID = IconInfo.IconFuncNameID
      HeadIconInfo.IconOffset = IconInfo.IconOffset
      self.HeadIconInfoLUT[SceneWidgetComponentID] = HeadIconInfo
    end
  end
  return HeadIconInfo
end

return s_CSM_SWM_CollectionObjectWidgetSystem
