local c_UMG_CharacterEquipmentFilter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipmentFilter:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Tab_Switch_Key_L_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tab_Switch_Key_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tab_Switch_Key_R_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tab_Switch_Key_R_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPScrollBox_Attr_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Title_Set_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FilterBtn_Set_Text_Add_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Rarity_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_PriAttr_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Hint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FilterBtn_PriAttr_Text_Add_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_SecAttr_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FilterBtn_SecAttr_Text_Add_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClearFilters_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tab_Switch_Key_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tab_Switch_Key_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CurSelectTabType = 1
  self.SelectTabBindIDList = {}
  self.EquipmentFilterModule = self:GetOtherSubModule("EquipmentFilterModule")
  if not self.EquipmentFilterModule then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnInitialize EquipmentFilterModule is nil")
    return
  end
  self.EquipmentFilterSys = self.EquipmentFilterModule:GetSubModuleSystem("CharacterEquipmentFilterSystem")
  if not self.EquipmentFilterSys then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnInitialize EquipmentFilterSys is nil")
    return
  end
  self.OutsideAttributeModule = self:GetOtherSubModule("OutsideAttribute")
  if not self.OutsideAttributeModule then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipmentFilter_Popup_SetSelection:OnInitialize OutsideAttributeModule is nil")
    return
  end
  self.IsFilterDirty = true
  self.TabList = self.EquipmentFilterModule.SubModuleConfig.EquipFilterTabConfig
  self.StateList = self.EquipmentFilterSys:GetEquipFilterStateList()
  self.RareList = self.EquipmentFilterSys:GetEquipRareFilterList()
  self:InitAttrTabContext()
  self:InitStateTabContext()
end

function c_UMG_CharacterEquipmentFilter:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.EquipmentFilterModule = nil
  self.EquipmentFilterSys = nil
  self.OutsideAttributeModule = nil
  self.TabList = nil
  self.StateList = nil
  self.RareList = nil
  self.IsFilterDirty = nil
  self:OnHidden()
  self.SelectTabBindIDList = nil
  self:UnInitAttrContext()
  self:UnInitStateContext()
end

function c_UMG_CharacterEquipmentFilter:OnLoadData(EquipmentFilterData)
  self.EquipmentFilterData = EquipmentFilterData
  self.ViewModel:OpenWidget("UMG_CharacterEquipmentFilter")
end

function c_UMG_CharacterEquipmentFilter:OnShow()
  self.CurSelectTabType = 1
  self:OnShowByAttr()
  self:OnShowByState()
  self:SetAllContext()
end

function c_UMG_CharacterEquipmentFilter:OnHidden()
  self.CurSelectTabType = nil
  for _, value in pairs(self.SelectTabBindIDList) do
    if value then
      _SP.DelegateEntry:UnRegisterCppDelegate(value.OnClicked)
    end
  end
  self.SelectTabBindIDList = {}
  self:OnHiddenByAttr()
  self:OnHiddenByState()
end

function c_UMG_CharacterEquipmentFilter:SetAllContext()
  self:UpdateSelectTabContext()
  self:SetTabSelectList()
  self:SetSuitList()
  self:SetRareList()
  self:SetPriAttrList()
  self:SetSecAttrList()
  self:SetStateList()
end

function c_UMG_CharacterEquipmentFilter:UpdateAllContext()
  self:UpdateSelectTabContext()
  self:UpdateRareList()
  self:UpdateStateList()
  self:SetSuitList()
  self:SetPriAttrList()
  self:SetSecAttrList()
end

