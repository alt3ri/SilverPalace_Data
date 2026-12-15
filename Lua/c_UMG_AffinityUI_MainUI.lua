local c_UMG_AffinityUI_MainUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_MainUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_Character_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_AffinityUI_GiftGiving_Schedule_Item_V2_PB_Affinity_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_AffinityUI_GiftGiving_Schedule_Item2_V2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_NameReveal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_SidePopup_ItemList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Sort_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Sort_Txt_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_SidePopup_CharTop_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_AffinityUI_GiftGiving_Schedule_Item2_V2_PB_Affinity_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_AffinityUI_GiftGiving_Schedule_Item_V2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Date_Panel_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Date_Panel_Coming_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Memory_Panel_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Memory_Panel_Coming_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tab_Switch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_UnLock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ok_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NameReveal_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NameReveal_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Memory_Text_Soon_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Memory_Text_Coming_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Memory_Text_Normal_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Date_Text_Soon_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Date_Text_Coming_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Date_Text_Normal_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_Text_Affinity_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_PB_Affinity_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_SPTextBlock_Grade_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ok_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichText_NameReveal_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CharacterShow_Tab_UniFallView_TabL_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HB_Date_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Left_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Right_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Tab_Character_Mobile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_Key_Console_Information_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_SPInputDevicePanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  self.AffinityModule = self.ParentSubModule:GetOtherSubModule("Affinity")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.ScheduleControllerList = false
  self.LanguagePrompts = nil
  self.SM_NameMask = _SP.ModuleManager:GetSubModule("TextMask")
  self.OnSwitchCharacterShowDeleID = self.AffinityMainUI:RegisterOnSwitchCharacterShow(self, self.OnSwitchCharacterShow)
  self.OnCharacterSelectionChangedDeleID = self.AffinityMainUI:RegisterOnCharacterSelectionChanged(self, self.OnCharacterSelectionChanged)
  self.OnOpenCharacterListDeleID = self.AffinityMainUI:RegisterOnOpenCharacterList(self, self.OnOpenCharacterList)
  self.OnSelectInfoItemChangedDeleID = self.AffinityMainUI:RegisterOnSelectIntelligenceItem(self, self.SwitchInfoTip)
  self.TabSwitchUniFallViewBindings = {}
  self.MotiveCharacterUniFallViewBindings = {}
  self.FilterMenuOptionUniFallViewBindings = {}
  self.TabClickBind = {}
  self.PageTitleList = {
    1951000007,
    1951000008,
    1951000230
  }
  self.SwitchPageWidgetList = {
    "UMG_AffinityUI_InformationDisplay_List_V2",
    "UMG_AffinityUI_AwardList_Item_V2",
    "UMG_AffinityUI_Play_List_V2"
  }
  self.SwitchTabWidgetList = {
    "UMG_AffinityUI_InformationDisplay_List_V2",
    "UMG_AffinityUI_Play_List_V2"
  }
  self.DependentWidgetList = {
    "UMG_AffinityUI_Intelligence_Popup"
  }
  self.CharacterDataSystem = nil
  self.CharacterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  self.ElementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable)
  self.Stage2RichText = self.ParentSubModule.SubModuleConfig.Stage2RichText
  self.RedDotUIModule = self.ParentSubModule:GetOtherSubModule("RedDotUI")
  self.MainUIRedDotRegIDs = {}
  self.MainUITabRedDotRegIDs = {}
  self.bMainUIShowing = false
  self.HeadIconRedDotRegIDs = {}
  self.MotiveCharRedDotRegIDs = {}
  self._LastReadCtx = nil
  self.FilterAndSortedCharacterDataList = {}
  self.UniqueID2IndexMap = {}
  self.BindIDOnAffinityChanged = self.AffinityModule:RegisterOnAffinityChanged(self, self.OnAffinityChanged)
  self.view_tab = {}
  self.HeadIconList = self.WidgetBP.UMG_Common_Top_Character.UMG_Common_Character_Tab_PC.UniFallView_HeadList
  if nil ~= self.HeadIconList then
    self._head_icon_initialized_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.HeadIconList.BP_OnEntryInitialized, self, self._OnHeadIconInitialized)
    self._head_icon_released_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.HeadIconList.BP_OnEntryReleased, self, self._OnHeadIconReleased)
  else
    _SP.Logger.LogError("c_UMG_CharacterShow_Main:OnInitialize: Head icon list not found")
  end
  self.MotiveUniFallViewBindings = {}
  self.TabSwitchInfo = {
    [1] = {Text = 1951000009},
    [2] = {Text = 1951000010}
  }
  self.IsCharacter = false
  self.TargetPage = false
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_Character_InputPrompt_WBPText", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_Character_Key_Console_Information_WBPText", 1000001026)
end

function c_UMG_AffinityUI_MainUI:OnUnInitialize()
  self.bMainUIShowing = false
  self:UnRegisterAllMainUIRedDots()
  self:CleanCharacterListRedDotIndicator()
  self:UnRegisterAllHeadIconRedDots()
  if self.OnSwitchCharacterShowDeleID then
    self.AffinityMainUI:UnRegisterOnSwitchCharacterShow(self.OnSwitchCharacterShowDeleID)
    self.OnSwitchCharacterShowDeleID = nil
  end
  if self.OnCharacterSelectionChangedDeleID then
    self.AffinityMainUI:UnRegisterOnCharacterSelectionChanged(self.OnCharacterSelectionChangedDeleID)
    self.OnCharacterSelectionChangedDeleID = nil
  end
  if self.OnOpenCharacterListDeleID then
    self.AffinityMainUI:UnRegisterOnOpenCharacterList(self.OnOpenCharacterListDeleID)
    self.OnOpenCharacterListDeleID = nil
  end
  if self.OnSelectInfoItemChangedDeleID then
    self.AffinityMainUI:UnRegisterOnSelectIntelligenceItem(self.OnSelectInfoItemChangedDeleID)
    self.OnSelectInfoItemChangedDeleID = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, value in pairs(self.TabClickBind) do
    if value then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
  end
  for k, v in pairs(self.MotiveUniFallViewBindings) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.MotiveUniFallViewBindings = {}
  if self.BindIDOnAffinityChanged then
    self.AffinityModule:UnRegisterOnAffinityChanged(self.BindIDOnAffinityChanged)
    self.BindIDOnAffinityChanged = nil
  end
end

function c_UMG_AffinityUI_MainUI:OnShow()
  self.AffinityMainUI:SetCharacterSwitchActive(true)
  self.bMainUIShowing = true
  self.WidgetBinding.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_AffinityUI_GiftGiving_Schedule_Item2_V2_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Panel_NameReveal_Visibility = UE.ESlateVisibility.Collapsed
  self.TabList = self.WidgetBP.UMG_CharacterShow_Tab.UniFallView_TabL
  self.MotiveCharacterUniFallView = self.WidgetBP.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2.SidePopup_ItemList.UniFallView_Item
  self.FilterMenuOptionUniFallView = self.WidgetBP.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2.Filter_Menu_Group.List_Option
  self:InitScheduleItem()
  self:InitLanguagePrompts()
  self:InitUniFallViewHandle()
  self:InitUILayout()
  self:RefreshNameReveal()
  self:UpdateAffinityScheduleItemPanel()
  self:RefreshVerticalBox()
  self:RefreshMemoirBtn()
  self:InitTabSwitch()
  self:RefreshMainUIRedDots()
  self:RefreshScheduleItem2()
  self:OnCharacterSelectionChanged()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2.Filter_Char, 6)
  local IsUnlocked, IsRevealable, IsRevealed = self:GetAffinityState()
  if not IsRevealed and not IsUnlocked then
    self:PlayAnimation("Lock_In")
  end
end

function c_UMG_AffinityUI_MainUI:OnHidden()
  self.AffinityMainUI:SetCharacterSwitchActive(false)
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self.bMainUIShowing = false
  self:_FlushReadCtx()
  self:UnInitScheduleItem()
  self:UnInitPropmpts()
  self:UnInitUniFallViewHandle()
  self:UnInitButtonHandle()
  self:UnRegisterAllMainUIRedDots()
  self:CleanCharacterListRedDotIndicator()
end

function c_UMG_AffinityUI_MainUI:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_Character_WBP_Common_Btn_CloseGroup_ButtonClickedEvent(true)
  return true
end

function c_UMG_AffinityUI_MainUI:InitUILayout()
  self:InitAvatarList()
  self:UpdateAffinityScheduleItemPanel()
  self:SetWidgetLuaBindingLocalizedText("UMG_AffinityUI_Information_Panel_Txt_GiftEntrance_Text", 1951000044)
  self:SetWidgetLuaBindingLocalizedText("UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_SidePopup_CharTop_Text_Title_Text", 1951000101)
  self:SetWidgetLuaBindingLocalizedText("Text_NameReveal_Text", 1000012228)
  self:SetWidgetLuaBindingLocalizedText("Text_NameReveal_1_Text", 1000012236)
  self:SetWidgetLuaBindingLocalizedText("Btn_Ok_Text_Info_Text", 1000012230)
  self:InitFillList()
end

function c_UMG_AffinityUI_MainUI:InitAvatarList()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Left_WBPText", 1000001060)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Right_WBPText", 1000001061)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_WBPText", 1000001216)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_WBPText", 1000001204)
  local _, FilterAndSortedCharacterDataList, UniqueID2IndexMap = self.AffinityMainUI:GetFilterAndSortedCharacterDataList()
  self.FilterAndSortedCharacterDataList = FilterAndSortedCharacterDataList
  self.UniqueID2IndexMap = UniqueID2IndexMap
  self.CharacterDataList = self.AffinityMainUI:GetCharacterDataList()
  if self.HeadIconList ~= nil then
    local ItemCount = #self.CharacterDataList
    self.HeadIconList:BP_SetListItems(ItemCount)
    for ItemIndex = 1, ItemCount do
      local Widget = self.HeadIconList:GetEntryWidgetFromItem(ItemIndex - 1)
      local CharacterData = self.AffinityMainUI:GetCharacterDataByIndex(ItemIndex)
      if Widget and CharacterData and not self.HeadIconRedDotRegIDs[ItemIndex] then
        self:RegisterHeadIconRedDot(ItemIndex, Widget, CharacterData.UniqueID)
      end
    end
  end
