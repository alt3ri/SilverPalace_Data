local c_UMG_WPUI_Entrance_RoleList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_Entrance_RoleList:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Title_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Filter_Menu_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.UISystem = self.ParentSubModule.SubSystems.WantedPosterEntranceUISystem
  self.TeamSystem = self.ParentSubModule.SubSystems.WantedPosterEntranceTeamSystem
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_RoleList : PlayerDetailDataModule is nil")
    return
  end
  self.CharacterDataSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.CharacterDataSystem then
    _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_RoleList : CharacterDataSystem is nil")
    return
  end
  self:RegisterListDelegate()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.ShowSortType = false
  self.btnSortBinds = {}
  self.btnSortCheckBoxBinds = {}
  self.btnCharacterBinds = {}
end

function c_UMG_WPUI_Entrance_RoleList:OnUnInitialize()
  self:UnRegisterListDelegate()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_WPUI_Entrance_RoleList:RegisterListDelegate()
  self.CharacterListSortHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Filter_Menu_Group.List_Option.BP_OnEntryInitialized, self, self.OnEntrySortInitialized)
  self.CharacterListSortReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Filter_Menu_Group.List_Option.BP_OnEntryReleased, self, self.OnEntrySortReleased)
  self.CharacterListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Role.BP_OnEntryInitialized, self, self.OnEntryCharacterInitialized)
  self.CharacterListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Role.BP_OnEntryReleased, self, self.OnEntryCharacterReleased)
end

function c_UMG_WPUI_Entrance_RoleList:UnRegisterListDelegate()
  if self.CharacterListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterListHandle)
    self.CharacterListHandle = nil
  end
  if self.CharacterListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterListReleasedHandle)
    self.CharacterListReleasedHandle = nil
  end
  if self.CharacterListSortHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterListSortHandle)
    self.CharacterListSortHandle = nil
  end
  if self.CharacterListSortReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterListSortReleasedHandle)
    self.CharacterListSortReleasedHandle = nil
  end
  self:ClearBtnBinds()
end

function c_UMG_WPUI_Entrance_RoleList:ClearBtnBinds()
  for k, v in pairs(self.btnSortBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    v = nil
  end
  self.btnSortBinds = {}
  for k, v in pairs(self.btnSortCheckBoxBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    v = nil
  end
  self.btnSortCheckBoxBinds = {}
  for k, v in pairs(self.btnCharacterBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    v = nil
  end
  self.btnCharacterBinds = {}
end

function c_UMG_WPUI_Entrance_RoleList:OnShow()
  self.bShowing = true
  self.RefreshTeamHandle = self.TeamSystem.OnEventRefreshTeam:Register(self, self.OnRefreshTeam)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Filter_Motive, 3, false)
  self:InitStaticTrans()
  self:InitSortList()
  self:RefreshCharacterList()
  self:ShowBySwitchShowInfo()
  self.bShowing = false
end

function c_UMG_WPUI_Entrance_RoleList:ShowBySwitchShowInfo()
  self.UISystem.hasSwitchShowInfo = false
end

function c_UMG_WPUI_Entrance_RoleList:OnHidden()
  self.TeamSystem.OnEventRefreshTeam:UnRegister(self.RefreshTeamHandle)
end

function c_UMG_WPUI_Entrance_RoleList:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_Btn_Close_Bg_OnClicked()
  return true
end

function c_UMG_WPUI_Entrance_RoleList:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("Title_SPTextBlock_Title_Text", 1880000121)
end

function c_UMG_WPUI_Entrance_RoleList:InitSortList()
  self.SortInfo = {
    {
      sortType = _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level,
      transID = 1010700061
    },
    {
      sortType = _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Rare,
      transID = 1010700060
    }
  }
  self.WidgetBP.Filter_Menu_Group.List_Option:BP_SetListItems(#self.SortInfo)
  self:RefreshSortState()
  self:ChangeSortTypeListShowState(false)
end

function c_UMG_WPUI_Entrance_RoleList:RefreshCharacterList()
  local hasFilter, allCharacterInfo = self.TeamSystem:GetAllCharacterList()
  self.AllCharacterInfo = allCharacterInfo
  self.WidgetBP.Filter_Motive.WBP_Common_Filter:WBPSetActive(hasFilter)
  self.WidgetBP.UniFallView_Role:BP_SetListItems(#self.AllCharacterInfo)
end

function c_UMG_WPUI_Entrance_RoleList:OnRefreshTeam()
  self:SetCharacterInRoomFlag()
end

function c_UMG_WPUI_Entrance_RoleList:SetCharacterInRoomFlag()
  local characterID2Slot = self.TeamSystem.OldCharacterID2Slot
  for characterInstID, slotInfo in pairs(characterID2Slot) do
    self:SetCharacterListFlag(characterInstID, false)
  end
  characterID2Slot = self.TeamSystem.CharacterID2Slot
  for characterInstID, slotInfo in pairs(characterID2Slot) do
    self:SetCharacterListFlag(characterInstID, true)
  end
end

function c_UMG_WPUI_Entrance_RoleList:SetCharacterListFlag(characterInstID, bShowDecrease)
  local characterIndex = self.TeamSystem.CharacterID2Index[characterInstID]
  if characterIndex then
    local characterWidget = self.WidgetBP.UniFallView_Role:GetEntryWidgetFromItem(characterIndex - 1)
    if characterWidget then
      characterWidget.Slot_Reduce:SetVisibility(bShowDecrease and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_WPUI_Entrance_RoleList:RefreshSortState()
  for k, v in ipairs(self.SortInfo) do
    if v.sortType == self.TeamSystem.SortData.sortType then
      self.WidgetBP.Filter_Motive.WBP_Common_Sort:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(v.transID))
    end
  end
  if self.TeamSystem.SortData.sortOrder == _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Ascending then
    self.WidgetBP.Filter_Motive.WBP_Common_Reverse_Cell:WBPSetState(0)
  elseif self.TeamSystem.SortData.sortOrder == _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending then
    self.WidgetBP.Filter_Motive.WBP_Common_Reverse_Cell:WBPSetState(1)
  end
end

function c_UMG_WPUI_Entrance_RoleList:OnClickedSortOrderButton()
  self.TeamSystem.SortData.sortOrder = self.TeamSystem.SortData.sortOrder % 2 + 1
  self.TeamSystem:SaveSortInfo()
  self:RefreshCharacterList()
  self:RefreshSortState()
end

function c_UMG_WPUI_Entrance_RoleList:OnEntrySortInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    Widget:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(self.SortInfo[Index].transID))
    Widget:WBPSetState(0)
    Widget.CheckBox_Single:WBPSetActive(self.SortInfo[Index].sortType == self.TeamSystem.SortData.sortType)
    if self.btnSortBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnSortBinds[Index])
    end
    self.btnSortBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedSortTypeButton, Index, self.SortInfo[Index].sortType)
    if self.btnSortCheckBoxBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnSortCheckBoxBinds[Index])
    end
    self.btnSortCheckBoxBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedSortTypeButton, Index, self.SortInfo[Index].sortType)
  end
