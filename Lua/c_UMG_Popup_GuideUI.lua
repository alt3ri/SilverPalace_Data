local c_UMG_Popup_GuideUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_GuideUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonPopup_NewBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CommonPopup_OldBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CommonPopup_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.GuideModule = self.ParentSubModule:GetOtherSubModule("Guide")
  if not self.GuideModule then
    _SP.Logger.LogWarn("c_UMG_Popup_GuideUI : GuideModule is nil")
    return
  end
  self.InputSwitchBlockedHandle = self.GuideModule:RegisterGuideInputSwitchBlockedDelegate(self, self.SwitchBlockedCallBack)
  self.InputSwitchRecoveredHandle = self.GuideModule:RegisterGuideInputSwitchRecoveredDelegate(self, self.SwitchRecoveredCallBack)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Content_Text", 1000012189)
  self:SetWidgetLuaBindingLocalizedText("CommonPopup_TextBlock_Title_Text", 1000012188)
  self.WidgetBinding.CommonPopup_NewBtn_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.CommonPopup_OldBtn_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_Popup_GuideUI:OnUnInitialize()
  if self.InputSwitchBlockedHandle then
    self.GuideModule:UnRegisterGuideInputSwitchBlockedDelegate(self.InputSwitchBlockedHandle)
    self.InputSwitchBlockedHandle = nil
  end
  if self.InputSwitchRecoveredHandle then
    self.GuideModule:UnRegisterGuideInputSwitchRecoveredDelegate(self.InputSwitchRecoveredHandle)
    self.InputSwitchRecoveredHandle = nil
  end
end

function c_UMG_Popup_GuideUI:OnShow()
end

function c_UMG_Popup_GuideUI:OnHidden()
end

function c_UMG_Popup_GuideUI:SwitchBlockedCallBack()
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_Popup_GuideUI:SwitchRecoveredCallBack()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_Popup_GuideUI