end

function c_UMG_AffinityUI_MainUI:InitUniFallViewHandle()
  self.MotiveCharacterUniFallViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.MotiveCharacterUniFallView.BP_OnEntryInitialized, self, self.OnMotiveCharacterUniFallViewInitialized)
  self.MotiveCharacterUniFallViewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.MotiveCharacterUniFallView.BP_OnEntryReleased, self, self.OnMotiveCharacterUniFallViewReleased)
  self.MotiveCharacterUniFallViewInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.MotiveCharacterUniFallView.BP_OnListInitFinished, self, self.OnMotiveCharacterUniFallViewInitFinished)
  self.FilterMenuOptionUniFallViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.FilterMenuOptionUniFallView.BP_OnEntryInitialized, self, self.OnFilterMenuOptionUniFallViewInitialized)
  self.FilterMenuOptionUniFallViewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.FilterMenuOptionUniFallView.BP_OnEntryReleased, self, self.OnFilterMenuOptionUniFallViewReleased)
  self.FilterMenuOptionUniFallViewInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.FilterMenuOptionUniFallView.BP_OnListInitFinished, self, self.OnFilterMenuOptionUniFallViewInitFinished)
end

function c_UMG_AffinityUI_MainUI:UnInitUniFallViewHandle()
  if self.MotiveCharacterUniFallViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MotiveCharacterUniFallViewInitHandle)
    self.MotiveCharacterUniFallViewInitHandle = nil
  end
  if self.MotiveCharacterUniFallViewReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MotiveCharacterUniFallViewReleaseHandle)
    self.MotiveCharacterUniFallViewReleaseHandle = nil
  end
  if self.MotiveCharacterUniFallViewInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MotiveCharacterUniFallViewInitFinishedHandle)
    self.MotiveCharacterUniFallViewInitFinishedHandle = nil
  end
  if self.FilterMenuOptionUniFallViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FilterMenuOptionUniFallViewInitHandle)
    self.FilterMenuOptionUniFallViewInitHandle = nil
  end
  if self.FilterMenuOptionUniFallViewReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FilterMenuOptionUniFallViewReleaseHandle)
    self.FilterMenuOptionUniFallViewReleaseHandle = nil
  end
  if self.FilterMenuOptionUniFallViewInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FilterMenuOptionUniFallViewInitFinishedHandle)
    self.FilterMenuOptionUniFallViewInitFinishedHandle = nil
  end
end

function c_UMG_AffinityUI_MainUI:UnInitButtonHandle()
  for key, bind in pairs(self.TabSwitchUniFallViewBindings) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bind.OnClicked)
  end
  self.TabSwitchUniFallViewBindings = {}
  for key, bind in pairs(self.FilterMenuOptionUniFallViewBindings) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bind.OnClicked)
  end
  self.FilterMenuOptionUniFallViewBindings = {}
  for key, bind in pairs(self.MotiveCharacterUniFallViewBindings) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bind.OnClicked)
  end
  if self.TabList ~= nil then
    self.TabList:ClearItems()
  end
  self.MotiveCharacterUniFallViewBindings = {}
  self:UnRegisterAllMotiveCharRedDot()
end

function c_UMG_AffinityUI_MainUI:InitFillList()
  if self.TabList ~= nil then
    local tab_count = 3
    if tab_count > 1 then
      self.TabList:BP_SetListItems(tab_count)
    else
      self.TabList:ClearItems()
    end
  end
  self:OnTabSwitchUniFallViewInitFinished()
end

function c_UMG_AffinityUI_MainUI:BindEvent_UMG_CharacterShow_Tab_UniFallView_TabL_BP_OnEntryInitialized(Index, Widget)
  local TabIndex = Index + 1
  local PageInfo = self.ParentSubModule.SubModuleConfig.PageInfoList[TabIndex] or {}
  local IconPath = PageInfo.Icon
  if type(IconPath) == "string" then
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget, "Img_icon_S")
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget, "Img_icon_N")
  end
  local _, CurrPageIndex = self.AffinityMainUI:GetCurrentPageIndex()
  if -1 ~= CurrPageIndex and CurrPageIndex == TabIndex then
    Widget:MarkSelected(true)
  else
    Widget:MarkSelected(false)
  end
  self:BindTabSwitchUniFallViewEvents(TabIndex, Widget)
  self:_RegisterMainUITabRedDot(TabIndex, Widget)
  _SP.UIManager:SetNavigationContextId(Widget, 3)
end

function c_UMG_AffinityUI_MainUI:BindEvent_UMG_CharacterShow_Tab_UniFallView_TabL_BP_OnEntryReleased(Index)
  local TabIndex = Index + 1
  self:UnBindTabSwitchUniFallViewEvents(TabIndex)
  self:_UnRegisterMainUITabRedDot(TabIndex)
end

function c_UMG_AffinityUI_MainUI:OnTabSwitchUniFallViewInitFinished()
  local _, CurrPageIndex = self.AffinityMainUI:GetCurrentPageIndex()
  local TargetIndex = math.min(math.max(CurrPageIndex, 1), 3)
  self:TabSwitchShow(TargetIndex)
end

function c_UMG_AffinityUI_MainUI:BindTabSwitchUniFallViewEvents(TabIndex, Widget)
  self:UnBindTabSwitchUniFallViewEvents(TabIndex)
  self.TabSwitchUniFallViewBindings[TabIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, self.OnTabSwitchClicked, TabIndex)
  }
end

function c_UMG_AffinityUI_MainUI:UnBindTabSwitchUniFallViewEvents(TabIndex)
  local TabSwitchBinding = self.TabSwitchUniFallViewBindings[TabIndex]
  if _SP.SPUtil.CountTableNum(TabSwitchBinding) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabSwitchBinding.OnClicked)
  end
  self.TabSwitchUniFallViewBindings[TabIndex] = nil
end

function c_UMG_AffinityUI_MainUI:TabSwitchShow(TabIndex)
  local PrePageIndex, CurrPageIndex = self.AffinityMainUI:GetCurrentPageIndex()
  local PreTabIndex, CurrTabIndex = self.AffinityMainUI:GetCurrentTabIndex()
  self.AffinityMainUI:SetCurrentTabIndex(1)
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] Main OnTabSwitchClicked TargetPage=%s PrePage=%s CurrPage=%s PreTab=%s CurrTab=%s", tostring(TabIndex), tostring(PrePageIndex), tostring(CurrPageIndex), tostring(PreTabIndex), tostring(CurrTabIndex))
  self.AffinityMainUI:SetCurrentPageIndex(TabIndex)
  self:SwitchPageShow(TabIndex)
  self.TabList:BP_SetSelectedItem(TabIndex - 1)
  local _, CurrPageIndex = self.AffinityMainUI:GetCurrentPageIndex()
  local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local TabRedDotTypeMap = {
    [1] = RedDotType.Affinity_BaseInfoTab,
    [2] = RedDotType.Affinity_RewardTab,
    [3] = RedDotType.Affinity_IntelVoiceTab
  }
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  self:_ReportMain(tostring(6 + TabIndex), {
    preview_content = tostring(CurrPageIndex > 0 and CurrPageIndex or 1),
    red_dot = self:_GetMainRedDot(TabRedDotTypeMap[TabIndex], CharUID)
  })
end

function c_UMG_AffinityUI_MainUI:OnTabSwitchClicked(DelegateID, TabIndex)
  local _, CurrPageIndex = self.AffinityMainUI:GetCurrentPageIndex()
  if TabIndex == CurrPageIndex then
    return
  end
  self.WidgetBP:StopAnimation(self.WidgetBP.Switch_In)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Switch_In)
  self:TabSwitchShow(TabIndex)
end

function c_UMG_AffinityUI_MainUI:InitScheduleItem()
  local ScheduleItem = self.WidgetBP.UMG_AffinityUI_GiftGiving_Schedule_Item_V2
  self.ScheduleControllerList = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.ScheduleControllerPath).New(self.ViewModel, self, ScheduleItem)
end

function c_UMG_AffinityUI_MainUI:InitLanguagePrompts()
  local PropmptsItem = self.WidgetBP.Propmpts
  self.LanguagePrompts = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.LanguagePromptsPath).New(self.ViewModel, self, PropmptsItem)
end

function c_UMG_AffinityUI_MainUI:UnInitScheduleItem()
  if self.ScheduleControllerList then
    self.ScheduleControllerList:OnDestruct()
    self.ScheduleControllerList = false
  end
end

function c_UMG_AffinityUI_MainUI:UnInitPropmpts()
  if self.LanguagePrompts then
    self.LanguagePrompts:OnDestruct()
  end
end

function c_UMG_AffinityUI_MainUI:GetLanguagePrompts()
  return self.LanguagePrompts
end

