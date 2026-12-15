local c_UMG_Profile_ChangeDisplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Profile_ChangeDisplay:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Current_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Current_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SidePopup_CharTop_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  local OwnedCharacterListView = self.WidgetBP.SidePopup_ItemList.UniFallView_Item
  self.OwnedCharacterListView = OwnedCharacterListView
  self.UniFallViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.SidePopup_ItemList.UniFallView_Item.BP_OnEntryInitialized, self, self.OnEntryInitialized_UniFallView)
  self.UniFallViewReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(OwnedCharacterListView.BP_OnEntryReleased, self, self.OnEntryReleased_UniFallView)
  self.FilterCharController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Filter_Char)
  if not self.FilterCharController then
    _SP.Logger.LogError("c_UMG_Profile_ChangeDisplay:OnInitialize FilterCharController is nil")
  end
  self.ChangeDisplayUISystem = self:GetSubModuleSystem("ChangeDisplayUI")
  self.ItemInfoList = {}
  for i = 1, 3 do
    local ItemWidget = self.WidgetBP[string.format("ChangeDisplay_Item%02d", i)]
    local ItemLogic = _SP.MakeClass("Module/CommonSubModule/SubModule_Profile/Controller/lt_CSM_P_ChangeDisplayItem"):New()
    if ItemWidget and ItemLogic then
      self.ItemInfoList[i] = {Logic = ItemLogic, Widget = ItemWidget}
      ItemLogic:InitItem(ItemWidget, self)
    end
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CharacterDataList = {}
  self.BtnCharacterBinds = {}
  self.DisplayCharacterCountlimit = 0
  self.CurDisplayCharacterInstIDList = {}
end

function c_UMG_Profile_ChangeDisplay:OnUnInitialize()
  for _, BindID in pairs(self.BtnCharacterBinds or {}) do
    _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
  end
  self.BtnCharacterBinds = {}
  if self.UniFallViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewInitHandle)
    self.UniFallViewInitHandle = nil
  end
  if self.UniFallViewReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewReleasedHandle)
    self.UniFallViewReleasedHandle = nil
  end
  if self.UniFallViewListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewListInitFinishedHandle)
    self.UniFallViewListInitFinishedHandle = nil
  end
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, ItemInfo in pairs(self.ItemInfoList or {}) do
    if ItemInfo and ItemInfo.Logic then
      ItemInfo.Logic:Destroy()
    end
  end
  self.ItemInfoList = {}
end

function c_UMG_Profile_ChangeDisplay:OnShow()
  if not self.ChangeDisplayUISystem then
    return
  end
  self.FirstOpenWidget = true
  self.ChangeDisplayUISystem:ResetCharacterFilter()
  self.DisplayCharacterCountlimit = self.ChangeDisplayUISystem:GetDisplayCharacterCountlimit()
  self.CurDisplayCharacterInstIDList = self.ChangeDisplayUISystem:GetPlayerDisplayInstIDList() or {}
  self:SetupCharacterSort()
  self:TranslateText()
  self:RefreshCharacterList()
  self:RefreshCharacterDisplayTab()
end

function c_UMG_Profile_ChangeDisplay:OnHidden()
  for _, BindID in pairs(self.BtnCharacterBinds or {}) do
    _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
  end
  self.CharacterDataList = {}
  self.BtnCharacterBinds = {}
  self.DisplayCharacterCountlimit = 0
  self.CurDisplayCharacterInstIDList = {}
end

