local c_UMG_CompendiumUI_Gossip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CompendiumUI_Gossip:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Txt_Explain_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Txt_InfoState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Remove_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Track_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.CompendiumUIGossipSystem = self:GetSubModuleSystem("CompendiumUIGossipSystem")
  self.ETabType = self.ParentSubModule.SubModuleConfig.ETabType
  self.ECompendiumType = self.ParentSubModule.SubModuleConfig.ECompendiumType
  self.ECompendiumTabItemState = self.ParentSubModule.SubModuleConfig.ECompendiumTabItemState
  self.TabListBindEvents = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.TabRedDotRegisterIDMap = {}
  self:InitListHandle()
end

function c_UMG_CompendiumUI_Gossip:OnUnInitialize()
  self:UnRegisterAllTabRedDot()
  self:UnInitListHandle()
  self:UnBindAllTabItemEvents()
end

function c_UMG_CompendiumUI_Gossip:OnShow()
  self:InitTransText()
  self:RefreshUI()
end

function c_UMG_CompendiumUI_Gossip:OnHidden()
  self:UnRegisterAllTabRedDot()
end

function c_UMG_CompendiumUI_Gossip:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_CompendiumUI_Gossip:OnLoadIcon(Texture, Widget)
  if Texture and Widget then
    Widget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_CompendiumUI_Gossip:RefreshUI()
  self:RefreshTitle()
  self:UpdateCloseBtnState()
  self:RefreshCollectState()
  self:RefreshTabList()
end

function c_UMG_CompendiumUI_Gossip:RefreshTitle()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1012000000)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1012000003)
end

function c_UMG_CompendiumUI_Gossip:UpdateCloseBtnState()
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex", 1)
end

function c_UMG_CompendiumUI_Gossip:RefreshCollectState()
  local CompendiumDataModule = self:GetOtherSubModule("Compendium")
  if CompendiumDataModule then
    local GossipType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Gossip
    local TotalCount, UnlockedCount = CompendiumDataModule:GetCompendiumCountAndUnlockedCountByType(GossipType)
    local UnlockStateText = _SP.MultiLanguageManager:TryGetLocalizedText(1012000010, nil, UnlockedCount, TotalCount)
    local UMG_Common_TopInfo_Group = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
    if UMG_Common_TopInfo_Group then
      UMG_Common_TopInfo_Group:SetTag_SPNamedSlot_Custom1("Text_Cell", UnlockStateText)
    end
  end
end

function c_UMG_CompendiumUI_Gossip:RefreshTabList()
  self.PriorityIndex = nil
  local LayoutList = self.CompendiumUIGossipSystem:GetEntryLayoutList()
  self.PriorityIndex = self.CompendiumUIGossipSystem:GetPriorityCompendiumIndex()
  self.TabList:SetEntryList(LayoutList)
  if 0 == #LayoutList then
    self:RefreshInfoPanel()
  end
end

function c_UMG_CompendiumUI_Gossip:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  local CompendiumMainUIModule = self:GetOtherSubModule("CompendiumUIMain")
  if CompendiumMainUIModule then
    CompendiumMainUIModule:SwitchCompendium(0, _SP.DataManager.DataEnumTypeConfig.CompendiumType.Gossip)
  end
end

function c_UMG_CompendiumUI_Gossip:InitTransText()
  self:SetWidgetLuaBindingValue("Txt_Info_Text", "")
  self:SetWidgetLuaBindingValue("Title_Txt_Title_Text", "")
  self:SetWidgetLuaBindingValue("Title_Txt_Explain_Text", "")
  self:SetWidgetLuaBindingValue("Title_Txt_InfoState_Text", "")
end

function c_UMG_CompendiumUI_Gossip:InitListHandle()
  self.TabList = self.WidgetBP.List_Tab
  self.TabListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TabList.BP_OnEntryInitialized, self, self.OnTabListInitialized)
  self.TabListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TabList.BP_OnEntryReleased, self, self.OnTabListReleased)
  self.TabListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.TabList.BP_OnListInitFinished, self, self.OnTabListInitFinished)
end

function c_UMG_CompendiumUI_Gossip:UnInitListHandle()
  if self.TabListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabListInitHandle)
    self.TabListInitHandle = nil
  end
  if self.TabListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabListReleaseHandle)
    self.TabListReleaseHandle = nil
  end
  if self.TabListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabListInitFinishedHandle)
    self.TabListInitFinishedHandle = nil
  end