function c_UMG_AffinityUI_MainUI:SwitchPageShow(PageIndex, TabIndex)
  local RequestedTabIndex = TabIndex
  local TargetPage = self.SwitchPageWidgetList[PageIndex]
  local PageTitle = self.PageTitleList[PageIndex]
  local PrePageIndex, CurrPageIndex = self.AffinityMainUI:GetCurrentPageIndex()
  local PreTabIndex, CurrTabIndex = self.AffinityMainUI:GetCurrentTabIndex()
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] Main SwitchPageShow Start Page=%s RequestedTab=%s PrePage=%s CurrPage=%s PreTab=%s CurrTab=%s", tostring(PageIndex), tostring(RequestedTabIndex), tostring(PrePageIndex), tostring(CurrPageIndex), tostring(PreTabIndex), tostring(CurrTabIndex))
  local CurrPage = self.SwitchPageWidgetList[PrePageIndex]
  if 3 == PrePageIndex then
    CurrPage = self.SwitchTabWidgetList[PreTabIndex]
  end
  if -1 ~= CurrPageIndex and PrePageIndex == CurrPageIndex and -1 ~= PreTabIndex and TabIndex == PreTabIndex then
    _SP.Logger.LogFormat("[AffinityRead-DEBUG] Main SwitchPageShow SkipSamePage Page=%s RequestedTab=%s PreTab=%s", tostring(PageIndex), tostring(RequestedTabIndex), tostring(PreTabIndex))
    return
  end
  if 1 == PageIndex then
    self.WidgetBinding.Tab_Switch_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.HB_Date_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_AffinityUI_GiftGiving_Schedule_Item_V2_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_AffinityUI_GiftGiving_Schedule_Item2_V2_Visibility = UE.ESlateVisibility.Collapsed
  elseif 2 == PageIndex then
    self.WidgetBinding.Tab_Switch_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.HB_Date_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_AffinityUI_GiftGiving_Schedule_Item_V2_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_AffinityUI_GiftGiving_Schedule_Item2_V2_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self:RefreshScheduleItem2()
  else
    TabIndex = TabIndex or 1
    TargetPage = self.SwitchTabWidgetList[TabIndex]
    self.WidgetBinding.Tab_Switch_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.HB_Date_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_AffinityUI_GiftGiving_Schedule_Item_V2_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_AffinityUI_GiftGiving_Schedule_Item2_V2_Visibility = UE.ESlateVisibility.Collapsed
  end
  local bSwitchingReadSubTab = 3 == PageIndex and nil ~= TabIndex and PreTabIndex ~= TabIndex
  local bLeavingReadPage = 3 == PrePageIndex and 3 ~= PageIndex
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] Main SwitchPageShow FlushDecision Page=%s RequestedTab=%s ResolvedTab=%s PrePage=%s CurrPage=%s PreTab=%s SwitchSubTab=%s LeaveBigPage=%s", tostring(PageIndex), tostring(RequestedTabIndex), tostring(TabIndex), tostring(PrePageIndex), tostring(CurrPageIndex), tostring(PreTabIndex), tostring(bSwitchingReadSubTab), tostring(bLeavingReadPage))
  if bSwitchingReadSubTab or bLeavingReadPage then
    self:_FlushCurrentReadSubPage(PreTabIndex, bSwitchingReadSubTab and "SubTabSwitch" or "LeaveBigPage")
  end
  self:_FlushReadCtx()
  local CurWidget = self.TabList:GetEntryWidgetFromItem(PageIndex - 1)
  if CurWidget then
    CurWidget:MarkSelected(true)
  end
  local LastWidget = self.TabList:GetEntryWidgetFromItem(PrePageIndex - 1)
  if LastWidget then
    LastWidget:MarkSelected(false)
  end
  local SubPageLuaObject = false
  local SubPageSlot = false
  if TargetPage then
    local PageName = self.SwitchPageWidgetList[PageIndex]
    if 3 == CurrPageIndex then
      PageName = self.SwitchTabWidgetList[TabIndex]
      local ItemsNum = self.WidgetBP.Tab_Switch.List_Tab:GetItemsNum()
      for index = 1, ItemsNum do
        local Widget = self.WidgetBP.Tab_Switch.List_Tab:GetItemByIndex(index - 1)
        Widget:WBPSetSelect(index == CurrTabIndex)
      end
    end
    SubPageLuaObject = self.ViewModel:GetWidgetLuaObject(PageName)
    if SubPageLuaObject then
      self.WidgetBP.Slot_Detail:ClearChildren()
      SubPageSlot = _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_Detail, self.WidgetBP, self.ControllerID, SubPageLuaObject.WidgetBP, SubPageLuaObject.ControllerID)
      _SP.UIManager:SetCurrentNavigationChild(self.WidgetBP.Slot_Detail, SubPageLuaObject.WidgetBP, true)
    end
  end
  if CurrPage and TargetPage then
    self.ViewModel:CloseWidget(CurrPage)
    self.ViewModel:CloseWidget(TargetPage)
    self.ViewModel:OpenWidget(TargetPage)
  elseif TargetPage then
    self.ViewModel:CloseWidget(TargetPage)
    self.ViewModel:OpenWidget(TargetPage)
  end
  self.TargetPage = TargetPage
  if "UMG_AffinityUI_InformationDisplay_List_V2" == TargetPage then
  else
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false, false)
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_Character_WBP_Common_Title_Txt_Title_Text", PageTitle)
  self:_CaptureReadCtx(PageIndex)
end

function c_UMG_AffinityUI_MainUI:_FlushCurrentReadSubPage(TabIndex, Reason)
  local SubPageName = self.SwitchTabWidgetList[TabIndex]
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] Main FlushCurrentSubPage Reason=%s TabIndex=%s SubPage=%s", tostring(Reason), tostring(TabIndex), tostring(SubPageName))
  if not SubPageName then
    _SP.Logger.LogFormat("[AffinityRead-DEBUG] Main FlushCurrentSubPage SkipNoSubPage TabIndex=%s", tostring(TabIndex))
    return
  end
  local SubPageController = self.ViewModel:GetWidgetLuaObject(SubPageName)
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] Main FlushCurrentSubPage ControllerFound=%s HasFlush=%s SubPage=%s", tostring(nil ~= SubPageController), tostring(SubPageController and nil ~= SubPageController.FlushReadOnPageLeave), tostring(SubPageName))
  if SubPageController and SubPageController.FlushReadOnPageLeave then
    SubPageController:FlushReadOnPageLeave(Reason)
  end
end

function c_UMG_AffinityUI_MainUI:_CaptureReadCtx(PageIndex)
  local DetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  if not (DetailData and CharUID) or CharUID <= 0 then
    self._LastReadCtx = nil
    return
  end
  self._LastReadCtx = {
    CharUID = CharUID,
    PageIndex = PageIndex,
    Stage = DetailData.Stage or 0
  }
end

function c_UMG_AffinityUI_MainUI:_FlushReadCtx()
  local Ctx = self._LastReadCtx
  self._LastReadCtx = nil
  if not (Ctx and self.AffinityModule and Ctx.CharUID) or Ctx.CharUID <= 0 then
    return
  end
  if 1 == Ctx.PageIndex then
    self.AffinityModule:ReqReadStage(Ctx.CharUID, Ctx.Stage or 0)
  end
end

function c_UMG_AffinityUI_MainUI:OnSwitchCharacterShow()
  self:_FlushReadCtx()
  self:RefreshNameReveal()
  self:RefreshItemSelectionName()
  self:UpdateAffinityScheduleItemPanel()
  self:RefreshMainUIRedDots()
  local _, CurrPageIndex = self.AffinityMainUI:GetCurrentPageIndex()
  self:_CaptureReadCtx(CurrPageIndex)
  self:RefreshVerticalBox()
  self:RefreshMemoirBtn()
  self:RefreshScheduleItem2()
  local Item2Widget = self.WidgetBP.UMG_AffinityUI_GiftGiving_Schedule_Item2_V2
  Item2Widget:StopAnimation(Item2Widget.Common_In)
  Item2Widget:PlayAnimation(Item2Widget.Common_In)
  local IsUnlocked, IsRevealable, IsRevealed = self:GetAffinityState()
  if not IsRevealed and not IsUnlocked then
    self:PlayAnimation("Lock_In")
  end
  self:OnCharacterSelectionChanged()
end

function c_UMG_AffinityUI_MainUI:OnCharacterSelectionChanged()
  if not self.bMainUIShowing then
    return
  end
  local curCharacterUID = self.AffinityMainUI:GetTargetCharacterUID()
  for index, character_data in ipairs(self.FilterAndSortedCharacterDataList or {}) do
    local widget = self.MotiveCharacterUniFallView ~= nil and self.MotiveCharacterUniFallView:GetEntryWidgetFromItem(index - 1) or nil
    if nil ~= widget then
      local bSelect = character_data.UniqueID == curCharacterUID
      if widget.bSelect ~= bSelect then
        widget:NativeSetSelect(bSelect)
      end
    end
  end
  if nil ~= self.HeadIconList then
    for index, character_data in ipairs(self.AffinityMainUI:GetCharacterDataList()) do
      local widget = self.HeadIconList:GetEntryWidgetFromItem(index - 1)
      if nil ~= widget then
        self:UpdateHeadWidgetSelectByID(widget, character_data.UniqueID == curCharacterUID, nil, index)
      end
    end
  end
end

