local c_UMG_PSNBind_LoginMethod = _SP.MakeClass("StartUpDev/MainModule_VersionUpdate/SM_VU_PSNBind/ControllerBase/c_UMG_PSNBind_LoginMethod_Base")
local NavigationSource = "PSNBind"
local TextID = {
  Title = 1010000174,
  Subtitle = 1010000155,
  ExistingAccount = 1010000156,
  CreateAccount = 1010000157,
  CreateAccountConfirm = 1000008022,
  Select = 1000002002,
  Close = 1000002004,
  Scroll = 1000002005
}

function c_UMG_PSNBind_LoginMethod:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextBlock_LoginMethodTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_LoginMethodBody_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_LoginExist_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_LoginExist_Selected_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_CreateAccout_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_CreateAccout_Selected_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Scroll_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Scroll_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Select_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PsnInFlight = false
  local authentic = _SP.VersionUpdateManager and _SP.VersionUpdateManager.Authentic
  if authentic then
    self.PsnResultBindID = authentic:RegisterPSNQuickLoginResultDelegate(self, self.OnPsnQuickLoginResult)
    self.HeLoginBindID = authentic:RegisterHeLoginDelegate(self, self.OnPsnLoginSucceeded)
  end
end

function c_UMG_PSNBind_LoginMethod:OnUnInitialize()
  local authentic = _SP.VersionUpdateManager and _SP.VersionUpdateManager.Authentic
  if authentic then
    if self.PsnResultBindID then
      authentic:UnRegisterPSNQuickLoginResultDelegate(self.PsnResultBindID)
      self.PsnResultBindID = nil
    end
    if self.HeLoginBindID then
      authentic:UnRegisterHeLoginDelegate(self.HeLoginBindID)
      self.HeLoginBindID = nil
    end
  end
  self.PsnInFlight = false
end

function c_UMG_PSNBind_LoginMethod:OnShow()
  self.bNeedPlayCommonOutAnimation = true
  self:SetPSNQuickLoginButtonsEnabled(true)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_LoginMethodTitle_Text", TextID.Title)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_LoginMethodBody_Text", TextID.Subtitle)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_LoginExist_Text", TextID.ExistingAccount)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_CreateAccout_Selected_Text", TextID.CreateAccount)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_LoginExist_Selected_Text", TextID.ExistingAccount)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_CreateAccout_Text", TextID.CreateAccount)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Scroll_Text", TextID.Scroll)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Select_Text", TextID.Select)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Close_Text", TextID.Close)
  self:SetScrollHintVisibility()
  if _SP.UIManager and _SP.UIManager.ActiveUINavigation then
    _SP.UIManager:ActiveUINavigation(NavigationSource)
  end
  if self.WidgetBP and _SP.UIManager and _SP.UIManager.SwitchFocus then
    _SP.UIManager:SwitchFocus(self.WidgetBP.SPButton_loginExist, true, true)
  end
end

function c_UMG_PSNBind_LoginMethod:OnHidden()
  self.PsnInFlight = false
end

