local c_UMG_GuideUI_HighlightDesc_Combat = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideUI_HighlightDesc_Combat:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HighlightArrowTopVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighlightArrowLeftVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighlightArrowRightVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighlightArrowBottomVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighlightPercent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HighlightProgressBarVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighlightDescText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HighLightFinishImageVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Pro_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Continue_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Continue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Continue_Top_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_GuideUI_HighlightDesc_Combat:OnUnInitialize()
end

function c_UMG_GuideUI_HighlightDesc_Combat:OnShow()
end

function c_UMG_GuideUI_HighlightDesc_Combat:OnHidden()
end

function c_UMG_GuideUI_HighlightDesc_Combat:UpdateUIForHealthWidget(GuideInfo)
  self.WidgetBinding.Panel_Pro_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Overlay_Continue_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Overlay_Continue_Top_Visibility = UE.ESlateVisibility.Collapsed
  if GuideInfo then
    self:SetWidgetLuaBindingLocalizedText("HighlightDescText", GuideInfo.Text)
  end
end

function c_UMG_GuideUI_HighlightDesc_Combat:ResetParamCustom()
  self.WidgetBinding.HighlightProgressBarVis = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.HighLightFinishImageVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HighlightArrowTopVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HighlightArrowBottomVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HighlightArrowLeftVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HighlightArrowRightVis = UE.ESlateVisibility.Collapsed
end

return c_UMG_GuideUI_HighlightDesc_Combat
