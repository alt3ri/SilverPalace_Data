local c_UMG_PhotoUI_Share = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PhotoUI_Share:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_PhotoUI_Share_Content_Image_Screenshot_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_PhotoUI_Share_Content_Image_Logo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_PhotoUI_Share_Content_VerticalBox_PlayerInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_PhotoUI_Share_Content_SPTextBlock_PlayerName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_PhotoUI_Share_Content_SPTextBlock_UID_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Confirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Confirm_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self._ShareInfo2Index = self.ParentSubModule.SubModuleConfig.ShareInfo2Index
  self._ShareInfoCount = #self._ShareInfo2Index
  self._BtnClickHandle = {}
  self._BtnSelectedState = {}
  self:SetWidgetLuaBindingLocalizedText("Button_Confirm_Key_Console_Txt_Key_Text", 1000001004)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingValue("Button_Confirm_Visibility", UE.ESlateVisibility.Visible)
end

function c_UMG_PhotoUI_Share:OnUnInitialize()
  self._ShareInfo2Index = nil
  self._BtnClickHandle = nil
  self._BtnSelectedState = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_PhotoUI_Share:InitData(PhotoTexture, BDetectionSuccess)
  self._PhotoTexture = PhotoTexture
  self._BDetectionSuccess = BDetectionSuccess
  self.WidgetBinding.UMG_PhotoUI_Share_Content_Image_Screenshot_SetBrushFromTexture = self._PhotoTexture
  self:UpdateScreenshotLayoutSize()
  self.WidgetBinding.Overlay_Tips_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_PhotoUI_Share:UpdateScreenshotLayoutSize()
  local ContentWidget = self.WidgetBP.UMG_PhotoUI_Share_Content
  local ScreenshotImage = ContentWidget and ContentWidget.Image_Screenshot
  if not ScreenshotImage then
    _SP.Logger.LogError("c_UMG_PhotoUI_Share:UpdateScreenshotLayoutSize Image_Screenshot is nil")
    return
  end
  local World = _SP.GetWorld()
  if not World then
    _SP.Logger.LogError("c_UMG_PhotoUI_Share:UpdateScreenshotLayoutSize World is nil")
    return
  end
  local ViewportScale = UE.UWidgetLayoutLibrary.GetViewportScale(World)
  if not ViewportScale or ViewportScale <= 0 then
    _SP.Logger.LogWarn("c_UMG_PhotoUI_Share:UpdateScreenshotLayoutSize ViewportScale invalid : %s", tostring(ViewportScale))
    return
  end
  ScreenshotImage:SetDesiredSizeOverride(UE.UWidgetLayoutLibrary.GetViewportSize(World) / ViewportScale)
end

function c_UMG_PhotoUI_Share:OnShow()
  self._PhotoModule = self:GetOtherSubModule("PhotoModule")
  if not self._PhotoModule then
    _SP.Logger.LogError("c_UMG_PhotoUI_Share:OnShow Can not find PhotoModule SubModule")
    return
  end
  local playerInfo = _SP.NetWork:GetPlayerInfo()
  if playerInfo then
    self.WidgetBinding.UMG_PhotoUI_Share_Content_SPTextBlock_PlayerName_Text = playerInfo.role_name or ""
    self.WidgetBinding.UMG_PhotoUI_Share_Content_SPTextBlock_UID_Text = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.UIDFmtInfo), tostring(playerInfo.role_id or 0))
  else
    _SP.Logger.LogError("c_UMG_PhotoUI_Share:OnShow _SP.NetWork:GetPlayerInfo() is nil!")
  end
  self._SettingEntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_SettingList.BP_OnEntryInitialized, self, self.OnSettingEntryInitialized)
  self._SettingEntryReleaseHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_SettingList.BP_OnEntryReleased, self, self.OnSettingEntryReleased)
  self.WidgetBP.UniFallView_SettingList:BP_SetListItems(self._ShareInfoCount)
  self._OnSavePhotoDelegateID = self._PhotoModule:RegisterOnSavePhotoDelegate(self, self.OnSavePhotoDelegate)
  self:SetWidgetLuaBindingLocalizedText("Button_Confirm_Text_Info_Text", self.ParentSubModule.SubModuleConfig.LocID.ButtonConfirmText)
  local popup_module = self:GetOtherSubModule("Popup")
  if nil ~= popup_module then
    if self._PhotoModule:GetPhotoMode() == self.ParentSubModule.SubModuleConfig.EPhotoMode.Normal then
      popup_module:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.CapturePhotoSucess)
    else
      popup_module:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.CapturePhotoSucessToTask)
    end
  else
    _SP.Logger.LogError("c_UMG_PhotoUI_Share:OnSavePhotoDelegate Can not find popup_module")
    return
  end
  self.WidgetBinding.UMG_PhotoUI_Share_Content_VerticalBox_PlayerInfo_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.UMG_PhotoUI_Share_Content_Image_Logo_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.OnLanguageChangedHandle = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
  self:OnLanguageChanged()
