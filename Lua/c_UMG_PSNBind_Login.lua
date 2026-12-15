local c_UMG_PSNBind_Login = _SP.MakeClass("StartUpDev/MainModule_VersionUpdate/SM_VU_PSNBind/ControllerBase/c_UMG_PSNBind_Login_Base")
local NavigationSource = "PSNBind"
local TextID = {
  Email = 1010000158,
  VerificationCode = 1000008028,
  Send = 1000008029,
  SendCooldown = 1010000178,
  Resend = 1010000179,
  EmptyEmailHint = 1010000180,
  InvalidEmailHint = 1010000181,
  EmptyCodeHint = 1010000182,
  MailCodeCheckMailError = 1000008164,
  MailCodeInvalidRegisteredAccountError = 1000008165,
  MailCodeDuplicateRegisteredError = 1000008166,
  MailCodeAccountNotExist = 1000008167,
  MailCodeSendOverLimit = 1000008168,
  JsSdkMailCodeSendOverLimit = 1000008169,
  EmailCodeInfoError = 1000008170,
  CodeInvalidError = 1000008171,
  LoginMailCodeErrorLimit = 1000008173,
  ResetPasswordCodeErrorLimit = 1000008174,
  ResetEmailCodeErrorLimit = 1000008175,
  PassportBindOtherError = 1000008176,
  AppAccountNullError = 1000008177,
  PassportNullError = 1000008178,
  MustRebindToOriginalChannelAccount = 1000008179,
  ViewTerms = 1010000161,
  ViewPrivacy = 1010000162,
  AgreementHint = 1000008021,
  AgreementRequired = 1010000018,
  DialogTitle = 1010000050,
  Login = 1010000164,
  QrTitle = 1010000165,
  QrHint = 1010000166,
  Select = 1000002002,
  Back = 1010000128
}
local QrExpiredStates = {
  [-13] = true,
  [2014] = true
}
local QrRetryDelaySec = 3
local SendCodeState = {
  UnUsed = 0,
  Cooldown = 1,
  SendCode = 2,
  Resend = 3
}
local EmailPattern = "^[A-Za-z0-9._%+%-]+@[A-Za-z0-9.-]+%.[A-Za-z][A-Za-z]+$"

local function HasText(text)
  return nil ~= text and nil ~= text:match("%S")
end

local function IsValidEmail(text)
  return HasText(text) and text:match(EmailPattern) ~= nil
end

local ServerErrorTextID = {
  [41] = TextID.MailCodeCheckMailError,
  [50] = TextID.MailCodeInvalidRegisteredAccountError,
  [39] = TextID.MailCodeDuplicateRegisteredError,
  [40] = TextID.MailCodeAccountNotExist,
  [42] = TextID.MailCodeSendOverLimit,
  [2001] = TextID.JsSdkMailCodeSendOverLimit,
  [48] = TextID.EmailCodeInfoError,
  [32] = TextID.CodeInvalidError,
  [38] = TextID.CodeInvalidError,
  [2003] = TextID.LoginMailCodeErrorLimit,
  [2010] = TextID.ResetPasswordCodeErrorLimit,
  [2011] = TextID.ResetEmailCodeErrorLimit,
  [1019] = TextID.PassportBindOtherError,
  [1025] = TextID.AppAccountNullError,
  [1009] = TextID.PassportNullError,
  [1037] = TextID.MustRebindToOriginalChannelAccount
}

local function ShowServerErrorHint(self, errMsg)
  local errorCode = tonumber(tostring(errMsg):match("ServerError:(%d+)"))
  local textID = ServerErrorTextID[errorCode]
  if textID then
    self:ShowInputHint(textID)
  end
end

