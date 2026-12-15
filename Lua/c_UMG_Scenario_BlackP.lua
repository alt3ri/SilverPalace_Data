local c_UMG_Scenario_BlackP = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_BlackP:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_BlackP:OnInitialize")
end

function c_UMG_Scenario_BlackP:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_BlackP:OnUnInitialize")
end

function c_UMG_Scenario_BlackP:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_BlackP:OnShow")
end

function c_UMG_Scenario_BlackP:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_BlackP:OnOpenScenarioWidget")
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Scenario_BlackP:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_BlackP:CloseScenarioWidget")
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Scenario_BlackP:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_BlackP:OnHidden")
end

return c_UMG_Scenario_BlackP
