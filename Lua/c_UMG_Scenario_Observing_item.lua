local c_UMG_Scenario_Observing_item = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_Observing_item:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_Observing_item:OnInitialize")
end

function c_UMG_Scenario_Observing_item:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_Observing_item:OnUnInitialize")
end

function c_UMG_Scenario_Observing_item:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_Observing_item:OnShow")
end

function c_UMG_Scenario_Observing_item:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_Observing_item:OnOpenScenarioWidget")
  if self.WidgetBP then
    if OpenData and _SP.SPUtil.CountTableNum(OpenData) > 0 and OpenData.TexturePath and OpenData.TexturePath ~= "" then
      if self.WidgetBP.Img_Icon then
        _SP.LoadManager:AsyncLoadAsset(OpenData.TexturePath, self, self.OnLoadIcon, {
          self.WidgetBP.Img_Icon
        }, "Scenario")
      else
        _SP.Logger.LogError("c_UMG_Scenario_Observing_item:OnOpenScenarioWidget() Img_Icon is nil")
      end
    end
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  end
end

function c_UMG_Scenario_Observing_item:OnLoadIcon(DeleID, IconObject, ImgWidget, ErrorCode)
  _SP.Logger.Log("c_UMG_Scenario_Observing_item:OnLoadIcon")
  if self.WidgetBP then
    _SP.LoadManager:ReleaseLoadHandle(DeleID)
    if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
      _SP.Logger.LogError("c_UMG_Scenario_Observing_item:OnLoadIcon load failed, ErrorCode=%s", tostring(ErrorCode))
      return
    end
    if IconObject and ImgWidget then
      ImgWidget:SetBrushFromTexture(IconObject, true)
    else
      _SP.Logger.LogError("c_UMG_Scenario_Observing_item:OnLoadIcon IconObject or ImgWidget is nil")
    end
  end
end

function c_UMG_Scenario_Observing_item:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_Observing_item:CloseScenarioWidget")
  if self.WidgetBP and self.WidgetBP then
    self.WidgetBP:StopAllAnimations()
    local AnimEndTime = self.WidgetBP.Common_Out:GetEndTime()
    self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonOutPlayEnd, {})
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
  end
end

function c_UMG_Scenario_Observing_item:AnimCommonOutPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_Observing_item:AnimCommonOutPlayEnd")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_Observing_item:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_Observing_item:OnHidden")
end

return c_UMG_Scenario_Observing_item