function c_UMG_CharacterEquipmentFilter:UpdateSelectTabContext(IsPlayAnimation)
  if 1 == self.CurSelectTabType then
    self:SetWidgetLuaBindingValue("SPScrollBox_Attr_Visibility", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("UniFallView_State_Visibility", UE.ESlateVisibility.Collapsed)
    if IsPlayAnimation then
      self:PlayAnimation("Switch_In")
    end
  else
    self:SetWidgetLuaBindingValue("UniFallView_State_Visibility", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("SPScrollBox_Attr_Visibility", UE.ESlateVisibility.Collapsed)
    if IsPlayAnimation then
      self:PlayAnimation("Switch_In")
      self.WidgetBP.UniFallView_State:PlayAnimationByOrder(0.03)
    end
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, self.CurSelectTabType, true)
end

function c_UMG_CharacterEquipmentFilter:SetTabSelectList()
  local Num = _SP.SPUtil.CountTableNum(self.TabList)
  self.WidgetBP.Tab_Switch.List_Tab:SetItemsNum(Num)
  for i = 1, Num do
    local widget = self.WidgetBP.Tab_Switch.List_Tab:GetItemByIndex(i - 1)
    if widget then
      self:RefreshTabList(i, widget)
    else
      _SP.Logger.LogError("c_UMG_CharacterEquipmentFilter:InitFillList widget is nil.")
    end
  end
end

function c_UMG_CharacterEquipmentFilter:UpdateTabSelected()
  local Num = _SP.SPUtil.CountTableNum(self.TabList)
  for i = 1, Num do
    local Widget = self.WidgetBP.Tab_Switch.List_Tab:GetItemByIndex(i - 1)
    if Widget then
      if self.CurSelectTabType == i then
        Widget:WBPSetSelect(true)
      else
        Widget:WBPSetSelect(false)
      end
    end
  end
end

function c_UMG_CharacterEquipmentFilter:RefreshTabList(LuaIndex, Widget)
  local name = self.TabList[LuaIndex].TitleName
  Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(name))
  if self.CurSelectTabType == LuaIndex then
    Widget:WBPSetSelect(true)
  else
    Widget:WBPSetSelect(false)
  end
  if self.SelectTabBindIDList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SelectTabBindIDList[LuaIndex].OnClicked)
  end
  self.SelectTabBindIDList[LuaIndex] = {}
  self.SelectTabBindIDList[LuaIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickSelectTabEvent, LuaIndex, Widget)
end

function c_UMG_CharacterEquipmentFilter:OnClickSelectTabEvent(DelegateID, LuaIndex, Widget)
  if self.CurSelectTabType == LuaIndex then
    return
  end
  self.CurSelectTabType = LuaIndex
  self:UpdateTabSelected()
  self:UpdateSelectTabContext(true)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_Btn_ClearFilters_ButtonClickedEvent()
  if not self.IsFilterDirty then
    return
  end
  self.IsFilterDirty = false
  self.EquipmentFilterData = self.EquipmentFilterModule:CreateEquipmentFilterData()
  self.EquipmentFilterSys:BroadcastEquipDataChange(self.EquipmentFilterData)
  self:UpdateAllContext()
end

function c_UMG_CharacterEquipmentFilter:BindEvent_Btn_Close_OnClicked()
  if self.EquipmentFilterSys then
    self.EquipmentFilterSys:TryExitSystem()
  end
end

function c_UMG_CharacterEquipmentFilter:InitAttrTabContext()
  self:SetWidgetLuaBindingLocalizedText("Btn_ClearFilters_Text_Info_Text", 1011910016)
  self:SetWidgetLuaBindingLocalizedText("Title_Set_Text_Title_Text", 1011910012)
  self:SetWidgetLuaBindingLocalizedText("FilterBtn_Set_Text_Add_Text", 1011910026)
  self.InitSuitListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Set.BP_OnEntryInitialized, self, self.RefreshSuitList)
  self.ReleasedSuitListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Set.BP_OnEntryReleased, self, self.ReleasedSuitList)
  self:SetWidgetLuaBindingLocalizedText("Title_Rarity_Text_Title_Text", 1011910013)
  self.InitRareListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Rarity.BP_OnEntryInitialized, self, self.RefreshRareList)
  self.ReleasedRareListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Rarity.BP_OnEntryReleased, self, self.ReleasedRareList)
  self:SetWidgetLuaBindingLocalizedText("Title_PriAttr_Text_Title_Text", 1011910014)
  self:SetWidgetLuaBindingLocalizedText("FilterBtn_PriAttr_Text_Add_Text", 1011910026)
  self.InitPriAttrListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_PriAttr.BP_OnEntryInitialized, self, self.RefreshPriAttrList)
  self.ReleasedPriAttrListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_PriAttr.BP_OnEntryReleased, self, self.ReleasedPriAttrList)
  self:SetWidgetLuaBindingLocalizedText("Title_SecAttr_Text_Title_Text", 1011910015)
  self:SetWidgetLuaBindingLocalizedText("FilterBtn_SecAttr_Text_Add_Text", 1011910026)
  self.InitSecAttrListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_SecAttr.BP_OnEntryInitialized, self, self.RefreshSecAttrList)
  self.ReleasedSecAttrListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_SecAttr.BP_OnEntryReleased, self, self.ReleasedSecAttrList)
  self.SuitReduceClickList = {}
  self.RareClickList = {}
  self.PriAttrReduceClickList = {}
  self.SecAttrReduceClickList = {}
end