end

function c_UMG_CompendiumUI_Gossip:OnTabListInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  self:RefreshTabItem(ItemIndex, Widget)
  self:BindTabItemEvents(ItemIndex, Widget)
  self:RegisterTabRedDot(ItemIndex, Widget)
end

function c_UMG_CompendiumUI_Gossip:OnTabListReleased(DelegateID, Index, Widget)
  self:UnRegisterTabRedDot(Index + 1)
  self:UnBindTabItemEvents(Index + 1)
end

function c_UMG_CompendiumUI_Gossip:OnTabListInitFinished()
  local InitIndex = self.PriorityIndex
  if not InitIndex then
    for Index, ItemData in ipairs(self.CompendiumUIGossipSystem:GetTabItemDataList()) do
      if ItemData.TabType == self.ETabType.Content then
        InitIndex = Index
        break
      end
    end
  end
  local TabItemData = self.CompendiumUIGossipSystem:GetTabItemDataListByIndex(InitIndex)
  if not TabItemData then
    self:RefreshInfoPanel()
    return
  end
  self.CompendiumUIGossipSystem:SetCurrSelectedItemIndex(InitIndex)
  self:MarkCompendiumRedDotRead(TabItemData.CompendiumID)
  self:TrackCompendiumContentClick(TabItemData)
  local CurrItem = self.TabList:GetEntryWidgetFromItem(InitIndex - 1)
  if CurrItem then
    local CurrTabState = self.ECompendiumTabItemState.LockSelected
    if TabItemData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
      CurrTabState = self.ECompendiumTabItemState.UnLockSelected
    end
    CurrItem:SetTabState(CurrTabState)
  end
  self:UpdateTitleItemSelectState()
  self:RefreshInfoPanel()
end

function c_UMG_CompendiumUI_Gossip:OnTabItemClicked(DelegateID, ItemIndex)
  local TabItemData = self.CompendiumUIGossipSystem:GetTabItemDataListByIndex(ItemIndex)
  if not TabItemData then
    _SP.Logger.LogFormat("c_UMG_CompendiumUI_Gossip OnTabItemClicked \231\172\172%s\230\157\161\232\161\151\232\176\136\229\183\183\232\174\174\230\157\161\231\155\174\230\151\160\230\149\176\230\141\174", ItemIndex)
    return
  end
  if TabItemData.TabType == self.ETabType.Title then
    local TabItem = self.TabList:GetEntryWidgetFromItem(ItemIndex - 1)
    local FoldState = self.CompendiumUIGossipSystem:GetTitleTabItemFoldState(TabItemData.GroupIndex)
    local StartIndex = ItemIndex + 1
    local EndIndex = ItemIndex + TabItemData.CollectLen
    self.CompendiumUIGossipSystem:SetTitleTabItemFoldState(TabItemData.GroupIndex)
    for Index = StartIndex, EndIndex do
      self.TabList:SetItemIsVisible(Index - 1, FoldState)
    end
    if TabItem then
      TabItem.Img_Arrow:SetRenderScale(FoldState and UE.FVector2D(1.0, -1.0) or UE.FVector2D(1.0, 1.0))
    end
  elseif TabItemData.TabType == self.ETabType.Content then
    self:MarkCompendiumRedDotRead(TabItemData.CompendiumID)
    local _, CurrIndex = self.CompendiumUIGossipSystem:GetCurrSelectedItemIndex()
    self.CompendiumUIGossipSystem:SetCurrSelectedItemIndex(ItemIndex)
    self:TrackCompendiumContentClick(TabItemData)
    local PrevItem
    if CurrIndex and CurrIndex >= 1 then
      PrevItem = self.TabList:GetEntryWidgetFromItem(CurrIndex - 1)
    end
    local CurrItem = self.TabList:GetEntryWidgetFromItem(ItemIndex - 1)
    local PrevTabState = self.ECompendiumTabItemState.Lock
    local CurrTabState = self.ECompendiumTabItemState.LockSelected
    local PrevTabItemData = self.CompendiumUIGossipSystem:GetTabItemDataListByIndex(CurrIndex)
    if PrevTabItemData and PrevTabItemData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
      PrevTabState = self.ECompendiumTabItemState.UnLock
    end
    if TabItemData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
      CurrTabState = self.ECompendiumTabItemState.UnLockSelected
    end
    if PrevItem then
      PrevItem:SetTabState(PrevTabState)
    end
    if CurrItem then
      CurrItem:SetTabState(CurrTabState)
    end
    self:UpdateTitleItemSelectState()
    self:RefreshInfoPanel()
  end
