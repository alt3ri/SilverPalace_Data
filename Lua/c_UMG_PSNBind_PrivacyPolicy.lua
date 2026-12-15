local c_UMG_PSNBind_PrivacyPolicy = _SP.MakeClass("StartUpDev/MainModule_VersionUpdate/SM_VU_PSNBind/ControllerBase/c_UMG_PSNBind_PrivacyPolicy_Base")
local NavigationSource = "PSNBind"
local TextID = {
  ProtocolTitle = 1010000168,
  ProtocolBody = 1010000169,
  ViewTerms = 1010000161,
  ViewPrivacy = 1010000162,
  AgreementRequired = 1010000018,
  Agree = 1010000176,
  Refuse = 1010000177,
  DialogTitle = 1010000050,
  ReEnterGame = 1010000197,
  ReturnToReading = 1010000017,
  Scroll = 1000002005
}

function c_UMG_PSNBind_PrivacyPolicy:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextBlock_NoticeTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_NoticeBody_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_TermsService_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_PrivacyPolicy_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Scroll_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Scroll_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Agree_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Refuse_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_PSNBind_PrivacyPolicy:OnUnInitialize()
end

function c_UMG_PSNBind_PrivacyPolicy:OnShow()
  self:SetWidgetLuaBindingLocalizedText("TextBlock_NoticeTitle_Text", TextID.ProtocolTitle)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_TermsService_Text", TextID.ViewTerms)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_PrivacyPolicy_Text", TextID.ViewPrivacy)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Scroll_Text", TextID.Scroll)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Agree_Text", TextID.Agree)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Refuse_Text", TextID.Refuse)
  self:RefreshNoticeBody()
  self.IsScrollHintVisible = nil
  self:SetScrollHintVisibility()
  if _SP.UIManager and _SP.UIManager.ActiveUINavigation then
    _SP.UIManager:ActiveUINavigation(NavigationSource)
  end
  if self.WidgetBP and _SP.UIManager and _SP.UIManager.SwitchFocus then
    _SP.UIManager:SwitchFocus(self.WidgetBP.ScrollBox_Notice, true, true)
  end
end

function c_UMG_PSNBind_PrivacyPolicy:OnHidden()
end

function c_UMG_PSNBind_PrivacyPolicy:SetScrollHintVisibility()
  local scrollBox = self.WidgetBP and self.WidgetBP.ScrollBox_Notice
  local isScrollable = nil ~= scrollBox and nil ~= scrollBox.GetViewFraction and scrollBox:GetViewFraction() < 1
  if self.IsScrollHintVisible == isScrollable then
    return
  end
  self.IsScrollHintVisible = isScrollable
  self:SetWidgetLuaBindingValue("HorizontalBox_Scroll_Visibility", isScrollable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_PSNBind_PrivacyPolicy:RefreshNoticeBody()
  self:SetWidgetLuaBindingLocalizedText("TextBlock_NoticeBody_Text", TextID.ProtocolBody)
  local scrollBox = self.WidgetBP and self.WidgetBP.ScrollBox_Notice
  if scrollBox and scrollBox.ScrollToStart then
    scrollBox:ScrollToStart()
  end
  self.IsScrollHintVisible = nil
  self:SetScrollHintVisibility()
end

function c_UMG_PSNBind_PrivacyPolicy:ClosePanel()
  if self.ParentSubModule then
    self.ParentSubModule:CloseAllPSNBindWidgets()
  end
end

function c_UMG_PSNBind_PrivacyPolicy:AcceptPrivacyPolicy()
  if _SP.TrackSystem and _SP.TrackSystem.ProcessPrivacy then
    _SP.TrackSystem:ProcessPrivacy(true)
  end
  if self.ParentSubModule then
    self.ParentSubModule:OpenPSNBindPage("UMG_PSNBind_LoginMethod")
  end
end

function c_UMG_PSNBind_PrivacyPolicy:RefusePrivacyPolicy()
  if _SP.TrackSystem and _SP.TrackSystem.ProcessPrivacy then
    _SP.TrackSystem:ProcessPrivacy(false)
  end
  if _SP.UIManager == nil or nil == _SP.MultiLanguageManager then
    return
  end
  _SP.UIManager:ShowCommonDialogWidget_Hover({
    title = _SP.MultiLanguageManager:TryGetLocalizedText(TextID.DialogTitle),
    content = _SP.MultiLanguageManager:TryGetLocalizedText(TextID.AgreementRequired),
    confirmCallBack = self.OnClickedReturnToReading,
    cancelCallBack = self.OnClickedReEnterGame,
    ConfirmDescId = TextID.ReturnToReading,
    CancelDescId = TextID.ReEnterGame,
    isNotShowClose = true,
    luaObject = self
  })
end

function c_UMG_PSNBind_PrivacyPolicy:OnClickedReturnToReading()
  UE.UWidgetBlueprintLibrary.SetFocusToGameViewport()
end

function c_UMG_PSNBind_PrivacyPolicy:OnClickedReEnterGame()
  self:ClosePanel()
  _SP.SceneManager:BackToStartUp()
end

function c_UMG_PSNBind_PrivacyPolicy:OpenAgreementUrl(url)
  if nil == url or "" == url then
    return
  end
  if UE.USPUIFunctionLibrary and UE.USPUIFunctionLibrary.ShowWebPageByHeSDK then
    UE.USPUIFunctionLibrary.ShowWebPageByHeSDK(url)
  else
    _SP.Logger.LogWarn("[PSNBind.PrivacyPolicy] LaunchURLByHeSDK is unavailable")
  end
end

function c_UMG_PSNBind_PrivacyPolicy:OpenTermsService()
  local userAgreementUrl
  if self.ParentSubModule and self.ParentSubModule.GetLocalizedAgreementUrls then
    userAgreementUrl = self.ParentSubModule:GetLocalizedAgreementUrls()
  end
  self:OpenAgreementUrl(userAgreementUrl)
end

function c_UMG_PSNBind_PrivacyPolicy:OpenPrivacyPolicy()
  local privacyPolicyUrl
  if self.ParentSubModule and self.ParentSubModule.GetLocalizedAgreementUrls then
    local _, resolvedPrivacyPolicyUrl = self.ParentSubModule:GetLocalizedAgreementUrls()
    privacyPolicyUrl = resolvedPrivacyPolicyUrl
  end
  self:OpenAgreementUrl(privacyPolicyUrl)
end

function c_UMG_PSNBind_PrivacyPolicy:BindEvent_ScrollBox_Notice_OnUserScrolled()
  self:SetScrollHintVisibility()
end

function c_UMG_PSNBind_PrivacyPolicy:BindEvent_ScrollBox_Notice_OnScrollBarVisibilityChanged()
  self:SetScrollHintVisibility()
end

function c_UMG_PSNBind_PrivacyPolicy:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  local inputKeys = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  if UIInputEvent.InputLogicKey == inputKeys.LK_Gamepad_LT then
    self:OpenTermsService()
    return true
  elseif UIInputEvent.InputLogicKey == inputKeys.LK_Gamepad_RT then
    self:OpenPrivacyPolicy()
    return true
  elseif UIInputEvent.InputLogicKey == inputKeys.LK_Gamepad_A or UIInputEvent.NavInputKey == UE.EUINavigationInputKey.FaceButton_Bottom then
    self:AcceptPrivacyPolicy()
    return true
  elseif UIInputEvent.InputLogicKey == inputKeys.LK_Gamepad_B then
    self:RefusePrivacyPolicy()
    return true
  end
  return false
end

return c_UMG_PSNBind_PrivacyPolicy
