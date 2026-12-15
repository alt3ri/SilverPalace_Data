local c_UMG_GuideUI_TextBoxBase = require("Module.CommonSubModule.SubModule_GuideUI.Controller.c_UMG_GuideUI_TextBoxBase")
local c_UMG_GuideUI_Toast_GuideBar = _SP.MakeClass("Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_GuideUI_TextBoxBase")
local RefreshTextSourceInputStates = {
  UE.ESPInputStateGroup.UISystem
}
local RefreshTextInputStates = {
  UE.ESPInputStateGroup.NewPlayerGuideInFight
}

function c_UMG_GuideUI_Toast_GuideBar:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Continue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Guideui_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Progress_Bar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Progress_Bar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  c_UMG_GuideUI_TextBoxBase.OnInitialize(self)
end

function c_UMG_GuideUI_Toast_GuideBar:OnUnInitialize()
  c_UMG_GuideUI_TextBoxBase.OnUnInitialize(self)
end

function c_UMG_GuideUI_Toast_GuideBar:OnShow()
end

function c_UMG_GuideUI_Toast_GuideBar:OnHidden()
  self._last_text_input_state = nil
  self._pending_text_input_refresh = false
end

function c_UMG_GuideUI_Toast_GuideBar:SetStaticText()
  self:SetWidgetLuaBindingLocalizedText("Txt_Continue_Text", 1860000019)
end

function c_UMG_GuideUI_Toast_GuideBar:OnTickProgress(Percent)
  self.WidgetBinding.Progress_Bar_Percent = 1 - Percent
  if not (self.bIsShow and self._pending_text_input_refresh) or not self.GuideInfo then
    return
  end
  local input_module = self.ParentSubModule:GetOtherSubModule("InputSystem")
  local input_state = input_module and input_module:GetCurrentInputState()
  if nil == input_state or input_state == self._last_text_input_state then
    return
  end
  self._pending_text_input_refresh = false
  for _, refresh_state in ipairs(RefreshTextInputStates) do
    if input_state == refresh_state then
      self:SetWidgetLuaBindingLocalizedText("Txt_Guideui_Text", self.GuideInfo.Text)
      break
    end
  end
end

function c_UMG_GuideUI_Toast_GuideBar:OnSetGuideInfo(ShowArrow)
  local input_module = self.ParentSubModule:GetOtherSubModule("InputSystem")
  self._last_text_input_state = input_module and input_module:GetCurrentInputState()
  self._pending_text_input_refresh = false
  for _, source_state in ipairs(RefreshTextSourceInputStates) do
    if self._last_text_input_state == source_state then
      self._pending_text_input_refresh = true
      break
    end
  end
  self:SetWidgetLuaBindingLocalizedText("Txt_Guideui_Text", self.GuideInfo.Text)
  if self.GuideInfo.CountdownShow then
    self.WidgetBinding.Progress_Bar_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Progress_Bar_Visibility = UE.ESlateVisibility.Collapsed
  end
  if self.UISystem:IsStepClickAnywhere() then
    self.WidgetBinding.Txt_Continue_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Txt_Continue_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_GuideUI_Toast_GuideBar:OnSuccess()
  self:PlayAnimation("Success_Once")
end

function c_UMG_GuideUI_Toast_GuideBar:GetSuccessAnimationTime()
  return self.WidgetBP.Success_Once:GetEndTime()
end

return c_UMG_GuideUI_Toast_GuideBar