function c_UMG_CharacterEquipmentFilter:UnInitAttrContext()
  if self.InitSuitListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.InitSuitListEntryID)
    self.InitSuitListEntryID = nil
  end
  if self.ReleasedSuitListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ReleasedSuitListEntryID)
    self.ReleasedSuitListEntryID = nil
  end
  if self.InitRareListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.InitRareListEntryID)
    self.InitRareListEntryID = nil
  end
  if self.ReleasedRareListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ReleasedRareListEntryID)
    self.ReleasedRareListEntryID = nil
  end
  if self.InitPriAttrListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.InitPriAttrListEntryID)
    self.InitPriAttrListEntryID = nil
  end
  if self.ReleasedPriAttrListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ReleasedPriAttrListEntryID)
    self.ReleasedPriAttrListEntryID = nil
  end
  if self.InitSecAttrListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.InitSecAttrListEntryID)
    self.InitSecAttrListEntryID = nil
  end
  if self.ReleasedSecAttrListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ReleasedSecAttrListEntryID)
    self.ReleasedSecAttrListEntryID = nil
  end
  self.SuitReduceClickList = nil
  self.RareClickList = nil
  self.PriAttrReduceClickList = nil
  self.SecAttrReduceClickList = nil
end

function c_UMG_CharacterEquipmentFilter:OnShowByAttr()
end

function c_UMG_CharacterEquipmentFilter:OnHiddenByAttr()
  for _, v in pairs(self.SuitReduceClickList) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnPressed)
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnReleased)
    end
  end
  self.SuitReduceClickList = {}
  for _, v in pairs(self.RareClickList) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnPressed)
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnReleased)
    end
  end
  self.RareClickList = {}
  for _, v in pairs(self.PriAttrReduceClickList) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnPressed)
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnReleased)
    end
  end
  self.PriAttrReduceClickList = {}
  for _, v in pairs(self.SecAttrReduceClickList) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnPressed)
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnReleased)
    end
  end
  self.SecAttrReduceClickList = {}
end

function c_UMG_CharacterEquipmentFilter:SetSuitList()
  if not self.EquipmentFilterData.suit_id_list then
    self.WidgetBP.UniFallView_Set:BP_SetListItems(0)
    return
  end
  local Num = _SP.SPUtil.CountTableNum(self.EquipmentFilterData.suit_id_list)
  self.WidgetBP.UniFallView_Set:BP_SetListItems(Num)
end

function c_UMG_CharacterEquipmentFilter:RefreshSuitList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local SuitID = tonumber(self.EquipmentFilterData.suit_id_list[LuaIndex])
  local EquipmentSuitTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EquipmentSuitTable, SuitID)
  if not EquipmentSuitTable then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipmentFilter_Popup_SetSelection:RefreshSuitList C_EquipmentFilterRuleTable not has SuitID = " .. SuitID)
    return
  end
  local name = EquipmentSuitTable.Name and _SP.MultiLanguageManager:GetLanguageTransData(EquipmentSuitTable.Name) or "\230\156\170\233\133\141\231\189\174"
  Widget.Text_Filter:SetText(name)
  local IconPath = EquipmentSuitTable.Icon or ""
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadSuitIcon, Index)
  if self.SuitReduceClickList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SuitReduceClickList[LuaIndex].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SuitReduceClickList[LuaIndex].OnPressed)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SuitReduceClickList[LuaIndex].OnReleased)
  end
  self.SuitReduceClickList[LuaIndex] = {}
  self.SuitReduceClickList[LuaIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Reduce.Btn_ClickArea.OnClicked, self, self.OnSuitReduceClickEvent, LuaIndex)
  self.SuitReduceClickList[LuaIndex].OnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Reduce.Btn_ClickArea.OnPressed, self, self.OnSuitReducePressedEvent, Widget)
  self.SuitReduceClickList[LuaIndex].OnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Reduce.Btn_ClickArea.OnReleased, self, self.OnSuitReduceReleasedEvent, Widget)
end

function c_UMG_CharacterEquipmentFilter:OnLoadSuitIcon(Object, Index)
  if Object then
    local Widget = self.WidgetBP.UniFallView_Set:GetEntryWidgetFromItem(Index)
    if Widget then
      Widget.Icon_Prop:SetBrushFromTexture(Object)
    end
  end
end

function c_UMG_CharacterEquipmentFilter:ReleasedSuitList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.SuitReduceClickList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SuitReduceClickList[LuaIndex].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SuitReduceClickList[LuaIndex].OnPressed)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SuitReduceClickList[LuaIndex].OnReleased)
    self.SuitReduceClickList[LuaIndex] = nil
  end
end