function c_UMG_PSNBind_Login:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    EditableText_Email_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Email_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Code_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Code_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_SendState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TextBlock_SendCode_UnUsed_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_SendCode_Cooldown_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_SendCode_SendCode_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_SendCode_Resend_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_TermsService_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_PrivacyPolicy_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_AgreeState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TextBlock_ReadAndAgree_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Login_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_QrTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_QRCode_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    TextBlock_ScanCode_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Select_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Return_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.Destroying = false
  self.EmailText = ""
  self.CodeText = ""
  self.VerifyingEmail = nil
  self.AgreementAccepted = false
  self.EmailInFlight = false
  self.CooldownTimer = nil
  self.CooldownRemainingSec = 0
  self.HasSentCode = false
  self.ExpireTimer = nil
  self.RemainingSec = 0
  self.QrRetryTimer = nil
  self.QrRetryRemainingSec = 0
  self.CoreTickHandle = nil
  self.RequestSeq = 0
  self.ActiveSeq = nil
  self.QrTexture = nil
  self.GetCodeEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnGetVerifyCodeResult, self, self.OnGetCodeResult)
  self.VerifyEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnVerifyCodeResult, self, self.OnVerifyCodeResult)
  self.QrReadyEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnQrReady, self, self.OnQrReady)
  self.BindCompleteID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnBindComplete, self, self.OnBindComplete)
end

function c_UMG_PSNBind_Login:OnUnInitialize()
  self.Destroying = true
  local events = {
    self.GetCodeEventID,
    self.VerifyEventID,
    self.QrReadyEventID,
    self.BindCompleteID
  }
  for _, eventID in ipairs(events) do
    if eventID then
      _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(eventID)
    end
  end
  self.GetCodeEventID = nil
  self.VerifyEventID = nil
  self.QrReadyEventID = nil
  self.BindCompleteID = nil
  self:StopCooldown()
  self:StopExpireTimer()
  self:StopQrRetryTimer()
end

function c_UMG_PSNBind_Login:OnShow()
  self.bNeedPlayCommonOutAnimation = true
  self.Destroying = false
  self:StopCooldown()
  self:StopExpireTimer()
  self:StopQrRetryTimer()
  self.ActiveSeq = nil
  self:ResetInputs()
  self:SetWidgetLuaBindingLocalizedText("EditableText_Email_HintText", TextID.Email)
  self:SetWidgetLuaBindingLocalizedText("EditableText_Code_HintText", TextID.VerificationCode)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_SendCode_UnUsed_Text", TextID.Send)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_SendCode_SendCode_Text", TextID.Send)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_SendCode_Resend_Text", TextID.Resend)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_TermsService_Text", TextID.ViewTerms)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_PrivacyPolicy_Text", TextID.ViewPrivacy)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_ReadAndAgree_Text", TextID.AgreementHint)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_QrTitle_Text", TextID.QrTitle)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_ScanCode_Text", TextID.QrHint)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Select_Text", TextID.Select)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Return_Text", TextID.Back)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Login_Text", TextID.Login)
  if _SP.UIManager and _SP.UIManager.ActiveUINavigation then
    _SP.UIManager:ActiveUINavigation(NavigationSource)
  end
  if self.WidgetBP and _SP.UIManager and _SP.UIManager.SwitchFocus then
    _SP.UIManager:SwitchFocus(self.WidgetBP.EditableText_Email, true, true)
  end
  self:RequestQr()
end

function c_UMG_PSNBind_Login:OnHidden()
  self:StopCooldown()
  self:StopExpireTimer()
  self:StopQrRetryTimer()
  self:ClearQrTexture()
  self.EmailInFlight = false
  self.VerifyingEmail = nil
  self.ActiveSeq = nil
end

function c_UMG_PSNBind_Login:BindEvent_EditableText_Email_OnTextChanged(inText)
  self.EmailText = inText and tostring(inText) or ""
  self:RefreshSendCodeState()
end

function c_UMG_PSNBind_Login:BindEvent_EditableText_Email_OnTextCommitted(inText)
  self.EmailText = inText and tostring(inText) or ""
  self:RefreshSendCodeState()
  if self.WidgetBP and _SP.UIManager and _SP.UIManager.SwitchFocus then
    _SP.UIManager:SwitchFocus(self.WidgetBP.EditableText_Code, true, true)
  end
end

