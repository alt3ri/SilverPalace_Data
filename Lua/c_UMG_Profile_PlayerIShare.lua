local c_UMG_Profile_PlayerIShare = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local SaveState = {
  Ready = "Ready",
  Saving = "Saving",
  Saved = "Saved"
}

function c_UMG_Profile_PlayerIShare:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Share_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Save_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Save_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_Share_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Share_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Screenshot_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Screenshot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.share_channel_list = {}
end

function c_UMG_Profile_PlayerIShare:OnUnInitialize()
  self:Cleanup()
  self.share_channel_list = nil
end

function c_UMG_Profile_PlayerIShare:InitData(handle_id)
  if nil == handle_id or handle_id <= 0 then
    return false
  end
  if nil ~= self.screenshot_handle_id then
    return self.screenshot_handle_id == handle_id
  end
  self.screenshot_handle_id = handle_id
  return true
end

function c_UMG_Profile_PlayerIShare:ResetData(handle_id)
  if nil ~= handle_id and self.screenshot_handle_id ~= handle_id then
    return false
  end
  self:Cleanup()
  return true
end

function c_UMG_Profile_PlayerIShare:OnShow()
  self:SetWidgetLuaBindingLocalizedText("Btn_Save_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Text_Share_Text", 1011220032)
  self:SetWidgetLuaBindingLocalizedText("Btn_Save_Text_Info_Text", 1011220038)
  self.screenshot_module = _SP.ModuleManager:GetSubModule("Screenshot")
  self.share_module = _SP.ModuleManager:GetSubModule("Share")
  self:SetSaveState(SaveState.Ready)
  self:UpdateSaveButtonVisibility()
  self.screenshot_texture = self.screenshot_module ~= nil and self.screenshot_module:GetScreenshotTexture(self.screenshot_handle_id) or nil
  self:SetWidgetLuaBindingValue("Img_Screenshot_SetBrushFromTexture", self.screenshot_texture)
  self:SetWidgetLuaBindingValue("Img_Screenshot_Visibility", self.screenshot_texture ~= nil and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
  self:RefreshShareChannelList()
end

function c_UMG_Profile_PlayerIShare:OnHidden()
  self:Cleanup()
end

function c_UMG_Profile_PlayerIShare:RefreshShareChannelList()
  self.share_channel_list = self.share_channel_list or {}
  if self.share_module ~= nil then
    self.share_module:GetShareChannelList(self.share_channel_list)
  else
    _SP.SPUtil.ResetTable(self.share_channel_list)
  end
  local visibility = #self.share_channel_list > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden
  self:SetWidgetLuaBindingValue("Text_Share_Visibility", visibility)
  self:SetWidgetLuaBindingValue("UniFallView_Share_Visibility", visibility)
  local list = nil ~= self.WidgetBP and self.WidgetBP.UniFallView_Share or nil
  if nil ~= list then
    list:ClearItems()
    list:BP_SetListItems(#self.share_channel_list)
  end
end

function c_UMG_Profile_PlayerIShare:BindEvent_UniFallView_Share_BP_OnEntryInitialized(index, entry_widget, entry_controller_id)
  local lua_index = index + 1
  local share_row = self.share_channel_list ~= nil and self.share_channel_list[lua_index] or nil
  if nil == entry_widget or nil == share_row then
    return
  end
  self:ReleaseShareEntry(lua_index)
  self.share_entry_widgets = self.share_entry_widgets or {}
  self.share_entry_widgets[lua_index] = entry_widget
  if nil ~= entry_widget.Btn_ClickArea and nil ~= entry_widget.Btn_ClickArea.OnClicked then
    self.share_click_handles = self.share_click_handles or {}
    self.share_click_handles[lua_index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(entry_widget.Btn_ClickArea.OnClicked, self, self.OnShareButtonClicked, share_row.Channel)
  end
  if nil ~= entry_widget.Img_Icon then
    entry_widget.Img_Icon:SetBrushFromTexture(nil)
  end
  if type(share_row.Icon) == "string" and share_row.Icon ~= "" then
    self:LoadIcon(share_row.Icon, entry_widget, self.OnShareIconLoaded, self, lua_index, share_row.Channel)
  end
end

function c_UMG_Profile_PlayerIShare.OnShareIconLoaded(entry_widget, texture, controller, lua_index, channel)
  local share_row = controller.share_channel_list ~= nil and controller.share_channel_list[lua_index] or nil
  if nil == texture or nil == controller.share_entry_widgets or controller.share_entry_widgets[lua_index] ~= entry_widget or nil == share_row or share_row.Channel ~= channel then
    return
  end
  if nil ~= entry_widget.Img_Icon then
    entry_widget.Img_Icon:SetBrushFromTexture(texture)
  end
end

function c_UMG_Profile_PlayerIShare:BindEvent_UniFallView_Share_BP_OnEntryReleased(index, entry_widget, entry_controller_id)
  if nil ~= index then
    local lua_index = index + 1
    if nil == entry_widget or nil == self.share_entry_widgets or self.share_entry_widgets[lua_index] == entry_widget then
      self:ReleaseShareEntry(lua_index)
    end
  end
end

function c_UMG_Profile_PlayerIShare:ReleaseShareEntry(lua_index)
  if self.share_click_handles ~= nil and self.share_click_handles[lua_index] ~= nil then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.share_click_handles[lua_index])
    self.share_click_handles[lua_index] = nil
  end
  if nil ~= self.share_entry_widgets then
    local entry_widget = self.share_entry_widgets[lua_index]
    if nil ~= entry_widget then
      self:CancelLoadIcon(entry_widget, self.OnShareIconLoaded)
    end
    self.share_entry_widgets[lua_index] = nil
  end
end

function c_UMG_Profile_PlayerIShare:ReleaseAllShareEntries()
  if self.share_click_handles ~= nil then
    for _, bind_id in pairs(self.share_click_handles) do
      _SP.DelegateEntry:UnRegisterCppDelegate(bind_id)
    end
    self.share_click_handles = nil
  end
  if nil ~= self.share_entry_widgets then
    for _, entry_widget in pairs(self.share_entry_widgets) do
      self:CancelLoadIcon(entry_widget, self.OnShareIconLoaded)
    end
  end
  self.share_entry_widgets = nil
end

function c_UMG_Profile_PlayerIShare:OnShareButtonClicked(delegate_id, channel)
  if self.share_module == nil or nil == self.screenshot_handle_id then
    return
  end
  local error_code = self.share_module:ShareScreenshot(self.screenshot_handle_id, channel)
  if error_code ~= UE.ESPShareErrorCode.Success then
    _SP.Logger.LogWarn("[c_UMG_Profile_PlayerIShare:OnShareButtonClicked] Share failed, channel=%s, error_code=%s", tostring(channel), tostring(error_code))
  end
end

function c_UMG_Profile_PlayerIShare:SetSaveState(save_state)
  self.save_state = save_state
  local save_button = self.WidgetBP ~= nil and self.WidgetBP.Btn_Save or nil
  if nil ~= save_button and nil ~= save_button.WBPSetDisable then
    save_button:WBPSetDisable(save_state == SaveState.Saving)
  end
end

function c_UMG_Profile_PlayerIShare:UpdateSaveButtonVisibility()
  local save_button = self.WidgetBP ~= nil and self.WidgetBP.Btn_Save or nil
  if nil == save_button then
    return
  end
  save_button:SetVisibility(UE.ESlateVisibility.Visible)
end

function c_UMG_Profile_PlayerIShare:ShowSaveToastByID(content_id, ...)
  local popup = self:GetOtherSubModule("Popup")
  if nil ~= popup and nil ~= popup.ShowToastWidgetByID then
    popup:ShowToastWidgetByID(content_id, nil, ...)
  end
end

function c_UMG_Profile_PlayerIShare:ShowSaveToast(content)
  local popup = self:GetOtherSubModule("Popup")
  if nil ~= popup and nil ~= popup.ShowToastWidget then
    popup:ShowToastWidget(content)
  end
end

function c_UMG_Profile_PlayerIShare:ShowSaveSuccessToast(handle_id)
  local saved_file_path = ""
  saved_file_path = self.screenshot_module:GetSavedFilePath(handle_id)
  local localization_text = self.ParentSubModule.SubModuleConfig.ShareLocalizationText
  local content_format = _SP.MultiLanguageManager:GetLanguageTransData(localization_text.SaveSuccessToast)
  self:ShowSaveToast(string.format(content_format, #saved_file_path > 0 and "\n" .. saved_file_path or ""))
end

function c_UMG_Profile_PlayerIShare:OnScreenshotSaveCompleted(handle_id, error_code)
  if self.save_state ~= SaveState.Saving or self.screenshot_handle_id ~= handle_id then
    return
  end
  if error_code == UE.ESPScreenshotErrorCode.Success then
    self:SetSaveState(SaveState.Saved)
    self:ShowSaveSuccessToast(handle_id)
  else
    _SP.Logger.LogError("[c_UMG_Profile_PlayerIShare:OnScreenshotSaveCompleted] Save screenshot failed, handle_id=%s, error_code=%s", tostring(handle_id), tostring(error_code))
    self:SetSaveState(SaveState.Ready)
  end
end

function c_UMG_Profile_PlayerIShare:BindEvent_Btn_Save_ButtonClickedEvent()
  if self.save_state == SaveState.Saved then
    local localization_text = self.ParentSubModule.SubModuleConfig.ShareLocalizationText
    self:ShowSaveToastByID(localization_text.AlreadySavedToast)
    return
  end
  if self.save_state ~= SaveState.Ready or self.screenshot_module == nil or nil == self.screenshot_handle_id then
    return
  end
  self:SetSaveState(SaveState.Saving)
  local error_code = self.screenshot_module:SaveScreenshot(self.screenshot_handle_id, nil, self, self.OnScreenshotSaveCompleted)
  if error_code ~= UE.ESPScreenshotErrorCode.Success then
    self:SetSaveState(SaveState.Ready)
  end
end

function c_UMG_Profile_PlayerIShare:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:OnExitKeyExecute(true)
end

function c_UMG_Profile_PlayerIShare:Cleanup()
  self:ReleaseAllShareEntries()
  local list = self.WidgetBP ~= nil and self.WidgetBP.UniFallView_Share or nil
  if nil ~= list then
    list:ClearItems()
  end
  if nil ~= self.share_channel_list then
    _SP.SPUtil.ResetTable(self.share_channel_list)
  end
  self:SetWidgetLuaBindingValue("Text_Share_Visibility", UE.ESlateVisibility.Hidden)
  self:SetWidgetLuaBindingValue("UniFallView_Share_Visibility", UE.ESlateVisibility.Hidden)
  self:SetWidgetLuaBindingValue("Img_Screenshot_SetBrushFromTexture", nil)
  self:SetWidgetLuaBindingValue("Img_Screenshot_Visibility", UE.ESlateVisibility.Hidden)
  self.screenshot_texture = nil
  self.screenshot_handle_id = nil
  self.screenshot_module = nil
  self.share_module = nil
  self.save_state = nil
end

function c_UMG_Profile_PlayerIShare:OnExitKeyExecute(exit_from_btn)
  self.bExitFromKey = not exit_from_btn
  local share_system = self:GetSubModuleSystem("Share")
  if nil ~= share_system then
    share_system:RequestCloseShareWidget(self)
  else
    self.ViewModel:CloseWidget(self.WidgetName)
  end
  return true
end

return c_UMG_Profile_PlayerIShare
