local SM_VU_VersionUpdate = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_VU_VersionUpdate.SubModuleConfig = _SP.MakeClass("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/SMC_VU_VersionUpdate"):New()
SM_VU_VersionUpdate.SystemListConfig = _SP.MakeClass("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/SL_VU_VersionUpdate"):New()

function SM_VU_VersionUpdate:OnConstruct(MainModuleConfig)
  self.IsSkipSplash = _SP.VersionUpdateManager.IsSkipSplash
  self.WaitingList_GlobalLoad = _SP.DeclarationUtil:WaitingList("WaitingList_GlobalLoad")
  self.WaitingList_GlobalLoad:OnInitialize()
end

function SM_VU_VersionUpdate:OnInitialize(MainModuleConfig)
  _SP.Logger.Log("SM_VU_VersionUpdate:OnInitialize")
  self:OnSubModuleWaitingOver()
  self.OpenDialogBindId = _SP.VersionUpdateManager.Authentic:RegisterOpenDialogDelegate(self, self.OnOpenDialog)
  local res = _SP.VersionUpdateManager.Resource
  if _SP.VersionUpdateManager.IsFormal and (not res.MediaPlayer or not res.MediaPlayer:IsHandleValid()) then
    res:PreloadMedia()
  end
  local languageTypeEnum = _SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum
  local voiceTypeEnum = _SP.DataManager.DataEnumTypeConfig.VoiceTypeEnum
  local settingIdEnum = _SP.DataManager.DataEnumTypeConfig.ESettingID
  local _, isDefault140000 = _SP.GameSettingSystem:GetSettingValue(settingIdEnum.TextLanguage)
  local _, isDefault140001 = _SP.GameSettingSystem:GetSettingValue(settingIdEnum.VoiceLanguage)
  if isDefault140000 and isDefault140001 then
    if _SP.CPPUtil.IsCNRegion() then
      _SP.GameSettingSystem:SetSettingValue(settingIdEnum.TextLanguage, languageTypeEnum.c_zh, true)
      _SP.GameSettingSystem:SetSettingValue(settingIdEnum.VoiceLanguage, voiceTypeEnum.c_zh, true)
    else
      local language_code = UE.FTrackLibrary.GetHeSDKDefaultLanguage()
      local language_value = _SP.MultiLanguageManager:GetLanguageByHeSDKCode(language_code)
      if nil ~= language_value then
        _SP.GameSettingSystem:SetSettingValue(settingIdEnum.TextLanguage, languageTypeEnum[language_value], true)
        local voice_value = voiceTypeEnum[language_value] or voiceTypeEnum.c_zh
        _SP.GameSettingSystem:SetSettingValue(settingIdEnum.VoiceLanguage, voice_value, true)
      else
        _SP.Logger.LogWarn("SM_VU_VersionUpdate:OnInitialize GetHeSDKDefaultLanguage returned unsupported EHeSDKLanguageCode: " .. tostring(language_code))
        _SP.GameSettingSystem:SetSettingValue(settingIdEnum.TextLanguage, languageTypeEnum.c_en, true)
        _SP.GameSettingSystem:SetSettingValue(settingIdEnum.VoiceLanguage, voiceTypeEnum.c_en, true)
      end
    end
  else
    local language_index, _ = _SP.GameSettingSystem:GetSettingValue(settingIdEnum.TextLanguage)
    _SP.GameSettingSystem:SetSettingValue(settingIdEnum.TextLanguage, language_index, true)
  end
  self:OpenSplashWidget()
end

function SM_VU_VersionUpdate:OnSubModuleWaitingOver()
  self:CallGlobalSystemLoadAsyncAsset()
end

function SM_VU_VersionUpdate:OpenSplashWidget()
  if not _SP.VersionUpdateManager.IsSkipSplash then
    self:OpenWidget("UMG_VersionUpdate_LogoShower")
  else
    self:SkipLogoShower()
  end
end

