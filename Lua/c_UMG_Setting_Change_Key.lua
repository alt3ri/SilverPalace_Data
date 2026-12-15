local c_UMG_Setting_Change_Key = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Setting_Change_Key:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Btn_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_Decision_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.TabInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Change.BP_OnEntryInitialized, self, self.OnTabEntryInitialized)
  self.GameSettingUISystem = self.ParentSubModule.SubSystems.GameSettingUI
end

function c_UMG_Setting_Change_Key:OnUnInitialize()
  if self.TabInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle)
    self.TabInitHandle = nil
  end
end

function c_UMG_Setting_Change_Key:OnShow()
  self:InitText()
  self.WidgetBP.List_Change:BP_SetListItems(1 + (self.ConflictSettingIds and #self.ConflictSettingIds or 0))
end

function c_UMG_Setting_Change_Key:OnTabEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_Setting_Change_Key:OnTabEntryInitialized Widget is nil!")
    return
  end
  local settingInfo, curTitle, textConflictChangeKey, textChangeKey
  if 1 == Index then
    settingInfo = self.GameSettingUISystem:GetSettingById(self.CurSettingId, 1)
    if not settingInfo then
      return
    end
    curTitle = settingInfo.Title
    textConflictChangeKey = self.GameSettingUISystem:GetRichTextByFkey(self.ConflictChangeKey)
    textChangeKey = self.GameSettingUISystem:GetRichTextByFkey(self.ChangeKeys[1])
  else
    if not self.ConflictSettingIds[Index - 1] then
      _SP.Logger.LogWarn("c_UMG_Setting_Change_Key:OnTabEntryInitialized self.ConflictSettingIds[Index - 1] is nil!")
      return
    end
    settingInfo = self.GameSettingUISystem:GetSettingById(self.ConflictSettingIds[Index - 1], 1)
    if not settingInfo then
      _SP.Logger.LogWarn("c_UMG_Setting_Change_Key:OnTabEntryInitialized settingInfo is nil! self.ConflictSettingIds[Index - 1] = " .. tostring(self.ConflictSettingIds[Index - 1]))
      return
    end
    curTitle = settingInfo.Title
    textConflictChangeKey = self.GameSettingUISystem:GetRichTextByFkey(self.ChangeKeys[Index - 1])
    textChangeKey = self.GameSettingUISystem:GetRichTextByFkey(self.ConflictChangeKey)
  end
  Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(curTitle))
  Widget.Txt_Key_Left:WBPSetText(textConflictChangeKey)
  Widget.Txt_Key_Right:WBPSetText(textChangeKey)
end

function c_UMG_Setting_Change_Key:OnHidden()
end

function c_UMG_Setting_Change_Key:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
  return true
end

function c_UMG_Setting_Change_Key:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
  local E_BN = self.ParentSubModule.SubModuleConfig.ETrackButtonName_SettingSub
  self.GameSettingUISystem:TrackDataReport_GameSettingUI_SettingSub({
    button_name = E_BN.Close,
    function_id = tostring(self.CurSettingId)
  })
  self:OnCloseChangeKeyPopup(false)
end

function c_UMG_Setting_Change_Key:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent()
  local SMC = self.ParentSubModule.SubModuleConfig
  local E_BN = SMC.ETrackButtonName_SettingSub
  local E_FT = SMC.ETrackFunctionType
  local E_MT = SMC.ETrackModifiedType
  local oldValue = tostring(_SP.GameSettingSystem:GetSettingValue(self.CurSettingId) or "")
  _SP.GameSettingSystem:SetSettingValue(self.CurSettingId, self.ChangeKeys[1])
  for i = 1, #self.ConflictSettingIds do
    _SP.GameSettingSystem:SetSettingValue(self.ConflictSettingIds[i], self.ConflictChangeKey)
  end
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowToastWidgetByID(1010300430)
  else
    _SP.Logger.LogError("c_UMG_Setting_Change_Key:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent \230\137\190\228\184\141\229\136\176Popup\230\168\161\229\157\151")
  end
  self.GameSettingUISystem:TrackDataReport_GameSettingUI_SettingSub({
    button_name = E_BN.Confirm,
    function_id = tostring(self.CurSettingId),
    sub_function_id = tostring(self.CurSettingId),
    sub_function_type = E_FT.KeyBinding,
    type = E_MT.Modified,
    progress_before = oldValue,
    progress = tostring(self.ChangeKeys[1])
  })
  self:OnCloseChangeKeyPopup(true)
end

function c_UMG_Setting_Change_Key:InitText()
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_2_Text_Info_Text", 1010700006)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_2_Key_Console_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_1_Text_Info_Text", 1010700007)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_1_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_Decision_TextBlock_Title_Text", 1010300353)
end

function c_UMG_Setting_Change_Key:SetConflictInfos(settingId, conflictSettingIds)
  self.CurSettingId = settingId
  self.ChangeKeys = {}
  self.ConflictSettingIds = {}
  self.ConflictChangeKey = _SP.GameSettingSystem:GetSettingValue(settingId)
  for i, v in ipairs(conflictSettingIds or {}) do
    local ChangeKey = _SP.GameSettingSystem:GetSettingValue(v)
    table.insert(self.ChangeKeys, ChangeKey)
    table.insert(self.ConflictSettingIds, v)
  end
end

function c_UMG_Setting_Change_Key:OnCloseChangeKeyPopup(bSuccessful)
  self.GameSettingUISystem:SetConflictStatus(false)
  local UMG_Setting_Main = self.ViewModel:GetWidgetLuaObject("UMG_Setting_Main")
  if not UMG_Setting_Main then
    return
  end
  if bSuccessful then
    for i = 1, #self.ChangeKeys do
      UMG_Setting_Main:OnChangeKeySucceed(self.ChangeKeys[i], self.ConflictSettingIds[i], self.ConflictChangeKey)
    end
  else
    UMG_Setting_Main:SetKeyDownActive(true)
    UMG_Setting_Main:EnterFocus()
  end
  self.ViewModel:CloseWidget("UMG_Setting_Change_Key")
end

return c_UMG_Setting_Change_Key