end

function c_UMG_PhotoUI_Share:OnHidden()
  self._PhotoTexture = nil
  if self._SettingEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._SettingEntryInitHandle)
    self._SettingEntryInitHandle = nil
  end
  if self._SettingEntryReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._SettingEntryReleaseHandle)
    self._SettingEntryReleaseHandle = nil
  end
  for _, v in pairs(self._BtnClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  if self._OnSavePhotoDelegateID then
    self._PhotoModule:UnRegisterOnSavePhotoDelegate(self._OnSavePhotoDelegateID)
    self._OnSavePhotoDelegateID = nil
  end
  if self.OnLanguageChangedHandle then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.OnLanguageChangedHandle)
    self.OnLanguageChangedHandle = nil
  end
end

function c_UMG_PhotoUI_Share:OnLanguageChanged()
  local language = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  local langSetting = _SP.VersionUpdateManager.Resource.ResourceConfig.SplashConfigs[language]
  if nil ~= langSetting then
    self.WidgetBinding.UMG_PhotoUI_Share_Content_Image_Logo_Visibility = UE.ESlateVisibility.Collapsed
    self.IconLoader:LoadIcon(langSetting.TexGameLogo, self, self.SetTextureAsset, self.WidgetBP.UMG_PhotoUI_Share_Content.Image_Logo)
  end
end

function c_UMG_PhotoUI_Share:SetTextureAsset(Texture, WidgetBp)
  if not Texture then
    return
  end
  WidgetBp:SetBrushFromTexture(Texture, false)
  self.WidgetBinding.UMG_PhotoUI_Share_Content_Image_Logo_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_PhotoUI_Share:OnSettingEntryInitialized(DeleID, Index, Widget, SubFallView)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_PhotoUI_Share:OnSettingEntryInitialized Widgetis nil Index: %d", Index)
    return
  end
  if not self._ShareInfo2Index[Index] then
    _SP.Logger.LogError("c_UMG_PhotoUI_Share:OnSettingEntryInitialized Index Error: %d", Index)
    return
  end
  Widget.SPTextBlock_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self._ShareInfo2Index[Index].Name))
  Widget.UMG_Common_Btn_Switch:WBPSetActive(true)
  self._BtnSelectedState[Index] = true
  if self._BtnClickHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._BtnClickHandle[Index])
  end
  self._BtnClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Btn_Switch.ButtonClickedEvent, self, function()
    self._BtnSelectedState[Index] = not self._BtnSelectedState[Index]
    Widget.UMG_Common_Btn_Switch:WBPSetActive(self._BtnSelectedState[Index])
    local SMC = self.ParentSubModule.SubModuleConfig
    if self._ShareInfo2Index[Index].Type == SMC.EShareInfo.PlayerInfo then
      self.WidgetBinding.UMG_PhotoUI_Share_Content_VerticalBox_PlayerInfo_Visibility = self._BtnSelectedState[Index] and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden
    elseif self._ShareInfo2Index[Index].Type == SMC.EShareInfo.GameLogo then
      self.WidgetBinding.UMG_PhotoUI_Share_Content_Image_Logo_Visibility = self._BtnSelectedState[Index] and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden
    end
    self:_TrackPhotoFinalized(Index, self._BtnSelectedState[Index] and SMC.ETrackType.On or SMC.ETrackType.Off)
  end)