function c_UMG_CharacterEquipmentFilter:OnSuitReduceClickEvent(DelegateID, LuaIndex)
  table.remove(self.EquipmentFilterData.suit_id_list, LuaIndex)
  local Num = _SP.SPUtil.CountTableNum(self.EquipmentFilterData.suit_id_list)
  self.WidgetBP.UniFallView_Set:BP_ResetItems(Num)
  self:BroadcastEquipDataChange()
end

function c_UMG_CharacterEquipmentFilter:OnSuitReducePressedEvent(DelegateID, Widget)
  Widget.Btn_Reduce:PlayAnimation(Widget.Pressed)
end

function c_UMG_CharacterEquipmentFilter:OnSuitReduceReleasedEvent(DelegateID, Widget)
  Widget.Btn_Reduce:PlayAnimationReverse(Widget.Pressed)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_FilterBtn_Set_Btn_Click_OnClicked()
  self.EquipmentFilterSys:OpenSuitSelectWidget(self.EquipmentFilterData.suit_id_list)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_FilterBtn_Set_Btn_Click_OnPressed()
  self.WidgetBP.FilterBtn_Set:PlayAnimation(self.WidgetBP.FilterBtn_Set.Pressed)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_FilterBtn_Set_Btn_Click_OnReleased()
  self.WidgetBP.FilterBtn_Set:PlayAnimationReverse(self.WidgetBP.FilterBtn_Set.Pressed)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_FilterBtn_Set_Btn_Click_OnHovered()
  self.WidgetBP.FilterBtn_Set:PlayAnimation(self.WidgetBP.FilterBtn_Set.Hover)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_FilterBtn_Set_Btn_Click_OnUnhovered()
  self.WidgetBP.FilterBtn_Set:PlayAnimationReverse(self.WidgetBP.FilterBtn_Set.Hover)
end

function c_UMG_CharacterEquipmentFilter:GetSelectedIndex(RareID)
  if not self.EquipmentFilterData.rare_list then
    return 0
  end
  local SelectedIndex = 0
  for index, value in pairs(self.EquipmentFilterData.rare_list) do
    if RareID == value then
      SelectedIndex = index
      break
    end
  end
  return SelectedIndex
end

function c_UMG_CharacterEquipmentFilter:SetRareList()
  local Num = _SP.SPUtil.CountTableNum(self.RareList)
  self.WidgetBP.UniFallView_Rarity:BP_SetListItems(Num)
end

function c_UMG_CharacterEquipmentFilter:UpdateRareList()
  local Num = _SP.SPUtil.CountTableNum(self.RareList)
  for i = 1, Num do
    local Widget = self.WidgetBP.UniFallView_Rarity:GetEntryWidgetFromItem(i - 1)
    if Widget then
      local RareInfo = self.RareList[i]
      local RareID = tonumber(RareInfo.SubFilterValue)
      local SelectedIndex = self:GetSelectedIndex(RareID)
      if SelectedIndex > 0 then
        Widget.Selected:SetRenderOpacity(1)
      else
        Widget.Selected:SetRenderOpacity(0)
      end
    end
  end
end

function c_UMG_CharacterEquipmentFilter:RefreshRareList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local RareInfo = self.RareList[LuaIndex]
  local name = RareInfo.SubFilterName or "\230\156\170\233\133\141\231\189\174"
  Widget.Text_NotSel:SetText(_SP.MultiLanguageManager:GetLanguageTransData(name))
  Widget.Text_Selected:SetText(_SP.MultiLanguageManager:GetLanguageTransData(name))
  local RareID = tonumber(RareInfo.SubFilterValue)
  local SelectedIndex = self:GetSelectedIndex(RareID)
  if SelectedIndex > 0 then
    Widget.Selected:SetRenderOpacity(1)
  else
    Widget.Selected:SetRenderOpacity(0)
  end
  if self.RareClickList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RareClickList[LuaIndex].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RareClickList[LuaIndex].OnPressed)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RareClickList[LuaIndex].OnReleased)
  end
  self.RareClickList[LuaIndex] = {}
  self.RareClickList[LuaIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnRareClickEvent, LuaIndex, Widget)
  self.RareClickList[LuaIndex].OnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnPressed, self, self.OnRarePressedEvent, Widget)
  self.RareClickList[LuaIndex].OnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnReleased, self, self.OnRareReleasedEvent, Widget)
end

function c_UMG_CharacterEquipmentFilter:ReleasedRareList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.RareClickList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RareClickList[LuaIndex].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RareClickList[LuaIndex].OnPressed)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RareClickList[LuaIndex].OnReleased)
    self.RareClickList[LuaIndex] = nil
  end
end