function c_UMG_PSNBind_Login:BindEvent_EditableText_Code_OnTextChanged(inText)
  self.CodeText = inText and tostring(inText) or ""
end

function c_UMG_PSNBind_Login:BindEvent_EditableText_Code_OnTextCommitted(inText)
  self.CodeText = inText and tostring(inText) or ""
end

function c_UMG_PSNBind_Login:OpenAgreementUrl(url)
  if nil == url or "" == url then
    return
  end
  if UE.USPUIFunctionLibrary and UE.USPUIFunctionLibrary.ShowWebPageByHeSDK then
    UE.USPUIFunctionLibrary.ShowWebPageByHeSDK(url)
  else
    _SP.Logger.LogWarn("[PSNBind.Login] agreement URL opener is unavailable")
  end
end

function c_UMG_PSNBind_Login:OpenTermsService()
  local userAgreementUrl
  if self.ParentSubModule and self.ParentSubModule.GetLocalizedAgreementUrls then
    userAgreementUrl = self.ParentSubModule:GetLocalizedAgreementUrls()
  end
  self:OpenAgreementUrl(userAgreementUrl)
end

function c_UMG_PSNBind_Login:OpenPrivacyPolicy()
  local privacyPolicyUrl
  if self.ParentSubModule and self.ParentSubModule.GetLocalizedAgreementUrls then
    local _, resolvedPrivacyPolicyUrl = self.ParentSubModule:GetLocalizedAgreementUrls()
    privacyPolicyUrl = resolvedPrivacyPolicyUrl
  end
  self:OpenAgreementUrl(privacyPolicyUrl)
end

function c_UMG_PSNBind_Login:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  local inputKeys = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  if UIInputEvent.InputLogicKey == inputKeys.LK_Gamepad_B then
    self:ShowLoginMethodPage()
    return true
  elseif UIInputEvent.InputLogicKey == inputKeys.LK_Gamepad_X then
    self:OnGetCode()
    return true
  elseif UIInputEvent.InputLogicKey == inputKeys.LK_Gamepad_Y then
    self:OnSubmitCode()
    return true
  elseif UIInputEvent.InputLogicKey == inputKeys.LK_Gamepad_LB then
    self:OpenTermsService()
    return true
  elseif UIInputEvent.InputLogicKey == inputKeys.LK_Gamepad_RB then
    self:OpenPrivacyPolicy()
    return true
  elseif UIInputEvent.InputLogicKey == inputKeys.LK_Gamepad_LT then
    self:SetAgreementAccepted(not self.AgreementAccepted)
    return true
  end
  return false
end

function c_UMG_PSNBind_Login:SetAgreementAccepted(accepted)
  self.AgreementAccepted = true == accepted
  self:SetWidgetLuaBindingValue("WidgetSwitcher_AgreeState_ActiveWidgetIndex", self.AgreementAccepted and 1 or 0)
end

function c_UMG_PSNBind_Login:ShowAgreementRequired()
  if _SP.UIManager == nil or nil == _SP.MultiLanguageManager then
    return
  end
  _SP.UIManager:ShowCommonDialogWidget_Hover({
    title = _SP.MultiLanguageManager:TryGetLocalizedText(TextID.DialogTitle),
    content = _SP.MultiLanguageManager:TryGetLocalizedText(TextID.AgreementRequired),
    confirmCallBack = self.OnAgreementRequiredConfirmed,
    cancelCallBack = function()
      UE.UWidgetBlueprintLibrary.SetFocusToGameViewport()
    end,
    luaObject = self,
    isNotShowClose = true
  })
end

function c_UMG_PSNBind_Login:OnAgreementRequiredConfirmed()
  UE.UWidgetBlueprintLibrary.SetFocusToGameViewport()
  self:SetAgreementAccepted(true)
  self:OnSubmitCode()
end

function c_UMG_PSNBind_Login:ShowInputHint(textID)
  if _SP.UIManager == nil or nil == _SP.MultiLanguageManager then
    return
  end
  _SP.UIManager:ShowToastWidget(_SP.MultiLanguageManager:TryGetLocalizedText(textID))
