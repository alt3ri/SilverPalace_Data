local c_UMG_CompendiumUI_Information = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CompendiumUI_Information:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Txt_Explain_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Txt_InfoState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_UnlockState_TextBlock_CurrencyNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Remove_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Remove_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Track_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Track_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.CompendiumUIInformationSystem = self:GetSubModuleSystem("CompendiumUIInformationSystem")
  self.ETabType = self.ParentSubModule.SubModuleConfig.ETabType
  self.ECompendiumType = self.ParentSubModule.SubModuleConfig.ECompendiumType
  self.ECompendiumTabItemState = self.ParentSubModule.SubModuleConfig.ECompendiumTabItemState
  self.ECompendiumTabTitleFoldState = self.ParentSubModule.SubModuleConfig.ECompendiumTabTitleFoldState
  self.TabListBindEvents = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.TabRedDotRegisterIDMap = {}
  self:InitListHandle()
end

function c_UMG_CompendiumUI_Information:OnUnInitialize()
  self:UnRegisterAllTabRedDot()
  self:UnInitListHandle()
  self:UnBindAllTabItemEvents()
end

function c_UMG_CompendiumUI_Information:OnShow()
  self:RefreshUI()
end

function c_UMG_CompendiumUI_Information:OnHidden()
  self:UnRegisterAllTabRedDot()
end

function c_UMG_CompendiumUI_Information:OnExitKeyExecute()
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_CompendiumUI_Information:RefreshUI()
  self:RefreshTitle()
  self:UpdateCloseBtnState()
  self:RefreshCollectState()
  self:RefreshTabList()
end

function c_UMG_CompendiumUI_Information:RefreshTitle()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1012000000)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1012000003)
end

function c_UMG_CompendiumUI_Information:UpdateCloseBtnState()
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex", 1)
end

function c_UMG_CompendiumUI_Information:RefreshCollectState()
  local CompendiumDataModule = self:GetOtherSubModule("Compendium")
  if CompendiumDataModule then
    local TotalCount, UnlockedCount = CompendiumDataModule:GetCompendiumCountAndUnlockedCountByType(_SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation)
    local UnlockStateText = _SP.MultiLanguageManager:TryGetLocalizedText(1012000010, nil, UnlockedCount, TotalCount)
    local UMG_Common_TopInfo_Group = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
    if UMG_Common_TopInfo_Group then
      UMG_Common_TopInfo_Group:SetTag_SPNamedSlot_Custom1("Text_Cell", UnlockStateText)
    end
  end
end

function c_UMG_CompendiumUI_Information:RefreshTabList()
  local LayoutList = {}
  local TabItemDataList = self.CompendiumUIInformationSystem:GetTabItemDataList()
  for index, itemData in ipairs(TabItemDataList) do
    if itemData.TabType == self.ETabType.Title then
      LayoutList[#LayoutList + 1] = 0
    elseif itemData.TabType == self.ETabType.Content then
      LayoutList[#LayoutList + 1] = 1
    end
    if itemData.CompendiumID ~= nil and itemData.CompendiumID == self.CompendiumUIInformationSystem:GetPriorityCompendiumID() then
      self.PriorityIndex = index
    end
  end
  self.TabList:SetEntryList(LayoutList)
  self.LayoutList = LayoutList
end

function c_UMG_CompendiumUI_Information:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  local CompendiumMainUIModule = self:GetOtherSubModule("CompendiumUIMain")
  if CompendiumMainUIModule then
    CompendiumMainUIModule:SwitchCompendium(0, _SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation)
  end
end

function c_UMG_CompendiumUI_Information:BindEvent_Btn_Track_ButtonClickedEvent()
  local _, CurrIndex = self.CompendiumUIInformationSystem:GetCurrSelectedItemIndex()
  local TabItemData = self.CompendiumUIInformationSystem:GetTabItemDataListByIndex(CurrIndex)
  if not TabItemData then
    return
  end
  local WorldID, NPCIDList = TabItemData.WorldID, {
    1001001,
    1001002,
    1001003
  }
  if TabItemData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_COLLECTING then
    local JumpNPCID = NPCIDList[TabItemData.InformationIndex]
    if JumpNPCID then
      _SP.SystemFunctionController:SwitchMutexGroup("BigMapPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SystemJump", {
        IntArgs = {
          WorldID,
          _SP.DataManager.DataEnumTypeConfig.MapTagType.UrbanMemory,
          JumpNPCID
        }
      }, false)
    end
  elseif TabItemData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
    _SP.SystemFunctionController:SwitchMutexGroup("BigMapPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SystemJump", {
      IntArgs = {
        WorldID,
        _SP.DataManager.DataEnumTypeConfig.MapTagType.UrbanMemoryNPC,
        103117
      }
    }, false)
  end
end

function c_UMG_CompendiumUI_Information:BindEvent_Btn_Remove_ButtonClickedEvent()
  local _, CurrIndex = self.CompendiumUIInformationSystem:GetCurrSelectedItemIndex()
  local TabItemData = self.CompendiumUIInformationSystem:GetTabItemDataListByIndex(CurrIndex)
  if not TabItemData then
    return
  end
  _SP.SystemFunctionController:SwitchMutexGroup("BigMapPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SystemJump", {
    IntArgs = {
      TabItemData.WorldID,
      _SP.DataManager.DataEnumTypeConfig.MapTagType.UrbanMemoryNPC,
      103117
    }
  }, false)
end

function c_UMG_CompendiumUI_Information:InitListHandle()
  self.TabList = self.WidgetBP.List_Tab
  self.SubTabListHandles = {}
  self.TabListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TabList.BP_OnEntryInitialized, self, self.OnTabListInitialized)
  self.TabListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TabList.BP_OnEntryReleased, self, self.OnTabListReleased)
  self.TabListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.TabList.BP_OnListInitFinished, self, self.OnTabListInitFinished)
