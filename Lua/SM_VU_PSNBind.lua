local SM_VU_PSNBind = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_VU_PSNBind.SubModuleConfig = _SP.MakeClass("StartUpDev/MainModule_VersionUpdate/SM_VU_PSNBind/SMC_VU_PSNBind"):New()
SM_VU_PSNBind.SystemListConfig = _SP.MakeClass("StartUpDev/MainModule_VersionUpdate/SM_VU_PSNBind/SL_VU_PSNBind"):New()
local PSNBindWidgets = {
  "UMG_PSNBind_PrivacyPolicy",
  "UMG_PSNBind_LoginMethod",
  "UMG_PSNBind_Login",
  "UMG_PSNBind_Success"
}
local DomesticAgreementContentId = 1010000036
local OverseasAgreementContentId = 1010000124
local DisclaimerAgreeAccountSettingPrefix = "DisclaimerAgree_"

local function ExtractHyperlinkUrls(localizedText)
  local urls = {}
  if nil == localizedText then
    return urls
  end
  for url in string.gmatch(tostring(localizedText), "<hyperlink%s+href=\"([^\"]+)\"") do
    urls[#urls + 1] = url
  end
  return urls
end

local function FirstNonEmptyString(...)
  for index = 1, select("#", ...) do
    local value = select(index, ...)
    if nil ~= value then
      local text = tostring(value)
      if "" ~= text then
        return text
      end
    end
  end
  return ""
end

local function IsVisibleNavigationWidget(widget)
  if nil == widget or nil == widget.GetVisibility then
    return false
  end
  local visibility = widget:GetVisibility()
  return visibility ~= UE.ESlateVisibility.Collapsed and visibility ~= UE.ESlateVisibility.Hidden
end

local function GetVersionUpdateMainController()
  local currentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local versionUpdateModule = currentModule and currentModule.SubModules and currentModule.SubModules.VersionUpdate
  if nil == versionUpdateModule or nil == versionUpdateModule.GetViewModel then
    return nil
  end
  local viewModel = versionUpdateModule:GetViewModel()
  if nil == viewModel then
    return nil
  end
  return viewModel:GetWidgetLuaObject("UMG_VersionUpdate_MainWidget")
end

function SM_VU_PSNBind:OnInitialize(MainModuleConfig)
  local authentic = _SP.VersionUpdateManager and _SP.VersionUpdateManager.Authentic
  if authentic then
    self.PSNBindDelegateID = authentic:RegisterPSNBindDelegate(self, self.OnPSNBindOpen)
  end
end

function SM_VU_PSNBind:OnUnInitialize()
  local authentic = _SP.VersionUpdateManager and _SP.VersionUpdateManager.Authentic
  if authentic then
    if self.PSNBindDelegateID then
      authentic:UnRegisterPSNBindDelegate(self.PSNBindDelegateID)
      self.PSNBindDelegateID = nil
    end
    authentic:SetPSNBindOpen(false, "SM OnUnInitialize")
  end
end

function SM_VU_PSNBind:OnPSNBindOpen(info)
  local userInfo = info and info.UserInfo
  self.PSNBindInfo = info and {
    ChannelName = info.ChannelName,
    ChannelUid = info.ChannelUid,
    UserInfo = userInfo and {
      ChannelUserName = userInfo.ChannelUserName
    }
  }
  _SP.Logger.Log(string.format("[PSNBind.SM] OnPSNBindOpen channelName=%s", tostring(info and info.ChannelName)))
  self.CurrentPSNBindWidget = nil
  if self:HasAgreedToPrivacyPolicy() then
    self:OpenPSNBindPage("UMG_PSNBind_LoginMethod")
  else
    self:OpenPSNBindPage("UMG_PSNBind_PrivacyPolicy")
  end
  _SP.Logger.Log("[PSNBind.SM] OpenWidget called")
end

function SM_VU_PSNBind:GetDisclaimerAgreeSettingName()
  local channelUid = self.PSNBindInfo and self.PSNBindInfo.ChannelUid
  local accountUid = nil ~= channelUid and string.match(tostring(channelUid), "^%s*(.-)%s*$") or ""
  if "" == accountUid then
    _SP.Logger.LogWarn("[PSNBind.SM] PSN account uid is unavailable")
    return nil
  end
  return DisclaimerAgreeAccountSettingPrefix .. accountUid
end

function SM_VU_PSNBind:HasAgreedToPrivacyPolicy()
  local localCacheManager = _SP.LocalCacheManager
  if nil == localCacheManager or nil == localCacheManager.GetLCCommonSetting then
    return false
  end
  local systemType = localCacheManager.SystemType.Login
  local settingName = self:GetDisclaimerAgreeSettingName()
  if nil == settingName then
    return false
  end
  local agreed = localCacheManager:GetLCCommonSetting(1, systemType, settingName) == "true"
  _SP.Logger.Log(string.format("[PSNBind.SM] HasAgreedToPrivacyPolicy setting=%s agreed=%s", settingName, tostring(agreed)))
  return agreed
end

function SM_VU_PSNBind:SetPrivacyPolicyAgreed()
  local localCacheManager = _SP.LocalCacheManager
  if nil == localCacheManager or nil == localCacheManager.SaveCommonSetting then
    return false
  end
  local settingName = self:GetDisclaimerAgreeSettingName()
  if nil == settingName then
    _SP.Logger.LogWarn("[PSNBind.SM] PSN account uid is unavailable, skip saving privacy agreement")
    return false
  end
  local systemType = localCacheManager.SystemType.Login
  local saved = localCacheManager:SaveCommonSetting(1, systemType, settingName, "true")
  _SP.Logger.Log(string.format("[PSNBind.SM] SetPrivacyPolicyAgreed setting=%s saved=%s", settingName, tostring(saved)))
  return true == saved
end

function SM_VU_PSNBind:GetLocalizedAgreementUrls()
  local contentId = OverseasAgreementContentId
  if _SP.CPPUtil and _SP.CPPUtil.IsCNRegion() then
    contentId = DomesticAgreementContentId
  end
  local multiLanguageManager = _SP.MultiLanguageManager
  if nil == multiLanguageManager or nil == multiLanguageManager.GetLanguageTransData then
    _SP.Logger.LogWarn("[PSNBind.SM] MultiLanguageManager is unavailable when resolving agreement URLs")
    return nil, nil
  end
  local localizedText = multiLanguageManager:GetLanguageTransData(contentId)
  local urls = ExtractHyperlinkUrls(localizedText)
  if #urls < 2 then
    _SP.Logger.LogWarn(string.format("[PSNBind.SM] Agreement localization %s does not contain two hyperlink URLs", tostring(contentId)))
    return nil, nil
  end
  return urls[1], urls[2]
end

function SM_VU_PSNBind:OpenPSNBindPage(widgetName)
  if self.CurrentPSNBindWidget ~= widgetName then
    local previousWidget = self.CurrentPSNBindWidget
    self.CurrentPSNBindWidget = widgetName
    if nil ~= previousWidget then
      self:CloseWidget(previousWidget)
    end
    for _, name in ipairs(PSNBindWidgets) do
      if name ~= widgetName and name ~= previousWidget then
        self:CloseWidget(name)
      end
    end
  end
  self:SetVersionUpdateLoginPromptVisible(false)
  self:OpenWidget(widgetName)
end

function SM_VU_PSNBind:SetVersionUpdateLoginPromptVisible(bVisible)
  local mainController = GetVersionUpdateMainController()
  if nil == mainController or nil == mainController.SetLoginEntryPromptVisible then
    return
  end
  mainController:SetLoginEntryPromptVisible(true == bVisible)
end

function SM_VU_PSNBind:CompletePSNBind(heLoginInfo, accountName, bShowSuccessPage)
  local authentic = _SP.VersionUpdateManager and _SP.VersionUpdateManager.Authentic
  self:SetPrivacyPolicyAgreed()
  if authentic then
    authentic:OnHeLogin_Successed(heLoginInfo)
  end
  if false == bShowSuccessPage then
    self:CloseAllPSNBindWidgets()
    return
  end
  local userInfo = heLoginInfo and heLoginInfo.UserInfo
  local initialUserInfo = self.PSNBindInfo and self.PSNBindInfo.UserInfo
  self.BindingSuccessArgs = {
    FirstNonEmptyString(userInfo and userInfo.ChannelUserName, initialUserInfo and initialUserInfo.ChannelUserName),
    FirstNonEmptyString(accountName, heLoginInfo and heLoginInfo.ChannelUid)
  }
  self:OpenPSNBindPage("UMG_PSNBind_Success")
end

function SM_VU_PSNBind:CloseAllPSNBindWidgets()
  local hadOpenWidget = self.CurrentPSNBindWidget ~= nil
  self.CurrentPSNBindWidget = nil
  for _, name in ipairs(PSNBindWidgets) do
    self:CloseWidget(name)
  end
  local authentic = _SP.VersionUpdateManager and _SP.VersionUpdateManager.Authentic
  if authentic and hadOpenWidget then
    authentic:SetPSNBindOpen(false, "SM CloseAll")
    if authentic.OnPSNBindClosed then
      authentic.OnPSNBindClosed:Broadcast()
    end
  end
  self:SetVersionUpdateLoginPromptVisible(true)
  self:RestoreVersionUpdateNavigationFocus()
end

function SM_VU_PSNBind:RestoreVersionUpdateNavigationFocus()
  UE.UWidgetBlueprintLibrary.SetFocusToGameViewport()
  if _SP.UIManager and _SP.UIManager.ActiveUINavigation then
    _SP.UIManager:ActiveUINavigation("PSNBind")
  end
  local mainController = GetVersionUpdateMainController()
  if nil == mainController or nil == mainController.WidgetBP then
    return
  end
  local focusWidget = mainController.GetNavigationCustomDefaultFocus and mainController:GetNavigationCustomDefaultFocus()
  if not IsVisibleNavigationWidget(focusWidget) then
    focusWidget = mainController.WidgetBP.AwakeAuthLogin
  end
  if not IsVisibleNavigationWidget(focusWidget) and mainController.WidgetBP.Btn_Change then
    focusWidget = mainController.WidgetBP.Btn_Change.Btn_Item
  end
  if IsVisibleNavigationWidget(focusWidget) and _SP.UIManager and _SP.UIManager.SwitchFocus then
    _SP.UIManager:SwitchFocus(focusWidget, true, true)
  end
end

return SM_VU_PSNBind
