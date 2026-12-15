local s_CSM_SWM_NPCInfoWidgetSystem = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/ModuleSystem/s_CSM_SWM_HeadIconWidgetSystem")

function s_CSM_SWM_NPCInfoWidgetSystem:OnConstruct(WaitingList)
  s_CSM_SWM_NPCInfoWidgetSystem.Super.OnConstruct(self, WaitingList)
  self.FuncNpcInfoSystem = nil
  self.FunctionalNPCSystem = nil
end

function s_CSM_SWM_NPCInfoWidgetSystem:OnInitialize(WaitingList)
  s_CSM_SWM_NPCInfoWidgetSystem.Super.OnInitialize(self, WaitingList)
  local FunctionalNPCModule = self.ParentSubModule:GetOtherSubModule("FunctionalNPCModule")
  self.FuncNpcInfoSystem = FunctionalNPCModule and FunctionalNPCModule:GetSubModuleSystem("FuncNpcInfoSystem")
  self.FunctionalNPCSystem = FunctionalNPCModule and FunctionalNPCModule:GetSubModuleSystem("FunctionalNPC")
end

function s_CSM_SWM_NPCInfoWidgetSystem:OnUnInitialize()
  s_CSM_SWM_NPCInfoWidgetSystem.Super.OnUnInitialize(self)
  self.FuncNpcInfoSystem = nil
  self.FunctionalNPCSystem = nil
end

function s_CSM_SWM_NPCInfoWidgetSystem:RegisterController(SceneWidgetComponentID, Controller)
  s_CSM_SWM_NPCInfoWidgetSystem.Super.RegisterController(self, SceneWidgetComponentID, Controller)
  if self.FuncNpcInfoSystem then
    local FunctionalNPCInstance = self.FuncNpcInfoSystem:GetFunctionalNpcInstanceByWidgetCompID(SceneWidgetComponentID)
    if FunctionalNPCInstance then
      self:RegisterInteractingObject(SceneWidgetComponentID, FunctionalNPCInstance.InteractingObjectHandle)
    end
    self.FuncNpcInfoSystem:RegisterFunctionalNPCIconChange(Controller.SceneWidgetComponentID, Controller, Controller.UpdateNPCIcon)
  end
end

function s_CSM_SWM_NPCInfoWidgetSystem:UnregisterController(SceneWidgetComponentID)
  local WidgetControl = self.WidgetControllers[SceneWidgetComponentID]
  if WidgetControl then
    if self.FuncNpcInfoSystem then
      self.FuncNpcInfoSystem:UnregisterFunctionalNPCIconChange(WidgetControl.SceneWidgetComponentID)
    end
    s_CSM_SWM_NPCInfoWidgetSystem.Super.UnregisterController(self, SceneWidgetComponentID)
  end
end

function s_CSM_SWM_NPCInfoWidgetSystem:GetHeadIconInfo(SceneWidgetComponentID, bForceRefresh)
  local HeadIconInfo = self.HeadIconInfoLUT[SceneWidgetComponentID]
  if (not HeadIconInfo or true == bForceRefresh) and self.FuncNpcInfoSystem then
    local NPCIconInfo = self.FuncNpcInfoSystem:GetFunctionalNPCIconInfoByComponentID(SceneWidgetComponentID)
    if NPCIconInfo then
      local NPCIconConfig = NPCIconInfo.IconType and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCIconTable, NPCIconInfo.IconType) or nil
      HeadIconInfo = {}
      HeadIconInfo.IconType = NPCIconInfo.IconType
      HeadIconInfo.IconPath = NPCIconConfig and NPCIconConfig.IconPath
      HeadIconInfo.IconNameID = NPCIconInfo.IconNameID
      HeadIconInfo.IconFuncNameID = NPCIconInfo.IconFuncNameID
      HeadIconInfo.IconOffset = NPCIconInfo.IconOffset
      self.HeadIconInfoLUT[SceneWidgetComponentID] = HeadIconInfo
    end
  end
  if HeadIconInfo then
    local IconType = self.FunctionalNPCSystem:GetFunctionalNPCIconTypeByComponentID(SceneWidgetComponentID)
    if IconType and HeadIconInfo.IconType ~= IconType then
      HeadIconInfo.IconType = IconType
      local NPCIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCIconTable, IconType)
      HeadIconInfo.IconPath = NPCIconConfig and NPCIconConfig.IconPath
    end
  end
  return HeadIconInfo
end

function s_CSM_SWM_NPCInfoWidgetSystem:HideAllControllers()
  for SceneWidgetComponentID, WidgetControl in pairs(self.WidgetControllers) do
    WidgetControl:OnHide_ControllerBase()
  end
end

return s_CSM_SWM_NPCInfoWidgetSystem