end

function c_UMG_CompendiumUI_Information:UnInitListHandle()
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

function c_UMG_CompendiumUI_Information:OnTabListInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  self:RefreshTabItem(ItemIndex, Widget)
  self:BindTabItemEvents(ItemIndex, Widget)
  self:RegisterTabRedDot(ItemIndex, Widget)
end

function c_UMG_CompendiumUI_Information:OnTabListReleased(DelegateID, Index, Widget)
  self:UnRegisterTabRedDot(Index + 1)
  self:UnBindTabItemEvents(Index + 1)
end

function c_UMG_CompendiumUI_Information:OnTabListInitFinished()
  local InitIndex = self.PriorityIndex and self.PriorityIndex or 2
  local TabItemData = self.CompendiumUIInformationSystem:GetTabItemDataListByIndex(InitIndex)
  if not TabItemData then
    return
  end
  if TabItemData.TabType == self.ETabType.Title then
    self:OnTabItemClicked(_, InitIndex)
    return
  end
  self.CompendiumUIInformationSystem:SetCurrSelectedItemIndex(InitIndex)
  if TabItemData.CompendiumID then
    self:MarkCompendiumRedDotRead(TabItemData.CompendiumID)
  end
  self:TrackCompendiumContentClick(TabItemData)
  local CurrItem = self.TabList:GetEntryWidgetFromItem(InitIndex - 1)
  if CurrItem then
    local CurrTabState = self.ECompendiumTabItemState.LockSelected
    if TabItemData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
      CurrTabState = self.ECompendiumTabItemState.UnLockSelected
    end
    CurrItem:SetTabState(CurrTabState)
  end
  self:RefreshInfoPanel()
end

