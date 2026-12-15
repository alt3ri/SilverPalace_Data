local c_UMG_GuideUI_TextBoxBase = require("Module.CommonSubModule.SubModule_GuideUI.Controller.c_UMG_GuideUI_TextBoxBase")
local c_UMG_GuideUI_HighlightDesc = _SP.MakeClass("Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_GuideUI_TextBoxBase")
local ArrowDirEnum = _SP.DataManager.DataEnumTypeConfig.HighlightArrowDirection
local ArrowAlignEnum = _SP.DataManager.DataEnumTypeConfig.HighlightArrowAlignment

function c_UMG_GuideUI_HighlightDesc:OnInitialize()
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
  c_UMG_GuideUI_TextBoxBase.OnInitialize(self)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_GuideUI_HighlightDesc:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  c_UMG_GuideUI_TextBoxBase.OnUnInitialize(self)
end

function c_UMG_GuideUI_HighlightDesc:OnShow()
end

function c_UMG_GuideUI_HighlightDesc:OnHidden()
  self:ResetParam()
end

function c_UMG_GuideUI_HighlightDesc:SetStaticText()
  self:SetWidgetLuaBindingLocalizedText("Continue_Text", 1860000019)
  self:SetWidgetLuaBindingLocalizedText("Txt_Continue_Top_Text", 1860000019)
end

function c_UMG_GuideUI_HighlightDesc:ResetParamCustom()
  self.WidgetBinding.HighlightProgressBarVis = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.HighLightFinishImageVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HighlightArrowTopVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HighlightArrowBottomVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HighlightArrowLeftVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HighlightArrowRightVis = UE.ESlateVisibility.Collapsed
end

function c_UMG_GuideUI_HighlightDesc:OnTickProgress(Percent)
  self.WidgetBinding.HighlightPercent = 1 - Percent
end

function c_UMG_GuideUI_HighlightDesc:OnSetGuideInfo(ShowArrow)
  if ShowArrow then
    self:UpdateArrowView()
  end
  if self.GuideInfo.CountdownShow then
    self.WidgetBinding.Panel_Pro_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Panel_Pro_Visibility = UE.ESlateVisibility.Collapsed
  end
  self:SetWidgetLuaBindingLocalizedText("HighlightDescText", self.GuideInfo.Text)
  local TextFrameOffsetX = self.GuideInfo.TextFrameOffsetX or 0
  local TextFrameOffsetY = self.GuideInfo.TextFrameOffsetY or 0
  self.WidgetBP.Overlay_Main:SetRenderTranslation(UE.FVector2D(TextFrameOffsetX, TextFrameOffsetY))
  self.WidgetBinding.Overlay_Continue_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Overlay_Continue_Top_Visibility = UE.ESlateVisibility.Collapsed
  if self.UISystem:IsStepClickAnywhere() then
    local CurArrowDir = self.GuideInfo.ArrowDirection
    if CurArrowDir == ArrowDirEnum.Bottom then
      self.WidgetBinding.Overlay_Continue_Top_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    else
      self.WidgetBinding.Overlay_Continue_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    end
  end
  self.WidgetBinding.Avatar_Left_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Avatar_Right_Visibility = UE.ESlateVisibility.Collapsed
  local RoleIcon = self.GuideInfo.RoleIcon or 0
  if 0 ~= RoleIcon then
    self:UpdateCharacterHeadIcon()
  end
end

function c_UMG_GuideUI_HighlightDesc:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  local ImgMaterial = Widget:GetDynamicMaterial()
  if ImgMaterial then
    ImgMaterial:SetTextureParameterValue("BaseColorTexture", Texture)
  end
end