function c_UMG_Profile_ChangeDisplay:SetupCharacterSort()
  local SubModuleConfig = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local CharacterSortIDConfig = SubModuleConfig and SubModuleConfig.CharacterSortID
  local CharacterSortOrderConfig = SubModuleConfig and SubModuleConfig.CharacterSortOrder
  local FilterController = self.FilterCharController
  self.FilterWidget = self.WidgetBP.Filter_Char.WBP_Common_Filter
  if not (FilterController and FilterController.SetShowData and CharacterSortIDConfig) or not CharacterSortOrderConfig then
    _SP.Logger.LogWarn("[ProfileChangeDisplay] c_UMG_Profile_ChangeDisplay:SetupCharacterSort filter controller or FriendUICommon missing")
    return
  end
  self.SelectedSortID = CharacterSortIDConfig.Level or 1
  self.SortOrder = CharacterSortOrderConfig.Desc or 2
  FilterController:SetShowData({
    OptionList = SubModuleConfig.CharacterListSortOptionList,
    SelectedID = self.SelectedSortID,
    SortOrder = self.SortOrder,
    bShowFilter = true,
    bShowReverse = true,
    OnFilterRuleChanged = function(Rule)
      if type(Rule) ~= "table" then
        _SP.Logger.LogWarn("[ProfileChangeDisplay] c_UMG_Profile_ChangeDisplay:SetupCharacterSort invalid filter rule")
        return
      end
      local SelectedSortID = Rule.SelectedID
      local SortOrder = Rule.SortOrder
      if self.SelectedSortID == SelectedSortID and self.SortOrder == SortOrder then
        return
      end
      self.SelectedSortID = SelectedSortID
      self.SortOrder = SortOrder
      self:RefreshCharacterList()
    end,
    OnClickFilter = function()
      self:OnFilterButtonClickedEvent()
    end
  })
end

function c_UMG_Profile_ChangeDisplay:OnFilterButtonClickedEvent()
  local ParamData = {
    EntryType = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character,
    LuaObject = self,
    Function = self.CharFilter_CallBack
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterFilterUI", ParamData)
end

function c_UMG_Profile_ChangeDisplay:CharFilter_CallBack()
  self:RefreshCharacterList()
end

function c_UMG_Profile_ChangeDisplay:RefreshFilterWidget()
  local CharacterDataList, HasCharacterFilter = self.ChangeDisplayUISystem and self.ChangeDisplayUISystem:GetCharFilterCharacterList()
  if not CharacterDataList or not HasCharacterFilter then
    _SP.Logger.Log("[ProfileChangeDisplay]  c_UMG_Profile_ChangeDisplay:RefreshFilterWidget CharacterDataList or HasCharacterFilter is nil\239\188\129 ")
    return
  end
  self.FilterWidget:WBPSetActive(HasCharacterFilter)
  return CharacterDataList
end

function c_UMG_Profile_ChangeDisplay:RefreshCharacterList()
  if not self.ChangeDisplayUISystem or not self.ChangeDisplayUISystem.GetSortedCharacterList then
    _SP.Logger.LogWarn("[ProfileChangeDisplay]  c_UMG_Profile_ChangeDisplay:RefreshCharacterList  ChangeDisplayUISystem missing\239\188\129")
    return
  end
  local OwnedCharacterListView = self.OwnedCharacterListView
  if not OwnedCharacterListView or not OwnedCharacterListView.BP_SetListItems then
    _SP.Logger.LogWarn("[ProfileChangeDisplay] c_UMG_Friend_Management:RefreshCharacterList OwnedCharacterListView missing\239\188\129")
    return
  end
  for _, BindID in pairs(self.BtnCharacterBinds or {}) do
    _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
  end
  self.BtnCharacterBinds = {}
  local CharacterDataList = self:RefreshFilterWidget()
  self.CharacterDataList = self.ChangeDisplayUISystem:GetSortedCharacterList(self.SelectedSortID, self.SortOrder, CharacterDataList) or {}
  if self.FirstOpenWidget then
    self.CharacterDataList = self.ChangeDisplayUISystem:SortOnFirstOpenWidget(self.CharacterDataList)
    self.FirstOpenWidget = false
  end
  local FallViewLen = OwnedCharacterListView:GetEntryListNum()
  if FallViewLen == _SP.SPUtil.CountTableNum(self.CharacterDataList) then
    OwnedCharacterListView:ResetAllItems()
  else
    OwnedCharacterListView:BP_ResetItems(_SP.SPUtil.CountTableNum(self.CharacterDataList))
  end
  OwnedCharacterListView:ScrollToTop()
end

function c_UMG_Profile_ChangeDisplay:OnEntryInitialized_UniFallView(DelegateID, Index, Widget)
  Index = Index + 1
  local CharacterInfo = self.CharacterDataList[Index]
  if not CharacterInfo then
    _SP.Logger.LogWarn(table.concat({
      "[ProfileChangeDisplay]  c_UMG_Profile_ChangeDisplay:OnEntryInitialized_UniFallView Get CharacterData is nil\239\188\129     Index\239\188\154",
      tostring(Index)
    }))
    return
  end
  _SP.UIManager:SetNavigationContextId(Widget, 6)
  if Widget.Slot_CornerGroup then
    Widget.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_CornerGroup:SetActiveByTag(_SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character)
  end
  if Widget.Slot_Marked then
    Widget.Slot_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Slot_Marked:SetActiveByTag("Num")
  end
  for i = 1, _SP.SPUtil.CountTableNum(self.CurDisplayCharacterInstIDList) do
    if self.CurDisplayCharacterInstIDList[i] == CharacterInfo.inst_id then
      _SP.UIManager:SetNavigationContextId(Widget, 7)
      if Widget.Slot_Marked then
        Widget.Slot_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        local FinalWidget = Widget.Slot_Marked:GetActiveChildWidget()
        if FinalWidget and FinalWidget.Txt_Num then
          FinalWidget.Txt_Num:SetText(tostring(i))
        end
      end
    end
  end
  if self.BtnCharacterBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnCharacterBinds[Index])
    self.BtnCharacterBinds[Index] = nil
  end
  if Widget.Btn_ClickArea then
    self.BtnCharacterBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnBtnCharacterClick, Widget, Index)
  end
  self:SetHeadWidget(Widget, CharacterInfo, Index)
