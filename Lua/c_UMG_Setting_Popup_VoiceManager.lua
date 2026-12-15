local c_UMG_Setting_Popup_VoiceManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local VoiceConfig = {
  [1] = {LocWithSize = 1010300389, Loc = 1010300219},
  [2] = {LocWithSize = 1010300390, Loc = 1010300220},
  [3] = {LocWithSize = 1010300391, Loc = 1010300221},
  [4] = {LocWithSize = 1010300392, Loc = 1010300222}
}

function c_UMG_Setting_Popup_VoiceManager:OnInitialize()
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
  self.selectVoice = -1
end

function c_UMG_Setting_Popup_VoiceManager:OnUnInitialize()
end

function c_UMG_Setting_Popup_VoiceManager:OnShow()
  self:InitTrans()
  self:InitListBind()
  self.OnClickedBind = {}
  self:RefreshVoiceList()
end

function c_UMG_Setting_Popup_VoiceManager:OnHidden()
  self:ClearListBind()
end

function c_UMG_Setting_Popup_VoiceManager:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
  return true
end

function c_UMG_Setting_Popup_VoiceManager:RefreshVoiceList()
  self.InstalledAudioPakList = _SP.MultiLanguageManager:GetInstalledAudioPakList()
  if not self.InstalledAudioPakList or 0 == #self.InstalledAudioPakList then
    _SP.Logger.LogFormat("c_UMG_Setting_Popup_VoiceManager:RefreshVoiceList self.InstalledAudioPakList is valid")
    return
  end
  self.selectVoice = 1
  self:RefreshConfirmBtn()
  self.ListVoiceType:BP_SetListItems(#self.InstalledAudioPakList)
  self.ListVoiceType:BP_SetSelectedItem(self.selectVoice - 1)
  self.WidgetBinding.Txt_Hint_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_Setting_Popup_VoiceManager:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
  self.ViewModel:CloseWidget("UMG_Setting_Popup_VoiceManager")
end

function c_UMG_Setting_Popup_VoiceManager:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
end

function c_UMG_Setting_Popup_VoiceManager:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
end

function c_UMG_Setting_Popup_VoiceManager:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent()
  local popUpSubModule = self:GetOtherSubModule("Popup")
  if not popUpSubModule then
    _SP.Logger.LogFormat("c_UMG_Setting_Popup_VoiceManager:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent popUpSubModule is nil")
    return
  end
  local popSystem = popUpSubModule:GetSubModuleSystem("PopupSystem")
  if not popSystem then
    _SP.Logger.LogFormat("c_UMG_Setting_Popup_VoiceManager:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent popSystem is nil")
    return
  end
  if not self.InstalledAudioPakList[self.selectVoice] then
    _SP.Logger.LogFormat("c_UMG_Setting_Popup_VoiceManager:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent self.InstalledAudioPakList[self.selectVoice] is nil self.selectVoice = %s", tostring(self.selectVoice))
    return
  end
  local VoiceType = self.InstalledAudioPakList[self.selectVoice].VoiceType
  if not VoiceType then
    _SP.Logger.LogFormat("c_UMG_Setting_Popup_VoiceManager:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent VoiceType is nil self.selectVoice = %s", tostring(self.selectVoice))
    return
  end
  local VoiceTypeConfig = VoiceConfig[VoiceType]
  if not VoiceTypeConfig then
    _SP.Logger.LogFormat("c_UMG_Setting_Popup_VoiceManager:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent VoiceTypeConfig is nil VoiceType = %s", tostring(VoiceType))
    return
  end
  local VoiceTypeLoc = VoiceTypeConfig.Loc
  if self.InstalledAudioPakList[self.selectVoice].InUse then
    popSystem:ShowToastWidgetByID(1010300393)
  else
    local args = {}
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010300234)
    local desc = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010300395), _SP.MultiLanguageManager:GetLanguageTransData(VoiceTypeLoc))
    args.content = desc
    args.isNotShowClose = true
    args.luaObject = self
    
    function args.confirmCallBack()
      local success, reason = _SP.MultiLanguageManager:UninstallAudioPak(VoiceType)
      if success then
        popSystem:ShowToastWidgetByID(1010300394)
        self:RefreshVoiceList()
      else
        _SP.Logger.LogFormat("c_UMG_Setting_Popup_VoiceManager:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent UninstallAudioPak failed VoiceType = %s reason = %s", tostring(VoiceType), tostring(reason))
      end
    end
    
    function args.cancelCallBack()
    end
    
    popSystem:OnOpenDialog(args)
  end
end

function c_UMG_Setting_Popup_VoiceManager:InitTrans()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010300387)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_2_Text_Info_Text", 1010300225)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_2_Key_Console_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_1_Text_Info_Text", 1010300388)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_1_Key_Console_WBPText", 1000001001)
end

