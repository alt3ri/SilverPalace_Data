local c_UMG_Scenario_SceneWidget = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_Scenario_SceneWidget:OnInitialize()
  self.ScenarioWidgetSystem = self.ParentSubModule:GetSubModuleSystem("ScenarioWidgetSystem")
  if self.ScenarioWidgetSystem then
    self.ScenarioWidgetSystem:RegisterScenarioSceneWidgetController(self.SceneWidgetComponentID, self)
  end
end

function c_UMG_Scenario_SceneWidget:OnUnInitialize()
  if self.ScenarioWidgetSystem then
    self.ScenarioWidgetSystem:UnRegisterScenarioSceneWidgetController(self.SceneWidgetComponentID)
  end
end

function c_UMG_Scenario_SceneWidget:OnShow()
  if self.ScenarioWidgetSystem then
    self.ScenarioWidgetSystem:CheckPendingAddToSceneWidget(self.SceneWidgetComponentID)
  end
end

function c_UMG_Scenario_SceneWidget:OnHidden()
end

function c_UMG_Scenario_SceneWidget:AddUserWidgetToOverlay(UserWidget)
  if UserWidget then
    local Slot = self.WidgetBP.ParentOverlay:AddChildToOverlay(UserWidget)
    Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  end
end

return c_UMG_Scenario_SceneWidget
