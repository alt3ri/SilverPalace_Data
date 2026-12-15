local c_UMG_Common_Character_Filter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Character_Filter:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharFilter_CloseBtnVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharFilter_BtnConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharFilter_BtnReset = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharFilter_Title = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.btnBinds = {}
  self.checkBoxBinds = {}
  self.OptionCheckState = {}
  self.FilterViewList = {}
end

function c_UMG_Common_Character_Filter:OnUnInitialize()
end

function c_UMG_Common_Character_Filter:Init(args)
  self.confirmCallBack = args.confirmCallBack
  self.resetCallBack = args.resetCallBack
  self.luaObject = args.luaObject
  self.entryType = args.entryType
  self.defaultNavigationContextId = args.defaultNavigationContextId
  self.btnBinds = {}
  self.checkBoxBinds = {}
  self.OptionCheckState = {}
  self.FilterViewList = {}
  self:InitCharFilterInfo()
end

function c_UMG_Common_Character_Filter:Button_Reset_OnButtonClicked()
  self:ResetFilter()
end

function c_UMG_Common_Character_Filter:ResetFilter()
  self.PlayerDetailDataModule:ResetCharacterFilterMap(self.entryType)
  local num = self.WidgetBP.CustomView_TypeList:GetListItems()
  for i = 1, num do
    local entryClassIndex = self.WidgetBP.CustomView_TypeList:GetEntryClassIndex(i - 1)
    if 1 == entryClassIndex then
      self.OptionCheckState[self.FilterViewList[i].Type][self.FilterViewList[i].ID] = false
      local widget = self.WidgetBP.CustomView_TypeList:GetEntryWidgetFromItem(i - 1)
      if widget then
        widget.CheckBox_State:SetIsChecked(false)
      end
    end
  end
end

function c_UMG_Common_Character_Filter:Button_Confirm_OnButtonClicked()
  self.PlayerDetailDataModule:SetCharacterFilterMap(self.entryType, self.OptionCheckState.Element, self.OptionCheckState.Identity)
  if self.confirmCallBack then
    self.confirmCallBack(self.luaObject)
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Common_Character_Filter:BindEvent_UMG_Common_Popup_Button_Close_Close_Btn_OnClicked()
  self:ResetFilter()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Common_Character_Filter:OnShow()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Common_Character_Filter : PlayerDetailDataModule is nil")
    return
  end
  self:InitTrans()
end

function c_UMG_Common_Character_Filter:OnHidden()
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

function c_UMG_Common_Character_Filter:InitTrans()
  local prefixConfirm = "<RickTextImage_Input Key=\"Gamepad_Y\">"
  local prefixReset = "<RickTextImage_Input Key=\"Gamepad_X\">"
  local ConfirmContext = prefixConfirm .. _SP.MultiLanguageManager:GetLanguageTransData(1700000029)
  local ResetContext = prefixReset .. _SP.MultiLanguageManager:GetLanguageTransData(1010800021)
  local TitleContext = _SP.MultiLanguageManager:GetLanguageTransData(1010800020)
  self:SetWidgetLuaBindingValue("CharFilter_BtnConfirm", ConfirmContext)
  self:SetWidgetLuaBindingValue("CharFilter_BtnReset", ResetContext)
  self:SetWidgetLuaBindingValue("CharFilter_Title", TitleContext)
end

function c_UMG_Common_Character_Filter:OnClickedButtonOption(DelegateID, TypeIndex, OptionIndex, Widget)
  self.OptionCheckState[TypeIndex][OptionIndex] = not self.OptionCheckState[TypeIndex][OptionIndex]
  Widget.CheckBox_State:SetIsChecked(self.OptionCheckState[TypeIndex][OptionIndex])
  _SP.Logger.Log("c_UMG_Common_Character_Filter : OnClickedButtonItem " .. TypeIndex .. " " .. OptionIndex)
end

function c_UMG_Common_Character_Filter:OnClickedCheckBoxOption(DelegateID, TypeIndex, OptionIndex, Widget)
  self.OptionCheckState[TypeIndex][OptionIndex] = Widget.CheckBox_State:IsChecked()
  _SP.Logger.Log("c_UMG_Common_Character_Filter : OnClickedCheckBoxOption " .. TypeIndex .. " " .. OptionIndex)
end

function c_UMG_Common_Character_Filter:OnFilterListEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_Common_Character_Filter : OnListSettingEntryInitialized init " .. Index)
  if Widget then
    local entryClassIndex = self.WidgetBP.CustomView_TypeList:GetEntryClassIndex(Index - 1)
    if 0 == entryClassIndex then
      local transID = self.FilterViewList[Index].TransID
      if transID then
        Widget.TextBlock_Type:SetText(_SP.MultiLanguageManager:GetLanguageTransData(transID))
      end
    elseif 1 == entryClassIndex then
      local transID = self.FilterViewList[Index].TransID
      if transID then
        Widget.SPRichTextBlock_Option:SetText(_SP.MultiLanguageManager:GetLanguageTransData(transID))
      end
      local checkState = self.OptionCheckState[self.FilterViewList[Index].Type][self.FilterViewList[Index].ID]
      Widget.CheckBox_State:SetIsChecked(checkState)
      if self.btnBinds[Index] then
        _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[Index])
      end
      if self.checkBoxBinds[Index] then
        _SP.DelegateEntry:UnRegisterCppDelegate(self.checkBoxBinds[Index])
      end
      self.btnBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnClicked, self, self.OnClickedButtonOption, self.FilterViewList[Index].Type, self.FilterViewList[Index].ID, Widget)
      self.checkBoxBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.CheckBox_State.OnCheckStateChanged, self, self.OnClickedCheckBoxOption, self.FilterViewList[Index].Type, self.FilterViewList[Index].ID, Widget)
    end
    _SP.Logger.Log("c_UMG_Common_Character_Filter : OnListSettingEntryInitialized finish " .. Index)
  end
end

function c_UMG_Common_Character_Filter:OnFilterListEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  local entryClassIndex = self.WidgetBP.CustomView_TypeList:GetEntryClassIndex(Index - 1)
  if 1 == entryClassIndex then
    if self.btnBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.btnBinds[Index])
      self.btnBinds[Index] = nil
    end
    if self.checkBoxBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.checkBoxBinds[Index])
      self.checkBoxBinds[Index] = nil
    end
    _SP.Logger.Log("c_UMG_Common_Character_Filter : OnFilterListEntryReleased finish " .. Index)
  end
end

function c_UMG_Common_Character_Filter:ClearBtnBinds()
  for k, v in pairs(self.btnBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    v = nil
  end
  for k, v in pairs(self.checkBoxBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    v = nil
  end
end

function c_UMG_Common_Character_Filter:InitCharFilterInfo()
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
    if v.RichName then
      self.OptionCheckState.Identity[v.ID] = identity_map[v.ID] or false
      entryList[#entryList + 1] = 1
      self.FilterViewList[#self.FilterViewList + 1] = {
        TransID = v.RichName,
        Type = "Identity",
        ID = v.ID
      }
    end
  end
  self.CustomViewFilterListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView_TypeList.BP_OnEntryInitialized, self, self.OnFilterListEntryInitialized)
  self.CustomViewFilterListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView_TypeList.BP_OnEntryReleased, self, self.OnFilterListEntryReleased)
  self.WidgetBP.CustomView_TypeList:SetEntryList(entryList)
end

return c_UMG_Common_Character_Filter