function c_UMG_AffinityUI_MainUI:RefreshMainUIRedDots()
  self:UnRegisterAllMainUIRedDots()
  self:UpdateCharacterListRedDotIndicator()
  if not self.RedDotUIModule then
    return
  end
  local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  
  local function _RegisterCharacterListRedDot(RedDotWidget)
    if not RedDotWidget then
      return
    end
    self.MainUIRedDotRegIDs[#self.MainUIRedDotRegIDs + 1] = self.RedDotUIModule:RegisterRedDotWidget(RedDotType.Affinity_CharacterList, RedDotWidget, nil)
  end
  
  local TopCharacter = self.WidgetBP.UMG_Common_Top_Character
  _RegisterCharacterListRedDot(TopCharacter and TopCharacter.Btn_View and TopCharacter.Btn_View.UMG_Common_RedDot)
  local MobileCharacterTab = self.WidgetBP.UMG_Common_Tab_Character_Mobile
  _RegisterCharacterListRedDot(MobileCharacterTab and MobileCharacterTab.UMG_Common_Btn_CircleL and MobileCharacterTab.UMG_Common_Btn_CircleL.UMG_Common_RedDot)
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  if not CharUID or CharUID <= 0 then
    return
  end
  if self.TabList then
    for i = 1, 3 do
      local TabWidget = self.TabList:GetEntryWidgetFromItem(i - 1)
      self:_RegisterMainUITabRedDot(i, TabWidget, CharUID)
    end
  end
  local SubTabConfigByIndex = {
    RedDotType.Affinity_IntelTab,
    RedDotType.Affinity_VoiceTab
  }
  local SubTabList = self.WidgetBP.Tab_Switch and self.WidgetBP.Tab_Switch.List_Tab
  if SubTabList then
    for i = 1, #SubTabConfigByIndex do
      local TabWidget = SubTabList:GetItemByIndex(i - 1)
      local RedDotWidget = TabWidget and TabWidget.UMG_Common_RedDot
      if RedDotWidget then
        self.MainUIRedDotRegIDs[#self.MainUIRedDotRegIDs + 1] = self.RedDotUIModule:RegisterRedDotWidget(SubTabConfigByIndex[i], RedDotWidget, CharUID)
      end
    end
  end
  local AppointmentRedDotWidget = self.WidgetBP.Btn_Date and self.WidgetBP.Btn_Date.UMG_Common_RedDot
  if AppointmentRedDotWidget then
    self.MainUIRedDotRegIDs[#self.MainUIRedDotRegIDs + 1] = self.RedDotUIModule:RegisterRedDotWidget(RedDotType.Affinity_AppointmentEntry, AppointmentRedDotWidget, CharUID)
  end
  local GiftRedDotWidget = self.WidgetBP.Gift and self.WidgetBP.Gift.UMG_Common_RedDot
  if GiftRedDotWidget then
    self.MainUIRedDotRegIDs[#self.MainUIRedDotRegIDs + 1] = self.RedDotUIModule:RegisterRedDotWidget(RedDotType.Affinity_RomanticDateEntry, GiftRedDotWidget, CharUID)
  end
  local SetUpRedDot = self.WidgetBP.Come and self.WidgetBP.Come.UMG_Common_RedDot
  if SetUpRedDot then
    self.MainUIRedDotRegIDs[#self.MainUIRedDotRegIDs + 1] = self.RedDotUIModule:RegisterRedDotWidget(RedDotType.Affinity_AssistantEntry, SetUpRedDot, nil)
  end
  local MemoirRedDotWidget = self.WidgetBP.Btn_Memory and self.WidgetBP.Btn_Memory.UMG_Common_RedDot
  if MemoirRedDotWidget then
    self.MainUIRedDotRegIDs[#self.MainUIRedDotRegIDs + 1] = self.RedDotUIModule:RegisterRedDotWidget(RedDotType.Affinity_MemoirEntry, MemoirRedDotWidget, CharUID)
  end
  local InviteRedDotWidget = self.WidgetBP.Btn_Invite and self.WidgetBP.Btn_Invite.UMG_Common_RedDot
  if InviteRedDotWidget then
    self.MainUIRedDotRegIDs[#self.MainUIRedDotRegIDs + 1] = self.RedDotUIModule:RegisterRedDotWidget(RedDotType.Affinity_InviteEntry, InviteRedDotWidget, CharUID)
  end
end

function c_UMG_AffinityUI_MainUI:_GetCharacterListRedDotIndicator()
  if not self.ViewModel or not self.ViewModel.GetWidgetLuaObjectByUserWidget then
    return nil
  end
  local IndicatorWidget
  local TopCharacter = self.WidgetBP and self.WidgetBP.UMG_Common_Top_Character
  local CharacterTab = TopCharacter and TopCharacter.UMG_Common_Character_Tab_PC
  IndicatorWidget = CharacterTab and CharacterTab.UMG_RedDotIndicator_Horizontal
  if not IndicatorWidget then
    return nil
  end
  return self.ViewModel:GetWidgetLuaObjectByUserWidget(IndicatorWidget)
end

function c_UMG_AffinityUI_MainUI:UpdateCharacterListRedDotIndicator()
  local RedDotIndicatorController = self:_GetCharacterListRedDotIndicator()
  if not RedDotIndicatorController then
    return
  end
  RedDotIndicatorController:CleanRedDot()
  local CharacterDataList = self.CharacterDataList
  if type(CharacterDataList) ~= "table" or 0 == #CharacterDataList then
    return
  end
  local CharacterRedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_Character
  for Index, CharacterData in ipairs(CharacterDataList) do
    if CharacterData and CharacterData.UniqueID then
      RedDotIndicatorController:AddEntryRedDotInfo(CharacterRedDotType, Index - 1, CharacterData.UniqueID)
    end
  end
  RedDotIndicatorController:UpdateRedDot()
end

function c_UMG_AffinityUI_MainUI:CleanCharacterListRedDotIndicator()
  local RedDotIndicatorController = self:_GetCharacterListRedDotIndicator()
  if RedDotIndicatorController then
    RedDotIndicatorController:CleanRedDot()
  end
end

function c_UMG_AffinityUI_MainUI:_RegisterMainUITabRedDot(TabIndex, TabWidget, CharacterUID)
  self:_UnRegisterMainUITabRedDot(TabIndex)
  if not self.bMainUIShowing or not self.RedDotUIModule then
    return
  end
  local RedDotWidget = TabWidget and TabWidget.UMG_Common_RedDot
  if not RedDotWidget then
    return
  end
  local CharUID = CharacterUID
  if not CharUID or CharUID <= 0 then
    CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  end
  if not CharUID or CharUID <= 0 then
    return
  end
  local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local TabConfigByIndex = {
    RedDotType.Affinity_BaseInfoTab,
    RedDotType.Affinity_RewardTab,
    RedDotType.Affinity_IntelVoiceTab
  }
  local ConfigType = TabConfigByIndex[TabIndex]
  if not ConfigType then
    return
  end
  self.MainUITabRedDotRegIDs[TabIndex] = self.RedDotUIModule:RegisterRedDotWidget(ConfigType, RedDotWidget, CharUID)
end

function c_UMG_AffinityUI_MainUI:_UnRegisterMainUITabRedDot(TabIndex)
  local RegID = self.MainUITabRedDotRegIDs[TabIndex]
  if RegID and self.RedDotUIModule then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
  end
  self.MainUITabRedDotRegIDs[TabIndex] = nil
end

function c_UMG_AffinityUI_MainUI:UnRegisterAllMainUIRedDots()
  if self.RedDotUIModule then
    for _, RegID in ipairs(self.MainUIRedDotRegIDs) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
    end
    for _, RegID in pairs(self.MainUITabRedDotRegIDs) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
    end
  end
  self.MainUIRedDotRegIDs = {}
  self.MainUITabRedDotRegIDs = {}
end

function c_UMG_AffinityUI_MainUI:RegisterHeadIconRedDot(ItemIndex, Widget, CharacterUID)
  self:UnRegisterHeadIconRedDot(ItemIndex)
  if not (self.RedDotUIModule and CharacterUID) or CharacterUID <= 0 then
    return
  end
  local RedDotWidget = Widget and Widget.UMG_Common_RedDot
  if RedDotWidget then
    self.HeadIconRedDotRegIDs[ItemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_Character, RedDotWidget, CharacterUID)
  end
end

function c_UMG_AffinityUI_MainUI:UnRegisterHeadIconRedDot(ItemIndex)
  local RegID = self.HeadIconRedDotRegIDs[ItemIndex]
  if self.RedDotUIModule and RegID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
  end
  self.HeadIconRedDotRegIDs[ItemIndex] = nil
end

function c_UMG_AffinityUI_MainUI:UnRegisterAllHeadIconRedDots()
  if self.RedDotUIModule then
    for _, RegID in pairs(self.HeadIconRedDotRegIDs) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
    end
  end
  self.HeadIconRedDotRegIDs = {}
end

function c_UMG_AffinityUI_MainUI:OnOpenCharacterList()
  self:SetCharacterVisibleState(true)
  self.bSortOpen = false
  self:SwitchSortPanel()
  local sortType, _ = self.AffinityMainUI:GetCharacterSortInfo()
  local sortTransList = self.ParentSubModule.SubModuleConfig.SortTransList
  self:SetWidgetLuaBindingLocalizedText("UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Sort_Txt_Option_Text", sortTransList[sortType])
  self.WidgetBP.UMG_Common_Top_Character.WBP_Common_Btn_CloseGroup:WBPSetType_Static(1)
  self:RefreshItemSelectionName()
  self:RefreshCharacterList()
  self:RefreshSortBtn()
  _SP.UIManager:SwitchFocus(self.WidgetBP.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2, false)
end

function c_UMG_AffinityUI_MainUI:FindCharacterInAffinityMainAvatarList(CharacterId)
  if not (CharacterId and self.HeadIconList and self.AffinityMainUI and self.AffinityModule) or not self.CharacterDataList then
    return nil
  end
  local AffinityData = self.AffinityModule:GetAffinityDataByCharacterID(CharacterId)
  if not AffinityData then
    return nil
  end
  for ItemIndex = 1, #self.CharacterDataList do
    local CharacterData = self.AffinityMainUI:GetCharacterDataByIndex(ItemIndex)
    if CharacterData and CharacterData.UniqueID == AffinityData.UniqueID then
      self.HeadIconList:BP_ScrollItemIntoView(ItemIndex - 1)
      return self.HeadIconList:GetEntryWidgetFromItem(ItemIndex - 1)
    end
  end
  return nil
end

function c_UMG_AffinityUI_MainUI:OnMotiveCharacterUniFallViewInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  self:BindMotiveCharacterUniFallViewEvents(ItemIndex, Widget)
  local CharacterDataSystem = self:GetCharacterDataSystem()
  local _, FilterAndSortedCharacterDataList, UniqueID2IndexMap = self.AffinityMainUI:GetFilterAndSortedCharacterDataList()
  self.FilterAndSortedCharacterDataList = FilterAndSortedCharacterDataList
  self.UniqueID2IndexMap = UniqueID2IndexMap
  local CharacterData = FilterAndSortedCharacterDataList[ItemIndex]
  if CharacterDataSystem then
    if not CharacterData then
      _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI CharacterData is nil, ItemIndex:%s", tostring(ItemIndex))
      return
    end
    local CharacterDetailData = self.AffinityMainUI:GetAffinityCharacterDetailData(CharacterData.UniqueID) or {}
    local RoleBaseInfo = CharacterDataSystem:GetCharacterBaseInfo(CharacterData.UniqueID)
    local Level = CharacterData.AffinityLevel
    local ElementType = RoleBaseInfo.Element_Type
    local ItemID = self.CharacterTable[CharacterData.CharacterID].ItemID
    local Stage = CharacterDetailData.Stage or 1
    local LevelText = string.format("<img id=\"%s\"/>%s%s", self.Stage2RichText[Stage], _SP.MultiLanguageManager:GetLanguageTransData(1000012134), Level)
    _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, ItemID, LevelText, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
    local IconPath = self.PlayerDetailDataModule:GetCharacterCardIcon(CharacterData.UniqueID)
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget.ItemContent, "Img_Item")
    local ElementPath = self.ElementTable[ElementType].ElementIconColor
    self.IconLoader:LoadIcon(ElementPath, self, self.LoadElementIcon, Widget)
    local CornerGroup = Widget.Slot_CornerGroup:GetActiveChildWidget()
    if CornerGroup then
      CornerGroup.Img_InFormation:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    Widget:NativeSetPlayAnimation(false)
    Widget:NativeSetSelect(self.AffinityMainUI:GetTargetCharacterUID() == CharacterData.UniqueID)
    self:RegisterMotiveCharRedDot(ItemIndex, Widget, CharacterData.UniqueID)
    Widget:PlayAnimation(Widget.List_In)
    _SP.UIManager:SetNavigationContextId(Widget, 2, false, false)
  else
    _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI CharacterDataSystem is nil")
  end
end

function c_UMG_AffinityUI_MainUI:RegisterMotiveCharRedDot(ItemIndex, Widget, CharacterUID)
  self:UnRegisterMotiveCharRedDot(ItemIndex)
  if not self.RedDotUIModule then
    return
  end
  local RedDotWidget = Widget and Widget.RedDot
  if RedDotWidget and CharacterUID then
    self.MotiveCharRedDotRegIDs[ItemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_Character, RedDotWidget, CharacterUID)
  end
end

function c_UMG_AffinityUI_MainUI:UnRegisterMotiveCharRedDot(ItemIndex)
  if self.RedDotUIModule and self.MotiveCharRedDotRegIDs[ItemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.MotiveCharRedDotRegIDs[ItemIndex])
    self.MotiveCharRedDotRegIDs[ItemIndex] = nil
  end
end

function c_UMG_AffinityUI_MainUI:UnRegisterAllMotiveCharRedDot()
  if self.RedDotUIModule then
    for _, RegID in pairs(self.MotiveCharRedDotRegIDs) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
    end
  end
  self.MotiveCharRedDotRegIDs = {}
end

function c_UMG_AffinityUI_MainUI:OnMotiveCharacterUniFallViewReleased(DelegateID, Index, Widget)
  self:UnBindMotiveCharacterUniFallViewEvents(Index + 1)
  self:UnRegisterMotiveCharRedDot(Index + 1)
end

function c_UMG_AffinityUI_MainUI:OnMotiveCharacterUniFallViewInitFinished()
  self:OnCharacterSelectionChanged()
end

function c_UMG_AffinityUI_MainUI:OnFilterMenuOptionUniFallViewInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local TypeTextIDMap = self.ParentSubModule.SubModuleConfig.SortTransList
  self:BindFilterMenuOptionUniFallViewEvents(ItemIndex, Widget)
  local TypeText = TypeTextIDMap[ItemIndex]
  if TypeText then
    if type(TypeText) == "string" then
      Widget.Txt_Option:SetText(TypeText)
    elseif type(TypeText) == "number" then
      Widget.Txt_Option:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TypeText))
    end
  end
  Widget:NativeSetState(0)
  local sortType, _ = self.AffinityMainUI:GetCharacterSortInfo()
  Widget.CheckBox_Single:NativeSetActive(ItemIndex == sortType)
end

function c_UMG_AffinityUI_MainUI:OnFilterMenuOptionUniFallViewReleased(DelegateID, Index, Widget)
  self:UnBindFilterMenuOptionUniFallViewEvents(Index + 1)
end

function c_UMG_AffinityUI_MainUI:OnFilterMenuOptionUniFallViewInitFinished()
end

function c_UMG_AffinityUI_MainUI:LoadElementIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  local FinalWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
  if FinalWidget then
    FinalWidget.Img_Attribute:SetBrushFromTexture(Texture)
  end
end

function c_UMG_AffinityUI_MainUI:OnLoadIcon(IconObject, ImgWidget, ImgWidgetIconName)
  if not IconObject then
    return
  end
  if ImgWidget[ImgWidgetIconName] then
    ImgWidget[ImgWidgetIconName]:SetBrushFromTexture(IconObject)
  end
end

function c_UMG_AffinityUI_MainUI:BindMotiveCharacterUniFallViewEvents(ItemIndex, Widget)
  self:UnBindMotiveCharacterUniFallViewEvents(ItemIndex)
  self.MotiveCharacterUniFallViewBindings[ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnMotiveCharacterClicked, ItemIndex)
  }
end

function c_UMG_AffinityUI_MainUI:UnBindMotiveCharacterUniFallViewEvents(ItemIndex)
  local MotiveCharacterBinding = self.MotiveCharacterUniFallViewBindings[ItemIndex]
  if _SP.SPUtil.CountTableNum(MotiveCharacterBinding) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(MotiveCharacterBinding.OnClicked)
  end
  self.MotiveCharacterUniFallViewBindings[ItemIndex] = nil
end

function c_UMG_AffinityUI_MainUI:OnMotiveCharacterClicked(DelegateID, ItemIndex)
  local FilterAndSortedCharacterDataList = self.FilterAndSortedCharacterDataList
  local CharacterData = FilterAndSortedCharacterDataList[ItemIndex]
  local PrevCharacterUID = self.AffinityMainUI:GetTargetCharacterUID()
  if CharacterData then
    local bSwitched = CharacterData.UniqueID ~= PrevCharacterUID
    local PrevDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
    local PrevCharacterID = PrevDetailData and PrevDetailData.CharacterID or 0
    self.AffinityMainUI:SetCurrentCharacterUID(CharacterData.UniqueID)
    if bSwitched then
      local CharUID = self.AffinityMainUI:GetTargetCharacterUID()
      self:_ReportMain("6", {
        fav_character_id_before = PrevCharacterID,
        red_dot = self:_GetMainRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_Character, CharUID)
      })
    end
  end
end

function c_UMG_AffinityUI_MainUI:BindEvent_UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Btn_Close_OnClicked()
  self:BindEvent_UMG_Common_Top_Character_WBP_Common_Btn_CloseGroup_ButtonClickedEvent(false)
end

function c_UMG_AffinityUI_MainUI:BindEvent_UMG_Common_Top_Character_WBP_Common_Btn_CloseGroup_ButtonClickedEvent(bCloseByExitKey)
  self:_ReportMain(bCloseByExitKey and "16" or "15")
  if bCloseByExitKey then
    _SP.AudioUtil.PlayAudioAt2DSync(14012)
  end
  local CloseBtnType = self.WidgetBP.UMG_Common_Top_Character.WBP_Common_Btn_CloseGroup.Type
  if 1 == CloseBtnType then
    self:SetCharacterVisibleState(false)
  elseif self.AffinityMainUI then
    self.AffinityMainUI:TryExitSystem()
  end
end

function c_UMG_AffinityUI_MainUI:BindEvent_UMG_Common_Top_Character_UMG_Common_Btn_Information_ButtonClickedEvent()
  self:_ReportMain("5")
  local FeatureInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatureInfoModule then
    FeatureInfoModule:ShowFeatureInfo("Affinity")
  end
end

function c_UMG_AffinityUI_MainUI:BindFilterMenuOptionUniFallViewEvents(ItemIndex, Widget)
  self:UnBindFilterMenuOptionUniFallViewEvents(ItemIndex)
  self.FilterMenuOptionUniFallViewBindings[ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnFilterMenuOptionClicked, ItemIndex)
  }
end

function c_UMG_AffinityUI_MainUI:UnBindFilterMenuOptionUniFallViewEvents(ItemIndex)
  local FilterMenuOptionBinding = self.FilterMenuOptionUniFallViewBindings[ItemIndex]
  if _SP.SPUtil.CountTableNum(FilterMenuOptionBinding) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(FilterMenuOptionBinding.OnClicked)
  end
  self.FilterMenuOptionUniFallViewBindings[ItemIndex] = nil
end

function c_UMG_AffinityUI_MainUI:OnFilterMenuOptionClicked(DelegateID, Index)
  local sortType, _ = self.AffinityMainUI:GetCharacterSortInfo()
  if sortType == Index then
    return
  end
  self.AffinityMainUI:SetCharacterSortType(Index)
  self.bSortOpen = not self.bSortOpen
  self:SwitchSortPanel()
  local sortTransList = self.ParentSubModule.SubModuleConfig.SortTransList
  self:SetWidgetLuaBindingLocalizedText("UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Sort_Txt_Option_Text", sortTransList[Index])
  self:RefreshCharacterList()
end

function c_UMG_AffinityUI_MainUI:_GetCommonCharacterFilterPopup()
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    local PopupDialogWidgetBP = Popup.ViewModel:GetWidgetBlueprintObject("UMG_Common_Character_Filter")
    return PopupDialogWidgetBP
  end
end

function c_UMG_AffinityUI_MainUI:BindEvent_UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Filter_ButtonClickedEvent()
  local ParamData = {
    EntryType = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Affinity,
    LuaObject = self,
    Function = self.CharFilter_CallBack
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterFilterUI", ParamData)
end

function c_UMG_AffinityUI_MainUI:BindEvent_UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Sort_ButtonClickedEvent()
  self.bSortOpen = not self.bSortOpen
  self:SwitchSortPanel()
end

function c_UMG_AffinityUI_MainUI:SwitchSortPanel()
  local Filter_Menu_Group = self.WidgetBP.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2.Filter_Menu_Group
  local Filter_Char = self.WidgetBP.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2.Filter_Char
  if self.bSortOpen then
    Filter_Menu_Group:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Filter_Menu_Group.List_Option:BP_ResetItems(3)
    self.WidgetBinding.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Sort_bActive = true
    _SP.UIManager:SwitchFocus(Filter_Menu_Group)
  else
    Filter_Menu_Group:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBinding.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Sort_bActive = false
    _SP.UIManager:SwitchFocus(Filter_Char.WBP_Common_Sort)
  end
end

function c_UMG_AffinityUI_MainUI:BindEvent_UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  local _, CurrSortOrder = self.AffinityMainUI:GetCharacterSortInfo()
  local TargetSortOrder = CurrSortOrder % 2 + 1
  self.AffinityMainUI:SetCharacterSortOrder(TargetSortOrder)
  self:RefreshCharacterList()
  self:RefreshSortBtn()
end

function c_UMG_AffinityUI_MainUI:SwitchInfoTip(Index)
  if -1 ~= Index then
    self.WidgetBinding.UMG_AffinityUI_Information_Panel_Button_Click_Visibility = UE.ESlateVisibility.Visible
  else
    self.WidgetBinding.UMG_AffinityUI_Information_Panel_Button_Click_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_AffinityUI_MainUI:BindEvent_UMG_AffinityUI_Information_Panel_Button_Click_OnClicked()
  self.AffinityMainUI:SetSelectedIntelligenceItemIndex(-1)
end

function c_UMG_AffinityUI_MainUI:CloseInfoTipByHandle()
end

function c_UMG_AffinityUI_MainUI:CharFilter_CallBack()
  self:RefreshCharacterList()
end

function c_UMG_AffinityUI_MainUI:OnConfirmClick()
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    _SP.Logger.LogWarn("[AffinityUI] c_UMG_AffinityUI_MainUI:OnConfirmClick CurrDetailData is nil")
    return
  end
  self.AffinityModule:GiftTransmitFromMainUI(CurrDetailData.CharacterID)
end

function c_UMG_AffinityUI_MainUI:OnCancelClick()
end

function c_UMG_AffinityUI_MainUI:_ShowGiftPopup(CharacterID, ContentID)
  local CharacterConfig = self.CharacterTable[CharacterID]
  if not CharacterConfig then
    _SP.Logger.LogWarn("[AffinityUI] c_UMG_AffinityUI_MainUI:_ShowGiftPopup CharacterConfig is nil CharacterID:%d", CharacterID)
    return
  end
  local CharacterNameID = CharacterConfig.Name
  local CharacterName = _SP.MultiLanguageManager:GetLanguageTransData(CharacterNameID or 0)
  local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(nil, CharacterNameID)
  if bHasTranslated then
    CharacterName = TransContent
  end
  local FormattedContent = string.gsub(_SP.MultiLanguageManager:GetLanguageTransData(ContentID), "{0}", CharacterName)
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil == PopupModule then
    return
  end
  local Popup = PopupModule:GetSubModuleSystem("PopupSystem")
  if Popup then
    local Args = {
      title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014),
      content = FormattedContent,
      confirmCallBack = self.OnConfirmClick,
      cancelCallBack = self.OnCancelClick,
      luaObject = self
    }
    Popup:OnOpenDialog(Args)
  end
end

function c_UMG_AffinityUI_MainUI:UpdateAffinityScheduleItemPanel()
  if self.ScheduleControllerList then
    self.ScheduleControllerList:RefreshPanel()
  end
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    return
  end
  local PBAffinity = CurrDetailData.AffinityExp / CurrDetailData.AffinityLevelMaxExp
  if CurrDetailData.bMaxLevel then
    PBAffinity = 1
  end
  self:SetWidgetLuaBindingValue("UMG_AffinityUI_GiftGiving_Schedule_Item_V2_PB_Affinity_Percent", PBAffinity)
  self:SetWidgetLuaBindingValue("UMG_AffinityUI_GiftGiving_Schedule_Item2_V2_PB_Affinity_Percent", PBAffinity)
  local CharacterName = _SP.MultiLanguageManager:GetLanguageTransData(CurrDetailData.CharacterNameRevealed or 0)
  local IsUnlocked, IsRevealable, IsRevealed = self:GetAffinityState()
  if not IsRevealed and not IsUnlocked then
    local CharacterNameID = CurrDetailData.CharacterName
    CharacterName = _SP.MultiLanguageManager:GetLanguageTransData(CharacterNameID or 0)
    local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(nil, CharacterNameID)
    if bHasTranslated then
      CharacterName = TransContent
    end
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Top_Character_WBP_Common_Title_Txt_System_Text", CharacterName)
end

function c_UMG_AffinityUI_MainUI:RefreshNameReveal()
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    return
  end
  local curCharacterID = CurrDetailData.CharacterID
  local IsUnlocked, IsRevealable, IsRevealed = self:GetAffinityState()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
  self.WidgetBP:StopAnimation(self.WidgetBP.Common_Out)
  if IsRevealable then
    self:PlayUnlockedAnim()
  elseif IsRevealed or IsUnlocked then
    self.WidgetBinding.Panel_NameReveal_Visibility = UE.ESlateVisibility.Collapsed
    if self.IsCharacter then
      self.WidgetBinding.Panel_UnLock_Visibility = UE.ESlateVisibility.Collapsed
    else
      self.WidgetBinding.Panel_UnLock_Visibility = UE.ESlateVisibility.Visible
    end
    self.WidgetBinding.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_Visibility = UE.ESlateVisibility.Visible
    self.WidgetBinding.UMG_CharacterShow_Tab_UniFallView_TabL_Visibility = UE.ESlateVisibility.Visible
    self.WidgetBinding.Btn_Ok_Visibility = UE.ESlateVisibility.Collapsed
    self:UpdateAffinityScheduleItemPanel()
  else
    if self.IsCharacter then
      self.WidgetBinding.Panel_NameReveal_Visibility = UE.ESlateVisibility.Collapsed
    else
      self.WidgetBinding.Panel_NameReveal_Visibility = UE.ESlateVisibility.Visible
    end
    self.WidgetBinding.Panel_UnLock_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_CharacterShow_Tab_UniFallView_TabL_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Btn_Ok_Visibility = UE.ESlateVisibility.Visible
    local UnlockText = ""
    local ConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, curCharacterID)
    local MaskID = ConfigRow and ConfigRow.RevealID
    if MaskID then
      local TextInfos = self.SM_NameMask:GetUnlockConditionTextsByMaskID(MaskID)
      if TextInfos then
        TextInfos = TextInfos[1]
        UnlockText = TextInfos.Text
      end
    end
    self:SetWidgetLuaBindingLocalizedText("RichText_NameReveal_Level_Text", 1030000305, nil, UnlockText)
  end
