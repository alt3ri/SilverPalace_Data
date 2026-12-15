local c_UMG_Scenario_Information = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_Information:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_1_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_2_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_3_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_3_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_3_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType
  }
  _SP.Logger.Log("c_UMG_Scenario_Information:OnInitialize")
end

function c_UMG_Scenario_Information:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_Information:OnShow")
end

function c_UMG_Scenario_Information:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_Information:OnHidden")
end

function c_UMG_Scenario_Information:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_Information:OnUnInitialize")
end

function c_UMG_Scenario_Information:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_Information:OnOpenScenarioWidget")
  if OpenData and OpenData.TextCount then
    OpenData.TextCount = tonumber(OpenData.TextCount)
    self:InitText(OpenData)
  end
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  end
end

function c_UMG_Scenario_Information:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_Information:CloseScenarioWidget")
  if self.WidgetBP then
    self.WidgetBP:StopAllAnimations()
    local AnimEndTime = 0.3
    if self.WidgetBP.Common_Out then
      AnimEndTime = self.WidgetBP.Common_Out:GetEndTime()
    end
    self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonOutPlayEnd, {})
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
  end
end

function c_UMG_Scenario_Information:AnimCommonOutPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_Information:AnimCommonOutPlayEnd")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_Information:InitText(InOpenData)
  _SP.Logger.Log("c_UMG_Scenario_Information:InitText")
  for i = 1, InOpenData.TextCount do
    if InOpenData["Content" .. i] then
      local TxtId = InOpenData["Content" .. i]
      local VmVarName = "Txt_" .. tostring(i) .. "_Text"
      self.ViewModel:SetWidgetLuaBindingScenarioLocalized(self.ControllerID, VmVarName, tonumber(TxtId))
    end
  end
end

return c_UMG_Scenario_Information
