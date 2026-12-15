local c_UMG_Scenario_2DCG = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_2DCG:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_2DCG:OnInitialize")
end

function c_UMG_Scenario_2DCG:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_2DCG:OnUnInitialize")
end

function c_UMG_Scenario_2DCG:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_2DCG:OnShow")
end

function c_UMG_Scenario_2DCG:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_2DCG:OnOpenScenarioWidget")
  if OpenData and _SP.SPUtil.CountTableNum(OpenData) > 0 and OpenData.TexturePath and OpenData.TexturePath ~= "" then
    local Image = self.WidgetBP.Image_CG or self.WidgetBP.Img_logo
    if Image then
      local UseMultiLanguage = OpenData.UseMultiLanguage and "" ~= OpenData.UseMultiLanguage
      local TexturePath = UseMultiLanguage and _SP.PathUtil.GetUIMultiLanguagePath(OpenData.TexturePath) or OpenData.TexturePath
      _SP.LoadManager:AsyncLoadAsset(TexturePath, self, self.OnLoadIcon, {Image}, "Scenario")
    else
      _SP.Logger.LogError("c_UMG_Scenario_2DCG:OnOpenScenarioWidget() Image is nil")
    end
  end
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
end

function c_UMG_Scenario_2DCG:OnLoadIcon(DeleID, IconObject, ImgWidget, ErrorCode)
  _SP.Logger.Log("c_UMG_Scenario_2DCG:OnLoadIcon")
  _SP.LoadManager:ReleaseLoadHandle(DeleID)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_Scenario_2DCG:OnLoadIcon load failed, ErrorCode=%s", tostring(ErrorCode))
    return
  end
  if IconObject and ImgWidget and ImgWidget:IsValid() then
    ImgWidget:SetBrushFromTexture(IconObject, true)
    if self.WidgetBP and self.WidgetBP:IsValid() then
      self.WidgetBP:RequestPaintInvalidation_PrePass()
    end
  else
    _SP.Logger.LogError("c_UMG_Scenario_2DCG:OnLoadIcon IconObject or ImgWidget is nil")
  end
end

function c_UMG_Scenario_2DCG:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_2DCG:CloseScenarioWidget")
  if self.WidgetBP then
    self.WidgetBP:StopAllAnimations()
    local AnimEndTime = self.WidgetBP.Common_Out:GetEndTime()
    self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonOutPlayEnd, {})
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
  end
end

function c_UMG_Scenario_2DCG:AnimCommonOutPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_2DCG:AnimCommonOutPlayEnd")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_2DCG:OnHidden()
end

return c_UMG_Scenario_2DCG