end

function c_UMG_PSNBind_Login:ClosePanel()
  if self.ParentSubModule then
    self.ParentSubModule:CloseAllPSNBindWidgets()
  end
end

function c_UMG_PSNBind_Login:ShowLoginMethodPage()
  self:CancelQrSession()
  if self.ParentSubModule then
    self.ParentSubModule:OpenPSNBindPage("UMG_PSNBind_LoginMethod")
  end
end

function c_UMG_PSNBind_Login:FocusCodeInput()
  local focusWidget = self.WidgetBP and self.WidgetBP.EditableText_Code
  if nil == focusWidget then
    return
  end
  if _SP.UIManager and _SP.UIManager.SwitchFocus then
    _SP.UIManager:SwitchFocus(focusWidget, true, true)
  end
end

function c_UMG_PSNBind_Login:RefreshSendCodeState()
  if self.Destroying then
    return
  end
  local state = SendCodeState.UnUsed
  if IsValidEmail(self.EmailText) then
    if self.CooldownTimer ~= nil then
      state = SendCodeState.Cooldown
    elseif self.HasSentCode then
      state = SendCodeState.Resend
    else
      state = SendCodeState.SendCode
    end
  end
  self:SetWidgetLuaBindingValue("WidgetSwitcher_SendState_ActiveWidgetIndex", state)
  if state == SendCodeState.Cooldown then
    local seconds = math.max(0, math.ceil(tonumber(self.CooldownRemainingSec) or 0))
    self:SetWidgetLuaBindingLocalizedText("TextBlock_SendCode_Cooldown_Text", TextID.SendCooldown, nil, seconds)
  end
end

function c_UMG_PSNBind_Login:ResetInputs()
  self.EmailText = ""
  self.CodeText = ""
  self.VerifyingEmail = nil
  self.HasSentCode = false
  self:SetWidgetLuaBindingValue("EditableText_Email_Text", "")
  self:SetWidgetLuaBindingValue("EditableText_Code_Text", "")
  self:SetAgreementAccepted(false)
  self:RefreshSendCodeState()
end

function c_UMG_PSNBind_Login:OnGetCode()
  if self.EmailInFlight or self.CooldownTimer ~= nil or not IsValidEmail(self.EmailText) then
    return
  end
  self.EmailInFlight = true
  UE.ULoginExtension.GetCodeByUser("login", "email", "", self.EmailText)
end

function c_UMG_PSNBind_Login:OnGetCodeResult(states, errMsg, loginSource, channelName, coolDownSeconds, codeLength)
  if not self.EmailInFlight then
    return
  end
  self.EmailInFlight = false
  if 1 == states then
    self.HasSentCode = true
    self:StartCooldown(coolDownSeconds)
    self:FocusCodeInput()
  else
    ShowServerErrorHint(self, errMsg)
    _SP.Logger.LogWarn(string.format("[PSNBind.Login] GetCode error states=%s msg=%s", tostring(states), tostring(errMsg)))
  end
end

function c_UMG_PSNBind_Login:OnSubmitCode()
  if self.EmailInFlight then
    return
  end
  if not HasText(self.EmailText) then
    self:ShowInputHint(TextID.EmptyEmailHint)
    return
  end
  if not IsValidEmail(self.EmailText) then
    self:ShowInputHint(TextID.InvalidEmailHint)
    return
  end
  if not HasText(self.CodeText) then
    self:ShowInputHint(TextID.EmptyCodeHint)
    return
  end
  if not self.AgreementAccepted then
    self:ShowAgreementRequired()
    return
  end
  local verifyingEmail = self.EmailText
  self.VerifyingEmail = verifyingEmail
  self.EmailInFlight = true
  UE.ULoginExtension.VerifyCodeByUser("login", "email", "", verifyingEmail, self.CodeText)
end