end

function c_UMG_AffinityUI_MainUI:PlayUnlockedAnim()
  self.WidgetBinding.Panel_UnLock_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_CharacterShow_Tab_UniFallView_TabL_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Panel_NameReveal_Visibility = UE.ESlateVisibility.Visible
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "Unlock",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward,
      RestoreState = false
    },
    LuaObject = self,
    Callback = self.RefreshNameReveal
  }
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local curCharacterID = CurrDetailData.CharacterID
  local ConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, curCharacterID)
  local MaskID = ConfigRow and ConfigRow.RevealID
  if MaskID then
    self.SM_NameMask:ReqTextMaskReveal({MaskID})
    self.AffinityModule:MarkCharacterAffinityRevealRedDotRead(curCharacterID)
  end
end

function c_UMG_AffinityUI_MainUI:RefreshCharacterList()
  local _, FilterAndSortedCharacterDataList, UniqueID2IndexMap = self.AffinityMainUI:GetFilterAndSortedCharacterDataList()
  self.FilterAndSortedCharacterDataList = FilterAndSortedCharacterDataList
  self.UniqueID2IndexMap = UniqueID2IndexMap
  local DataNum = _SP.SPUtil.CountTableNum(FilterAndSortedCharacterDataList)
  self.WidgetBinding.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_SidePopup_ItemList_Visibility = 0 == DataNum and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self.MotiveCharacterUniFallView:BP_ResetItems(_SP.SPUtil.CountTableNum(FilterAndSortedCharacterDataList))