function SM_VU_VersionUpdate:OnUnInitialize()
  _SP.Logger.Log("SM_VU_VersionUpdate:OnUnInitialize")
  if self.OpenDialogBindId then
    _SP.VersionUpdateManager.Authentic:UnRegisterOpenDialogDelegate(self.OpenDialogBindId)
  end
  if self.WaitingList_GlobalLoad and self.WaitingList_GlobalLoad.Delegate_OnWaitingListOverCallBack then
    self.WaitingList_GlobalLoad.Delegate_OnWaitingListOverCallBack:UnBind()
  end
end

function SM_VU_VersionUpdate:OnCoreTick(DeltaTime)
  self.WaitingList_GlobalLoad:CheckAndExecuteWaitingList()
end

function SM_VU_VersionUpdate:NeedAutoTickSubModule()
  return true
end

function SM_VU_VersionUpdate:CallGlobalSystemLoadAsyncAsset()
  self.WaitingList_GlobalLoad.Delegate_OnWaitingListOverCallBack:Bind(self, self.OnGlobalSystemLoadOver)
  _SP.GlobalManager:StartSystemAsyncLoadAsset(self.WaitingList_GlobalLoad)
  self.WaitingList_GlobalLoad:StartCheck()
end

function SM_VU_VersionUpdate:OnGlobalSystemLoadOver()
  _SP.Logger.Log(string.format("SM_VU_VersionUpdate:OnGlobalSystemLoadOver"))
  self.WaitingList_GlobalLoad:StopCheck()
  self.SubSystems.VersionUpdate.GlobalSystemLoadOver = true
end

function SM_VU_VersionUpdate:OnOpenDialog(args)
  local VmHere = self:GetViewModel()
  if VmHere then
    VmHere:OpenWidget("UMG_Popup_Dialog")
    local popupDialogWidget = VmHere:GetWidgetLuaObject("UMG_Popup_Dialog")
    _SP.AudioUtil.PlayAudioAt2DSync(14029)
    popupDialogWidget:Init(args)
  end
end

function SM_VU_VersionUpdate:OnModuleOver()
  _SP.Logger.Log(string.format("SM_VU_VersionUpdate:OnModuleOver"))
  _SP.ModuleManager:SwitchMainModule(_SP.CommonDefine.ModuleType.LoginV1)
end

function SM_VU_VersionUpdate:OpenAgreementPopup(PopupName)
  local Announcement_Lua = self:GetViewModel():GetWidgetLuaObject("UMG_Login_Announcement")
  if Announcement_Lua then
    Announcement_Lua:Open(PopupName)
  end
end

function SM_VU_VersionUpdate:CloseAgreementPopup()
  self:GetViewModel():CloseWidget("UMG_Login_Announcement")
end

function SM_VU_VersionUpdate:OpenFirstLaunchSetting()
  local gameSettingUI = _SP.ModuleManager.CurrentModule.SubModules.GameSettingUI
  local system = gameSettingUI.SubSystems.GameSettingUI
  system.IsFirstLoginSet = true
  system.FirstLoginSetStep = system.EFirstLoginSetStep.Step1
  system:RefreshSettingTab()
  system:InitSet_OnlyFirstLogin()
  gameSettingUI:GetViewModel():OpenWidget("UMG_Setting_Main")
  _SP.TrackSystem:ActiveAppLifecycleTrack({}, 108)
end

function SM_VU_VersionUpdate:CloseFirstLaunchSetting()
  _SP.ModuleManager.CurrentModule.SubModules.GameSettingUI:GetViewModel():CloseWidget("UMG_Setting_Main")
end

function SM_VU_VersionUpdate:SkipLogoShower()
  _SP.Logger.Log("SM_VU_VersionUpdate:SkipLogoShower")
  self:OpenWidget("UMG_VersionUpdate_MainWidget")
end

function SM_VU_VersionUpdate:NeedAutoTickSystem()
  return true
end

return SM_VU_VersionUpdate