function c_UMG_CharacterEquipmentFilter:OnRareClickEvent(DelegateID, LuaIndex, Widget)
  self.EquipmentFilterData.rare_list = self.EquipmentFilterData.rare_list or {}
  local RareID = tonumber(self.RareList[LuaIndex].SubFilterValue)
  local SelectedIndex = self:GetSelectedIndex(RareID)
  if SelectedIndex > 0 then
    table.remove(self.EquipmentFilterData.rare_list, SelectedIndex)
    Widget:PlayAnimationReverse(Widget.Select)
  else
    table.insert(self.EquipmentFilterData.rare_list, RareID)
    Widget:PlayAnimation(Widget.Select)
  end
  self:BroadcastEquipDataChange()
end

function c_UMG_CharacterEquipmentFilter:OnRarePressedEvent(DelegateID, Widget)
  Widget:PlayAnimation(Widget.Pressed)
end

function c_UMG_CharacterEquipmentFilter:OnRareReleasedEvent(DelegateID, Widget)
  Widget:PlayAnimationReverse(Widget.Pressed)
end

function c_UMG_CharacterEquipmentFilter:SetPriAttrList()
  if not self.EquipmentFilterData.main_attribute_list then
    self.WidgetBP.UniFallView_PriAttr:BP_SetListItems(0)
    return
  end
  local Num = _SP.SPUtil.CountTableNum(self.EquipmentFilterData.main_attribute_list)
  self.WidgetBP.UniFallView_PriAttr:BP_SetListItems(Num)
end

function c_UMG_CharacterEquipmentFilter:RefreshPriAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local AttrName = self.EquipmentFilterData.main_attribute_list[LuaIndex]
  local AttrEnum = self.OutsideAttributeModule:GetAttributeEnum(AttrName)
  local name = self.OutsideAttributeModule:GetAttributeShowName(AttrEnum)
  Widget.Text_Filter:SetText(name)
  local IconPath = self.OutsideAttributeModule:GetAttributeIconPath(AttrEnum)
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadPriAttrIcon, Index)
  if self.PriAttrReduceClickList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.PriAttrReduceClickList[LuaIndex].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.PriAttrReduceClickList[LuaIndex].OnPressed)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.PriAttrReduceClickList[LuaIndex].OnReleased)
  end
  self.PriAttrReduceClickList[LuaIndex] = {}
  self.PriAttrReduceClickList[LuaIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Reduce.Btn_ClickArea.OnClicked, self, self.OnPriAttrReduceClickEvent, LuaIndex)
  self.PriAttrReduceClickList[LuaIndex].OnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Reduce.Btn_ClickArea.OnPressed, self, self.OnPriAttrReducePressedEvent, Widget)
  self.PriAttrReduceClickList[LuaIndex].OnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Reduce.Btn_ClickArea.OnReleased, self, self.OnPriAttrReduceReleasedEvent, Widget)
end

function c_UMG_CharacterEquipmentFilter:OnLoadPriAttrIcon(Object, Index)
  if Object then
    local Widget = self.WidgetBP.UniFallView_PriAttr:GetEntryWidgetFromItem(Index)
    if Widget then
      Widget.Icon_Attr:SetBrushFromTexture(Object)
    end
  end
end

function c_UMG_CharacterEquipmentFilter:ReleasedPriAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.PriAttrReduceClickList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.PriAttrReduceClickList[LuaIndex].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.PriAttrReduceClickList[LuaIndex].OnPressed)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.PriAttrReduceClickList[LuaIndex].OnReleased)
    self.PriAttrReduceClickList[LuaIndex] = nil
  end
end

function c_UMG_CharacterEquipmentFilter:OnPriAttrReduceClickEvent(DelegateID, LuaIndex)
  table.remove(self.EquipmentFilterData.main_attribute_list, LuaIndex)
  local Num = _SP.SPUtil.CountTableNum(self.EquipmentFilterData.main_attribute_list)
  self.WidgetBP.UniFallView_PriAttr:BP_ResetItems(Num)
  self:BroadcastEquipDataChange()
end

function c_UMG_CharacterEquipmentFilter:OnPriAttrReducePressedEvent(DelegateID, Widget)
  Widget.Btn_Reduce:PlayAnimation(Widget.Pressed)
end