function c_UMG_PSNBind_LoginMethod:SetScrollHintVisibility()
  local scrollBox = self.WidgetBP and self.WidgetBP.ScrollBox_LoginMethod
  local isScrollable = nil ~= scrollBox and nil ~= scrollBox.GetViewFraction and scrollBox:GetViewFraction() < 1
  self:SetWidgetLuaBindingValue("HorizontalBox_Scroll_Visibility", isScrollable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_PSNBind_LoginMethod:ClosePanel()
  if self.ParentSubModule then
    self.ParentSubModule:CloseAllPSNBindWidgets()
  end
end

function c_UMG_PSNBind_LoginMethod:ShowLoginPage()
  if self.ParentSubModule then
    self.ParentSubModule:OpenPSNBindPage("UMG_PSNBind_Login")
  end
end

function c_UMG_PSNBind_LoginMethod:ShowCreateAccountConfirmDialog()
  if _SP.UIManager == nil or nil == _SP.MultiLanguageManager then
    return
  end
  _SP.UIManager:ShowCommonDialogWidget_Hover({
    title = _SP.MultiLanguageManager:TryGetLocalizedText(1010000050),
    content = _SP.MultiLanguageManager:TryGetLocalizedText(TextID.CreateAccountConfirm),
    confirmCallBack = self.OnCreateAccountConfirmed,
    cancelCallBack = self.OnCreateAccountCancelled,
    luaObject = self,
    isNotShowClose = true
  })
end

function c_UMG_PSNBind_LoginMethod:OnCreateAccountConfirmed()
  UE.UWidgetBlueprintLibrary.SetFocusToGameViewport()
  self:OnPsnQuickLogin()
end

function c_UMG_PSNBind_LoginMethod:OnCreateAccountCancelled()
  UE.UWidgetBlueprintLibrary.SetFocusToGameViewport()
end

function c_UMG_PSNBind_LoginMethod:SetPSNQuickLoginButtonsEnabled(enabled)
  if self.WidgetBP == nil then
    return
  end
  if self.WidgetBP.SPButton_loginExist then
    self.WidgetBP.SPButton_loginExist:SetIsEnabled(enabled)
  end
  if self.WidgetBP.SPButton_CreateAccount then
    self.WidgetBP.SPButton_CreateAccount:SetIsEnabled(enabled)
  end
end

function c_UMG_PSNBind_LoginMethod:SetPSNQuickLoginInFlight(inFlight)
  self.PsnInFlight = inFlight
  self.bNeedPlayCommonOutAnimation = not inFlight
  self:SetPSNQuickLoginButtonsEnabled(not inFlight)
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(inFlight and UE.ESlateVisibility.Hidden or UE.ESlateVisibility.SelfHitTestInvisible)
    if not inFlight and _SP.UIManager and _SP.UIManager.SwitchFocus then
      _SP.UIManager:SwitchFocus(self.WidgetBP.SPButton_CreateAccount, true, true)
    end
  end
end

function c_UMG_PSNBind_LoginMethod:OnPsnQuickLogin()
  if self.PsnInFlight then
    return
  end
  local authentic = _SP.VersionUpdateManager and _SP.VersionUpdateManager.Authentic
  if nil == authentic or nil == authentic.HeLogin then
    _SP.Logger.LogError("[PSNBind.LoginMethod] PSN quick login unavailable")
    return
  end
  self:SetPSNQuickLoginInFlight(true)
  _SP.Logger.Log("[PSNBind.LoginMethod] OnPsnQuickLogin -> Authentic HeLogin(psn)")
  if not authentic:HeLogin("psn") then
    self:SetPSNQuickLoginInFlight(false)
  end
end

function c_UMG_PSNBind_LoginMethod:OnPsnLoginSucceeded()
  if not self.PsnInFlight then
    return
  end
  self.PsnInFlight = false
  if self.ParentSubModule then
    self.ParentSubModule:SetPrivacyPolicyAgreed()
    self.ParentSubModule:CloseAllPSNBindWidgets()
  end
end

function c_UMG_PSNBind_LoginMethod:OnPsnQuickLoginResult(state, info)
  if not self.PsnInFlight then
    return
  end
  if 10 == state then
    return
  end
  self:SetPSNQuickLoginInFlight(false)
  if 1 ~= state then
    _SP.Logger.LogWarn(string.format("[PSNBind.LoginMethod] PSN quick login result state=%s info=%s", tostring(state), tostring(info)))
  end
end

function c_UMG_PSNBind_LoginMethod:BindEvent_ScrollBox_LoginMethod_OnUserScrolled()
  self:SetScrollHintVisibility()
end

function c_UMG_PSNBind_LoginMethod:BindEvent_ScrollBox_LoginMethod_OnScrollBarVisibilityChanged()
  self:SetScrollHintVisibility()
end

function c_UMG_PSNBind_LoginMethod:BindEvent_SPButton_loginExist_OnClicked()
  self:ShowLoginPage()
end

function c_UMG_PSNBind_LoginMethod:BindEvent_SPButton_CreateAccount_OnClicked()
  self:ShowCreateAccountConfirmDialog()
end

function c_UMG_PSNBind_LoginMethod:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if self.PsnInFlight then
    return true
  end
  local inputKeys = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  if UIInputEvent.InputLogicKey == inputKeys.LK_Gamepad_B then
    self:ClosePanel()
    return true
  end
  return false
end

return c_UMG_PSNBind_LoginMethod
