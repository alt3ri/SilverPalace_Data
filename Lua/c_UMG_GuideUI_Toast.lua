local c_UMG_GuideUI_TextBoxBase = require("Module.CommonSubModule.SubModule_GuideUI.Controller.c_UMG_GuideUI_TextBoxBase")
local c_UMG_GuideUI_Toast = _SP.MakeClass("Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_GuideUI_TextBoxBase")

function c_UMG_GuideUI_Toast:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ToastPercent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ToastText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Continue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Success_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  c_UMG_GuideUI_TextBoxBase.OnInitialize(self)
end

function c_UMG_GuideUI_Toast:OnUnInitialize()
  c_UMG_GuideUI_TextBoxBase.OnUnInitialize(self)
end

function c_UMG_GuideUI_Toast:OnShow()
end

function c_UMG_GuideUI_Toast:OnHidden()
  self:ResetParam()
end

function c_UMG_GuideUI_Toast:SetStaticText()
  self:SetWidgetLuaBindingLocalizedText("Txt_Continue_Text", 1860000019)
end

function c_UMG_GuideUI_Toast:ResetParamCustom()
  self:SetWidgetLuaBindingValue("Overlay_Success_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_GuideUI_Toast:OnTickProgress(Percent)
  self.WidgetBinding.ToastPercent = 1 - Percent
end

function c_UMG_GuideUI_Toast:OnSetGuideInfo(ShowArrow)
  self:SetWidgetLuaBindingLocalizedText("ToastText", self.GuideInfo.Text)
  if self.GuideInfo.CountdownShow then
    self.WidgetBinding.SizeBox_Progress_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.SizeBox_Progress_Visibility = UE.ESlateVisibility.Collapsed
  end
  if self.UISystem:IsStepClickAnywhere() then
    self.WidgetBinding.Txt_Continue_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Txt_Continue_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_GuideUI_Toast:OnSuccess()
  self:SetWidgetLuaBindingValue("Overlay_Success_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:PlayAnimation("Toast_OnSuccess")
  self.WidgetBP.UMG_GuideUI_Success:PlayAnimation(self.WidgetBP.UMG_GuideUI_Success.Confirm_In)
end

function c_UMG_GuideUI_Toast:GetSuccessAnimationTime()
  return self.WidgetBP.UMG_GuideUI_Success.Confirm_In:GetEndTime()
end

return c_UMG_GuideUI_Toast
