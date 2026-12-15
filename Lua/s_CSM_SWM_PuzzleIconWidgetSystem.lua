local s_CSM_SWM_PuzzleIconWidgetSystem = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/ModuleSystem/s_CSM_SWM_HeadIconWidgetSystem")

function s_CSM_SWM_PuzzleIconWidgetSystem:OnConstruct(WaitingList)
  s_CSM_SWM_PuzzleIconWidgetSystem.Super.OnConstruct(self, WaitingList)
  self.PuzzleModule = nil
end

function s_CSM_SWM_PuzzleIconWidgetSystem:OnInitialize(WaitingList)
  s_CSM_SWM_PuzzleIconWidgetSystem.Super.OnInitialize(self, WaitingList)
  self.PuzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
end

function s_CSM_SWM_PuzzleIconWidgetSystem:OnUnInitialize()
  s_CSM_SWM_PuzzleIconWidgetSystem.Super.OnUnInitialize(self)
end

function s_CSM_SWM_PuzzleIconWidgetSystem:RegisterController(SceneWidgetComponentID, Controller)
  s_CSM_SWM_PuzzleIconWidgetSystem.Super.RegisterController(self, SceneWidgetComponentID, Controller)
  local PuzzleSystem = self.PuzzleModule:GetSubModuleSystem("PuzzleManager")
  if PuzzleSystem then
    local PuzzleObject = PuzzleSystem:GetPuzzleObjectByWidgetCompID(SceneWidgetComponentID)
    if PuzzleObject then
      self:RegisterInteractingObject(SceneWidgetComponentID, PuzzleObject.ObjectHandle)
    end
  end
end

function s_CSM_SWM_PuzzleIconWidgetSystem:UnregisterController(SceneWidgetComponentID)
  s_CSM_SWM_PuzzleIconWidgetSystem.Super.UnregisterController(self, SceneWidgetComponentID)
end

function s_CSM_SWM_PuzzleIconWidgetSystem:GetHeadIconInfo(SceneWidgetComponentID)
  local HeadIconInfo = self.HeadIconInfoLUT[SceneWidgetComponentID]
  if not HeadIconInfo and self.PuzzleModule then
    local NPCIconInfo = self.PuzzleModule:GetIconInfoByComponentID(SceneWidgetComponentID)
    if NPCIconInfo then
      local IconType = NPCIconInfo.IconType
      local NPCIconConfig = IconType and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCIconTable, IconType)
      HeadIconInfo = {}
      HeadIconInfo.IconType = IconType
      HeadIconInfo.IconPath = NPCIconConfig and NPCIconConfig.IconPath
      HeadIconInfo.IconNameID = NPCIconInfo.IconNameID
      HeadIconInfo.IconFuncNameID = NPCIconInfo.IconFuncNameID
      HeadIconInfo.IconOffset = NPCIconInfo.IconOffset
      self.HeadIconInfoLUT[SceneWidgetComponentID] = HeadIconInfo
    end
  end
  return HeadIconInfo
end

return s_CSM_SWM_PuzzleIconWidgetSystem