function c_UMG_CharacterEquipmentFilter:OnPriAttrReduceReleasedEvent(DelegateID, Widget)
  Widget.Btn_Reduce:PlayAnimationReverse(Widget.Pressed)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_FilterBtn_PriAttr_Btn_Click_OnClicked()
  self.EquipmentFilterSys:OpenMainAttrSelectWidget(self.EquipmentFilterData.main_attribute_list)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_FilterBtn_PriAttr_Btn_Click_OnPressed()
  self.WidgetBP.FilterBtn_PriAttr:PlayAnimation(self.WidgetBP.FilterBtn_PriAttr.Pressed)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_FilterBtn_PriAttr_Btn_Click_OnReleased()
  self.WidgetBP.FilterBtn_PriAttr:PlayAnimationReverse(self.WidgetBP.FilterBtn_PriAttr.Pressed)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_FilterBtn_PriAttr_Btn_Click_OnHovered()
  self.WidgetBP.FilterBtn_PriAttr:PlayAnimation(self.WidgetBP.FilterBtn_PriAttr.Hover)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_FilterBtn_PriAttr_Btn_Click_OnUnhovered()
  self.WidgetBP.FilterBtn_PriAttr:PlayAnimationReverse(self.WidgetBP.FilterBtn_PriAttr.Hover)
end

function c_UMG_CharacterEquipmentFilter:SetSecAttrList()
  if self.EquipmentFilterData.sub_attribute_exclude then
    self:SetWidgetLuaBindingLocalizedText("Text_Hint_Text", 1011910009, nil, self.EquipmentFilterData.sub_attribute_include_count)
  else
    self:SetWidgetLuaBindingLocalizedText("Text_Hint_Text", 1011910008, nil, self.EquipmentFilterData.sub_attribute_include_count)
  end
  if not self.EquipmentFilterData.sub_attribute_list then
    self.WidgetBP.UniFallView_SecAttr:BP_SetListItems(0)
    return
  end
  local Num = _SP.SPUtil.CountTableNum(self.EquipmentFilterData.sub_attribute_list)
  self.WidgetBP.UniFallView_SecAttr:BP_SetListItems(Num)
end

function c_UMG_CharacterEquipmentFilter:RefreshSecAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local AttrName = self.EquipmentFilterData.sub_attribute_list[LuaIndex]
  local AttrEnum = self.OutsideAttributeModule:GetAttributeEnum(AttrName)
  local name = self.OutsideAttributeModule:GetAttributeShowName(AttrEnum)
  Widget.Text_Filter:SetText(name)
  local IconPath = self.OutsideAttributeModule:GetAttributeIconPath(AttrEnum)
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadSecAttrIcon, Index)
  if self.SecAttrReduceClickList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SecAttrReduceClickList[LuaIndex].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SecAttrReduceClickList[LuaIndex].OnPressed)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SecAttrReduceClickList[LuaIndex].OnReleased)
  end
  self.SecAttrReduceClickList[LuaIndex] = {}
  self.SecAttrReduceClickList[LuaIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Reduce.Btn_ClickArea.OnClicked, self, self.OnSecAttrReduceClickEvent, LuaIndex)
  self.SecAttrReduceClickList[LuaIndex].OnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Reduce.Btn_ClickArea.OnPressed, self, self.OnSecAttrReducePressedEvent, Widget)
  self.SecAttrReduceClickList[LuaIndex].OnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Reduce.Btn_ClickArea.OnReleased, self, self.OnSecAttrReduceReleasedEvent, Widget)
end

function c_UMG_CharacterEquipmentFilter:OnLoadSecAttrIcon(Object, Index)
  if Object then
    local Widget = self.WidgetBP.UniFallView_SecAttr:GetEntryWidgetFromItem(Index)
    if Widget then
      Widget.Icon_Attr:SetBrushFromTexture(Object)
    end
  end
end

function c_UMG_CharacterEquipmentFilter:ReleasedSecAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.SecAttrReduceClickList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SecAttrReduceClickList[LuaIndex].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SecAttrReduceClickList[LuaIndex].OnPressed)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SecAttrReduceClickList[LuaIndex].OnReleased)
    self.SecAttrReduceClickList[LuaIndex] = nil
  end
end

function c_UMG_CharacterEquipmentFilter:OnSecAttrReduceClickEvent(DelegateID, LuaIndex)
  table.remove(self.EquipmentFilterData.sub_attribute_list, LuaIndex)
  local Num = _SP.SPUtil.CountTableNum(self.EquipmentFilterData.sub_attribute_list)
  self.WidgetBP.UniFallView_SecAttr:BP_ResetItems(Num)
  self:BroadcastEquipDataChange()
end

function c_UMG_CharacterEquipmentFilter:OnSecAttrReducePressedEvent(DelegateID, Widget)
  Widget.Btn_Reduce:PlayAnimation(Widget.Pressed)
end