end

function c_UMG_CompendiumUI_Gossip:TrackCompendiumContentClick(TabItemData)
  local CompendiumMainUIModule = self:GetOtherSubModule("CompendiumUIMain")
  if CompendiumMainUIModule and TabItemData then
    CompendiumMainUIModule:TrackDataReport_Compendium_Content_Click({
      CompendiumType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Gossip,
      CompendiumID = TabItemData.CompendiumID
    })
  end
end

function c_UMG_CompendiumUI_Gossip:BindTabItemEvents(Index, Widget)
  self:UnBindTabItemEvents(Index)
  if Widget then
    self.TabListBindEvents[Index] = {
      OnBtnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnTabItemClicked, Index)
    }
  end
end

function c_UMG_CompendiumUI_Gossip:UnBindTabItemEvents(Index)
  local TabItemEvent = self.TabListBindEvents[Index]
  if _SP.SPUtil.CountTableNum(TabItemEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabItemEvent.OnBtnClicked)
  end
  self.TabListBindEvents[Index] = nil
end

function c_UMG_CompendiumUI_Gossip:UnBindAllTabItemEvents()
  for _, TabItemEvent in pairs(self.TabListBindEvents) do
    if _SP.SPUtil.CountTableNum(TabItemEvent) > 0 then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabItemEvent.OnBtnClicked)
    end
  end
  self.TabListBindEvents = {}
end

function c_UMG_CompendiumUI_Gossip:RefreshTabItem(Index, Widget)
  local TabItemData = self.CompendiumUIGossipSystem:GetTabItemDataListByIndex(Index)
  if not TabItemData or not Widget then
    return
  end
  if TabItemData.TabType == self.ETabType.Title then
    Widget:SetTabType(self.ECompendiumType.Information)
    Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabItemData.NameID))
    Widget.Txt_Num:SetText(string.format("%s/%s", TabItemData.UnlockCount, TabItemData.CollectLen))
    _SP.UIManager:SetNavigationContextId(Widget, self.ECompendiumType.Information, false)
    Widget.Img_Select:SetRenderOpacity(0)
  elseif TabItemData.TabType == self.ETabType.Content then
    local _, CurrSelectedItemIndex = self.CompendiumUIGossipSystem:GetCurrSelectedItemIndex()
    if TabItemData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
      Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabItemData.TitleID))
      Widget:SetTabState(CurrSelectedItemIndex == Index and self.ECompendiumTabItemState.UnLockSelected or self.ECompendiumTabItemState.UnLock)
    else
      local LockedTitleText = _SP.MultiLanguageManager:TryGetLocalizedText(self.ParentSubModule.SubModuleConfig.LocID.LOCKED_TITLE)
      Widget.Txt_Title:SetText(LockedTitleText)
      Widget:SetTabState(CurrSelectedItemIndex == Index and self.ECompendiumTabItemState.LockSelected or self.ECompendiumTabItemState.Lock)
    end
  end
end

function c_UMG_CompendiumUI_Gossip:UpdateTitleItemSelectState()
  local NearestTitleIndex
  local _, CurrSelectedItemIndex = self.CompendiumUIGossipSystem:GetCurrSelectedItemIndex()
  local EntryLayoutList = self.CompendiumUIGossipSystem:GetEntryLayoutList()
  for i = CurrSelectedItemIndex, 1, -1 do
    local EntryType = EntryLayoutList[i]
    if EntryType == self.ETabType.Title and not NearestTitleIndex then
      NearestTitleIndex = i
      break
    end
  end
  for j, EntryType in pairs(EntryLayoutList) do
    if EntryType == self.ETabType.Title then
      local Widget = self.TabList:GetEntryWidgetFromItem(j - 1)
      if Widget then
        Widget.Img_Select:SetRenderOpacity(NearestTitleIndex == j and 1 or 0)
      end
    end
  end
end

