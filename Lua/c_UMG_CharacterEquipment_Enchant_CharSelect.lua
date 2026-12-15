local c_UMG_CharacterEquipment_Enchant_CharSelect = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipment_Enchant_CharSelect:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Filter_WBP_Common_Filter_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Filter_WBP_Common_Sort_Txt_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Filter_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Filter_Menu_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharEquip_IntroTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CharList = self.WidgetBP.UniFallView_Item
  self.ItemInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.CharList.BP_OnEntryInitialized, self, self.OnItemInitialized)
  self.ItemReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.CharList.BP_OnEntryReleased, self, self.OnItemReleased)
  self.PlayerDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.CEDataSystem = self:GetSubModuleSystem("CEData")
  if self.PlayerDataModule ~= nil then
    self.TeamData = self.PlayerDataModule:GetSubModuleSystem("TeamData")
  end
  self.CharacterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  self.ItemClickBind = {}
  self.btnSortBinds = {}
  self.btnSortCheckboxBinds = {}
  self.CurSortType = _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level
  self.SortOrder = _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Ascending
  self.EntryType = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character
  self.bShowSort = false
  self:SetWidgetLuaBindingLocalizedText("CharEquip_IntroTitle_Text_Introduction_Text", 1320000005)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Filter, 3, false)
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemInitHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemReleasedHandle)
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _k, v in pairs(self.ItemClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.ItemClickBind = {}
  for _k, v in pairs(self.btnSortBinds) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.btnSortBinds = {}
  for _k, v in pairs(self.btnSortCheckboxBinds) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.btnSortCheckboxBinds = {}
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:OnShow()
  self.SelectCharacter = self.CEDataSystem:GetSelectCharacterID()
  self:InitSortList()
  self:UpdateCharacterList()
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:OnHidden()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewSortHandle)
  self.UniFallViewSortHandle = nil
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:OnItemInitialized(DelegateID, Index, Widget)
  local NewIndex = Index + 1
  local CharDate = self.CharacterData[NewIndex]
  if nil == CharDate then
    _SP.Logger.Log("c_UMG_CharacterEquipment_Enchant_CharSelect:OnItemInitialized CharDate is nil")
    return
  end
  local ItemID = self.CharacterTable[CharDate.character_id].ItemID
  local LevelText = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(CharDate.level)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, ItemID, LevelText, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
  local HeadIconPath = CharDate.GetCardIcon and CharDate:GetCardIcon() or nil
  if self.IconLoader and HeadIconPath and Widget.ItemContent and Widget.ItemContent.Img_Item then
    self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadCharacterHeadIcon, Widget)
  end
  local CharacterInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, CharDate.character_id)
  local ElementInfo = CharacterInfo and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, CharacterInfo.Element_Type)
  local CharacterTypeWidget = Widget.Slot_CornerGroup and Widget.Slot_CornerGroup:GetActiveChildWidget()
  if self.IconLoader and ElementInfo and ElementInfo.ElementIconColor and CharacterTypeWidget and CharacterTypeWidget.Img_Attribute then
    self.IconLoader:LoadIcon(ElementInfo.ElementIconColor, self, self.OnLoadElementIcon, Widget)
  end
  if self.ItemClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickBind[Index])
  end
  self.ItemClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnItemClick, CharDate.inst_id)
  Widget.Slot_Marked:SetActiveByTag("Selected")
  local Vis_Mark = self.SelectCharacter == CharDate.inst_id and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed
  Widget.Slot_Marked:SetVisibility(Vis_Mark)
  Widget.Frame_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Frame_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:OnItemReleased(DelegateID, Index, Widget)
  if self.ItemClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickBind[Index])
    self.ItemClickBind[Index] = nil
  end
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:OnLoadCharacterHeadIcon(Texture, Widget)
  if not (Texture and Widget and Widget.ItemContent) or not Widget.ItemContent.Img_Item then
    return
  end
  Widget.ItemContent.Img_Item:SetBrushFromTexture(Texture)
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:OnLoadElementIcon(Texture, Widget)
  if not (Texture and Widget) or not Widget.Slot_CornerGroup then
    return
  end
  local CharacterTypeWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
  if CharacterTypeWidget and CharacterTypeWidget.Img_Attribute then
    CharacterTypeWidget.Img_Attribute:SetBrushFromTexture(Texture)
  end
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:OnItemClick(DelegateID, inst_id)
  self.CEDataSystem:SetSelectCharacterID(inst_id)
  self.CEDataSystem.DelegateSelectCharacter:ExecuteIfBind()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.CEDataSystem:OnShowEquipRefineCostList(false, false)
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:InitSortList()
  self.sortIDList = {
    {
      sortType = _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level,
      transID = 1010700061
    },
    {
      sortType = _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Rare,
      transID = 1010700060
    }
  }
  local SortList = self.WidgetBP.UMG_Common_Filter_Menu_Group.List_Option
  self.UniFallViewSortHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(SortList.BP_OnEntryInitialized, self, self.OnEntrySortInitialized)
  SortList:BP_SetListItems(2)
  self.WidgetBinding.UMG_Common_Filter_Menu_Group_Visibility = UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingLocalizedText("Filter_WBP_Common_Sort_Txt_Option_Text", self.sortIDList[1].transID)
  self:RefreshSortState()
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:OnEntrySortInitialized(DelegateID, Index, Widget)
  local Idx = (Index or 0) + 1
  local SortInfo = self.sortIDList and self.sortIDList[Idx]
  if not SortInfo or not SortInfo.sortType then
    return
  end
  local SortType = SortInfo.sortType
  Widget:WBPSetState(0)
  Widget.CheckBox_Single:WBPSetActive(self.CurSortType == SortType)
  Widget.Txt_Option:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SortInfo.transID))
  Widget:SetVisibility(UE.ESlateVisibility.Visible)
  
  local function Rebind(Store, Key, WidgetDelegate, Callback, ...)
    if Store[Key] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Store[Key])
      Store[Key] = nil
    end
    Store[Key] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetDelegate, self, Callback, ...)
  end
  
  Rebind(self.btnSortBinds, Idx, Widget.ButtonClickedEvent, self.OnClickedSortTypeButton, Idx, SortType)
  Rebind(self.btnSortCheckboxBinds, Idx, Widget.CheckBox_Single.ButtonClickedEvent, self.OnClickedSortTypeButton, Idx, SortType)
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:OnClickedSortTypeButton(_, Index, SortID)
  local SortInfo = SortID and Index and self.sortIDList and self.sortIDList[Index]
  if not SortInfo then
    return
  end
  local IsChanged = self.CurSortType ~= SortID
  self.CurSortType = SortID
  local SortList = self.WidgetBP and self.WidgetBP.UMG_Common_Filter_Menu_Group and self.WidgetBP.UMG_Common_Filter_Menu_Group.List_Option
  if SortList then
    for i = 1, SortList:GetListItems() or 0 do
      local EntryWidget = SortList:GetEntryWidgetFromItem(i - 1)
      local EntrySortInfo = self.sortIDList[i]
      if EntryWidget and EntrySortInfo and EntrySortInfo.sortType then
        EntryWidget.CheckBox_Single:WBPSetActive(EntrySortInfo.sortType == SortID)
      end
    end
  end
  self:SetWidgetLuaBindingLocalizedText("Filter_WBP_Common_Sort_Txt_Option_Text", SortInfo.transID)
  self.WidgetBinding.UMG_Common_Filter_Menu_Group_Visibility = UE.ESlateVisibility.Collapsed
  self.bShowSort = false
  if IsChanged and self.PlayerDataModule then
    self.PlayerDataModule:SetCharacterSortData(self.EntryType, SortID, self.SortOrder)
    self:UpdateCharacterList()
  end
  self:SwitchSortNavigation()
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:SwitchSortNavigation()
  if self.bShowSort then
    _SP.UIManager:SwitchFocus(self.WidgetBP.UMG_Common_Filter_Menu_Group)
  else
    _SP.UIManager:SwitchFocus(self.WidgetBP.Filter.WBP_Common_Sort)
  end
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:UpdateCharacterList()
  local TeamID = self.TeamData:GetCurrentTeamID()
  local HasFilter = self.PlayerDataModule:HasCharacterFilterMap(self.EntryType)
  self.CharacterData = self.PlayerDataModule:GetSortedCharacterList(_, self.EntryType, TeamID)
  self.CharacterData = self:CharacterListFilter(self.CharacterData)
  local CharCount = _SP.CountOfTableValue(self.CharacterData)
  self.WidgetBinding.Filter_WBP_Common_Filter_bActive = HasFilter and true or false
  self.CharList:BP_SetListItems(CharCount)
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:CharacterListFilter(characterList)
  if self.PlayerDataModule == nil then
    return characterList
  end
  local entryType = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character
  if not self.PlayerDataModule:HasCharacterFilterMap(entryType) then
    return characterList
  end
  local TeamID = self.TeamData:GetCurrentTeamID()
  local filterFunc = self.PlayerDataModule:MakeCharacterFilter(entryType, TeamID)
  if nil == filterFunc then
    return characterList
  end
  local newCharacterList = {}
  for _, characterData in pairs(characterList or {}) do
    if filterFunc(characterData) then
      newCharacterList[#newCharacterList + 1] = characterData
    end
  end
  return newCharacterList
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:SwitchSortOrder()
  local SortOrderEnum = _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder
  self.SortOrder = self.SortOrder == SortOrderEnum.Ascending and SortOrderEnum.Descending or SortOrderEnum.Ascending
  self.PlayerDataModule:SetCharacterSortData(self.EntryType, self.CurSortType, self.SortOrder)
  self:UpdateCharacterList()
  self:RefreshSortState()
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:RefreshSortState()
  local SortOrderEnum = _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder
  local ReverseCell = self.WidgetBP.Filter.WBP_Common_Reverse_Cell
  local StateIndex = self.SortOrder == SortOrderEnum.Descending and 1 or 0
  ReverseCell:WBPSetState(StateIndex)
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:CharFilter_CallBack()
  self:UpdateCharacterList()
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:BindEvent_Btn_Click_0_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.CEDataSystem:OnShowEquipRefineCostList(false, false)
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:BindEvent_Filter_WBP_Common_Sort_ButtonClickedEvent()
  self.bShowSort = not self.bShowSort
  local Vis_Sort = self.bShowSort and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_Common_Filter_Menu_Group_Visibility = Vis_Sort
  self:SwitchSortNavigation()
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:BindEvent_Filter_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  self:SwitchSortOrder()
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:BindEvent_Filter_WBP_Common_Filter_ButtonClickedEvent()
  local ParamData = {
    EntryType = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character,
    LuaObject = self,
    Function = self.UpdateCharacterList
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterFilterUI", ParamData)
end

function c_UMG_CharacterEquipment_Enchant_CharSelect:OnExitKeyExecute()
  self:BindEvent_Btn_Click_0_OnClicked()
  return true
end

return c_UMG_CharacterEquipment_Enchant_CharSelect
