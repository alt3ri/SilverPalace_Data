local c_UMG_Scenario_Photo = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_Photo:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_Photo:OnInitialize")
end

function c_UMG_Scenario_Photo:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_Photo:OnUnInitialize")
end

function c_UMG_Scenario_Photo:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_Photo:OnShow")
end

function c_UMG_Scenario_Photo:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_Photo:OnOpenScenarioWidget")
  self.PlayAudio = OpenData and OpenData.PlayAudio
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.WidgetBP.Common_In then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
    end
  end
end

function c_UMG_Scenario_Photo:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_Photo:CloseScenarioWidget")
  if self.PlayAudio ~= "false" then
    _SP.AudioUtil.PlayAudioAt2DSync(250680)
  end
  if self.WidgetBP then
    self.WidgetBP:StopAllAnimations()
    if self.WidgetBP.Common_Out then
      local AnimEndTime = self.WidgetBP.Common_Out:GetEndTime()
      self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonOutPlayEnd, {})
      self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
    else
      self:AnimCommonOutPlayEnd()
    end
  end
end

function c_UMG_Scenario_Photo:AnimCommonOutPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_Photo:AnimCommonOutPlayEnd")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_Photo:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_Photo:OnHidden")
end

return c_UMG_Scenario_Photo