function c_UMG_CompendiumUI_Information:OnTabItemClicked(DelegateID, ItemIndex)
  local TabItemData = self.CompendiumUIInformationSystem:GetTabItemDataListByIndex(ItemIndex)
  if not TabItemData then
    _SP.Logger.LogFormat("c_UMG_CompendiumUI_Information OnTabItemClicked \228\191\161\230\129\175\229\155\190\233\137\180\231\172\172%s\230\157\161\228\191\161\230\129\175\230\157\161\231\155\174\230\151\160\230\149\176\230\141\174", ItemIndex)
    return
  end
  if TabItemData.TabType == self.ETabType.Title then
    local TabItem = self.TabList:GetEntryWidgetFromItem(ItemIndex - 1)
    local FoldState = self.CompendiumUIInformationSystem:GetTitleTabItemFoldState(TabItemData.GroupIndex)
    local StartIndex, EndIndex = ItemIndex + 1, ItemIndex + TabItemData.CollectLen
    if not FoldState then
      self.CompendiumUIInformationSystem:SetTitleTabItemFoldState(TabItemData.GroupIndex)
      for i = StartIndex, EndIndex do
        self.TabList:SetItemIsVisible(i - 1, false)
      end
      if TabItem then
        TabItem.Img_Arrow:SetRenderScale(UE.FVector2D(1.0, 1.0))
      end
    elseif FoldState then
      self.CompendiumUIInformationSystem:SetTitleTabItemFoldState(TabItemData.GroupIndex)
      for i = StartIndex, EndIndex do
        self.TabList:SetItemIsVisible(i - 1, true)
      end
      if TabItem then
        TabItem.Img_Arrow:SetRenderScale(UE.FVector2D(1.0, -1.0))
      end
    end
  elseif TabItemData.TabType == self.ETabType.Content then
    if TabItemData.CompendiumID then
      self:MarkCompendiumRedDotRead(TabItemData.CompendiumID)
    end
    local _, CurrIndex = self.CompendiumUIInformationSystem:GetCurrSelectedItemIndex()
    self.CompendiumUIInformationSystem:SetCurrSelectedItemIndex(ItemIndex)
    self:TrackCompendiumContentClick(TabItemData)
    local PrevItem, CurrItem
    if math.max(CurrIndex, 1) == CurrIndex then
      PrevItem = self.TabList:GetEntryWidgetFromItem(CurrIndex - 1)
    end
    CurrItem = self.TabList:GetEntryWidgetFromItem(ItemIndex - 1)
    local PrevTabState, CurrTabState = self.ECompendiumTabItemState.Lock, self.ECompendiumTabItemState.LockSelected
    local PrevTabItemData = self.CompendiumUIInformationSystem:GetTabItemDataListByIndex(CurrIndex)
    if PrevTabItemData then
      if PrevTabItemData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
        PrevTabState = self.ECompendiumTabItemState.UnLock
      else
        PrevTabState = self.ECompendiumTabItemState.Lock
      end
    end
    if TabItemData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
      CurrTabState = self.ECompendiumTabItemState.UnLockSelected
    end
    if nil ~= PrevItem then
      PrevItem:SetTabState(PrevTabState)
    end
    CurrItem:SetTabState(CurrTabState)
  end
  self:RefreshInfoPanel()
end

function c_UMG_CompendiumUI_Information:TrackCompendiumContentClick(TabItemData)
  local CompendiumMainUIModule = self:GetOtherSubModule("CompendiumUIMain")
  if CompendiumMainUIModule and TabItemData then
    CompendiumMainUIModule:TrackDataReport_Compendium_Content_Click({
      CompendiumType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation,
      CompendiumID = TabItemData.CompendiumID
    })
  end
end

function c_UMG_CompendiumUI_Information:BindTabItemEvents(Index, Widget)
  self:UnBindTabItemEvents(Index)
  if Widget then
    self.TabListBindEvents[Index] = {
      OnBtnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnTabItemClicked, Index)
    }
  end
end

function c_UMG_CompendiumUI_Information:UnBindTabItemEvents(Index)
  local TabItemEvent = self.TabListBindEvents[Index]
  if _SP.SPUtil.CountTableNum(TabItemEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabItemEvent.OnBtnClicked)
  end
  self.TabListBindEvents[Index] = nil
end

function c_UMG_CompendiumUI_Information:UnBindAllTabItemEvents()
  for Index, TabItemEvent in pairs(self.TabListBindEvents) do
    if _SP.SPUtil.CountTableNum(TabItemEvent) > 0 then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabItemEvent.OnBtnClicked)
    end
  end
  self.TabListBindEvents = {}
end