function c_UMG_Setting_Popup_VoiceManager:InitListBind()
  self.ListVoiceType = self.WidgetBP.List_Voice
  self.ListVoiceHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListVoiceType.BP_OnEntryInitialized, self, self.OnListVoiceEntryInitialized)
  self.ListVoiceReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListVoiceType.BP_OnEntryReleased, self, self.OnListVoiceEntryReleased)
  self.ListVoiceFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.ListVoiceType.BP_OnListInitFinished, self, self.OnListVoiceEntryFinished)
end

function c_UMG_Setting_Popup_VoiceManager:ClearListBind()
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

function c_UMG_Setting_Popup_VoiceManager:OnListVoiceEntryInitialized(DelegateID, Index, Widget)
  if Widget then
    local curIndex = Index + 1
    if not self.InstalledAudioPakList[curIndex] then
      _SP.Logger.LogFormat("c_UMG_Setting_Popup_VoiceManager:OnListVoiceEntryInitialized self.InstalledAudioPakList[curIndex] is nil curIndex = %s", tostring(curIndex))
      return
    end
    local VoiceType = self.InstalledAudioPakList[curIndex].VoiceType
    if not VoiceType then
      _SP.Logger.LogFormat("c_UMG_Setting_Popup_VoiceManager:OnListVoiceEntryInitialized VoiceType is nil curIndex = %s", tostring(curIndex))
      return
    end
    local SizeBytes = self.InstalledAudioPakList[curIndex].SizeBytes
    if not SizeBytes then
      _SP.Logger.LogFormat("c_UMG_Setting_Popup_VoiceManager:OnListVoiceEntryInitialized SizeBytes is nil curIndex = %s", tostring(curIndex))
      return
    end
    local VoiceTypeConfig = VoiceConfig[VoiceType]
    if not VoiceTypeConfig then
      _SP.Logger.LogFormat("c_UMG_Setting_Popup_VoiceManager:OnListVoiceEntryInitialized VoiceTypeConfig is nil VoiceType = %s", tostring(VoiceType))
      return
    end
    local VoiceTypeLocWithSize = VoiceTypeConfig.LocWithSize
    Widget.SPRichTextBlock_Option:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(VoiceTypeLocWithSize), self:GetDownloadDesc(SizeBytes)))
    Widget.SPRichTextBlock_Using:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010300223))
    Widget.SPRichTextBlock_NotDownload:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.UMG_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    if curIndex == self.selectVoice then
      Widget.UMG_CheckBox:WBPSetActive(true)
    else
      Widget.UMG_CheckBox:WBPSetActive(false)
    end
    if self.InstalledAudioPakList[curIndex].InUse then
      Widget.SPRichTextBlock_Using:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.SPRichTextBlock_Using:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.OnClickedBind[curIndex] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnClickedBind[curIndex])
    end
    self.OnClickedBind[curIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnClicked, self, function()
      self:OnBtnClicked(curIndex)
    end)
  else
    _SP.Logger.Log("c_UMG_Setting_Popup_VoiceManager:OnListVoiceEntryInitialized Widget is nil")
  end
end

function c_UMG_Setting_Popup_VoiceManager:OnBtnClicked(Index)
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
end

function c_UMG_Setting_Popup_VoiceManager:OnListVoiceEntryReleased(DelegateID, Index, Widget)
  local curIndex = Index + 1
  if self.OnClickedBind[curIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnClickedBind[curIndex])
    self.OnClickedBind[curIndex] = nil
  end
end

function c_UMG_Setting_Popup_VoiceManager:OnListVoiceEntryFinished()
  self.ListVoiceType:BP_SetSelectedItem(self.selectVoice - 1)
end

function c_UMG_Setting_Popup_VoiceManager:RefreshConfirmBtn()
  if self.InstalledAudioPakList[self.selectVoice] and self.InstalledAudioPakList[self.selectVoice].InUse then
    self.WidgetBP.UMG_Btn.Btn_1:WBPSetDisable(true)
  else
    self.WidgetBP.UMG_Btn.Btn_1:WBPSetDisable(false)
  end
end

function c_UMG_Setting_Popup_VoiceManager:GetDownloadDesc(bytesTotal)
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

function c_UMG_Setting_Popup_VoiceManager:ByteToKB(byte)
  return string.format("%.2f", byte / 1000)
end

function c_UMG_Setting_Popup_VoiceManager:ByteToMB(byte)
  return string.format("%.2f", byte / 1000 / 1024)
end

function c_UMG_Setting_Popup_VoiceManager:ByteToGB(byte)
  return string.format("%.2f", byte / 1000 / 1024 / 1024)
end

return c_UMG_Setting_Popup_VoiceManager