function c_UMG_PSNBind_Login:OnVerifyCodeResult(states, errMsg, loginSource, channelUid, channelName, userInfo)
  if not self.EmailInFlight then
    return
  end
  self.EmailInFlight = false
  local verifyingEmail = self.VerifyingEmail or self.EmailText
  self.VerifyingEmail = nil
  if 1 == states and userInfo then
    if self.ParentSubModule then
      self.ParentSubModule:CompletePSNBind({
        ChannelName = channelName,
        ChannelUid = channelUid,
        UserInfo = userInfo
      }, verifyingEmail, false)
    end
  else
    ShowServerErrorHint(self, errMsg)
    _SP.Logger.LogWarn(string.format("[PSNBind.Login] VerifyCode error states=%s msg=%s", tostring(states), tostring(errMsg)))
  end
end

function c_UMG_PSNBind_Login:RequestQr()
  self:StopQrRetryTimer()
  self:ClearQrTexture()
  self:StopExpireTimer()
  self.RequestSeq = self.RequestSeq + 1
  self.ActiveSeq = self.RequestSeq
  UE.ULoginExtension.GenerateBindQrCode()
end

function c_UMG_PSNBind_Login:OnQrReady(state, qrTexture, expireSec)
  if self.ActiveSeq == nil then
    return
  end
  if 1 == state and qrTexture then
    self.QrTexture = qrTexture
    self:SetWidgetLuaBindingValue("Image_QRCode_SetBrushFromTexture", qrTexture)
    self:StartExpireTimer(expireSec)
  else
    _SP.Logger.LogWarn(string.format("[PSNBind.Login] QR generation error state=%s texture=%s expire=%s", tostring(state), tostring(qrTexture), tostring(expireSec)))
    self:ScheduleQrRetry()
  end
end

function c_UMG_PSNBind_Login:OnBindComplete(states, errMsg, heLoginInfo)
  if self.ActiveSeq == nil then
    return
  end
  self:StopExpireTimer()
  if 1 == states and heLoginInfo then
    self.ActiveSeq = nil
    self:ShowQrBindingSuccess(heLoginInfo)
  elseif self:IsQrExpiredState(states, errMsg) then
    self:OnQrExpired()
  else
    ShowServerErrorHint(self, errMsg)
    _SP.Logger.LogWarn(string.format("[PSNBind.Login] QR bind error states=%s msg=%s", tostring(states), tostring(errMsg)))
    self:ScheduleQrRetry()
  end
end

function c_UMG_PSNBind_Login:IsQrExpiredState(states, errMsg)
  if QrExpiredStates[tonumber(states)] then
    return true
  end
  return 0 == tonumber(states) and tostring(errMsg):find("token-poll timeout", 1, true) ~= nil
end

function c_UMG_PSNBind_Login:ShowQrBindingSuccess(heLoginInfo)
  self:CancelQrSession()
  if self.ParentSubModule then
    self.bNeedPlayCommonOutAnimation = false
    self.ParentSubModule:CloseWidget(self.WidgetName)
    self.ParentSubModule:CompletePSNBind(heLoginInfo, heLoginInfo.ChannelUid, true)
  end
end

function c_UMG_PSNBind_Login:ScheduleQrRetry()
  self.ActiveSeq = nil
  self:StopExpireTimer()
  self:ClearQrTexture()
  if not self.bIsShow or self.Destroying then
    return
  end
  self:StopQrRetryTimer()
  self.QrRetryRemainingSec = QrRetryDelaySec
  self.QrRetryTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.QrRetryTimer:Bind(self, self.OnQrRetryTimerTick)
  self.QrRetryTimer:Start(true, 1.0)
  self:EnsureCoreTick()
end

function c_UMG_PSNBind_Login:StopQrRetryTimer()
  if self.QrRetryTimer then
    self.QrRetryTimer:UnBind()
    self.QrRetryTimer:Reset()
    self.QrRetryTimer = nil
  end
  self.QrRetryRemainingSec = 0
  self:ReleaseCoreTickIfIdle()
end

function c_UMG_PSNBind_Login:OnQrRetryTimerTick()
  self.QrRetryRemainingSec = self.QrRetryRemainingSec - 1
  if self.QrRetryRemainingSec <= 0 then
    self:StopQrRetryTimer()
    if self.bIsShow then
      self:RequestQr()
    end
  end