function c_UMG_CharacterEquipmentFilter:OnSecAttrReduceReleasedEvent(DelegateID, Widget)
  Widget.Btn_Reduce:PlayAnimationReverse(Widget.Pressed)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_FilterBtn_SecAttr_Btn_Click_OnClicked()
  self.EquipmentFilterSys:OpenSubAttrSelectWidget(self.EquipmentFilterData.sub_attribute_list, self.EquipmentFilterData.sub_attribute_include_count, self.EquipmentFilterData.sub_attribute_exclude)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_FilterBtn_SecAttr_Btn_Click_OnPressed()
  self.WidgetBP.FilterBtn_SecAttr:PlayAnimation(self.WidgetBP.FilterBtn_SecAttr.Pressed)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_FilterBtn_SecAttr_Btn_Click_OnReleased()
  self.WidgetBP.FilterBtn_SecAttr:PlayAnimationReverse(self.WidgetBP.FilterBtn_SecAttr.Pressed)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_FilterBtn_SecAttr_Btn_Click_OnHovered()
  self.WidgetBP.FilterBtn_SecAttr:PlayAnimation(self.WidgetBP.FilterBtn_SecAttr.Hover)
end

function c_UMG_CharacterEquipmentFilter:BindEvent_FilterBtn_SecAttr_Btn_Click_OnUnhovered()
  self.WidgetBP.FilterBtn_SecAttr:PlayAnimationReverse(self.WidgetBP.FilterBtn_SecAttr.Hover)
end

function c_UMG_CharacterEquipmentFilter:InitStateTabContext()
  self.SelectStateCheckBoxBindIDList = {}
  self.InitStateListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_State.BP_OnEntryInitialized, self, self.RefreshStateList)
  self.ReleasedStateListEntryID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_State.BP_OnEntryReleased, self, self.ReleasedStateList)
end

function c_UMG_CharacterEquipmentFilter:UnInitStateContext()
  if self.InitStateListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.InitStateListEntryID)
    self.InitStateListEntryID = nil
  end
  if self.ReleasedStateListEntryID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ReleasedStateListEntryID)
    self.ReleasedStateListEntryID = nil
  end
  self.SelectStateCheckBoxBindIDList = nil
end

function c_UMG_CharacterEquipmentFilter:OnShowByState()
end

function c_UMG_CharacterEquipmentFilter:OnHiddenByState()
  for _, v in pairs(self.SelectStateCheckBoxBindIDList) do
    if v then
      for _, value in pairs(v) do
        _SP.DelegateEntry:UnRegisterCppDelegate(value.OnClicked)
      end
    end
  end
  self.SelectStateCheckBoxBindIDList = {}
end

function c_UMG_CharacterEquipmentFilter:SetStateList()
  local Num = _SP.SPUtil.CountTableNum(self.StateList)
  if Num ~= self.WidgetBP.UniFallView_State:GetEntryListNum() then
    self.WidgetBP.UniFallView_State:BP_SetListItems(Num)
  else
    self.WidgetBP.UniFallView_State:BP_SetListItems(Num)
  end
end

function c_UMG_CharacterEquipmentFilter:UpdateStateList()
  local Num = _SP.SPUtil.CountTableNum(self.StateList)
  for i = 1, Num do
    local Widget = self.WidgetBP.UniFallView_State:GetEntryWidgetFromItem(i - 1)
    if Widget then
      local StateAttrName = self.StateList[i][1][1]
      local CurState = self.EquipmentFilterData[StateAttrName]
      if true == CurState then
        Widget.State_1.UMG_Common_CheckBox_Single:WBPSetActive(true)
        Widget.State_2.UMG_Common_CheckBox_Single:WBPSetActive(false)
      elseif false == CurState then
        Widget.State_1.UMG_Common_CheckBox_Single:WBPSetActive(false)
        Widget.State_2.UMG_Common_CheckBox_Single:WBPSetActive(true)
      else
        Widget.State_1.UMG_Common_CheckBox_Single:WBPSetActive(false)
        Widget.State_2.UMG_Common_CheckBox_Single:WBPSetActive(false)
      end
    end
  end
end

