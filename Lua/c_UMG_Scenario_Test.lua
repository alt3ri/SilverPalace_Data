local c_UMG_Scenario_Test = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_Test:OnInitialize()
end

function c_UMG_Scenario_Test:OnUnInitialize()
end

function c_UMG_Scenario_Test:OnShow()
end

function c_UMG_Scenario_Test:OnHidden()
end

function c_UMG_Scenario_Test:OnOpenScenarioWidget(OpenData)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Scenario_Test:CloseScenarioWidget()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
end

return c_UMG_Scenario_Test