end

function c_UMG_WPUI_Entrance_RoleList:OnEntrySortReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.btnSortBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnSortBinds[Index])
    self.btnSortBinds[Index] = nil
  end
  if self.btnSortCheckBoxBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnSortCheckBoxBinds[Index])
    self.btnSortCheckBoxBinds[Index] = nil
  end
end

function c_UMG_WPUI_Entrance_RoleList:OnClickedSortTypeButton(DelegateID, Index, SortType)
  local SortList = self.WidgetBP.Filter_Menu_Group.List_Option
  local num = SortList:GetListItems()
  for i = 1, num do
    local widget = SortList:GetEntryWidgetFromItem(i - 1)
    if widget then
      widget.CheckBox_Single:WBPSetActive(self.SortInfo[i].sortType == SortType)
    end
  end
  self.TeamSystem.SortData.sortType = SortType
  self.TeamSystem:SaveSortInfo()
  self:RefreshCharacterList()
  self:RefreshSortState()
  self:ChangeSortTypeListShowState(false)
end

function c_UMG_WPUI_Entrance_RoleList:ChangeSortTypeListShowState(isShow)
  self.ShowSortType = isShow
  if self.ShowSortType then
    self:SetWidgetLuaBindingValue("Filter_Menu_Group_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Filter_Motive.WBP_Common_Sort:PlayAnimation(self.WidgetBP.Filter_Motive.WBP_Common_Sort.Change)
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      _SP.UIManager:SwitchFocus(self.WidgetBP.Filter_Menu_Group)
    end
  else
    self:SetWidgetLuaBindingValue("Filter_Menu_Group_Visibility", UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Filter_Motive.WBP_Common_Sort:PlayAnimationReverse(self.WidgetBP.Filter_Motive.WBP_Common_Sort.Change)
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() and not self.bShowing then
      _SP.UIManager:SwitchFocus(self.WidgetBP.Filter_Motive)
    end
  end
end

function c_UMG_WPUI_Entrance_RoleList:OnClickedSortOrderButton()
  self.TeamSystem.SortData.sortOrder = self.TeamSystem.SortData.sortOrder % 2 + 1
  self.TeamSystem:SaveSortInfo()
  self:RefreshCharacterList()
  self:RefreshSortState()
end

function c_UMG_WPUI_Entrance_RoleList:OnEntryCharacterInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    local CharacterInfo = self.AllCharacterInfo[Index]
    local elementType = CharacterInfo.data.Element_Type
    local charRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterInfo.data.character_id)
    local ItemID = charRow and charRow.ItemID or nil
    local LevelText = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(CharacterInfo.data.level)
    _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, ItemID, LevelText, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
    local elementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, elementType)
    if elementInfo then
      self.IconLoader:LoadIcon(elementInfo.ElementIconColor, self, self.OnCharacterListElementLoadIcon, self.WidgetBP.UniFallView_Role, Index, "Img_Attribute")
    end
    if self.btnCharacterBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnCharacterBinds[Index])
    end
    self.btnCharacterBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickCharacter, Index, CharacterInfo.characterID)
    local characterID2Slot = self.TeamSystem.CharacterID2Slot[CharacterInfo.characterID]
    local bShowDecrease = characterID2Slot and true or false
    Widget.Slot_Reduce:SetVisibility(bShowDecrease and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed)
    Widget.Slot_Reduce:SetActiveByTag("Reduce")
    local ReduceBtnWidget = Widget.Slot_Reduce:GetActiveChildWidget()
    if ReduceBtnWidget then
      ReduceBtnWidget.UMG_Common_Btn_Reduce.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    end
  end