function c_UMG_CompendiumUI_Gossip:RefreshInfoPanel()
  local _, CurrIndex = self.CompendiumUIGossipSystem:GetCurrSelectedItemIndex()
  local TabItemData = self.CompendiumUIGossipSystem:GetTabItemDataListByIndex(CurrIndex)
  if not TabItemData then
    self:SetWidgetLuaBindingValue("Switcher_State_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingValue("Btn_Track_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Remove_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("Switcher_State_ActiveWidgetIndex", 0)
  self:RefreshBackground(TabItemData.IconPath)
  self:SetWidgetLuaBindingLocalizedText("Title_Txt_InfoState_Text", self.ParentSubModule.SubModuleConfig.InfoStateTextIDList[TabItemData.State])
  self:SetWidgetLuaBindingValue("Btn_Track_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Remove_Visibility", UE.ESlateVisibility.Collapsed)
  if TabItemData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
    self:SetWidgetLuaBindingLocalizedText("Title_Txt_Title_Text", TabItemData.TitleID)
    local RegionName = _SP.MultiLanguageManager:GetLanguageTransData(TabItemData.RegionNameID)
    local SubRegionName = _SP.MultiLanguageManager:GetLanguageTransData(TabItemData.SubRegionNameID)
    self:SetWidgetLuaBindingValue("Title_Txt_Explain_Text", string.format("%s - %s", RegionName, SubRegionName))
    self:SetWidgetLuaBindingLocalizedText("Txt_Info_Text", TabItemData.Content)
  else
    self:SetWidgetLuaBindingLocalizedText("Txt_Info_Text", TabItemData.LockedContent)
    self:SetWidgetLuaBindingLocalizedText("Title_Txt_Title_Text", TabItemData.LockedTitleID)
    self:SetWidgetLuaBindingLocalizedText("Title_Txt_Explain_Text", TabItemData.LockedRegionID)
  end
end

function c_UMG_CompendiumUI_Gossip:RefreshBackground(IconPath)
  local IconLoader = self:GetIconLoader()
  if IconLoader then
    IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Street)
  end
end

function c_UMG_CompendiumUI_Gossip:MarkCompendiumRedDotRead(CompendiumID)
  if not self.RedDotUIModule or not CompendiumID then
    return
  end
  self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Compendium_New, {CompendiumID})
end

function c_UMG_CompendiumUI_Gossip:RegisterTabRedDot(ItemIndex, Widget)
  if not (self.RedDotUIModule and Widget) or not Widget.RedDot then
    return
  end
  self:UnRegisterTabRedDot(ItemIndex)
  local TabItemData = self.CompendiumUIGossipSystem:GetTabItemDataListByIndex(ItemIndex)
  if not TabItemData then
    return
  end
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  if TabItemData.TabType == self.ETabType.Title and TabItemData.RegionID then
    self.TabRedDotRegisterIDMap[ItemIndex] = self.RedDotUIModule:RegisterRedDotWidget(RedDotClientConfigType.Compendium_Group, Widget.RedDot, TabItemData.RegionID)
  elseif TabItemData.TabType == self.ETabType.Content and TabItemData.RegionID and TabItemData.CompendiumID then
    self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
      {
        RedDotConfigType = RedDotClientConfigType.Compendium_Group,
        DynamicId = TabItemData.RegionID
      },
      {
        RedDotConfigType = RedDotClientConfigType.Compendium_New,
        DynamicId = TabItemData.CompendiumID
      }
    })
    self.TabRedDotRegisterIDMap[ItemIndex] = self.RedDotUIModule:RegisterRedDotWidget(RedDotClientConfigType.Compendium_New, Widget.RedDot, TabItemData.CompendiumID)
  end
end

function c_UMG_CompendiumUI_Gossip:UnRegisterTabRedDot(ItemIndex)
  if not self.RedDotUIModule then
    return
  end
  local RegisterID = self.TabRedDotRegisterIDMap[ItemIndex]
  if RegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
    self.TabRedDotRegisterIDMap[ItemIndex] = nil
  end
end

function c_UMG_CompendiumUI_Gossip:UnRegisterAllTabRedDot()
  if not self.RedDotUIModule then
    return
  end
  for ItemIndex, RegisterID in pairs(self.TabRedDotRegisterIDMap) do
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
    self.TabRedDotRegisterIDMap[ItemIndex] = nil
  end
end

return c_UMG_CompendiumUI_Gossip
