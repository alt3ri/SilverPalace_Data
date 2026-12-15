local c_UMG_CharacterEquipmentFilter_Popup_CoreEquip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_FilterList_Text_Text_Type_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1011910031)
  self:SetWidgetLuaBindingValue("UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingLocalizedText("UMG_FilterList_Text_Text_Type_Text", 1011910032)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1011910002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1011910003)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.EquipmentFilterModule = self:GetOtherSubModule("EquipmentFilterModule")
  if not self.EquipmentFilterModule then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnInitialize EquipmentFilterModule is nil")
    return
  end
  self.CoreEquipmentFilterSystem = self:GetSubModuleSystem("CoreEquipmentFilterSystem")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.EntryBindIDList = {}
  self.SelectEnchantCheckBoxBindIDList = {}
  self.HoverItemIndex = nil
  self.EntryBindIDList[#self.EntryBindIDList + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_FilterList_Cell_HeadIcon_List.UniFallView.BP_OnEntryInitialized, self, self.RefreshCoreList)
  self.EntryBindIDList[#self.EntryBindIDList + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_FilterList_Cell_HeadIcon_List.UniFallView.BP_OnEntryReleased, self, self.ReleasedCoreList)
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:OnUnInitialize()
  self.PlayerDetailDataModule = nil
  self.CoreEquipmentFilterSystem = nil
  self.EquipmentFilterModule = nil
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.EntryBindIDList then
    for _, EntryBindID in pairs(self.EntryBindIDList) do
      _SP.DelegateEntry:UnRegisterCppDelegate(EntryBindID)
    end
  end
  self.EntryBindIDList = nil
  if self.SelectEnchantCheckBoxBindIDList then
    for _, v in pairs(self.SelectEnchantCheckBoxBindIDList) do
      if v then
        if v.OnClicked then
          _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
        end
        if v.OnHovered then
          _SP.DelegateEntry:UnRegisterCppDelegate(v.OnHovered)
        end
        if v.OnUnhovered then
          _SP.DelegateEntry:UnRegisterCppDelegate(v.OnUnhovered)
        end
      end
    end
  end
  self.SelectEnchantCheckBoxBindIDList = nil
  self.HoverItemIndex = nil
  self.EnchantSelectedMap = nil
  self.EnchantList = nil
  self.EquipmentFilterContext = nil
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:OnLoadData(EquipmentFilterContext)
  self.EquipmentFilterContext = EquipmentFilterContext
  self.EnchantList = self.CoreEquipmentFilterSystem:GetCoreEnchantList()
  table.insert(self.EnchantList, 1, -1)
  self.EnchantSelectedMap = {}
  self.EnchantSelectedMap[-1] = self.EquipmentFilterContext.enchant_affix_none
  local SelectedEnchantList = self.EquipmentFilterContext.enchant_affix_suitable_character_id_list or {}
  for _, EnchantID in pairs(SelectedEnchantList) do
    self.EnchantSelectedMap[EnchantID] = true
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:OnShow()
  self:SetEntryListNum(self.WidgetBP.UMG_FilterList_Cell_HeadIcon_List.UniFallView, #self.EnchantList)
  self.WidgetBP.UMG_FilterList_Cell_HeadIcon_List.UniFallView:SetScrollOffset(0)
  self.HoverItemIndex = nil
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:OnHidden()
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:RefreshCoreList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local EnchantID = self.EnchantList[LuaIndex]
  local IsSelected = self.EnchantSelectedMap[EnchantID] or false
  if Widget.Hover then
    Widget.Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  Widget:WBPSetState(0)
  Widget.UMG_Common_CheckBox:WBPSetActive(IsSelected)
  if EnchantID <= 0 then
    Widget.SW_State:SetActiveWidgetIndex(1)
    local TextID = self.EquipmentFilterModule.SubModuleConfig.CoreEnchantTitle[EnchantID]
    local Text = _SP.MultiLanguageManager:GetLanguageTransData(TextID)
    Widget.Text_Filter:SetText(Text)
  else
    Widget.SW_State:SetActiveWidgetIndex(0)
    local IconPath = _SP.UIManager.UIIconManager:GetCharacterHeadIcon(EnchantID)
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget, "Icon_Head")
    local AvatarName = self.PlayerDetailDataModule:GetCharacterName(EnchantID)
    Widget.Text_Name:SetText(AvatarName)
  end
  if self.SelectEnchantCheckBoxBindIDList[LuaIndex] then
    if self.SelectEnchantCheckBoxBindIDList[LuaIndex].OnClicked then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.SelectEnchantCheckBoxBindIDList[LuaIndex].OnClicked)
    end
    if self.SelectEnchantCheckBoxBindIDList[LuaIndex].OnHovered then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.SelectEnchantCheckBoxBindIDList[LuaIndex].OnHovered)
    end
    if self.SelectEnchantCheckBoxBindIDList[LuaIndex].OnUnhovered then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.SelectEnchantCheckBoxBindIDList[LuaIndex].OnUnhovered)
    end
  end
  self.SelectEnchantCheckBoxBindIDList[LuaIndex] = {}
  self.SelectEnchantCheckBoxBindIDList[LuaIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClickSelectEnchantEvent, LuaIndex, Widget)
  self.SelectEnchantCheckBoxBindIDList[LuaIndex].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnHovered, self, self.OnHoveredCoreList, Widget, LuaIndex)
  self.SelectEnchantCheckBoxBindIDList[LuaIndex].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnUnhovered, self, self.OnUnHoveredCoreList, Widget)
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:OnLoadIcon(TargetTexture, Widget, WidgetName)
  if not TargetTexture then
    return
  end
  if Widget and WidgetName and Widget[WidgetName] then
    Widget[WidgetName]:SetBrushFromTexture(TargetTexture)
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:OnClickSelectEnchantEvent(DelegateID, LuaIndex, Widget)
  local EnchantID = self.EnchantList[LuaIndex]
  local IsSelected = self.EnchantSelectedMap[EnchantID] or false
  self.EnchantSelectedMap[EnchantID] = not IsSelected
  Widget.UMG_Common_CheckBox:WBPSetActive(self.EnchantSelectedMap[EnchantID])
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:OnHoveredCoreList(DelegateID, Widget, LuaIndex)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if Widget then
      self.WidgetBP.ScrollBox:ScrollWidgetIntoView(Widget, true, 0, 0)
    end
    self.HoverItemIndex = LuaIndex
  elseif Widget and Widget.Hover then
    Widget.Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:OnUnHoveredCoreList(DelegateID, Widget)
  if Widget and Widget.Hover then
    Widget.Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:ReleasedCoreList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.SelectEnchantCheckBoxBindIDList[LuaIndex] then
    if self.SelectEnchantCheckBoxBindIDList[LuaIndex].OnClicked then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.SelectEnchantCheckBoxBindIDList[LuaIndex].OnClicked)
    end
    if self.SelectEnchantCheckBoxBindIDList[LuaIndex].OnHovered then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.SelectEnchantCheckBoxBindIDList[LuaIndex].OnHovered)
    end
    if self.SelectEnchantCheckBoxBindIDList[LuaIndex].OnUnhovered then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.SelectEnchantCheckBoxBindIDList[LuaIndex].OnUnhovered)
    end
    self.SelectEnchantCheckBoxBindIDList[LuaIndex] = nil
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:UpdateCoreEnchantList()
  local len = self.WidgetBP.UMG_FilterList_Cell_HeadIcon_List.UniFallView:GetListItems()
  for i = 1, len do
    local Widget = self.WidgetBP.UMG_FilterList_Cell_HeadIcon_List.UniFallView:GetEntryWidgetFromItem(i - 1)
    if Widget then
      local EnchantID = self.EnchantList[i]
      local IsSelected = self.EnchantSelectedMap[EnchantID] or false
      Widget.UMG_Common_CheckBox:WBPSetActive(IsSelected)
    end
  end
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  if _SP.SPUtil.CountTableNum(self.EnchantSelectedMap) > 0 then
    self.EnchantSelectedMap = {}
    self:UpdateCoreEnchantList()
  end
  self.CoreEquipmentFilterSystem:TrackBagFilter({
    button_name = "1",
    filter_content = "",
    filter_count = 0
  })
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  local EnchantIDList = {}
  for EnchantID, IsSelected in pairs(self.EnchantSelectedMap) do
    if IsSelected and EnchantID >= 0 then
      table.insert(EnchantIDList, EnchantID)
    end
  end
  self.EquipmentFilterContext.enchant_affix_none = self.EnchantSelectedMap[-1] or false
  self.EquipmentFilterContext.enchant_affix_suitable_character_id_list = EnchantIDList
  self.CoreEquipmentFilterSystem:BroadcastEquipDataChange(self.EquipmentFilterContext, false)
  local filterCount = #EnchantIDList
  if self.EquipmentFilterContext.enchant_affix_none then
    filterCount = filterCount + 1
  end
  self.CoreEquipmentFilterSystem:TrackBagFilter({
    button_name = "3",
    filter_content = table.concat(EnchantIDList, ","),
    filter_count = filterCount
  })
  self.CoreEquipmentFilterSystem:TryExitSystem()
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self.CoreEquipmentFilterSystem:TrackBagFilter({
    button_name = "2",
    filter_content = "",
    filter_count = 0
  })
  self.CoreEquipmentFilterSystem:TryExitSystem()
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.CoreEquipmentFilterSystem:TrackBagFilter({
    button_name = "2",
    filter_content = "",
    filter_count = 0
  })
  self.CoreEquipmentFilterSystem:TryExitSystem()
end

function c_UMG_CharacterEquipmentFilter_Popup_CoreEquip:SetEntryListNum(ListWidget, ListNum)
  if ListWidget:GetEntryListNum() ~= ListNum then
    ListWidget:BP_SetListItems(ListNum)
  else
    ListWidget:BP_ResetItems(ListNum)
  end
end

return c_UMG_CharacterEquipmentFilter_Popup_CoreEquip
