local c_UMG_Scenario_Photo_Paper = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_Photo_Paper:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_Photo_Paper:OnInitialize")
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.IconLoader = nil
end

function c_UMG_Scenario_Photo_Paper:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_Photo_Paper:OnUnInitialize")
  self:_UnloadIconLoader()
end

function c_UMG_Scenario_Photo_Paper:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_Photo_Paper:OnShow")
end

function c_UMG_Scenario_Photo_Paper:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_Photo_Paper:OnHidden")
end

function c_UMG_Scenario_Photo_Paper:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_Photo_Paper:OnOpenScenarioWidget")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:_UnloadIconLoader()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  if OpenData then
    self:LoadPaperImg(OpenData.ImgPath)
  end
end

function c_UMG_Scenario_Photo_Paper:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_Photo_Paper:OnCloseScenarioWidget")
  self:_UnloadIconLoader()
end

function c_UMG_Scenario_Photo_Paper:LoadPaperImg(ImgPath)
  if nil == ImgPath then
    _SP.Logger.LogWarn("c_UMG_Scenario_Photo_Paper:LoadPaperImg ImgPath is nil")
    return
  end
  if self.IconLoader then
    self.IconLoader:LoadIcon(ImgPath, self, self._OnImageLoadedFinished)
  end
end

function c_UMG_Scenario_Photo_Paper:_OnImageLoadedFinished(Image)
  if not Image then
    _SP.Logger.LogWarn("c_UMG_Scenario_Photo_Paper:_OnImageLoadedFinished Image is nil")
    return
  end
  if self.WidgetBP and self.WidgetBP.Img_Photo then
    self.WidgetBP.Img_Photo:SetBrushFromTexture(Image)
  end
end

function c_UMG_Scenario_Photo_Paper:_UnloadIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

return c_UMG_Scenario_Photo_Paper