end

function c_UMG_AffinityUI_MainUI:RefreshSortBtn()
  local _, SortOrder = self.AffinityMainUI:GetCharacterSortInfo()
  local Filter_Char = self.WidgetBP.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2.Filter_Char
  if Filter_Char then
    if SortOrder == self.AffinityMainUI.ECharacterSortOrder.Ascending then
      Filter_Char.WBP_Common_Reverse_Cell:WBPSetState(0)
    elseif SortOrder == self.AffinityMainUI.ECharacterSortOrder.Descending then
      Filter_Char.WBP_Common_Reverse_Cell:WBPSetState(1)
    end
  end
end

function c_UMG_AffinityUI_MainUI:RefreshVerticalBox()
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    _SP.Logger.LogError("c_UMG_AffinityUI_Date_Location_Screen:RefreshUI CurrDetailData is nil.")
    return
  end
  local curCharacterID = CurrDetailData.CharacterID
  self:SetWidgetLuaBindingLocalizedText("Btn_Date_Text_Normal_Text", 1951000121)
  self:SetWidgetLuaBindingLocalizedText("Btn_Date_Text_Coming_Text", 1951000121)
  self:SetWidgetLuaBindingLocalizedText("Btn_Date_Text_Soon_Text", 1951000152)
  local DateIconPath = "/Game/UI/Common/Atlas/Icon/AffinityUI/Icon/T_AffinityUI_Icon_Date.T_AffinityUI_Icon_Date"
  local BtnDate = self.WidgetBP.Btn_Date
  self.IconLoader:LoadIcon(DateIconPath, self, self.OnLoadIcon, BtnDate, "Img_NormalIcon")
  local List = self.AffinityModule:GetAppointmentListByCharacterID(curCharacterID)
  if not List or 0 == #List then
    self.WidgetBinding.Btn_Date_Panel_Coming_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Btn_Date_Panel_Normal_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.Btn_Date_Panel_Coming_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Btn_Date_Panel_Normal_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  local Come = self.WidgetBP.Come
  Come.Text_Enter:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000005))
  local TravelIconPath = "/Game/UI/Common/Atlas/Icon/AffinityUI/Icon/T_AffinityUI_Icon_Invite.T_AffinityUI_Icon_Invite"
  self.IconLoader:LoadIcon(TravelIconPath, self, self.OnLoadIcon, self.WidgetBP.Come, "Img_Icon")
  local Gift = self.WidgetBP.Gift
  Gift.Text_Enter:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000123))
  local GiftIconPath = "/Game/UI/Common/Atlas/Icon/AffinityUI/Icon/T_AffinityUI_Icon_Colleague.T_AffinityUI_Icon_Colleague"
  self.IconLoader:LoadIcon(GiftIconPath, self, self.OnLoadIcon, self.WidgetBP.Gift, "Img_Icon")
  local Invite = self.WidgetBP.Btn_Invite
  Invite.Text_Invite:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000187))
  local BtnGift = self.WidgetBP.Btn_Gift
  BtnGift.Text_Gift:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000006))
