local c_UMG_FilterConsumable_Popup_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_FilterConsumable_Popup_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.btnBinds = {}
  self.checkBoxBinds = {}
  self.isChangeFilter = {}
  self.FilterList = {}
end

function c_UMG_FilterConsumable_Popup_V2:OnUnInitialize()
end

function c_UMG_FilterConsumable_Popup_V2:OnShow()
  self:OnShowVM()
  self.isShowNum = self.ParentSubModule:GetIsShowNum()
  self.FilterList = self.ParentSubModule:GetFilterTable()
  self:OnShowFilter()
end

function c_UMG_FilterConsumable_Popup_V2:OnHidden()
  if _SP.SPUtil.CountTableNum(self.checkBoxBinds) >= 0 then
    for _, v in pairs(self.checkBoxBinds) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  if _SP.SPUtil.CountTableNum(self.btnBinds) >= 0 then
    for _, v in pairs(self.btnBinds) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.btnBinds = {}
  if self.bind then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bind)
  end
  self.FilterList = {}
  self.isChangeFilter = {}
end

function c_UMG_FilterConsumable_Popup_V2:OnShowVM()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1010700068)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1700000029)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010700064)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText", 1000001004)
end

function c_UMG_FilterConsumable_Popup_V2:OnShowFilter()
  if self.FilterList == nil or 0 == #self.FilterList then
    _SP.Logger.LogWarn("c_UMG_FilterConsumable_Popup_V2:OnShowFilter FilterList is nil or empty")
    return
  end
  local playerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local filterList = {}
  if playerDetailDataModule then
    filterList = playerDetailDataModule:GetFilterRule(_SP.DataManager.DataEnumTypeConfig.FilterType.ConsumMaterial) or {}
  end
  local filterIDSet = {}
  for _, filterID in pairs(filterList) do
    if filterID then
      filterIDSet[filterID] = true
    end
  end
  self.isChangeFilter = {}
  for index, filterData in ipairs(self.FilterList) do
    self.isChangeFilter[index] = filterData and not not filterIDSet[filterData.ID]
  end
  self.bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.WidgetBP.UniFallView:BP_SetListItems(#self.FilterList)
end

function c_UMG_FilterConsumable_Popup_V2:OnEntryInitialized(DeleID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_FilterConsumable_Popup_V2:OnEntryInitialized Widget is nil")
    return
  end
  Widget:WBPSetState(0)
  if self.btnBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[Index])
    self.btnBinds[Index] = nil
  end
  local filterData = self.FilterList[Index]
  self.btnBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnClickedButtonOption, Index, filterData.ID, Widget)
  if self.checkBoxBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.checkBoxBinds[Index])
    self.checkBoxBinds[Index] = nil
  end
  self.checkBoxBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_CheckBox.ButtonClickedEvent, self, self.OnClickedButtonOption, Index, filterData.ID, Widget)
  Widget.Text_Filter:SetText(_SP.MultiLanguageManager:GetLanguageTransData(filterData.FilterName))
  if self.isShowNum then
    Widget.Text_Num:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local itemNum = self.ParentSubModule:GetRecoverItemNum(filterData.FilterTypeValue)
    Widget.Text_Num:SetText(itemNum)
  else
    Widget.Text_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  Widget.UMG_Common_CheckBox:WBPSetActive(self.isChangeFilter[Index])
end

function c_UMG_FilterConsumable_Popup_V2:OnClickedButtonOption(DelegateID, Index, FilterID, Widget)
  if not Widget then
    return
  end
  self.isChangeFilter[Index] = not self.isChangeFilter[Index]
  Widget.UMG_Common_CheckBox:WBPSetActive(self.isChangeFilter[Index])
end

function c_UMG_FilterConsumable_Popup_V2:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_FilterConsumable_Popup_V2:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  local filterIDs = {}
  for i = 1, #self.isChangeFilter do
    if self.isChangeFilter[i] and self.FilterList[i] and self.FilterList[i].ID then
      filterIDs[#filterIDs + 1] = self.FilterList[i].ID
    end
  end
  local LuaObject = self.ParentSubModule:GetLuaObject()
  local Function = self.ParentSubModule:GetFunction()
  if Function and LuaObject then
    Function(LuaObject, filterIDs)
  end
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_FilterConsumable_Popup_V2:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  for i = 1, #self.isChangeFilter do
    self.isChangeFilter[i] = false
    local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
    if Widget then
      Widget.UMG_Common_CheckBox:WBPSetActive(false)
    end
  end
end

return c_UMG_FilterConsumable_Popup_V2
