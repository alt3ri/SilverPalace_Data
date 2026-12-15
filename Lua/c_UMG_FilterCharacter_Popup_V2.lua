local c_UMG_FilterCharacter_Popup_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_FilterCharacter_Popup_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharFilter_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharFilter_BtnReset = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharFilter_BtnConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Frame_Popup_Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.btnBinds = {}
  self.checkBoxBinds = {}
  self.OptionCheckState = {}
  self.FilterViewList = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_FilterCharacter_Popup_V2:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_FilterCharacter_Popup_V2:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self:ResetFilter()
end

function c_UMG_FilterCharacter_Popup_V2:ResetFilter()
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_FilterCharacter_Popup_V2 ResetFilter : PlayerDetailDataModule is nil")
    return
  end
  local num = self.WidgetBP.CustomView:GetListItems()
  for i = 1, num do
    local entryClassIndex = self.WidgetBP.CustomView:GetEntryClassIndex(i - 1)
    if 1 == entryClassIndex or 2 == entryClassIndex then
      self.OptionCheckState[self.FilterViewList[i].Type][self.FilterViewList[i].ID] = false
      local widget = self.WidgetBP.CustomView:GetEntryWidgetFromItem(i - 1)
      if widget and widget.UMG_Common_CheckBox then
        widget.UMG_Common_CheckBox:WBPSetActive(false)
      end
    end
  end
end

function c_UMG_FilterCharacter_Popup_V2:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_FilterCharacter_Popup_V2 BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailDataModule:SetCharacterFilterMap(self.entryType, self.OptionCheckState.Element, self.OptionCheckState.Identity)
  if self.confirmCallBack then
    self.confirmCallBack(self.luaObject)
  end
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_FilterCharacter_Popup_V2:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_FilterCharacter_Popup_V2:OnShow()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_FilterCharacter_Popup_V2 : PlayerDetailDataModule is nil")
    return
  end
  self.confirmCallBack = self.ParentSubModule:OnGetFunction()
  self.luaObject = self.ParentSubModule:OnGetLuaObject()
  self.entryType = self.ParentSubModule:OnGetEntryType()
  self.btnBinds = {}
  self.checkBoxBinds = {}
  self.OptionCheckState = {}
  self.FilterViewList = {}
  self:InitCharFilterInfo()
  self:InitTrans()
end

function c_UMG_FilterCharacter_Popup_V2:OnHidden()
  if self.CustomViewFilterListHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewFilterListHandle)
    self.CustomViewFilterListHandle = nil
  end
  if self.CustomViewFilterListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewFilterListReleasedHandle)
    self.CustomViewFilterListReleasedHandle = nil
  end
  self:ClearBtnBinds()
end

function c_UMG_FilterCharacter_Popup_V2:InitTrans()
  local prefixConfirm = "<RickTextImage_Input Key=\"Gamepad_Y\">"
  local prefixReset = "<RickTextImage_Input Key=\"Gamepad_X\">"
  local ConfirmContext = _SP.MultiLanguageManager:GetLanguageTransData(1700000029)
  local ResetContext = _SP.MultiLanguageManager:GetLanguageTransData(1010800021)
  local TitleContext = _SP.MultiLanguageManager:GetLanguageTransData(1010800020)
  self:SetWidgetLuaBindingValue("CharFilter_BtnConfirm", ConfirmContext)
  self:SetWidgetLuaBindingValue("CharFilter_BtnReset", ResetContext)
  self:SetWidgetLuaBindingValue("CharFilter_Title", TitleContext)
  self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText", prefixReset)
  self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text", prefixConfirm)
end

function c_UMG_FilterCharacter_Popup_V2:OnClickedButtonOption(DelegateID, TypeIndex, OptionIndex, Widget)
  if not (Widget and Widget.UMG_Common_CheckBox) or not self.OptionCheckState[TypeIndex] then
    return
  end
  self.OptionCheckState[TypeIndex][OptionIndex] = not self.OptionCheckState[TypeIndex][OptionIndex]
  Widget.UMG_Common_CheckBox:WBPSetActive(self.OptionCheckState[TypeIndex][OptionIndex])
  _SP.Logger.Log("c_UMG_FilterCharacter_Popup_V2 : OnClickedButtonItem " .. TypeIndex .. " " .. OptionIndex)
end

function c_UMG_FilterCharacter_Popup_V2:OnClickedCheckBoxOption(DelegateID, TypeIndex, OptionIndex, Widget)
  self.OptionCheckState[TypeIndex][OptionIndex] = Widget.UMG_Common_CheckBox.Select
  _SP.Logger.Log("c_UMG_FilterCharacter_Popup_V2 : OnClickedCheckBoxOption " .. TypeIndex .. " " .. OptionIndex)
end