end

function c_UMG_AffinityUI_MainUI:RefreshMemoirBtn()
  local BtnMemory = self.WidgetBP.Btn_Memory
  BtnMemory:SetVisibility(UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingLocalizedText("Btn_Memory_Text_Normal_Text", 1951000122)
  self:SetWidgetLuaBindingLocalizedText("Btn_Memory_Text_Coming_Text", 1951000122)
  self:SetWidgetLuaBindingLocalizedText("Btn_Memory_Text_Soon_Text", 1951000152)
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    _SP.Logger.LogError("c_UMG_AffinityUI_Date_Location_Screen:RefreshUI CurrDetailData is nil.")
    return
  end
  local MemoirIconPath = "/Game/UI/Common/Atlas/Icon/AffinityUI/Icon/T_AffinityUI_Icon_Memoir.T_AffinityUI_Icon_Memoir"
  self.IconLoader:LoadIcon(MemoirIconPath, self, self.OnLoadIcon, BtnMemory, "Img_NormalIcon")
  self.WidgetBinding.Btn_Memory_Panel_Coming_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_Memory_Panel_Normal_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_AffinityUI_MainUI:GetCharacterDataSystem()
  if not self.CharacterDataSystem and self.PlayerDetailDataModule then
    self.CharacterDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  end
  return self.CharacterDataSystem
end

function c_UMG_AffinityUI_MainUI:_ReportMain(ButtonName, ExtraParams)
  self.AffinityMainUI:ReportMainClick(ButtonName, ExtraParams)
end

function c_UMG_AffinityUI_MainUI:_GetMainRedDot(ConfigType, DynamicId)
  if not self.RedDotUIModule or not ConfigType then
    return "0"
  end
  return self.RedDotUIModule:IsRedDotActive(ConfigType, DynamicId) and "1" or "0"
end

function c_UMG_AffinityUI_MainUI:BindEvent_Come_Btn_Click_OnClicked()
  self:_ReportMain("1", {
    red_dot = self:_GetMainRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_AssistantEntry, nil)
  })
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    _SP.Logger.LogWarn("[AffinityUI] c_UMG_AffinityUI_MainUI:BindEvent_Btn_Invite_Btn_Click_OnClicked CurrDetailData is nil")
    return
  end
  self.AffinityMainUI:SetAssistantCharacterID(CurrDetailData.CharacterID)
  self.ViewModel:OpenWidget("UMG_AffinityUI_SetUp")
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_AffinityUI_MainUI:BindEvent_Btn_Gift_Btn_Click_OnClicked()
  self:_ReportMain("4")
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    _SP.Logger.LogWarn("[AffinityUI] c_UMG_AffinityUI_MainUI:BindEvent_GiftBtn CurrDetailData is nil")
    return
  end
  local CharacterID = CurrDetailData.CharacterID
  if self.AffinityModule:CheckAndShowNpcOccupied(CharacterID) then
    return
  end
  local SMC = self.AffinityModule.SubModuleConfig
  local AffinityData = self.AffinityModule:GetAffinityDataByCharacterID(CharacterID)
  local bAssigned = AffinityData and AffinityData.AssistantPos > 0
  local ContentID = bAssigned and SMC.GiftConfirmDialogAssignedID or SMC.GiftConfirmDialogNotAssignedID
  self:_ShowGiftPopup(CharacterID, ContentID)
end

function c_UMG_AffinityUI_MainUI:BindEvent_Gift_Btn_Click_OnClicked()
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  self:_ReportMain("0", {
    red_dot = self:_GetMainRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_RomanticDateEntry, CharUID)
  })
  local CharacterUID = self.AffinityMainUI:GetCurrentCharacterUID()
  self.AffinityModule:ReqEnterRomanticDate(CharacterUID, "UI")
end

function c_UMG_AffinityUI_MainUI:BindEvent_Btn_Date_Btn_Normal_OnClicked()
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    _SP.Logger.LogError("c_UMG_AffinityUI_Date_Location_Screen:RefreshUI CurrDetailData is nil.")
    return
  end
  local curCharacterID = CurrDetailData.CharacterID
  local List = self.AffinityModule:GetAppointmentListByCharacterID(curCharacterID)
  if not List or 0 == #List then
    self:OnClick_ShowToast(1951000167)
    return
  end
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  self:_ReportMain("3", {
    red_dot = self:_GetMainRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_AppointmentEntry, CharUID)
  })
  self.ViewModel:OpenWidget("UMG_AffinityUI_Date_Location_Screen_V2")
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_AffinityUI_MainUI:BindEvent_Btn_Memory_Btn_Normal_OnClicked()
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  self:_ReportMain("2", {
    red_dot = self:_GetMainRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_MemoirEntry, CharUID)
  })
  self.ViewModel:OpenWidget("UMG_AffinityUI_Memoir_Screen")
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_AffinityUI_MainUI:OnClick_ShowToast(ToastID)
  local Popup = self:GetOtherSubModule("Popup")
  if nil ~= Popup then
    Popup:ShowToastWidgetByID(ToastID)
  end
end

function c_UMG_AffinityUI_MainUI:_OnHeadIconInitialized(delegate_id, index, Widget)
  index = index + 1
  local CharacterData = self.AffinityMainUI:GetCharacterDataByIndex(index)
  if not CharacterData then
    return
  end
  self:RegisterHeadIconRedDot(index, Widget, CharacterData.UniqueID)
  local AvatarIconPath = self.PlayerDetailDataModule:GetCharacterHeadIcon(CharacterData.UniqueID)
  Widget.Icon_Head:SetVisibility(UE.ESlateVisibility.Hidden)
  self.IconLoader:LoadIcon(AvatarIconPath, self, self.OnLoadIconFinish, Widget.Icon_Head)
  Widget:NativeSetState(CharacterData.RareType)
  if self.MotiveUniFallViewBindings and self.MotiveUniFallViewBindings[index] and self.MotiveUniFallViewBindings[index] > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MotiveUniFallViewBindings[index])
    self.MotiveUniFallViewBindings[index] = nil
  end
  self.MotiveUniFallViewBindings[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnClicked, self, self.OnClickedIcon, index)
  local CharUID = self.AffinityMainUI:GetTargetCharacterUID()
  self:UpdateHeadWidgetSelectByID(Widget, CharacterData.UniqueID == CharUID, true, index)
  Widget.Corner_Formation:SetVisibility(UE.ESlateVisibility.Hidden)
end

function c_UMG_AffinityUI_MainUI:OnClickedIcon(DelegateID, Index)
  if self.IsCharacter then
    return false
  end
  local CharacterData = self.AffinityMainUI:GetCharacterDataByIndex(Index)
  local PrevCharacterUID = self.AffinityMainUI:GetTargetCharacterUID()
  if CharacterData and CharacterData.UniqueID ~= PrevCharacterUID then
    self.AffinityMainUI:SetCurrentCharacterUID(CharacterData.UniqueID)
    self.HeadIconList:BP_SetSelectedItem(Index - 1)
  end
end

function c_UMG_AffinityUI_MainUI:OnLoadIconFinish(Texture, Widget)
  if not Texture then
    return
  end
  Widget:SetBrushFromTexture(Texture)
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_AffinityUI_MainUI:UpdateHeadWidgetSelectByID(Widget, bSelect, bInitialize, Index)
  if bInitialize then
    Widget:NativeSetPlayAnimation(false)
    Widget:NativeSetSelect(bSelect)
  elseif Widget.bSelect ~= bSelect then
    Widget:NativeSetSelect(bSelect)
  end
  if bSelect then
    self.HeadIconList:BP_SetSelectedItem(Index - 1)
  end
end

function c_UMG_AffinityUI_MainUI:_OnHeadIconReleased(delegate_id, index, widget)
  index = index + 1
  self:UnRegisterHeadIconRedDot(index)
  if self.MotiveUniFallViewBindings and self.MotiveUniFallViewBindings[index] and self.MotiveUniFallViewBindings[index] > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MotiveUniFallViewBindings[index])
    self.MotiveUniFallViewBindings[index] = nil
  end
end

function c_UMG_AffinityUI_MainUI:InitTabSwitch()
  local num = #self.TabSwitchInfo
  self.WidgetBP.Tab_Switch.List_Tab:SetItemsNum(num)
  for i = 1, num do
    local widget = self.WidgetBP.Tab_Switch.List_Tab:GetItemByIndex(i - 1)
    if widget then
      self:OnTabEntryInitialized(i, widget)
    else
      _SP.Logger.LogError("c_UMG_AffinityUI_MainUI:InitTabSwitch widget is nil.")
    end
  end
end

function c_UMG_AffinityUI_MainUI:OnTabEntryInitialized(Index, Widget)
  local Info = self.TabSwitchInfo[Index]
  local Text = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(Info.Text))
  Widget.Txt_Title:SetText(Text)
  if self.TabClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabClickBind[Index])
  end
  self.TabClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnTabClick, Index)
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
end

