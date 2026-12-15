local lt_CSM_PUI_WP_ReactorInfo = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function lt_CSM_PUI_WP_ReactorInfo:OnConstruct_Extend()
  self.ProgressBarPreMat = self.WidgetBP.Img_ProgressBarPre:GetDynamicMaterial()
  self.ProgressBarMat = self.WidgetBP.Img_ProgressBar:GetDynamicMaterial()
  self:InitReactorInfo()
end

function lt_CSM_PUI_WP_ReactorInfo:OnDestruct_Extend()
end

function lt_CSM_PUI_WP_ReactorInfo:InitReactorInfo()
  local curValue, maxValue = self:GetOtherSubModule("CommonUISubModule"):GetSubModuleSystem("ReactorSystem"):OnGetReactorCurSumValue()
  self.WidgetBP.RichText_Progress:SetText(table.concat({
    math.floor(curValue),
    "/",
    math.floor(maxValue)
  }))
  if self.ProgressBarMat then
    self.ProgressBarMat:SetScalarParameterValue("LiquidHeight", curValue / maxValue)
  end
  if self.ProgressBarPreMat then
    self.ProgressBarPreMat:SetScalarParameterValue("LiquidHeight", curValue / maxValue)
  end
end

return lt_CSM_PUI_WP_ReactorInfo
