local c_UMG_Scenario_WhiteP = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_WhiteP:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_WhiteP:OnInitialize")
end

function c_UMG_Scenario_WhiteP:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_WhiteP:OnUnInitialize")
end

function c_UMG_Scenario_WhiteP:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_WhiteP:OnShow")
end

function c_UMG_Scenario_WhiteP:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_WhiteP:OnOpenScenarioWidget")
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Scenario_WhiteP:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_WhiteP:CloseScenarioWidget")
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Scenario_WhiteP:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_WhiteP:OnHidden")
end

return c_UMG_Scenario_WhiteP
