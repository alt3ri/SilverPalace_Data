local c_UMG_Setting_Popup_SelectVoice_StartUp = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local SettingTypeDiscreteDisplayID = 117

function c_UMG_Setting_Popup_SelectVoice_StartUp:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Hint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Hint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Btn_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.GameSettingUISystem = self.ParentSubModule.SubSystems.GameSettingUI
  self.IsFirstLoginSet = self.GameSettingUISystem:GetIsFirstLoginSet()
  self.selectVoice = -1
  self.usingVoice = -1
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:OnUnInitialize()
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:OnShow()
  self:InitTrans()
  self:InitListBind()
  self.OnClickedBind = {}
  self.usingVoice = _SP.GameSettingSystem:GetSettingValue(140001)
  self.selectVoice = self.usingVoice
  self.VoiceData = {}
  self:InitVoiceList()
  self.ListVoiceType:BP_SetListItems(#self.VoiceData)
  self.ListVoiceType:BP_SetSelectedItem(self.selectVoice - 1)
  if self.IsFirstLoginSet then
    self:SetWidgetLuaBindingLocalizedText("Txt_Hint_Text", 1010000139)
    self.WidgetBinding.Txt_Hint_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Txt_Hint_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:InitVoiceList()
  local TransIDs = self.GameSettingUISystem:GetOptionsById(SettingTypeDiscreteDisplayID)
  if not TransIDs then
    _SP.Logger.LogFormat("c_UMG_Setting_Popup_SelectVoice_StartUp:InitVoiceList TransIDs is nil")
    return
  end
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.VersionUpdate then
    for k, v in pairs(TransIDs.OptionDisplay) do
      self.VoiceData[k] = {}
      self.VoiceData[k].TransID = v
      self.VoiceData[k].IsDownloaded = true
    end
  else
    for k, v in pairs(TransIDs.OptionDisplay) do
      self.VoiceData[k] = {}
      self.VoiceData[k].TransID = v
      self.VoiceData[k].IsDownloaded = _SP.MultiLanguageManager:IsAudioPakDownloaded(k) or false
    end
  end
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:OnHidden()
  self:ClearListBind()
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
  return true
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
  local E_BN = self.ParentSubModule.SubModuleConfig.ETrackButtonName_SettingSub
  self.GameSettingUISystem:TrackDataReport_GameSettingUI_SettingSub({
    button_name = E_BN.Close,
    function_id = "140001"
  })
  self.ViewModel:CloseWidget("UMG_Setting_Popup_SelectVoice")
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:BindEvent_UMG_Common_Frame_Popup_StartUp_Btn_Close_OnClicked()
  self:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent()
  local E_BN = self.ParentSubModule.SubModuleConfig.ETrackButtonName_SettingSub
  self.GameSettingUISystem:TrackDataReport_GameSettingUI_SettingSub({
    button_name = E_BN.Confirm,
    function_id = "140001"
  })
  if self.VoiceData[self.selectVoice].IsDownloaded then
    if self.selectVoice ~= self.usingVoice then
      self:SwitchVoice(self.selectVoice)
    else
      self.ViewModel:CloseWidget(self.WidgetName)
    end
  elseif self.IsFirstLoginSet then
    _SP.MultiLanguageManager:SetAudioTypeInLogin(self.selectVoice)
    self.ViewModel:CloseWidget(self.WidgetName)
  else
    self:DownloadVoice(self.selectVoice)
  end
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:SwitchVoice(LanguageType)
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.VersionUpdate then
    _SP.MultiLanguageManager:SetAudioTypeInLogin(LanguageType)
    self.ViewModel:CloseWidget(self.WidgetName)
  elseif _SP.MultiLanguageManager:SwitchAudioPak(LanguageType) then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:DownloadVoice(LanguageType)
  local popUpSubModule = self:GetOtherSubModule("Popup")
  if not popUpSubModule then
    _SP.Logger.LogFormat("c_UMG_Setting_Popup_SelectVoice_StartUp:DownloadVoice popUpSubModule is nil")
    return false
  end
  local popSystem = popUpSubModule:GetSubModuleSystem("PopupSystem")
  if not popSystem then
    _SP.Logger.LogFormat("c_UMG_Setting_Popup_SelectVoice_StartUp:DownloadVoice popSystem is nil")
    return false
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010300228)
  local richVoiceNameStr = table.concat({
    "<H_Highlight24>",
    _SP.MultiLanguageManager:GetLanguageTransData(self.VoiceData[self.selectVoice].TransID),
    "</>"
  })
  local desc = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010300229), richVoiceNameStr)
  if not self:CheckNetworkType() then
    desc = table.concat({
      desc,
      "\n",
      _SP.MultiLanguageManager:GetLanguageTransData(1010300230)
    })
  end
  args.content = desc
  local sizeDesc = self:GetDownloadDesc(_SP.MultiLanguageManager:GetAudioPakDownloadSize(LanguageType))
  args.downloadTips = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010300231), sizeDesc)
  args.subPopupType = popUpSubModule.SubPopupType.DescriptionDownload
  args.isNotShowClose = true
  args.luaObject = self
  args.confirmCallBack = self.OnDownloadVoice
  
  function args.cancelCallBack()
  end
  
  popSystem:OnOpenDialog(args)
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:DownloadFail()
  local popUpSubModule = self:GetOtherSubModule("Popup")
  if not popUpSubModule then
    _SP.Logger.LogFormat("c_UMG_Setting_Popup_SelectVoice_StartUp:DownloadVoice popUpSubModule is nil")
    return false
  end
  local popSystem = popUpSubModule:GetSubModuleSystem("PopupSystem")
  if not popSystem then
    _SP.Logger.LogFormat("c_UMG_Setting_Popup_SelectVoice_StartUp:DownloadVoice popSystem is nil")
    return false
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010300234)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010300235)
  args.luaObject = self
  args.isNotShowClose = true
  
  function args.confirmCallBack()
  end
  
  popSystem:OnOpenDialog(args)
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:OnDownloadVoice()
  if not self.VoiceData[self.selectVoice].IsDownloaded then
    if not _SP.MultiLanguageManager:CanDownloadAudioPak(self.selectVoice) then
      self:DownloadFail()
    else
      _SP.MultiLanguageManager:DownLoadAudioPak(self.selectVoice)
    end
  end
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:InitTrans()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010300218)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_2_Text_Info_Text", 1010300225)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_2_Key_Console_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_1_Text_Info_Text", 1010300226)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_1_Key_Console_WBPText", 1000001001)
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:InitListBind()
  self.ListVoiceType = self.WidgetBP.List_Voice
  self.ListVoiceHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListVoiceType.BP_OnEntryInitialized, self, self.OnListVoiceEntryInitialized)
  self.ListVoiceReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListVoiceType.BP_OnEntryReleased, self, self.OnListVoiceEntryReleased)
  self.ListVoiceFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.ListVoiceType.BP_OnListInitFinished, self, self.OnListVoiceEntryFinished)
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:ClearListBind()
  for k, v in pairs(self.OnClickedBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.OnClickedBind = {}
  if self.ListVoiceHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListVoiceHandle)
    self.ListVoiceHandle = nil
  end
  if self.ListVoiceReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListVoiceReleasedHandle)
    self.ListVoiceReleasedHandle = nil
  end
  if nil ~= self.ListVoiceFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListVoiceFinishedHandle)
    self.ListVoiceFinishedHandle = nil
  end
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:OnListVoiceEntryInitialized(DelegateID, Index, Widget)
  if Widget then
    local curIndex = Index + 1
    if not self.VoiceData[curIndex] then
      _SP.Logger.LogFormat("c_UMG_Setting_Popup_SelectVoice_StartUp:OnListVoiceEntryInitialized self.VoiceData[curIndex] is nil curIndex = %d", curIndex)
      return
    end
    Widget.SPRichTextBlock_Option:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.VoiceData[curIndex].TransID))
    Widget.SPRichTextBlock_Using:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010300223))
    Widget.SPRichTextBlock_NotDownload:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010300224))
    if curIndex == self.selectVoice then
      Widget.UMG_CheckBox:WBPSetActive(true)
      Widget.SPRichTextBlock_Using:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.SPRichTextBlock_NotDownload:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      Widget.UMG_CheckBox:WBPSetActive(false)
      Widget.SPRichTextBlock_Using:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.SPRichTextBlock_NotDownload:SetVisibility(self.VoiceData[curIndex].IsDownloaded and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if self.IsFirstLoginSet then
      Widget.SPRichTextBlock_Using:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.SPRichTextBlock_NotDownload:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if self.OnClickedBind[curIndex] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnClickedBind[curIndex])
    end
    self.OnClickedBind[curIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnClicked, self, function()
      self:OnBtnClicked(curIndex)
    end)
  end
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:OnBtnClicked(Index)
  local oldWidget = self.ListVoiceType:GetEntryWidgetFromItem(self.selectVoice - 1)
  if oldWidget then
    oldWidget.UMG_CheckBox:WBPSetActive(false)
  end
  local newWidget = self.ListVoiceType:GetEntryWidgetFromItem(Index - 1)
  if newWidget then
    newWidget.UMG_CheckBox:WBPSetActive(true)
  end
  self.selectVoice = Index
  self:RefreshConfirmBtn()
  local SMC = self.ParentSubModule.SubModuleConfig
  local E_BN = SMC.ETrackButtonName_SettingSub
  local E_FT = SMC.ETrackFunctionType
  local E_MT = SMC.ETrackModifiedType
  self.GameSettingUISystem:TrackDataReport_GameSettingUI_SettingSub({
    button_name = E_BN.FunctionClick,
    function_id = "140001",
    sub_function_id = tostring(Index),
    sub_function_type = E_FT.Dropdown,
    type = E_MT.NotModified
  })
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:OnListVoiceEntryReleased(DelegateID, Index, Widget)
  local curIndex = Index + 1
  if self.OnClickedBind[curIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnClickedBind[curIndex])
    self.OnClickedBind[curIndex] = nil
  end
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:OnListVoiceEntryFinished()
  self.ListVoiceType:BP_SetSelectedItem(self.selectVoice - 1)
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:RefreshConfirmBtn()
  if self.VoiceData[self.selectVoice].IsDownloaded then
    self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_1_Text_Info_Text", 1010300226)
  else
    self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_1_Text_Info_Text", 1010300227)
  end
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:GetDownloadDesc(bytesTotal)
  if nil == bytesTotal then
    return ""
  end
  local mbDescFmt = "%sMB"
  local gbDescFmt = "%sGB"
  local totalDesc = string.format(gbDescFmt, self:ByteToGB(bytesTotal))
  if bytesTotal < 1048576000 then
    totalDesc = string.format(mbDescFmt, self:ByteToMB(bytesTotal))
  end
  return totalDesc
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:ByteToKB(byte)
  return string.format("%.2f", byte / 1000)
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:ByteToMB(byte)
  return string.format("%.2f", byte / 1000 / 1024)
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:ByteToGB(byte)
  return string.format("%.2f", byte / 1000 / 1024 / 1024)
end

function c_UMG_Setting_Popup_SelectVoice_StartUp:CheckNetworkType()
  local ext = UE.UVersionUpdateExt.Get()
  if not ext then
    _SP.Logger.LogFormat("c_UMG_Setting_Popup_SelectVoice_StartUp:CheckNetworkType ext is nil")
    return false
  end
  local networkType = ext:Dolphin_GetNetworkType()
  if "WIFI" == networkType or "ETHERNET" == networkType then
    return true
  else
    return false
  end
end

return c_UMG_Setting_Popup_SelectVoice_StartUp