function c_UMG_FilterCharacter_Popup_V2:OnFilterListEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_FilterCharacter_Popup_V2 : OnListSettingEntryInitialized init " .. Index)
  if Widget then
    local entryClassIndex = self.WidgetBP.CustomView:GetEntryClassIndex(Index - 1)
    if 0 == entryClassIndex then
      local transID = self.FilterViewList[Index].TransID
      if transID then
        Widget.Text_Type:SetText(_SP.MultiLanguageManager:GetLanguageTransData(transID))
      end
    elseif 1 == entryClassIndex then
      local transID = self.FilterViewList[Index].TransID
      if transID then
        Widget.Text_Filter:SetText(_SP.MultiLanguageManager:GetLanguageTransData(transID))
      end
      Widget:WBPSetState(0)
      local checkState = self.OptionCheckState[self.FilterViewList[Index].Type][self.FilterViewList[Index].ID]
      Widget.UMG_Common_CheckBox:WBPSetActive(checkState)
      if self.btnBinds[Index] then
        _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[Index])
      end
      if self.checkBoxBinds[Index] then
        _SP.DelegateEntry:UnRegisterCppDelegate(self.checkBoxBinds[Index])
      end
      self.btnBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClickedButtonOption, self.FilterViewList[Index].Type, self.FilterViewList[Index].ID, Widget)
      self.checkBoxBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_CheckBox.Btn_ClickArea.OnClicked, self, self.OnClickedCheckBoxOption, self.FilterViewList[Index].Type, self.FilterViewList[Index].ID, Widget)
    elseif 2 == entryClassIndex then
      Widget:WBPSetState(0)
      local transID = self.FilterViewList[Index].TransID
      if transID then
        Widget.Text_Filter:SetText(_SP.MultiLanguageManager:GetLanguageTransData(transID))
      end
      local IconPath = self.FilterViewList[Index].IconPath
      if IconPath then
        self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget)
      end
      local checkState = self.OptionCheckState[self.FilterViewList[Index].Type][self.FilterViewList[Index].ID]
      Widget.UMG_Common_CheckBox:WBPSetActive(checkState)
      if self.btnBinds[Index] then
        _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[Index])
      end
      if self.checkBoxBinds[Index] then
        _SP.DelegateEntry:UnRegisterCppDelegate(self.checkBoxBinds[Index])
      end
      self.btnBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClickedButtonOption, self.FilterViewList[Index].Type, self.FilterViewList[Index].ID, Widget)
      self.checkBoxBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_CheckBox.Btn_ClickArea.OnClicked, self, self.OnClickedCheckBoxOption, self.FilterViewList[Index].Type, self.FilterViewList[Index].ID, Widget)
    end
    _SP.Logger.Log("c_UMG_FilterCharacter_Popup_V2 : OnListSettingEntryInitialized finish " .. Index)
  end
end

function c_UMG_FilterCharacter_Popup_V2:OnLoadIcon(Image, Widget)
  if Image and Widget and Widget.Icon_Identity then
    Widget.Icon_Identity:SetBrushFromTexture(Image)
  end
end

function c_UMG_FilterCharacter_Popup_V2:OnFilterListEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  local entryClassIndex = self.WidgetBP.CustomView:GetEntryClassIndex(Index - 1)
  if 1 == entryClassIndex or 2 == entryClassIndex then
    if self.btnBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.btnBinds[Index])
      self.btnBinds[Index] = nil
    end
    if self.checkBoxBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.checkBoxBinds[Index])
      self.checkBoxBinds[Index] = nil
    end
    _SP.Logger.Log("c_UMG_FilterCharacter_Popup_V2 : OnFilterListEntryReleased finish " .. Index)
  end
end

function c_UMG_FilterCharacter_Popup_V2:ClearBtnBinds()
  for k, v in pairs(self.btnBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    self.btnBinds[k] = nil
  end
  self.btnBinds = {}
  for k, v in pairs(self.checkBoxBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    self.checkBoxBinds[k] = nil
  end
  self.checkBoxBinds = {}
end

function c_UMG_FilterCharacter_Popup_V2:InitCharFilterInfo()
  local element_map, identity_map = self.PlayerDetailDataModule:GetCharacterFilterMap(self.entryType)
  local entryList = {}
  local CharacterElementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable)
  self.OptionCheckState.Element = {}
  entryList[#entryList + 1] = 0
  self.FilterViewList[#self.FilterViewList + 1] = {TransID = 1010800018}
  for k, v in ipairs(CharacterElementTable) do
    if v.ElementRichName then
      self.OptionCheckState.Element[v.ID] = element_map[v.ID] or false
      entryList[#entryList + 1] = 1
      self.FilterViewList[#self.FilterViewList + 1] = {
        TransID = v.ElementRichName,
        Type = "Element",
        ID = v.ID
      }
    end
  end
  local IdentityTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_IdentityTable)
  self.OptionCheckState.Identity = {}
  entryList[#entryList + 1] = 0
  self.FilterViewList[#self.FilterViewList + 1] = {TransID = 1010800019}
  for k, v in ipairs(IdentityTable) do
    if v.Name and v.IconPath then
      self.OptionCheckState.Identity[v.ID] = identity_map[v.ID] or false
      entryList[#entryList + 1] = 2
      self.FilterViewList[#self.FilterViewList + 1] = {
        TransID = v.Name,
        IconPath = v.IconPath,
        Type = "Identity",
        ID = v.ID
      }
    end
  end
  self.CustomViewFilterListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView.BP_OnEntryInitialized, self, self.OnFilterListEntryInitialized)
  self.CustomViewFilterListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView.BP_OnEntryReleased, self, self.OnFilterListEntryReleased)
  self.WidgetBP.CustomView:SetEntryList(entryList)
end

function c_UMG_FilterCharacter_Popup_V2:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self.ParentSubModule:TryExitSystem()
end

return c_UMG_FilterCharacter_Popup_V2