function c_UMG_GuideUI_HighlightDesc:UpdateArrowView()
  local CurArrowDir = self.GuideInfo.ArrowDirection
  local CurArrowAlign = self.GuideInfo.ArrowAlignment
  local SizeBoxOffsetX = 0
  if CurArrowDir == ArrowDirEnum.Left or CurArrowDir == ArrowDirEnum.Right then
    local VerticalAlign = UE.EVerticalAlignment.VAlign_Center
    if CurArrowAlign == ArrowAlignEnum.Start then
      VerticalAlign = UE.EVerticalAlignment.VAlign_Top
    elseif CurArrowAlign == ArrowAlignEnum.End then
      VerticalAlign = UE.EVerticalAlignment.VAlign_Bottom
    end
    local ArrowImage = CurArrowDir == ArrowDirEnum.Left and self.WidgetBP.Image_ArrowLeft or self.WidgetBP.Image_ArrowRight
    local HorizontalBoxSlot = UE.UWidgetLayoutLibrary.SlotAsHorizontalBoxSlot(ArrowImage)
    HorizontalBoxSlot:SetVerticalAlignment(VerticalAlign)
    if CurArrowDir == ArrowDirEnum.Left then
      self.WidgetBinding.HighlightArrowLeftVis = UE.ESlateVisibility.SelfHitTestInvisible
    else
      self.WidgetBinding.HighlightArrowRightVis = UE.ESlateVisibility.SelfHitTestInvisible
    end
  elseif CurArrowDir == ArrowDirEnum.Top or CurArrowDir == ArrowDirEnum.Bottom then
    local HorizontalAlign = UE.EHorizontalAlignment.HAlign_Center
    if CurArrowAlign == ArrowAlignEnum.Start then
      HorizontalAlign = UE.EHorizontalAlignment.HAlign_Left
      SizeBoxOffsetX = -self.WidgetBP.TransformValue
    elseif CurArrowAlign == ArrowAlignEnum.End then
      HorizontalAlign = UE.EHorizontalAlignment.HAlign_Right
      SizeBoxOffsetX = self.WidgetBP.TransformValue
    end
    local ArrowImage = CurArrowDir == ArrowDirEnum.Top and self.WidgetBP.Image_ArrowTop or self.WidgetBP.Image_ArrowBottom
    local VerticalBoxSlot = UE.UWidgetLayoutLibrary.SlotAsVerticalBoxSlot(ArrowImage)
    VerticalBoxSlot:SetHorizontalAlignment(HorizontalAlign)
    if CurArrowDir == ArrowDirEnum.Top then
      self.WidgetBinding.HighlightArrowTopVis = UE.ESlateVisibility.SelfHitTestInvisible
    else
      self.WidgetBinding.HighlightArrowBottomVis = UE.ESlateVisibility.SelfHitTestInvisible
    end
  end
  self.WidgetBP.SizeBox:SetRenderTranslation(UE.FVector2D(SizeBoxOffsetX, 0))
end

function c_UMG_GuideUI_HighlightDesc:UpdateCharacterHeadIcon()
  local CurArrowDir = self.GuideInfo.ArrowDirection
  local CurArrowAlign = self.GuideInfo.ArrowAlignment
  if CurArrowDir == ArrowDirEnum.Left then
    self.WidgetBinding.Avatar_Right_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  elseif CurArrowDir == ArrowDirEnum.Right then
    self.WidgetBinding.Avatar_Left_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  elseif CurArrowAlign == ArrowAlignEnum.Start then
    self.WidgetBinding.Avatar_Right_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  elseif CurArrowAlign == ArrowAlignEnum.End then
    self.WidgetBinding.Avatar_Left_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Avatar_Left_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  local HeadIconPath = _SP.UIManager.UIIconManager:GetCharacterHeadIcon(self.GuideInfo.RoleIcon)
  if not HeadIconPath then
    _SP.Logger.LogWarn("c_UMG_GuideUI_HighlightDesc:UpdateCharacterHeadIcon() HeadIconPath is nil, CharacterID: " .. tostring(self.GuideInfo.RoleIcon))
    return
  end
  local LoadIconWidget = self.WidgetBP.Avatar_Left.Img_Avatar
  if self.WidgetBinding.Avatar_Left_Visibility == UE.ESlateVisibility.Collapsed then
    LoadIconWidget = self.WidgetBP.Avatar_Right.Img_Avatar
  end
  self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadIcon, LoadIconWidget)
end

function c_UMG_GuideUI_HighlightDesc:OnSuccess()
  self:SetWidgetLuaBindingValue("HighLightFinishImageVis", UE.ESlateVisibility.SelfHitTestInvisible)
  self:PlayAnimation("Success_Once")
  self.WidgetBP.UMG_GuideUI_Success:PlayAnimation(self.WidgetBP.UMG_GuideUI_Success.Confirm_In)
end

function c_UMG_GuideUI_HighlightDesc:GetSuccessAnimationTime()
  return self.WidgetBP.UMG_GuideUI_Success.Confirm_In:GetEndTime()
end

return c_UMG_GuideUI_HighlightDesc