end

function c_UMG_Profile_ChangeDisplay:OnEntryReleased_UniFallView(DelegateID, Index, Widget)
  _SP.UIManager:SetNavigationContextId(Widget, 0)
  local ItemIndex = Index + 1
  if self.BtnCharacterBinds[ItemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnCharacterBinds[ItemIndex])
    self.BtnCharacterBinds[ItemIndex] = nil
  end
end

function c_UMG_Profile_ChangeDisplay:SetHeadWidget(HeadWidget, CharacterInfo, EntryIndex)
  if not HeadWidget or not CharacterInfo then
    _SP.Logger.Log(table.concat({
      "[ProfileChangeDisplay]  c_UMG_Profile_ChangeDisplay:SetHeadWidget HeadWidget or CharacterInfo missing!   EntryIndex:  ",
      tostring(EntryIndex)
    }))
    return
  end
  if HeadWidget.Frame_Select then
    HeadWidget.Frame_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local level = CharacterInfo.level or 1
  if HeadWidget.ItemContent then
    HeadWidget.ItemContent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if HeadWidget.ItemContent.Txt_Num then
      HeadWidget.ItemContent.Txt_Num:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(level))
    end
  end
  local ElementType = CharacterInfo.Element_Type or 1
  local Rare_Type = CharacterInfo.Rare_Type or 1
  local RareIconPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, tonumber(Rare_Type))
  if RareIconPath then
    self.IconLoader:LoadIcon(RareIconPath, self, self.OnCharacterListLoadIcon, self.OwnedCharacterListView, EntryIndex, "Img_Bg_Quality")
  end
  local card_icon_path = CharacterInfo.GetCardIcon and CharacterInfo:GetCardIcon() or nil
  if card_icon_path then
    self.IconLoader:LoadIcon(card_icon_path, self, self.OnCharacterListLoadIcon, self.OwnedCharacterListView, EntryIndex, "Img_Item")
  end
  if HeadWidget.Slot_CornerGroup then
    local FinalWidget = HeadWidget.Slot_CornerGroup:GetActiveChildWidget()
    local elementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, ElementType)
    if elementInfo then
      self.IconLoader:LoadIcon(elementInfo.ElementIconColor, self, self.OnCharacterLoadIcon, FinalWidget, "Img_Attribute")
    end
  end
