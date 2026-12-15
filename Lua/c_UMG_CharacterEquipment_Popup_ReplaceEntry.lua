local c_UMG_CharacterEquipment_Popup_ReplaceEntry = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipment_Popup_ReplaceEntry:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BindUniFallViewIDList = {}
  self.BindBtnClickIDList = {}
  self.BindUniFallViewIDList[#self.BindUniFallViewIDList + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnUniFallViewInitialized)
  self.CESystem = self:GetSubModuleSystem("CEData")
  self.PlayerDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1011910057)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1011910058)
end

function c_UMG_CharacterEquipment_Popup_ReplaceEntry:OnUnInitialize()
  for _, BindID in pairs(self.BindUniFallViewIDList) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
  end
  self:OnHidden()
end

function c_UMG_CharacterEquipment_Popup_ReplaceEntry:OnShow()
  if not self.CESystem then
    return
  end
  self.CurEquipData = self.CESystem:GetSelectEquipmentData()
  if not self.CurEquipData then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_ReplaceEntry self.CurEquipData is nil")
    return
  end
  self.SelectIndex = -1
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1:WBPSetDisableNotHit(true)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1011910059)
  self.EnchantDataList = self.CESystem:GetEnchantDataList(self.CurEquipData)
  self.WidgetBP.UniFallView:BP_ResetItems(#self.EnchantDataList)
  self.WidgetBP.UniFallView:ScrollToTop()
end

function c_UMG_CharacterEquipment_Popup_ReplaceEntry:OnHidden()
  for _, BindID in pairs(self.BindBtnClickIDList) do
    if nil ~= BindID then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
    end
  end
  self.BindBtnClickIDList = {}
end

function c_UMG_CharacterEquipment_Popup_ReplaceEntry:OnUniFallViewInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local EnchantData = self.EnchantDataList[LuaIndex]
  if not EnchantData then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_ReplaceEntry OnUniFallViewInitialized EnchantData is nil")
    return
  end
  if self.BindBtnClickIDList[LuaIndex] ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindBtnClickIDList[LuaIndex])
  end
  self.BindBtnClickIDList[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnItemClick, LuaIndex)
  self:ShowEnchantLevel(Widget, EnchantData.CurLevel, EnchantData.MaxLevel)
  Widget.Text_Content:SetText(EnchantData.desc)
  Widget.Select:WBPSetActive(self.SelectIndex == LuaIndex)
end

function c_UMG_CharacterEquipment_Popup_ReplaceEntry:ShowEnchantLevel(EntryWidget, CurLevel, MaxLevel)
  local MaxDotCount = 5
  CurLevel = math.max(0, math.min(CurLevel or 0, MaxLevel or 0))
  MaxLevel = math.max(0, math.min(MaxLevel or 0, MaxDotCount))
  for Index = 1, MaxDotCount do
    local DotWidget = EntryWidget["CharEquipment_Dot_" .. Index]
    if DotWidget then
      if Index <= MaxLevel then
        DotWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        DotWidget.SW_State:SetActiveWidgetIndex(CurLevel >= Index and 1 or 0)
      else
        DotWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_CharacterEquipment_Popup_ReplaceEntry:OnItemClick(DelegateID, LuaIndex)
  if self.SelectIndex == LuaIndex then
    return
  end
  if -1 ~= self.SelectIndex then
    local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(self.SelectIndex - 1)
    Widget.Select:WBPSetActive(false)
  end
  self.SelectIndex = LuaIndex
  self.WidgetBP.UniFallView:BP_SetSelectedItem(LuaIndex - 1)
  local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(LuaIndex - 1)
  Widget.Select:WBPSetActive(true)
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1:WBPSetDisableNotHit(false)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1011910060)
end

function c_UMG_CharacterEquipment_Popup_ReplaceEntry:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterEquipment_Popup_ReplaceEntry:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterEquipment_Popup_ReplaceEntry:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  if self.SelectIndex > 0 then
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil == PopupModule then
      return
    end
    local Popup = PopupModule:GetSubModuleSystem("PopupSystem")
    local args = {}
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
    args.content = _SP.MultiLanguageManager:GetLanguageTransData(1011910062)
    args.confirmCallBack = self.OnConfirmClick
    args.cancelCallBack = self.OnClickCancel
    args.luaObject = self
    if nil ~= Popup then
      Popup:OnOpenDialog(args)
    end
  end
end

function c_UMG_CharacterEquipment_Popup_ReplaceEntry:OnConfirmClick()
  self.PlayerDataModule:Request_EquipmentEnchantConfirm(self.CurEquipData.UID, self.SelectIndex)
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ViewModel:CloseWidget("UMG_CharacterEquipment_AcquireEntry")
end

function c_UMG_CharacterEquipment_Popup_ReplaceEntry:OnClickCancel()
end

return c_UMG_CharacterEquipment_Popup_ReplaceEntry