end

function c_UMG_WPUI_Entrance_RoleList:OnClickCharacter(DelegateID, Index, CharacterInstID)
  _SP.Logger.LogFormat("c_UMG_WPUI_Entrance_RoleList:OnClickCharacter Index = %s, CharacterID = %s", Index, CharacterInstID)
  local curCharacterID2Slot = self.TeamSystem.CharacterID2Slot[CharacterInstID]
  if curCharacterID2Slot then
    self.TeamSystem:RemoveCharacterFromWantedTeamInfo(curCharacterID2Slot.Slot, true)
  elseif self.TeamSystem.hasNextSlot then
    self.TeamSystem:InsertCharacterToWantedTeamInfo(self.TeamSystem.NextSlot, CharacterInstID, true)
  else
    _SP.Logger.LogFormat("c_UMG_WPUI_Entrance_RoleList:OnClickCharacter Team is full")
  end
  self.WidgetBP.UniFallView_Role:BP_ScrollItemIntoView(Index - 1)
end

function c_UMG_WPUI_Entrance_RoleList:OnEntryCharacterReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.btnCharacterBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnCharacterBinds[Index])
    self.btnCharacterBinds[Index] = nil
  end
end

function c_UMG_WPUI_Entrance_RoleList:Btn_OpenSortList_OnButtonClicked()
  self:ChangeSortTypeListShowState(not self.ShowSortType)
end

function c_UMG_WPUI_Entrance_RoleList:Btn_Order_OnButtonClicked()
  self:OnClickedSortOrderButton()
end

function c_UMG_WPUI_Entrance_RoleList:CharFilter_CallBack()
  self.TeamSystem:OnCharFilterChange()
  self:RefreshCharacterList()
end

function c_UMG_WPUI_Entrance_RoleList:Btn_Filter_OnButtonClicked()
  local ParamData = {
    EntryType = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team,
    LuaObject = self,
    Function = self.CharFilter_CallBack
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterFilterUI", ParamData)
end

function c_UMG_WPUI_Entrance_RoleList:CallBack_HiddenCharacterList()
  local MultipleTeamLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_WPUI_Entrance_MultipleTeam")
  if MultipleTeamLuaObject then
    MultipleTeamLuaObject:HiddenCharacterListPanel()
  end
end

function c_UMG_WPUI_Entrance_RoleList:BindEvent_Btn_Close_Bg_OnClicked()
  if self.TeamSystem.WaitTeamData then
    return
  end
  self.TeamSystem:SaveTeamData(function()
    self:CallBack_HiddenCharacterList()
  end)
end

function c_UMG_WPUI_Entrance_RoleList:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_WPUI_Entrance_RoleList:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_WPUI_Entrance_RoleList:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_WPUI_Entrance_RoleList:OnCharacterListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget.ItemContent[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_WPUI_Entrance_RoleList:OnCharacterListElementLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  local ElementWidget = ImgWidget.Slot_CornerGroup:GetActiveChildWidget()
  if ElementWidget then
    ElementWidget[WidgetName]:SetBrushFromTexture(Texture)
  end
end

function c_UMG_WPUI_Entrance_RoleList:OnCharacterListLoadMaterialIcon(Texture, ListWidget, Index, WidgetName, MaterialName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  local headImageM = ImgWidget.UMG_Team_List_Slot[WidgetName]:GetDynamicMaterial()
  headImageM:SetTextureParameterValue(MaterialName, Texture)
end

return c_UMG_WPUI_Entrance_RoleList