end

function c_UMG_PhotoUI_Share:OnSettingEntryReleased(delegateID, index, widget)
  index = index + 1
  if self._BtnClickHandle[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._BtnClickHandle[index])
  end
  self._BtnClickHandle[index] = nil
  if self._BtnSelectedState[index] then
    self._BtnSelectedState[index] = false
  end
end

function c_UMG_PhotoUI_Share:BindEvent_UMG_Common_Close_Btn_Close_Btn_OnClicked()
  local SMC = self.ParentSubModule.SubModuleConfig
  self:_TrackPhotoFinalized(SMC.ETrackButtonName_Finalized.Close, SMC.ETrackType.On)
  if self._BDetectionSuccess then
    self.ParentSubModule:TryExitSystem()
  else
    self.ViewModel:CloseWidget("UMG_PhotoUI_Share")
  end
end

function c_UMG_PhotoUI_Share:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
    self:BindEvent_UMG_Common_Close_Btn_Close_Btn_OnClicked()
    return true
  end
  return true
end

function c_UMG_PhotoUI_Share:BindEvent_Button_Confirm_ButtonClickedEvent()
  local SMC = self.ParentSubModule.SubModuleConfig
  self:_TrackPhotoFinalized(SMC.ETrackButtonName_Finalized.Save, SMC.ETrackType.On)
  for index, bShow in pairs(self._BtnSelectedState) do
    if bShow then
      self._PhotoModule:RenderPhoto(self.WidgetBP.UMG_PhotoUI_Share_Content)
      break
    end
  end
  self._PhotoModule:OnSavePhoto()
end

function c_UMG_PhotoUI_Share:OnSavePhotoDelegate(result, errorCode)
  local popup_module = self:GetOtherSubModule("Popup")
  if nil == popup_module then
    _SP.Logger.LogError("c_UMG_PhotoUI_Share:OnSavePhotoDelegate Can not find popup_module")
  end
  if 1 == result then
    if nil ~= popup_module then
      popup_module:ShowToastWidget(string.format(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.PCSavePhotoSucess), self._PhotoModule:GetPhotoSavedFilePath()))
    end
    self:_TrackPhotoSave()
  elseif errorCode == self.ParentSubModule.SubModuleConfig.ESaveFailedReason.SaveProcessing then
    if nil ~= popup_module then
      popup_module:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.SaveProcessing)
    end
  elseif errorCode == self.ParentSubModule.SubModuleConfig.ESaveFailedReason.PermissionDenied and nil ~= popup_module then
    popup_module:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.PermissionDenied)
  end
  self:BindEvent_UMG_Common_Close_Btn_Close_Btn_OnClicked()
end

function c_UMG_PhotoUI_Share:_TrackPhotoFinalized(button_name, type)
  local event_data = self.ParentSubModule:TrackGetCommonData()
  event_data.button_name = tostring(button_name)
  event_data.type = tostring(type)
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Photo, config.SubCategoryType.Photo_Finalized, event_data)
end

function c_UMG_PhotoUI_Share:_TrackPhotoSave()
  local ParentSubModule = self.ParentSubModule
  local event_data = ParentSubModule:TrackGetCommonData()
  event_data.setting_info = ParentSubModule:BuildPhotoSaveSettingInfo(self._BtnSelectedState[1], self._BtnSelectedState[2])
  event_data.group_character_info = ParentSubModule:BuildGroupCharacterInfo()
  event_data.weather_info = ParentSubModule:BuildWeatherInfo()
  event_data.photo_task_info = ParentSubModule:BuildPhotoTaskInfo()
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Photo, config.SubCategoryType.Photo_Save, event_data)
end

return c_UMG_PhotoUI_Share