end

function c_UMG_Profile_ChangeDisplay:OnBtnCharacterClick(DelegateID, EntryWidget, CharacterDataIndex)
  local CharacterInfo = self.CharacterDataList[CharacterDataIndex]
  if not CharacterInfo or not EntryWidget then
    _SP.Logger.LogWarn(table.concat({
      "[ProfileChangeDisplay]  c_UMG_Profile_ChangeDisplay:OnBtnCharacterClick CharacterInfo or EntryWidget missing!   DataInde: ",
      tostring(CharacterDataIndex)
    }))
    return
  end
  local InstID = CharacterInfo.inst_id
  local ClickedDisplayedChar = self:IsCharacterDisplayed(InstID)
  if ClickedDisplayedChar then
    self:RemoveDisplayedCharacter(EntryWidget, InstID)
  else
    self:AddDisplayedCharacter(EntryWidget, InstID)
  end
end

function c_UMG_Profile_ChangeDisplay:RemoveDisplayedCharacter(EntryWidget, InstID)
  if EntryWidget and EntryWidget.Slot_Marked then
    EntryWidget.Slot_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
    local FinalWidget = EntryWidget.Slot_Marked:GetActiveChildWidget()
    if FinalWidget then
      FinalWidget.Txt_Num:SetText("")
      _SP.UIManager:SetNavigationContextId(EntryWidget, 6)
    end
  end
  for i = _SP.SPUtil.CountTableNum(self.CurDisplayCharacterInstIDList), 1, -1 do
    if self.CurDisplayCharacterInstIDList[i] == InstID then
      table.remove(self.CurDisplayCharacterInstIDList, i)
    end
  end
  self:RefreshCharacterDisplayTabAndListBadges()
end

function c_UMG_Profile_ChangeDisplay:AddDisplayedCharacter(EntryWidget, InstID)
  if _SP.SPUtil.CountTableNum(self.CurDisplayCharacterInstIDList) >= self.DisplayCharacterCountlimit then
    self:ShowToast(1011220046)
    return
  end
  self.CurDisplayCharacterInstIDList[_SP.SPUtil.CountTableNum(self.CurDisplayCharacterInstIDList) + 1] = InstID
  self:RefreshCharacterDisplayTabAndListBadges()
end

function c_UMG_Profile_ChangeDisplay:RefreshCharacterDisplayTabAndListBadges()
  for i = 1, self.DisplayCharacterCountlimit do
    local InstID = self.CurDisplayCharacterInstIDList[i]
    local ItemInfoList = self.ItemInfoList[i]
    if nil ~= InstID then
      local EntryIndex = self:GetCharacterDataIndex(InstID)
      if EntryIndex then
        local EntryWidget = self.OwnedCharacterListView:GetEntryWidgetFromItem(EntryIndex - 1)
        if EntryWidget then
          _SP.UIManager:SetNavigationContextId(EntryWidget, 7)
          if EntryWidget.Slot_Marked then
            EntryWidget.Slot_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
            local FinalWidget = EntryWidget.Slot_Marked:GetActiveChildWidget()
            if FinalWidget and FinalWidget.Txt_Num then
              FinalWidget.Txt_Num:SetText(tostring(i))
            end
          end
        end
      end
      if ItemInfoList then
        ItemInfoList.Logic:RefreshDisplayInfo(self.ChangeDisplayUISystem:GetCharacterDisplayInfo(InstID))
      end
    elseif ItemInfoList then
      ItemInfoList.Logic:ClearDisplayInfo()
    end
  end
end