function c_UMG_CompendiumUI_Information:RefreshTabItem(Index, Widget)
  local TabItemData = self.CompendiumUIInformationSystem:GetTabItemDataListByIndex(Index)
  if TabItemData.TabType == self.ETabType.Title then
    Widget:SetTabType(self.ECompendiumType.Information)
    Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabItemData.NameID))
    Widget.Txt_Num:SetText(string.format("%s/%s", TabItemData.UnlockCount, TabItemData.CollectLen))
    _SP.UIManager:SetNavigationContextId(Widget, self.ECompendiumType.Information, true)
  elseif TabItemData.TabType == self.ETabType.Content then
    local State = TabItemData.State
    local _, CurrSelectedItemIndex = self.CompendiumUIInformationSystem:GetCurrSelectedItemIndex()
    if State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
      Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabItemData.UnlockedTitle1))
      if CurrSelectedItemIndex == Index then
        Widget:SetTabState(self.ECompendiumTabItemState.UnLockSelected)
      else
        Widget:SetTabState(self.ECompendiumTabItemState.UnLock)
      end
    else
      Widget.Txt_Title:SetText("? ? ?")
      if CurrSelectedItemIndex == Index then
        Widget:SetTabState(self.ECompendiumTabItemState.LockSelected)
      else
        Widget:SetTabState(self.ECompendiumTabItemState.Lock)
      end
    end
  end
end

function c_UMG_CompendiumUI_Information:RefreshInfoPanel()
  local _, CurrIndex = self.CompendiumUIInformationSystem:GetCurrSelectedItemIndex()
  local TabItemData = self.CompendiumUIInformationSystem:GetTabItemDataListByIndex(CurrIndex)
  if not TabItemData then
    _SP.Logger.LogFormat("c_UMG_CompendiumUI_Information TabItemData is nil CurrIndex:%s", tostring(CurrIndex))
    self:SetWidgetLuaBindingValue("Switcher_State_ActiveWidgetIndex", 1)
    return
  end
  self:SetWidgetLuaBindingValue("Switcher_State_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingLocalizedText("Title_Txt_InfoState_Text", self.ParentSubModule.SubModuleConfig.InfoStateTextIDList[TabItemData.State])
  self:SetWidgetLuaBindingLocalizedText("Btn_Track_Text_Info_Text", 1012003005)
  self:SetWidgetLuaBindingValue("Btn_Track_Visibility", TabItemData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_COLLECTING and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Btn_Remove_Text_Info_Text", 1010900009)
  self:SetWidgetLuaBindingValue("Btn_Remove_Visibility", TabItemData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_LOCKED and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  if TabItemData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
    self:SetWidgetLuaBindingLocalizedText("Title_Txt_Title_Text", TabItemData.UnlockedTitle1)
    self:SetWidgetLuaBindingValue("Title_Txt_Explain_Text", string.format("%s - %s", _SP.MultiLanguageManager:GetLanguageTransData(TabItemData.RegionNameID), _SP.MultiLanguageManager:GetLanguageTransData(TabItemData.SubRegionNameID)))
    self:SetWidgetLuaBindingLocalizedText("Txt_Info_Text", TabItemData.UnlockedContent)
  else
    self:SetWidgetLuaBindingValue("Title_Txt_Title_Text", "? ? ? ? ? ?")
    self:SetWidgetLuaBindingValue("Title_Txt_Explain_Text", "? ? ? ? ? ?")
    self:SetWidgetLuaBindingLocalizedText("Txt_Info_Text", TabItemData.LockedContent)
  end
end

function c_UMG_CompendiumUI_Information:MarkCompendiumRedDotRead(CompendiumID)
  if not self.RedDotUIModule or not CompendiumID then
    return
  end
  self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Compendium_New, {CompendiumID})
end

function c_UMG_CompendiumUI_Information:RegisterTabRedDot(ItemIndex, Widget)
  if not (self.RedDotUIModule and Widget) or not Widget.RedDot then
    return
  end
  self:UnRegisterTabRedDot(ItemIndex)
  local TabItemData = self.CompendiumUIInformationSystem:GetTabItemDataListByIndex(ItemIndex)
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

function c_UMG_CompendiumUI_Information:UnRegisterTabRedDot(ItemIndex)
  if not self.RedDotUIModule then
    return
  end
  local RegisterID = self.TabRedDotRegisterIDMap[ItemIndex]
  if RegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
    self.TabRedDotRegisterIDMap[ItemIndex] = nil
  end
end

function c_UMG_CompendiumUI_Information:UnRegisterAllTabRedDot()
  if not self.RedDotUIModule then
    return
  end
  for ItemIndex, RegisterID in pairs(self.TabRedDotRegisterIDMap) do
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
    self.TabRedDotRegisterIDMap[ItemIndex] = nil
  end
end

return c_UMG_CompendiumUI_Information