function c_UMG_AffinityUI_MainUI:OnTabClick(DelegateID, Index)
  local PrePageIndex, CurrPageIndex = self.AffinityMainUI:GetCurrentPageIndex()
  local PreTabIndex, CurrTabIndex = self.AffinityMainUI:GetCurrentTabIndex()
  if Index == CurrTabIndex then
    return
  end
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] Main OnTabClick Index=%s PrePage=%s CurrPage=%s PreTab=%s CurrTab=%s", tostring(Index), tostring(PrePageIndex), tostring(CurrPageIndex), tostring(PreTabIndex), tostring(CurrTabIndex))
  self.AffinityMainUI:SetCurrentTabIndex(Index)
  self:SwitchPageShow(CurrPageIndex, Index)
end

function c_UMG_AffinityUI_MainUI:RefreshScheduleItem2()
  local Item2Widget = self.WidgetBP.UMG_AffinityUI_GiftGiving_Schedule_Item2_V2
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if CurrDetailData then
    Item2Widget.SPTextBlock_Grade_Number:SetText(CurrDetailData.AffinityLevel)
    Item2Widget.SPTextBlock_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CurrDetailData.CharacterNameRevealed))
    local ExpTxt = string.format("(%d/%d)", CurrDetailData.AffinityExp, CurrDetailData.AffinityLevelMaxExp)
    if CurrDetailData.bMaxLevel then
      Item2Widget.Text_Affinity_Num:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000011))
    else
      Item2Widget.Text_Affinity_Num:SetText(ExpTxt)
    end
    local AffinityUIIcon = self.ParentSubModule.SubModuleConfig.AffinityUIIcon
    local rawColorIndex = CurrDetailData.Stage
    local AffinityUIIconImg = AffinityUIIcon[rawColorIndex]
    self.IconLoader:LoadIcon(AffinityUIIconImg, self, self.OnLoadIcon, Item2Widget, "Image_IconColor")
  end
end

function c_UMG_AffinityUI_MainUI:BindEvent_Btn_Invite_Btn_Click_OnClicked()
  self.ViewModel:OpenWidget("UMG_AffinityUI_OutDoor_Main")
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_AffinityUI_MainUI:BindEvent_UMG_Common_Top_Character_Btn_View_ButtonClickedEvent()
  self.AffinityMainUI:BroadcastOpenCharacterList()
end

function c_UMG_AffinityUI_MainUI:BindEvent_UMG_Common_Tab_Character_Mobile_UMG_Common_Btn_CircleL_ButtonClickedEvent()
  self.AffinityMainUI:BroadcastOpenCharacterList()
end

function c_UMG_AffinityUI_MainUI:SetCharacterVisibleState(IsCharacter)
  self.IsCharacter = IsCharacter
  local SidePopupCharBg = self.WidgetBP.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2.SidePopup_CharBg
  local Name = self.WidgetBP.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2.Name
  local FilterChar = self.WidgetBP.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2.Filter_Char
  local SidePopupL = self.WidgetBP.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2.UMG_Common_Frame_SidePopup_L
  if IsCharacter then
    SidePopupCharBg:StopAnimation(SidePopupCharBg.Common_In)
    SidePopupCharBg:PlayAnimation(SidePopupCharBg.Common_In)
    Name:StopAnimation(Name.Common_In)
    Name:PlayAnimation(Name.Common_In)
    FilterChar:StopAnimation(FilterChar.Common_In)
    FilterChar:PlayAnimation(FilterChar.Common_In)
    SidePopupL:StopAnimation(SidePopupL.Common_In)
    SidePopupL:PlayAnimation(SidePopupL.Common_In)
    self.WidgetBP:StopAnimation(self.WidgetBP.Common_Out)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
    self.WidgetBinding.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_Common_Top_Character_SPInputDevicePanel_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Panel_UnLock_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Panel_NameReveal_Visibility = UE.ESlateVisibility.Collapsed
    local UMG_AffinityUI_AvatarList_PC_LuaObject = self.ViewModel:GetWidgetLuaObject("UMG_AffinityUI_AvatarList_PC")
    if UMG_AffinityUI_AvatarList_PC_LuaObject then
      UMG_AffinityUI_AvatarList_PC_LuaObject.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  else
    local Args = {
      WidgetBP = SidePopupCharBg,
      AnimationName = "Common_Out",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward,
        RestoreState = false
      },
      LuaObject = self,
      Callback = function()
        self.WidgetBinding.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Visibility = UE.ESlateVisibility.Collapsed
        self.WidgetBinding.UMG_Common_Top_Character_SPInputDevicePanel_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
        self:RefreshNameReveal()
        self.WidgetBP.UMG_Common_Top_Character.WBP_Common_Btn_CloseGroup:WBPSetType_Static(0)
        _SP.UIManager:SwitchFocus(self.TabList)
        local UMG_AffinityUI_AvatarList_PC_LuaObject = self.ViewModel:GetWidgetLuaObject("UMG_AffinityUI_AvatarList_PC")
        if UMG_AffinityUI_AvatarList_PC_LuaObject then
          UMG_AffinityUI_AvatarList_PC_LuaObject.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        end
      end
    }
    self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
    Name:StopAnimation(Name.Common_Out)
    Name:PlayAnimation(Name.Common_Out)
    SidePopupL:StopAnimation(SidePopupL.Common_Out)
    SidePopupL:PlayAnimation(SidePopupL.Common_Out)
    self.WidgetBP:StopAnimation(self.WidgetBP.Common_In)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  end
end

function c_UMG_AffinityUI_MainUI:RefreshItemSelectionName()
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if CurrDetailData then
    self:SetWidgetLuaBindingLocalizedText("UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_SPTextBlock_Title_Text", CurrDetailData.CharacterNameRevealed)
    local ExpTxt = string.format("(%d/%d)", CurrDetailData.AffinityExp, CurrDetailData.AffinityLevelMaxExp)
    local PBAffinity = CurrDetailData.AffinityExp / CurrDetailData.AffinityLevelMaxExp
    if CurrDetailData.bMaxLevel then
      ExpTxt = _SP.MultiLanguageManager:GetLanguageTransData(1951000011)
      PBAffinity = 1
    end
    self:SetWidgetLuaBindingValue("UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_SPTextBlock_Grade_Number_Text", CurrDetailData.AffinityLevel)
    self:SetWidgetLuaBindingValue("UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_Text_Affinity_Num_Text", ExpTxt)
    self:SetWidgetLuaBindingValue("UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_PB_Affinity_Percent", PBAffinity)
    local NameWidget = self.WidgetBP.UMG_SubModule_AffinityUI_ItemSelection_Panel_V2.Name
    local AffinityUIIcon = self.ParentSubModule.SubModuleConfig.AffinityUIIcon
    local rawColorIndex = CurrDetailData.Stage
    local AffinityUIIconImg = AffinityUIIcon[rawColorIndex]
    self.IconLoader:LoadIcon(AffinityUIIconImg, self, self.OnLoadIcon, NameWidget, "Image_IconColor")
  end
end

function c_UMG_AffinityUI_MainUI:BindEvent_Btn_Ok_ButtonClickedEvent()
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local curCharacterID = CurrDetailData.CharacterID
  local ConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, curCharacterID)
  local MaskID = ConfigRow and ConfigRow.RevealID
  local TextInfos = self.SM_NameMask:GetUnlockConditionTextsByMaskID(MaskID)
  local TransID = 0
  if TextInfos then
    TextInfos = TextInfos[1]
    TransID = TextInfos.TransID
  end
  local ConfirmWindowParams = {
    Obj = self,
    CallBack = self.PlayUnlockedAnim,
    UnlockDesc = TransID
  }
  _SP.SystemFunctionController:SwitchFloatingGroup("CharacterNameReveal", "CharacterNameReveal", ConfirmWindowParams, false)
end

function c_UMG_AffinityUI_MainUI:OnInputDeviceChanged(deviceType)
  if 2 == deviceType then
    self.WidgetBinding.UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Left_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Right_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Left_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Right_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_AffinityUI_MainUI:OnSelectCharacterByKey(bNext)
  if self.IsCharacter then
    return
  end
  local CharacterUID2IndexMap = self.AffinityMainUI:GetCharacterUniqueID2IndexMap()
  if not CharacterUID2IndexMap then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI:OnSelectCharacterByKey UniqueID2IndexMap is nil.")
    return
  end
  local curCharacterUID = self.AffinityMainUI:GetTargetCharacterUID()
  if not curCharacterUID then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI:OnSelectCharacterByKey curCharacterUID is nil.")
    return
  end
  local num = _SP.SPUtil.CountTableNum(CharacterUID2IndexMap)
  if 0 == num then
    return
  end
  local curIndex = CharacterUID2IndexMap[curCharacterUID] or 1
  if bNext then
    curIndex = curIndex + 1
  else
    curIndex = curIndex - 1
  end
  curIndex = ((curIndex - 1) % num + num) % num + 1
  self:OnClickedIcon(nil, curIndex)
  if self.HeadIconList then
    self.HeadIconList:BP_ScrollItemIntoView(curIndex - 1)
  end
end

function c_UMG_AffinityUI_MainUI:OnKeyHappened_UIManager(bPressed, UIInputEvent)
  if self.IsCharacter then
    return false
  end
  if bPressed then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Q then
      self:OnSelectCharacterByKey(false)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E then
      self:OnSelectCharacterByKey(true)
      return true
    end
  end
  return false
end

function c_UMG_AffinityUI_MainUI:OnAffinityChanged()
  self.AffinityMainUI:UpdateCurrentCharacterDetailData()
  self:UpdateAffinityScheduleItemPanel()
  self:RefreshItemSelectionName()
end

function c_UMG_AffinityUI_MainUI:SetScrollableContextId(IsScrollable)
  if IsScrollable then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false, false)
  else
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, false, false)
  end
end

function c_UMG_AffinityUI_MainUI:GetAffinityState()
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    return false, false, false
  end
  local curCharacterID = CurrDetailData.CharacterID
  local IsUnlocked = self.AffinityModule:IsCharacterAffinityUnlocked(curCharacterID)
  local IsRevealable = self.AffinityModule:IsCharacterAffinityRevealable(curCharacterID)
  local IsRevealed = self.AffinityModule:IsCharacterAffinityRevealed(curCharacterID)
  return IsUnlocked, IsRevealable, IsRevealed
end

return c_UMG_AffinityUI_MainUI