function c_UMG_CharacterEquipmentFilter:RefreshStateList(DelegateID, Index, Widget)
  Widget.State_1:WBPSetState(1)
  Widget.State_2:WBPSetState(1)
  local LuaIndex = Index + 1
  local TitleID = self.StateList[LuaIndex][1][2]
  Widget.Title.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TitleID))
  local NameID = self.StateList[LuaIndex][2][1].SubFilterName
  Widget.State_1.Text_Filter:SetText(_SP.MultiLanguageManager:GetLanguageTransData(NameID))
  NameID = self.StateList[LuaIndex][2][2].SubFilterName
  Widget.State_2.Text_Filter:SetText(_SP.MultiLanguageManager:GetLanguageTransData(NameID))
  local StateAttrName = self.StateList[LuaIndex][1][1]
  local CurState = self.EquipmentFilterData[StateAttrName]
  if true == CurState then
    Widget.State_1.UMG_Common_CheckBox_Single:WBPSetActive(true)
    Widget.State_2.UMG_Common_CheckBox_Single:WBPSetActive(false)
  elseif false == CurState then
    Widget.State_1.UMG_Common_CheckBox_Single:WBPSetActive(false)
    Widget.State_2.UMG_Common_CheckBox_Single:WBPSetActive(true)
  else
    Widget.State_1.UMG_Common_CheckBox_Single:WBPSetActive(false)
    Widget.State_2.UMG_Common_CheckBox_Single:WBPSetActive(false)
  end
  if self.SelectStateCheckBoxBindIDList[LuaIndex] then
    for _, v in pairs(self.SelectStateCheckBoxBindIDList[LuaIndex]) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
    end
  end
  self.SelectStateCheckBoxBindIDList[LuaIndex] = {}
  self.SelectStateCheckBoxBindIDList[LuaIndex][1] = {}
  self.SelectStateCheckBoxBindIDList[LuaIndex][1].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.State_1.Btn_Click.OnClicked, self, self.OnClickSelectStateEvent, LuaIndex, Widget, 1)
  self.SelectStateCheckBoxBindIDList[LuaIndex][2] = {}
  self.SelectStateCheckBoxBindIDList[LuaIndex][2].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.State_2.Btn_Click.OnClicked, self, self.OnClickSelectStateEvent, LuaIndex, Widget, 2)
end

function c_UMG_CharacterEquipmentFilter:ReleasedStateList(DelegateID, LuaIndex, Widget)
  if self.SelectStateCheckBoxBindIDList[LuaIndex] then
    for _, v in pairs(self.SelectStateCheckBoxBindIDList[LuaIndex]) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
    end
    self.SelectStateCheckBoxBindIDList[LuaIndex] = nil
  end
end

function c_UMG_CharacterEquipmentFilter:OnClickSelectStateEvent(DelegateID, LuaIndex, Widget, StateIndex)
  local StateAttrName = self.StateList[LuaIndex][1][1]
  local CurState = self.EquipmentFilterData[StateAttrName]
  if 1 == StateIndex then
    if true == CurState then
      self.EquipmentFilterData[StateAttrName] = nil
      Widget.State_1.UMG_Common_CheckBox_Single:WBPSetActive(false)
      Widget.State_2.UMG_Common_CheckBox_Single:WBPSetActive(false)
    else
      self.EquipmentFilterData[StateAttrName] = true
      Widget.State_1.UMG_Common_CheckBox_Single:WBPSetActive(true)
      Widget.State_2.UMG_Common_CheckBox_Single:WBPSetActive(false)
    end
  elseif false == CurState then
    self.EquipmentFilterData[StateAttrName] = nil
    Widget.State_1.UMG_Common_CheckBox_Single:WBPSetActive(false)
    Widget.State_2.UMG_Common_CheckBox_Single:WBPSetActive(false)
  else
    self.EquipmentFilterData[StateAttrName] = false
    Widget.State_2.UMG_Common_CheckBox_Single:WBPSetActive(true)
    Widget.State_1.UMG_Common_CheckBox_Single:WBPSetActive(false)
  end
  self:BroadcastEquipDataChange()
end

function c_UMG_CharacterEquipmentFilter:UpdateSuitContext(SelectedSuitIDList)
  self.EquipmentFilterData.suit_id_list = SelectedSuitIDList
  self:SetSuitList()
  self:BroadcastEquipDataChange()
end

function c_UMG_CharacterEquipmentFilter:UpdateMainAttrContext(AttrNameList, MainAttrPartMap)
  self.EquipmentFilterData.main_attribute_list = AttrNameList
  self:SetPriAttrList()
  self:BroadcastEquipDataChange()
end

function c_UMG_CharacterEquipmentFilter:UpdateSubAttrContext(SecAttrList, IncludeNum, Exclude)
  self.EquipmentFilterData.sub_attribute_exclude = Exclude
  self.EquipmentFilterData.sub_attribute_include_count = IncludeNum
  self.EquipmentFilterData.sub_attribute_list = SecAttrList
  self:SetSecAttrList()
  self:BroadcastEquipDataChange()
end

function c_UMG_CharacterEquipmentFilter:BroadcastEquipDataChange()
  self.IsFilterDirty = true
  self.EquipmentFilterSys:BroadcastEquipDataChange(self.EquipmentFilterData)
end

return c_UMG_CharacterEquipmentFilter
