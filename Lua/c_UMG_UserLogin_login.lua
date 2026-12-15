local c_UMG_UserLogin_login = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_UserLogin_login:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Start = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GameName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_SeverName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Disclaimer = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_LoginWithConnectBtn = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_LoginWithoutConnectBtn = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Login_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_LoginPrompt = _SP.CommonDefine.WidgetLuaBindingType.FText,
    I_QueueSwitch_Active = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_ShowWaingNumber = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ShowWaitingCountdown = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_AccountInputPrompt = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_PasswordInputPrompt = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Server_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Server_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.GameName_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Login_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.IsTryEnterGame = false
  self.OnClickAnywhereHandle = nil
  self.Handles = {}
  self.loadHandleTable = {}
  self:SetWidgetLuaBindingValue("Text_SeverName", "")
  self:SetWidgetLuaBindingLocalizedText("Text_Disclaimer", 1010000042)
  self:SetWidgetLuaBindingLocalizedText("Text_LoginWithConnectBtn", 1010000025)
  self:SetWidgetLuaBindingLocalizedText("Text_LoginWithoutConnectBtn", 1010000026)
  self:SetWidgetLuaBindingLocalizedText("Text_AccountInputPrompt", 1010000116)
  self:SetWidgetLuaBindingLocalizedText("Text_PasswordInputPrompt", 1010000117)
  self:SetWidgetLuaBindingLocalizedText("Text_Start", 1010000081)
  self.WidgetBP.InputPrompt_Server:WBPSetText(self:ReplaceButtonIcon("Gamepad_FaceButton_Left"))
  self.WidgetBP.InputPrompt_GameStart:WBPSetText(self:ReplaceButtonIcon("Gamepad_FaceButton_Bottom"))
  self:UpdateWaitingPromptInformation(999, nil)
  self.SysLoginV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
  self:SetWidgetLuaBindingValue("Panel_Server_Visibility", self:IsServerEntryVisible() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:BindQueueSystem()
  self:SetWidgetLuaBindingValue("Txt_Server_Text", "")
end

function c_UMG_UserLogin_login:OnLanguageChanged()
  local language = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  local langSetting = _SP.VersionUpdateManager.Resource.ResourceConfig.SplashConfigs[language]
  langSetting = langSetting or _SP.VersionUpdateManager.Resource.ResourceConfig.EnSplashSetting
  if nil ~= langSetting then
    local gameHandle, gameObject = _SP.LoadManager:SyncLoadAsset(langSetting.TexGameLogo, "LoginGameLogo")
    if gameObject then
      self.loadHandleTable[#self.loadHandleTable + 1] = gameHandle
      self.WidgetBP.ImageGameLogo:SetBrushFromTexture(gameObject, true)
    end
  end
end

function c_UMG_UserLogin_login:OnUnInitialize()
  for _, v in pairs(self.loadHandleTable) do
    _SP.LoadManager:ReleaseLoadHandle(v)
  end
  self.loadHandleTable = {}
  self:UnBindQueueSystem()
end

function c_UMG_UserLogin_login:OnShow()
  _SP.Logger.Log("[LoginProcedure] c_UMG_UserLogin_login:OnShow called")
  self.SysLoginV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
  self.IsLoggedIn = _SP.VersionUpdateManager.Authentic.IsLoggedIn
  self.WidgetBP.EditableText_ID:SetText("")
  self.WidgetBP.EditableText_PWD:SetText("")
  self:SetWidgetLuaBindingValue("I_QueueSwitch_Active", 0)
  if _SP.GEnv.AuthRequired then
    self.OnHeLoginOutHandle = _SP.VersionUpdateManager.Authentic.OnHeLogoutDelegate:Register(self, self.OnHeLoginOut)
    self.OnAuthenticDoneHandle = _SP.VersionUpdateManager.Authentic.OnAuthenticDone:Register(self, self.OnAuthenticDone)
  end
  self.OnLanguageChangedHandle = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
  self:OnLanguageChanged()
  self:UserLogin()
  self.ReadySetLoginInfo = true
end

function c_UMG_UserLogin_login:OnHidden()
  if _SP.GEnv.AuthRequired then
    if self.OnHeLoginOutHandle then
      _SP.VersionUpdateManager.Authentic.OnHeLogoutDelegate:UnRegister(self.OnHeLoginOutHandle)
    end
    self.OnHeLoginOutHandle = nil
    if self.OnAuthenticDoneHandle then
      _SP.VersionUpdateManager.Authentic.OnAuthenticDone:UnRegister(self.OnAuthenticDoneHandle)
    end
    self.OnAuthenticDoneHandle = nil
  end
  if self.UpdataServerInfoHandle and self.SysLoginV1 then
    self.SysLoginV1:UnregisterDelServerSelect(self.UpdataServerInfoHandle)
    self.UpdataServerInfoHandle = nil
  end
  if self.OnLanguageChangedHandle then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.OnLanguageChangedHandle)
  end
  self:UnBindFocusObserverView()
  _SP.SPUtil.ShowMouseCursor(false, "UMG_UserLogin_login")
  self.ReadySetLoginInfo = false
end

function c_UMG_UserLogin_login:SetOwner(InOwner)
  self.OwnerLuaObj = InOwner
  self:BindFocusObserverView()
end

function c_UMG_UserLogin_login:BindFocusObserverView()
  if self.OwnerLuaObj == nil then
    return
  end
  local OwnerWidget = self.OwnerLuaObj.WidgetBP
  if OwnerWidget and OwnerWidget.Button_Start then
    _SP.UIManager:AddSelfFocusObserverView(OwnerWidget.Button_Start, self.WidgetBP)
  end
end

function c_UMG_UserLogin_login:UnBindFocusObserverView()
  if self.OwnerLuaObj == nil then
    return
  end
  local OwnerWidget = self.OwnerLuaObj.WidgetBP
  if OwnerWidget and OwnerWidget.Button_Start then
    _SP.UIManager:RemoveSelfFocusObserverView(OwnerWidget.Button_Start, self.WidgetBP)
  end
end

function c_UMG_UserLogin_login:BindQueueSystem()
  local LoginQueueSystem = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.QueueSystem
  self.Handles.DelEnterQueue = LoginQueueSystem:RegisterDelEnterQueue(self, self.OnDelEnterQueue)
  self.Handles.DelQuitQueueCompleted = LoginQueueSystem:RegisterDelQuitQueueCompleted(self, self.EndLoginQueue)
  self.Handles.DelUpdateQueueInfo = LoginQueueSystem:RegisterDelUpdateQueueInfo(self, self.UpdateWaitingPrompt)
end

function c_UMG_UserLogin_login:UnBindQueueSystem()
  local LoginQueueSystem = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.QueueSystem
  if self.Handles.DelEnterQueue then
    LoginQueueSystem:UnregisterDelEnterQueue(self.Handles.DelEnterQueue)
    self.Handles.DelEnterQueue = nil
  end
  if self.Handles.DelQuitQueueCompleted then
    LoginQueueSystem:UnregisterDelQuitQueueCompleted(self.Handles.DelQuitQueueCompleted)
    self.Handles.DelQuitQueueCompleted = nil
  end
  if self.Handles.DelUpdateQueueInfo then
    LoginQueueSystem:UnregisterDelUpdateQueueInfo(self.Handles.DelUpdateQueueInfo)
    self.Handles.DelUpdateQueueInfo = nil
  end
end

function c_UMG_UserLogin_login:OnDelEnterQueue(RemainQueue, RemainTime, bSucceed, ErrStr)
  _SP.Logger.Log(string.format("[LoginProcedure] c_UMG_UserLogin_login:OnDelEnterQueue RemainQueue=%s bSucceed=%s", tostring(RemainQueue), tostring(bSucceed)))
  if bSucceed then
    self:UpdateWaitingPromptInformation(RemainQueue, RemainTime)
    self.WidgetBP:StopAllAnimations()
    if not _SP.GEnv.AuthRequired then
      self:SetWidgetLuaBindingValue("GameName_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("Login_Visibility", UE.ESlateVisibility.Collapsed)
    end
    self.WidgetBP.Switcher_Queue:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Switcher_Queue:SetActiveWidgetIndex(1)
    self:SetWidgetLuaBindingValue("I_QueueSwitch_Active", 1)
    _SP.Logger.Log("[LoginProcedure] OnDelEnterQueue: AuthRequired=" .. tostring(_SP.GEnv.AuthRequired) .. " SwitcherVis=" .. tostring(self.WidgetBP.Switcher_Queue:GetVisibility()) .. " Idx=" .. tostring(self.WidgetBP.Switcher_Queue:GetActiveWidgetIndex()))
    self:PlayAnimation("Login_In")
  end
end

function c_UMG_UserLogin_login:EndLoginQueue()
  local ActiveIndex = self.WidgetBP.Switcher_Queue:GetActiveWidgetIndex()
  if 1 == ActiveIndex then
    self.WidgetBP:StopAllAnimations()
    self:UpdateWaitingPromptInformation(999, nil)
    if not _SP.GEnv.AuthRequired then
      self:SetWidgetLuaBindingValue("GameName_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("Login_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self:PlayAnimation("Login_Out")
  end
end

function c_UMG_UserLogin_login:UpdateWaitingPrompt(CurrentSorting, InCountdown, bSucceed, ErrStr)
  _SP.Logger.Log(string.format("[LoginProcedure] c_UMG_UserLogin_login:UpdateWaitingPrompt CurrentSorting=%s bSucceed=%s", tostring(CurrentSorting), tostring(bSucceed)))
  if not bSucceed then
    local LoginMain = self.ViewModel:GetWidgetLuaObject("UMG_UserLogin_Main")
    if LoginMain then
      LoginMain:OnEndQueuing()
    end
    self:EndLoginQueue()
  else
    self:UpdateWaitingPromptInformation(CurrentSorting, InCountdown)
  end
end

function c_UMG_UserLogin_login:UpdateWaitingPromptInformation(CurrentSorting, InCountdown)
  local WaitNumberText = self.GetTextUseID(1010000098)
  local WaitNumber = string.gsub(WaitNumberText, "{0}", tostring(CurrentSorting or 999))
  self:SetWidgetLuaBindingValue("Text_ShowWaingNumber", self.GetTextUseID(1010000097) .. WaitNumber)
  self:SetWidgetLuaBindingValue("Text_ShowWaitingCountdown", self:MinutesToTime(InCountdown))
end

function c_UMG_UserLogin_login:UserLogin()
  if _SP.GEnv.AuthRequired and _SP.VersionUpdateManager.Authentic.IsLoggedIn then
    self:OnAuthenticDone(_SP.VersionUpdateManager.Authentic.CachedUserName)
  end
  self:UpdateLoginShow()
end

function c_UMG_UserLogin_login:UpdateLoginShow()
  if _SP.GEnv.AuthRequired then
    self:SetWidgetLuaBindingValue("GameName_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Login_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("GameName_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Login_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    local InputId = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.MainModule.InputId or "a"
    local InputPassword = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.MainModule.InputPassword or "a"
    self.WidgetBP.EditableText_ID:SetText(InputId)
    self.WidgetBP.EditableText_PWD:SetText(InputPassword)
    self:SyncUnauthLoginInfo()
    self:SetWidgetLuaBindingLocalizedText("Text_LoginWithConnectBtn", 1010000025)
    self:SetWidgetLuaBindingLocalizedText("Text_LoginWithoutConnectBtn", 1010000026)
  end
  self:BindSelectedServerName()
end

function c_UMG_UserLogin_login:OnHeLoginOut()
  self.IsTryEnterGame = false
  self.IsLoggedIn = false
  self:EndLoginQueue()
  self.WidgetBP.Switcher_Queue:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("Text_LoginChange", 1010000023)
end

function c_UMG_UserLogin_login:OnAuthenticDone(ChannelUserName)
  self.IsLoggedIn = true
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("Text_LoginChange", 1010000022)
  self.WidgetBP.Switcher_Queue:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local ShowTextFmt = self.GetTextUseID(1010000073)
  local channel = _SP.VersionUpdateManager:GetVersionUpdateChannel()
  local DisplayUserName
  if channel.IsTapTap or channel.IsBilibili then
    DisplayUserName = ChannelUserName
  else
    DisplayUserName = self.MaskString(ChannelUserName)
  end
  local ReplacementUserName = string.gsub(DisplayUserName, "%%", "%%%%")
  local ShowText = string.gsub(ShowTextFmt, "{0}", ReplacementUserName)
  self:SetWidgetLuaBindingValue("Text_LoginPrompt", ShowText)
  local bShowLoginPrompt = true
  bShowLoginPrompt = not _SP.VersionUpdateManager:GetVersionUpdateChannel().IsBilibili
  if bShowLoginPrompt then
    self:PlayAnimation("LoginPromptShow")
  end
  self:TryOpenServerPopup()
end

function c_UMG_UserLogin_login:TryOpenServerPopup()
  if self.SysLoginV1 == nil then
    self.SysLoginV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
  end
  if self.SysLoginV1 then
    local IsFirstLogin = self.SysLoginV1:IsFirstLogin()
    if IsFirstLogin and self:IsServerEntryVisible() then
      self:BindEvent_Btn_Server_OnClicked()
    end
  end
end

function c_UMG_UserLogin_login:BindSelectedServerName()
  if self.SysLoginV1 == nil then
    self.SysLoginV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
  end
  if nil ~= self.UpdataServerInfoHandle then
    self.SysLoginV1:UnregisterDelServerSelect(self.UpdataServerInfoHandle)
  end
  self:SetServerNameText("")
  self:SetServerInfo()
  self.UpdataServerInfoHandle = self.SysLoginV1:RegisterDelServerSelect(self, self.UpdateServerInfo)
end

function c_UMG_UserLogin_login:SetServerInfo()
  if self.SysLoginV1 == nil then
    self.SysLoginV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
  end
  local server = self.SysLoginV1:GetSelectServerInfo()
  if server then
    self:SetServerNameText(server.name)
  end
end

function c_UMG_UserLogin_login:SetServerNameText(SvrName)
  self:SetWidgetLuaBindingValue("Txt_Server_Text", SvrName or "")
  self:SetWidgetLuaBindingValue("Text_SeverName", SvrName or "")
end

function c_UMG_UserLogin_login:CanSetLoginInfo()
  return self.ReadySetLoginInfo == true and self.WidgetBP ~= nil
end

function c_UMG_UserLogin_login:SetLoginInfo(id, password)
  if nil == id or nil == password then
    return false
  end
  if self:CanSetLoginInfo() ~= true then
    return false
  end
  self.WidgetBP.EditableText_ID:SetText(id)
  self.WidgetBP.EditableText_PWD:SetText(password)
  if nil == self.SysLoginV1 then
    self.SysLoginV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
  end
  if nil ~= self.SysLoginV1 then
    self.SysLoginV1:UpdateUnauthUserInfo(id, password)
    return true
  end
  return false
end

function c_UMG_UserLogin_login:UpdateServerInfo(idx, SvrName)
  if nil ~= SvrName then
    self:SetServerNameText(SvrName)
  end
end

function c_UMG_UserLogin_login:BindEvent_Button_LoginWithConnect_OnClicked()
  local bSuccess, passTime, connecting = self.SysLoginV1:IsConectSuccess()
  if bSuccess or connecting then
    self.SysLoginV1:onLogin()
    return
  end
  if connecting then
    _SP.ModuleManager.CurrentModule.SubModules.Popup:GetSubModuleSystem("PopupSystem"):ShowToastWidget("connecting ,please wait" .. (passTime or "nil"))
    return
  end
  local id = self.WidgetBP.EditableText_ID:GetText()
  local passWord = self.WidgetBP.EditableText_PWD:GetText()
  if not self:CheckLegitimacyOfAccount(id, passWord) then
    return
  end
  local LoginMain = self.ViewModel:GetWidgetLuaObject("UMG_UserLogin_Main")
  if LoginMain then
    LoginMain:ShowLoading(true)
  end
  self.SysLoginV1:ConnectToSelectedServer(true)
end

function c_UMG_UserLogin_login:BindEvent_Button_LoginWithoutConnect_OnClicked()
end

function c_UMG_UserLogin_login:BindEvent_Button_Server_OnClicked()
  local bSuccess, passTime, connecting = self.SysLoginV1:IsConectSuccess()
  if not connecting then
    self:SyncUnauthLoginInfo()
    _SP.ModuleManager.CurrentModule.SubModules.LoginV1:GetViewModel():OpenWidget("UMG_Login_ServerSelect")
    return
  end
  if _SP.ModuleManager.CurrentModule.SubModules.Popup then
    _SP.ModuleManager.CurrentModule.SubModules.Popup:GetSubModuleSystem("PopupSystem"):ShowToastWidget("connecting ,please wait" .. (math.floor(10 - passTime) .. "s" or "nil"))
  end
end

function c_UMG_UserLogin_login:CheckLegitimacyOfAccount(InUserId, InPassword)
  if "" == InUserId then
    if _SP.ModuleManager.CurrentModule.SubModules.Popup then
      _SP.ModuleManager.CurrentModule.SubModules.Popup:GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1010000013)
    end
    return false
  end
  if "" == InPassword then
    if _SP.ModuleManager.CurrentModule.SubModules.Popup then
      _SP.ModuleManager.CurrentModule.SubModules.Popup:GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1010000014)
    end
    return false
  end
  self.SysLoginV1:UpdateUnauthUserInfo(InUserId, InPassword)
  return true
end

function c_UMG_UserLogin_login:SyncUnauthLoginInfo()
  if not _SP.GEnv.AuthRequired then
    self.SysLoginV1:UpdateUnauthUserInfo(self.WidgetBP.EditableText_ID:GetText(), self.WidgetBP.EditableText_PWD:GetText())
  end
end

function c_UMG_UserLogin_login:IsServerEntryVisible()
  return _SP.GEnv.AuthRequired and self.SysLoginV1:IsServerSelectable()
end

function c_UMG_UserLogin_login:BindEvent_Btn_Server_OnClicked()
  self:SyncUnauthLoginInfo()
  self.ViewModel:OpenWidget("UMG_UserLogin_Select_Server_Popup")
end

function c_UMG_UserLogin_login.MaskString(str)
  if not str or type(str) ~= "string" then
    return ""
  end
  local len = string.len(str)
  if len > 7 and string.match(str, "^%d%d%d") then
    return string.sub(str, 1, 3) .. "****" .. string.sub(str, -4)
  end
  local keep = math.min(math.floor(len / 2), 4)
  local prefix = string.sub(str, 1, math.max(1, keep))
  local suffix = ""
  if 0 ~= keep then
    suffix = string.sub(str, keep * -1)
  end
  return prefix .. "****" .. suffix
end

function c_UMG_UserLogin_login:MinutesToTime(InSeconds)
  if nil == InSeconds or InSeconds < 0 then
    return self.GetTextUseID(1010000099) .. self.GetTextUseID(1010000103)
  end
  local Hours = math.floor(InSeconds / 3600)
  local Minutes = math.floor(InSeconds % 3600 / 60)
  if 0 == Hours and 0 == Minutes then
    Minutes = 1
  end
  local Outstr = self.GetTextUseID(1010000099)
  if Hours > 0 then
    local HoutText = self.GetTextUseID(1010000100)
    Outstr = Outstr .. string.gsub(HoutText, "{0}", tostring(Hours))
  end
  local MinuteText = self.GetTextUseID(1010000101)
  Outstr = Outstr .. string.gsub(MinuteText, "{0}", tostring(Minutes))
  return Outstr
end

function c_UMG_UserLogin_login.GetTextUseID(TextID)
  return _SP.MultiLanguageManager:GetLanguageTransData(TextID)
end

function c_UMG_UserLogin_login:ReplaceButtonIcon(ButtonName)
  return "<img id=\"" .. tostring(ButtonName) .. "\"/>"
end

return c_UMG_UserLogin_login
