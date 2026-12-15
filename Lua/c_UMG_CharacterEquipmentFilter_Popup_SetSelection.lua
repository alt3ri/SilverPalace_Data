local c_UMG_CharacterEquipmentFilter_Popup_SetSelection = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_ButtonTip_Btn_2_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_ButtonTip_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_ButtonTip_Btn_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_ButtonTip_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_ButtonTip_Btn_1_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_ButtonTip_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_ButtonTip_Btn_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_ButtonTip_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.SelcectSuitCheckBoxIDList = {}
  self.InitSuitListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.RefreshSuitList)
  self.ReleasedSuitListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self.ReleasedSuitList)
  local EquipmentFilterModule = self:GetOtherSubModule("EquipmentFilterModule")
  if not EquipmentFilterModule then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnInitialize EquipmentFilterModule is nil")
  end
  self.EquipmentFilterSys = EquipmentFilterModule:GetSubModuleSystem("CharacterEquipmentFilterSystem")
  if not self.EquipmentFilterSys then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnInitialize EquipmentFilterSys is nil")
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.InitSuitListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.InitSuitListEntryID)
    self.InitSuitListEntryID = nil
  end
  if self.ReleasedSuitListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ReleasedSuitListEntryID)
    self.ReleasedSuitListEntryID = nil
  end
  self.EquipmentFilterSys = nil
  self:OnHidden()
  self.SelcectSuitCheckBoxIDList = nil
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnLoadData(SelectedSuitIDList)
  self.SuitSelectMap = {}
  for _, SuitID in pairs(SelectedSuitIDList) do
    self.SuitSelectMap[SuitID] = true
  end
  self.AllSuitIDList = self.EquipmentFilterSys and self.EquipmentFilterSys:GetEquipSuitFilterList() or {}
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnShow()
  self:InitContext()
  self:SetSuitSelectList()
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnHidden()
  for _, v in pairs(self.SelcectSuitCheckBoxIDList) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
    end
  end
  self.SelcectSuitCheckBoxIDList = {}
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:InitContext()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_ButtonTip_Btn_1_Text_Info_Text", 1011910003)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_ButtonTip_Btn_2_Text_Info_Text", 1011910002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1011910001)
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:SetSuitSelectList()
  local Num = _SP.SPUtil.CountTableNum(self.AllSuitIDList)
  if Num ~= self.WidgetBP.UniFallView:GetEntryListNum() then
    self.WidgetBP.UniFallView:BP_SetListItems(Num)
  else
    self.WidgetBP.UniFallView:BP_ResetItems(Num)
  end
  self.WidgetBP.UniFallView:SetScrollOffset(0)
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:UpdateSuitSelectList()
  local WidgetNum = self.WidgetBP.UniFallView:GetEntryListNum()
  for i = 1, WidgetNum do
    local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
    if Widget then
      self:UpdateShowContent(i, Widget)
    end
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:RefreshSuitList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  Widget:WBPSetState(0)
  self:UpdateShowContent(LuaIndex, Widget)
  if self.SelcectSuitCheckBoxIDList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SelcectSuitCheckBoxIDList[LuaIndex].OnClicked)
  end
  self.SelcectSuitCheckBoxIDList[LuaIndex] = {}
  self.SelcectSuitCheckBoxIDList[LuaIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClickSelectEvent, LuaIndex, Widget)
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:UpdateShowContent(LuaIndex, Widget)
  local SuitID = tonumber(self.AllSuitIDList[LuaIndex][1])
  local EquipmentSuitTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EquipmentSuitTable, SuitID)
  if not EquipmentSuitTable then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipmentFilter_Popup_SetSelection:RefreshSuitList C_EquipmentFilterRuleTable not has SuitID = " .. SuitID)
    return
  end
  local IconPath = EquipmentSuitTable.Icon or ""
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadSuitIcon, LuaIndex - 1)
  local name = EquipmentSuitTable.Name and _SP.MultiLanguageManager:GetLanguageTransData(EquipmentSuitTable.Name) or "\230\156\170\233\133\141\231\189\174"
  Widget.Text_Filter:SetText(name)
  if self.SuitSelectMap[SuitID] then
    Widget.UMG_Common_CheckBox:WBPSetActive(true)
  else
    Widget.UMG_Common_CheckBox:WBPSetActive(false)
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnLoadSuitIcon(Object, Index)
  if Object then
    local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index)
    if Widget then
      Widget.Icon_Prop:SetBrushFromTexture(Object)
    end
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:ReleasedSuitList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.SelcectSuitCheckBoxIDList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SelcectSuitCheckBoxIDList[LuaIndex].OnClicked)
    self.SelcectSuitCheckBoxIDList[LuaIndex] = nil
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnClickSelectEvent(DelegateID, LuaIndex, Widget)
  local CurSuitID = tonumber(self.AllSuitIDList[LuaIndex][1])
  if self.SuitSelectMap[CurSuitID] then
    self.SuitSelectMap[CurSuitID] = nil
    Widget.UMG_Common_CheckBox:WBPSetActive(false)
  else
    self.SuitSelectMap[CurSuitID] = true
    Widget.UMG_Common_CheckBox:WBPSetActive(true)
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:BindEvent_UMG_Popup_ButtonTip_Btn_2_ButtonClickedEvent()
  if 0 == _SP.SPUtil.CountTableNum(self.SuitSelectMap) then
    return
  end
  self.SuitSelectMap = {}
  self:UpdateSuitSelectList()
end

function c_UMG_CharacterEquipmentFilter_Popup_SetSelection:BindEvent_UMG_Popup_ButtonTip_Btn_1_ButtonClickedEvent()
  local SelectedSuitIDList = {}
  for SuitID, State in pairs(self.SuitSelectMap) do
    if State then
      table.insert(SelectedSuitIDList, SuitID)
    end
  end
  self.EquipmentFilterSys:UpdateEquipmentFilterWidgetBySuit(SelectedSuitIDList)
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_CharacterEquipmentFilter_Popup_SetSelection