end

function c_UMG_PSNBind_Login:ClearQrTexture()
  self.QrTexture = nil
  if not self.Destroying then
    self:SetWidgetLuaBindingValue("Image_QRCode_SetBrushFromTexture", nil)
  end
end

function c_UMG_PSNBind_Login:CancelQrSession()
  self.ActiveSeq = nil
  self:StopExpireTimer()
  self:StopQrRetryTimer()
  self:ClearQrTexture()
end

function c_UMG_PSNBind_Login:OnQrExpired()
  self.ActiveSeq = nil
  self:StopExpireTimer()
  self:ClearQrTexture()
  if self.bIsShow then
    self:RequestQr()
  end
end

function c_UMG_PSNBind_Login:StartCooldown(seconds)
  self:StopCooldown()
  self.CooldownRemainingSec = tonumber(seconds) or 0
  if self.CooldownRemainingSec <= 0 then
    return
  end
  self.CooldownTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.CooldownTimer:Bind(self, self.OnCooldownTimerTick)
  self.CooldownTimer:Start(true, 1.0)
  self:RefreshSendCodeState()
  self:EnsureCoreTick()
end

function c_UMG_PSNBind_Login:StopCooldown()
  if self.CooldownTimer then
    self.CooldownTimer:UnBind()
    self.CooldownTimer:Reset()
    self.CooldownTimer = nil
  end
  self.CooldownRemainingSec = 0
  self:RefreshSendCodeState()
  self:ReleaseCoreTickIfIdle()
end

function c_UMG_PSNBind_Login:OnCooldownTimerTick()
  self.CooldownRemainingSec = self.CooldownRemainingSec - 1
  if self.CooldownRemainingSec <= 0 then
    self:StopCooldown()
  else
    self:RefreshSendCodeState()
  end
end

function c_UMG_PSNBind_Login:StartExpireTimer(seconds)
  self:StopExpireTimer()
  self.RemainingSec = tonumber(seconds) or 0
  if self.RemainingSec <= 0 then
    self:OnQrExpired()
    return
  end
  self.ExpireTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.ExpireTimer:Bind(self, self.OnExpireTimerTick)
  self.ExpireTimer:Start(true, 1.0)
  self:EnsureCoreTick()
end

function c_UMG_PSNBind_Login:StopExpireTimer()
  if self.ExpireTimer then
    self.ExpireTimer:UnBind()
    self.ExpireTimer:Reset()
    self.ExpireTimer = nil
  end
  self.RemainingSec = 0
  self:ReleaseCoreTickIfIdle()
end

function c_UMG_PSNBind_Login:OnExpireTimerTick()
  self.RemainingSec = self.RemainingSec - 1
  if self.RemainingSec <= 0 then
    self:OnQrExpired()
  end
end

function c_UMG_PSNBind_Login:EnsureCoreTick()
  if self.CoreTickHandle ~= nil then
    return
  end
  if nil == _SP.LuaCoreTicker then
    _SP.Logger.LogError("[PSNBind.Login] LuaCoreTicker is nil")
    return
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_PSNBind_Login:ReleaseCoreTickIfIdle()
  if self.CoreTickHandle == nil or nil ~= self.CooldownTimer or nil ~= self.ExpireTimer or nil ~= self.QrRetryTimer then
    return
  end
  if _SP.LuaCoreTicker then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  end
  self.CoreTickHandle = nil
end

function c_UMG_PSNBind_Login:OnCoreTick(deltaTime)
  if self.CooldownTimer then
    self.CooldownTimer:TickEvent(deltaTime)
  end
  if self.ExpireTimer then
    self.ExpireTimer:TickEvent(deltaTime)
  end
  if self.QrRetryTimer then
    self.QrRetryTimer:TickEvent(deltaTime)
  end
  self:ReleaseCoreTickIfIdle()
end

return c_UMG_PSNBind_Login
