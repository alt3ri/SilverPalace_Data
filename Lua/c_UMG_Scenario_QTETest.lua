local c_UMG_Scenario_QTETest = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_QTETest:OnInitialize()
end

function c_UMG_Scenario_QTETest:OnUnInitialize()
end

function c_UMG_Scenario_QTETest:OnShow()
end

function c_UMG_Scenario_QTETest:OnHidden()
end

function c_UMG_Scenario_QTETest:OnOpenScenarioWidget(OpenData)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Scenario_QTETest:CloseScenarioWidget()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Scenario_QTETest:ConfirmQTE_OnButtonClicked()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd()
end

return c_UMG_Scenario_QTETest