function c_UMG_Profile_ChangeDisplay:RefreshCharacterDisplayTab()
  for i = 1, self.DisplayCharacterCountlimit do
    local InistID = self.CurDisplayCharacterInstIDList[i]
    local ItemInfoList = self.ItemInfoList[i]
    if nil ~= InistID then
      if ItemInfoList then
        ItemInfoList.Logic:RefreshDisplayInfo(self.ChangeDisplayUISystem:GetCharacterDisplayInfo(InistID))
      end
    elseif ItemInfoList then
      ItemInfoList.Logic:ClearDisplayInfo()
    end
  end
end

function c_UMG_Profile_ChangeDisplay:OnCharacterLoadIcon(Texture, FinalWidget, WidgetName)
  if FinalWidget and FinalWidget[WidgetName] then
    FinalWidget[WidgetName]:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Profile_ChangeDisplay:OnCharacterListLoadIcon(Texture, ListWidget, EntryIndex, WidgetName)
  local ImgWidget = ListWidget and ListWidget:GetEntryWidgetFromItem(EntryIndex - 1)
  if ImgWidget and ImgWidget.ItemContent and ImgWidget.ItemContent[WidgetName] then
    ImgWidget.ItemContent[WidgetName]:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Profile_ChangeDisplay:BindEvent_Btn_CloseGroup_ButtonClickedEvent()
  if self.ChangeDisplayUISystem and self.ChangeDisplayUISystem.RequestChangeDisplayCharacters then
    self.ChangeDisplayUISystem.RequestChangeDisplayCharacters = nil
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Profile_ChangeDisplay:BindEvent_Btn_Current_ButtonClickedEvent()
  _SP.Logger.Log("[c_UMG_Profile_ChangeDisplay:BindEvent_Btn_Current_ButtonClickedEvent] ")
  if self.ChangeDisplayUISystem and self.ChangeDisplayUISystem.ChangeDisplayChCharacters then
    self.ChangeDisplayUISystem:ChangeDisplayChCharacters(self.CurDisplayCharacterInstIDList)
  end
end

function c_UMG_Profile_ChangeDisplay:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
    self:BindEvent_Btn_CloseGroup_ButtonClickedEvent()
    _SP.AudioUtil.PlayAudioAt2DSync(14012)
    return true
  end
  return false
end

function c_UMG_Profile_ChangeDisplay:ShowToast(TextId)
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowToastWidgetByID(TextId)
  else
    _SP.Logger.LogWarn("[ProfileChangeDisplay] c_UMG_Profile_ChangeDisplay:ShowToast: Popup module not found")
  end
end

function c_UMG_Profile_ChangeDisplay:TranslateText()
  self:SetWidgetLuaBindingLocalizedText("SidePopup_CharTop_Text_Title_Text", 1011220039)
  self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", 1011220040)
  self:SetWidgetLuaBindingLocalizedText("Btn_Current_Text_Info_Text", 1011220043)
  self:SetWidgetLuaBindingLocalizedText("Btn_Current_Key_Console_WBPText", 1000001004)
end

function c_UMG_Profile_ChangeDisplay:GetCharacterDataIndex(InstID)
  for i = 1, _SP.SPUtil.CountTableNum(self.CharacterDataList) do
    if self.CharacterDataList[i].inst_id == InstID then
      return i
    end
  end
  _SP.Logger.LogWarn(table.concat({
    "[ProfileChangeDisplay] c_UMG_Profile_ChangeDisplay:GetCharacterDataIndex CharacterDataList Index missing! InstID: ",
    tostring(InstID)
  }))
  return
end

function c_UMG_Profile_ChangeDisplay:IsCharacterDisplayed(InstID)
  for i = 1, _SP.SPUtil.CountTableNum(self.CurDisplayCharacterInstIDList) do
    if self.CurDisplayCharacterInstIDList[i] == InstID then
      return true
    end
  end
  return false
end

return c_UMG_Profile_ChangeDisplay
