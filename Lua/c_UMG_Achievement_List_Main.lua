local c_UMG_Achievement_List_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local SecondaryTabSelectMode = {
  Select = 1,
  UnSelect = 2,
  UnSelectEnd = 3
}

function c_UMG_Achievement_List_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Search_Key_View_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Search_Text_Search_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Search_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Search_Key_Close_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Search_Key_Paste_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Search_Key_Search_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TaskTag_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    TaskTag_RhTxt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TaskTag_SPProgressBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    TaskTag_RhTxt_Loadding_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TaskTag_RhTxt_Loadding_Number_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TaskTag_Box_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TaskTag_Btn_Reward_Switcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TaskTag_Btn_Reward_Text_Complete_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TaskTag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_SearchResult_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_SearchResult_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Search_WidgetSwitcher_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.Bind_ListLv2 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_TabList_Secondary_Tab.BP_OnEntryInitialized, self, self.RefreshListLv2)
  self.Bind_ListLvReleased2 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_TabList_Secondary_Tab.BP_OnEntryReleased, self, self.ReleasedListLv2)
  self.Bind_ListLvSelect2 = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_TabList_Secondary_Tab.BP_OnItemSelectionChanged, self, self.OnSelectListItemLv2)
  self.Bind_ListLv3 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Right.BP_OnEntryInitialized, self, self.RefreshListLv3)
  self.Bind_ListLvReleased3 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Right.BP_OnEntryReleased, self, self.ReleasedListLv3)
  self.PrimaryTabWidget = self.WidgetBP.UMG_Common_Tab_Primary_PC
  self.WidgetBP.UMG_Common_Tab_Primary_PC:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UMG_Common_Tab_Primary_Moblie:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.SysAchievementListUI = self:GetSubModuleSystem("AchievementListUISys")
  self:InitStaticTrans()
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  end
  self:UpdateAchieveSearchCloseBtnVisibility("")
  self.Data_Module = self:GetOtherSubModule("Achievement")
  self.BindAchievementUpdate = self.Data_Module:RegisterAchievementUpdate(self, self.AchievementUpdate)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.RedDotLv1RegisterIdMap = {}
  self.RedDotLv2RegisterIdMap = {}
  self.RedDotLv2RewardRegisterId = nil
  self.RedDotLv3RegisterIdMap = {}
  self.RedDotSearchLv3RegisterIdMap = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader("c_UMG_Achievement_List_Main")
  self.bindItemListClick2 = {}
  self.bindItemListPress2 = {}
  self.bindItemListRelease2 = {}
  self.bindItemListHover2 = {}
  self.bindItemListUnHover2 = {}
  self.bindItemListRewardClick3 = {}
  self.bindItemListRewardGetClick3 = {}
  self.bindItemListRewardHover3 = {}
  self.bindItemListRewardUnHover3 = {}
  self.bindItemListRewardGetHover3 = {}
  self.bindItemListRewardGetUnHover3 = {}
  self.bindItemListHover3 = {}
  self.bindItemListUnHover3 = {}
  self.bindSearchItemListRewardGetClick3 = {}
  self.bindSearchItemListRewardGetHover3 = {}
  self.bindSearchItemListRewardGetUnHover3 = {}
  self.bindSearchItemListRewardClick3 = {}
  self.CustomViewInfoList = {}
  self.CustomeViewType = {TaskTag = 0, TaskItem = 1}
  self.CustomViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView_Right.BP_OnEntryInitialized, self, self.OnEntryInitialized_CustomView)
  self.CustomViewReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView_Right.BP_OnEntryReleased, self, self.OnEntryReleased_CustomView)
  self.CustomViewListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.CustomView_Right.BP_OnListInitFinished, self, self.OnListInitFinished_CustomView)
  self.BindTagItemClick = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.TaskTag.Reward.Btn_ClickArea.OnClicked, self, self.OnClickTaskTagReWard)
  self._HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.WidgetBP.Empty.TextBlock_NoItemTips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010202006))
end

function c_UMG_Achievement_List_Main:OnUnInitialize()
  if self.BindAchievementUpdate then
    self.Data_Module:UnRegisterAchievementUpdate(self.BindAchievementUpdate)
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.Bind_ListLv2 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ListLv2)
  end
  if self.Bind_ListLvReleased2 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ListLvReleased2)
  end
  if self.Bind_ListLvSelect2 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ListLvSelect2)
  end
  if self.Bind_ListLv3 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ListLv3)
  end
  if self.Bind_ListLvReleased3 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ListLvReleased3)
  end
  for _, v in pairs(self.bindItemListClick2) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItemListRewardGetClick3) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItemListRewardClick3) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItemListPress2) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItemListRelease2) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItemListHover2) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItemListUnHover2) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItemListHover3) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItemListUnHover3) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItemListRewardHover3) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItemListRewardUnHover3) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItemListRewardGetHover3) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItemListRewardGetUnHover3) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindSearchItemListRewardGetClick3) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindSearchItemListRewardGetHover3) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindSearchItemListRewardGetUnHover3) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindSearchItemListRewardClick3) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  if self.CustomViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewInitHandle)
    self.CustomViewInitHandle = nil
  end
  if self.CustomViewReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewReleasedHandle)
    self.CustomViewReleasedHandle = nil
  end
  if self.CustomViewListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewListInitFinishedHandle)
    self.CustomViewListInitFinishedHandle = nil
  end
  self.PrimaryTabWidget = nil
  self:UnRegisterAllRedDotWidgets()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTagItemClick)
  self.BindTagItemClick = nil
  if self._HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._HandleInputDeviceChanged)
    self._HandleInputDeviceChanged = nil
  end
end

function c_UMG_Achievement_List_Main:OnShow()
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingLocalizedText("Btn_Search_Key_View_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("Btn_Search_Key_Close_Txt_Key_Text", 1000001064)
  self:SetWidgetLuaBindingLocalizedText("Btn_Search_Key_Paste_Txt_Key_Text", 1000001029)
  self:SetWidgetLuaBindingLocalizedText("Btn_Search_Key_Search_Txt_Key_Text", 1000001003)
  self:RefreshListCountLv1()
  self:RefreshListCountLv2()
  self:RefreshListCountLv3()
  self:UpdateTitleName()
  self:BuildPrimaryTabList()
  self:SetSearchClearButtonVisibile()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
end

function c_UMG_Achievement_List_Main:OnInputDeviceChanged(DeviceType)
  self:SetSearchClearButtonVisibile()
end

function c_UMG_Achievement_List_Main:SetSearchClearButtonVisibile()
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    self.WidgetBP.TaskTag.Btn_Reward.InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self.WidgetBP.TaskTag.Btn_Reward.InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local TextSearch = self:GetAchievementSearchTextWidget()
  local Keyword = TextSearch and TextSearch.GetText and tostring(TextSearch:GetText()) or ""
  if "" == Keyword then
    self:SetWidgetLuaBindingValue("Btn_Search_Key_Close_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Btn_Search_Key_Close_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Achievement_List_Main:InitStaticTrans()
  self.WidgetBP.TaskTag.Btn_Reward.InputPrompt:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001004))
  self.TaskItemBtnGetStr = _SP.MultiLanguageManager:GetLanguageTransData(1011400007)
  self.TaskItemBtnGetStr = _SP.RichTextUtil.TryRichTextConversation(self.TaskItemBtnGetStr)
end

function c_UMG_Achievement_List_Main:OnHidden()
  local TaskTag = self.WidgetBP and self.WidgetBP.TaskTag
  if TaskTag and TaskTag.Btn_Reward then
    self:UpdateRewardBtnLoop(TaskTag.Btn_Reward, 0)
  end
end

function c_UMG_Achievement_List_Main:ApplySecondaryTabSelectAnim(ItemWidget, Mode)
  if not ItemWidget then
    return
  end
  local Anim
  if Mode == SecondaryTabSelectMode.Select then
    Anim = ItemWidget.Select
  elseif Mode == SecondaryTabSelectMode.UnSelect or Mode == SecondaryTabSelectMode.UnSelectEnd then
    Anim = ItemWidget.UnSelect
  end
  if not Anim then
    return
  end
  if ItemWidget.Select then
    ItemWidget:StopAnimation(ItemWidget.Select)
  end
  if ItemWidget.UnSelect then
    ItemWidget:StopAnimation(ItemWidget.UnSelect)
  end
  local StartAtTime = 0
  if Mode == SecondaryTabSelectMode.UnSelectEnd then
    StartAtTime = Anim:GetEndTime()
  end
  ItemWidget:PlayAnimation(Anim, StartAtTime, 1, UE.EUMGSequencePlayMode.Forward, 1, false)
end

function c_UMG_Achievement_List_Main:PlayClaimBtnCommonIn(ClaimBtn)
  if not ClaimBtn or not ClaimBtn.Common_In then
    return
  end
  ClaimBtn:PlayAnimation(ClaimBtn.Common_In)
end

function c_UMG_Achievement_List_Main:UpdateRewardBtnLoop(RewardBtn, SwitcherIndex)
  if not RewardBtn or not RewardBtn.Loop then
    return
  end
  if 1 == SwitcherIndex then
    if not RewardBtn:IsAnimationPlaying(RewardBtn.Loop) then
      RewardBtn:PlayAnimation(RewardBtn.Loop, 0, 0, UE.EUMGSequencePlayMode.Forward, 1, false)
    end
  else
    RewardBtn:StopAnimation(RewardBtn.Loop)
  end
end

function c_UMG_Achievement_List_Main:BindEvent_UMG_Common_Tab_Primary_PC_List_Tab_BP_OnEntryInitialized(Index, Widget)
  _SP.Logger.Log("[c_UMG_Achievement_List_Main] BindEvent_UMG_Common_Tab_Primary_PC_List_Tab_BP_OnEntryInitialized")
  self:OnPrimaryTabEntryInitialized(Index, Widget)
end

function c_UMG_Achievement_List_Main:BindEvent_UMG_Common_Tab_Primary_PC_List_Tab_BP_OnEntryReleased(Index)
  self:OnPrimaryTabEntryReleased(Index)
end

function c_UMG_Achievement_List_Main:BindEvent_UMG_Common_Tab_Primary_Moblie_List_Tab_BP_OnEntryInitialized(Index, Widget)
  self:OnPrimaryTabEntryInitialized(Index, Widget)
end

function c_UMG_Achievement_List_Main:BindEvent_UMG_Common_Tab_Primary_Moblie_List_Tab_BP_OnEntryReleased(Index)
  self:OnPrimaryTabEntryReleased(Index)
end

function c_UMG_Achievement_List_Main:BuildPrimaryTabList()
  self:ClearPrimaryTabEntries()
  self.PrimaryTabData = {}
  local IconPathList = {}
  local RedDotInfoList = {}
  local AchievementFilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AchievementCategoryTable)
  for _, FilterData in pairs(AchievementFilterTable) do
    if FilterData.Sort then
      self.PrimaryTabData[FilterData.Sort] = FilterData
      IconPathList[FilterData.Sort] = FilterData.TabIcon or ""
      RedDotInfoList[FilterData.Sort] = {
        RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab,
        DynamicID = FilterData.Sort
      }
    end
  end
  local CurItemIndexNLv1 = self.SysAchievementListUI:GetItemIndexNLv1()
  self.CurPrimaryTabIndex = nil
  for LuaIndex, FilterData in pairs(self.PrimaryTabData) do
    if FilterData.ID == CurItemIndexNLv1 then
      self.CurPrimaryTabIndex = LuaIndex
      break
    end
  end
  self.CurPrimaryTabIndex = self.CurPrimaryTabIndex or 1
  local PrimaryTabController = self:GetPrimaryTabController()
  if not PrimaryTabController or not PrimaryTabController.FormatView then
    _SP.Logger.LogError("c_UMG_Achievement_List_Main:BuildPrimaryTabList PrimaryTabController is nil")
    return
  end
  self.PrimaryTabController = PrimaryTabController
  self:RegisterPrimaryTabEntryDelegates()
  PrimaryTabController:FormatView({
    IconPathList = IconPathList,
    SelectIndex = self.CurPrimaryTabIndex,
    OnTabSelected = function(Index)
      self:SelectPrimaryTab(Index, false)
      self:ClearAchieveSearchInput()
    end,
    RedDotInfoList = RedDotInfoList
  })
end

function c_UMG_Achievement_List_Main:RegisterPrimaryTabEntryDelegates()
  if self.PrimaryTabEntryInitializedHandle or self.PrimaryTabEntryReleasedHandle then
    return
  end
  local PrimaryTabList = self.PrimaryTabController and self.PrimaryTabController.WidgetBP and self.PrimaryTabController.WidgetBP.List_Tab
  if not PrimaryTabList then
    return
  end
  self.PrimaryTabEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(PrimaryTabList.BP_OnEntryInitialized, self, self.OnPrimaryTabEntryInitializedDelegate)
  self.PrimaryTabEntryReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(PrimaryTabList.BP_OnEntryReleased, self, self.OnPrimaryTabEntryReleasedDelegate)
end

function c_UMG_Achievement_List_Main:OnPrimaryTabEntryInitializedDelegate(_, Index, Widget)
  self:OnPrimaryTabEntryInitialized(Index, Widget)
end

function c_UMG_Achievement_List_Main:OnPrimaryTabEntryReleasedDelegate(_, Index)
  self:OnPrimaryTabEntryReleased(Index)
end

function c_UMG_Achievement_List_Main:OnPrimaryTabEntryInitialized(Index, Widget)
  if nil == Index or not Widget then
    return
  end
  local LuaIndex = Index + 1
  local FilterData = self.PrimaryTabData and self.PrimaryTabData[LuaIndex]
  if not FilterData then
    _SP.Logger.LogError("c_UMG_Achievement_List_Main:OnPrimaryTabEntryInitialized FilterData is nil, index=%s", tostring(LuaIndex))
    return
  end
  self:ReleasePrimaryTabEntry(LuaIndex)
  if self.RedDotUIModule and Widget.UMG_Common_RedDot then
    self:RegisterRedDotLv1(LuaIndex, FilterData.ID, Widget)
  end
end

function c_UMG_Achievement_List_Main:OnPrimaryTabEntryReleased(Index)
  if nil ~= Index then
    local LuaIndex = Index + 1
    self:ReleasePrimaryTabEntry(LuaIndex)
    self:UnRegisterRedDotLv1(LuaIndex)
  end
end

function c_UMG_Achievement_List_Main:SelectPrimaryTab(LuaIndex, bForceRefresh)
  _SP.Logger.Log(string.format("c_UMG_Achievement_List_Main:SelectPrimaryTab LuaIndex:%s", LuaIndex))
  local FilterData = self.PrimaryTabData and self.PrimaryTabData[LuaIndex]
  if not FilterData then
    return false
  end
  if self.CurPrimaryTabIndex == LuaIndex and not bForceRefresh then
    return false
  end
  self.CurPrimaryTabIndex = LuaIndex
  self.SysAchievementListUI:SetPrimaryTabIndex(LuaIndex)
  self:OnClickListItemLv1(LuaIndex)
  return true
end

function c_UMG_Achievement_List_Main:ClearPrimaryTabEntries()
  local TabIndexSet = {}
  for LuaIndex in pairs(self.PrimaryTabNewRedDotHandles or {}) do
    TabIndexSet[LuaIndex] = true
  end
  for LuaIndex in pairs(self.PrimaryTabTimedRedDotHandles or {}) do
    TabIndexSet[LuaIndex] = true
  end
  for LuaIndex in pairs(TabIndexSet) do
    self:ReleasePrimaryTabEntry(LuaIndex)
  end
end

function c_UMG_Achievement_List_Main:ReleasePrimaryTabEntry(LuaIndex)
  if self.RedDotUIModule and self.PrimaryTabNewRedDotHandles and self.PrimaryTabNewRedDotHandles[LuaIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.PrimaryTabNewRedDotHandles[LuaIndex])
    self.PrimaryTabNewRedDotHandles[LuaIndex] = nil
  end
  local TimedHandle = self.PrimaryTabTimedRedDotHandles and self.PrimaryTabTimedRedDotHandles[LuaIndex]
  if self.RedDotUIModule and TimedHandle then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(TimedHandle)
  end
  if self.PrimaryTabTimedRedDotHandles then
    self.PrimaryTabTimedRedDotHandles[LuaIndex] = nil
  end
end

function c_UMG_Achievement_List_Main:GetPrimaryTabController()
  if not self.PrimaryTabWidget then
    return nil
  end
  local PrimaryController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.PrimaryTabWidget)
  if not PrimaryController then
    _SP.Logger.LogError("[c_UMG_Achievement_List_Main] GetPrimaryTabController PrimaryController is nil")
  end
  return PrimaryController
end

function c_UMG_Achievement_List_Main:RefreshListCountLv1()
end

function c_UMG_Achievement_List_Main:RefreshListCountLv2()
  local Count = self.SysAchievementListUI:GetListCountLv2()
  self.WidgetBP.UniFallView_TabList_Secondary_Tab:BP_SetListItems(Count)
  if Count > 0 then
    self.WidgetBP.UniFallView_TabList_Secondary_Tab:BP_SetSelectedItem(self.SysAchievementListUI:GetItemIndexNLv2() - 1)
  else
    self.WidgetBP.UniFallView_TabList_Secondary_Tab:BP_ClearSelection()
  end
  self.WidgetBP.UniFallView_Right:ScrollToTop()
end

function c_UMG_Achievement_List_Main:RefreshListCountLv3()
  local Count = self.SysAchievementListUI:GetListCountLv3()
  self.WidgetBP.UniFallView_Right:BP_SetListItems(Count)
  self.WidgetBP.UniFallView_Right:ScrollToTop()
  self:RefreshThreeListTopInfo()
end

function c_UMG_Achievement_List_Main:AchievementUpdate(ChangedIdsLv3, ChangedIdsLv2)
  if not self.bIsShow then
    return
  end
  if ChangedIdsLv3 then
    self:AchievementUpdateLv3(ChangedIdsLv3)
  end
  if ChangedIdsLv2 then
    self:AchievementUpdateLv2(ChangedIdsLv2)
  end
end

function c_UMG_Achievement_List_Main:BindEvent_UniFallView_TabList_Secondary_Tab_BP_OnListInitFinished()
end

function c_UMG_Achievement_List_Main:RefreshListLv2(delegateID, itemIndex, itemWidget)
  local LuaIndex = itemIndex + 1
  if 0 == itemIndex then
    self:ApplySecondaryTabSelectAnim(itemWidget, SecondaryTabSelectMode.Select)
  else
    self:ApplySecondaryTabSelectAnim(itemWidget, SecondaryTabSelectMode.UnSelectEnd)
  end
  itemWidget.Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  local ItemInfo = self.SysAchievementListUI:GetItemInfoByIndexNLv2(LuaIndex)
  if not ItemInfo then
    return
  end
  if ItemInfo.IconPath ~= "" then
    self.IconLoader:LoadIcon(ItemInfo.IconPath, self, self.OnLoadItemIcon, "UniFallView_TabList_Secondary_Tab", "Img_Icon", itemIndex)
  end
  local TempStr = ""
  if ItemInfo.NameId then
    TempStr = _SP.MultiLanguageManager:GetLanguageTransData(ItemInfo.NameId)
  end
  itemWidget.SPTxtName:SetText(TempStr)
  if ItemInfo.PercentStr then
    if ItemInfo.PercentStr == "100%" then
      itemWidget.SPTxtProgressMax:SetText(ItemInfo.PercentStr)
      itemWidget.Switcher_Progress:SetActiveWidgetIndex(1)
    else
      itemWidget.SPTxtProgress:SetText(ItemInfo.PercentStr)
      itemWidget.Switcher_Progress:SetActiveWidgetIndex(0)
    end
  end
  if ItemInfo.hasReward then
    itemWidget.Img_Reward_Normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.Img_Reward_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    itemWidget.Img_Reward_Normal:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.Img_Reward_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.bindItemListClick2[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnClicked, self, self.OnClickListItemLv2, itemIndex)
  self.bindItemListPress2[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnPressed, self, self.OnPressedListItemLv2, itemIndex)
  self.bindItemListRelease2[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnReleased, self, self.OnReleasedListItemLv2, itemIndex)
  self.bindItemListHover2[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnHovered, self, self.OnHoveredListItemLv2, itemIndex)
  self.bindItemListUnHover2[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnUnHovered, self, self.OnUnHoveredListItemLv2, itemIndex)
  local Lv2ItemId = self.SysAchievementListUI:GetLevelTwoIdByIndexN(LuaIndex)
  self:RegisterRedDotLv2(LuaIndex, Lv2ItemId, itemWidget)
end

function c_UMG_Achievement_List_Main:ReleasedListLv2(delegateID, itemIndex, itemWidget)
  local LuaIndex = itemIndex + 1
  if self.bindItemListClick2[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemListClick2[LuaIndex])
    self.bindItemListClick2[LuaIndex] = nil
  end
  if self.bindItemListPress2[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemListPress2[LuaIndex])
    self.bindItemListPress2[LuaIndex] = nil
  end
  if self.bindItemListRelease2[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemListRelease2[LuaIndex])
    self.bindItemListRelease2[LuaIndex] = nil
  end
  if self.bindItemListHover2[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemListHover2[LuaIndex])
    self.bindItemListHover2[LuaIndex] = nil
  end
  if self.bindItemListUnHover2[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemListUnHover2[LuaIndex])
    self.bindItemListUnHover2[LuaIndex] = nil
  end
  self:UnRegisterRedDotLv2(LuaIndex)
end

function c_UMG_Achievement_List_Main:AchievementUpdateLv2(ChangedIdsLv2)
  local ItemsInfo = self.SysAchievementListUI:GetItemChangedInfoByIdsLv2(ChangedIdsLv2)
  for _, ItemInfo in pairs(ItemsInfo) do
    local itemWidget = self.WidgetBP.UniFallView_TabList_Secondary_Tab:GetEntryWidgetFromItem(ItemInfo.IndexN - 1)
    if itemWidget and ItemInfo.PercentStr then
      if ItemInfo.PercentStr == "100%" then
        itemWidget.Switcher_Progress:SetActiveWidgetIndex(1)
        itemWidget.SPTxtProgressMax:SetText(ItemInfo.PercentStr)
      else
        itemWidget.Switcher_Progress:SetActiveWidgetIndex(0)
        itemWidget.SPTxtProgress:SetText(ItemInfo.PercentStr)
      end
      self:SetWidgetLuaBindingValue("TaskTag_RhTxt_Loadding_Number_Text", ItemInfo.PercentStr)
      self:SetWidgetLuaBindingValue("TaskTag_SPProgressBar_Percent", ItemInfo.PercentNum)
      if ItemInfo.hasReward then
        if ItemInfo.FinishTime then
          if ItemInfo.bRewardGet then
            self:SetWidgetLuaBindingValue("TaskTag_Btn_Reward_Switcher_State_ActiveWidgetIndex", 2)
            self:SetWidgetLuaBindingValue("TaskTag_Btn_Reward_Text_Complete_Text", ItemInfo.FinishTime)
          else
            local LinerColor = _SP.UIUtil.HexToFLinearColor("#E0C863FF")
            self:SetWidgetLuaBindingValue("TaskTag_RhTxt_Loadding_Number_ColorAndOpacity", LinerColor)
            if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
              self.WidgetBP.TaskTag.Btn_Reward.InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
            end
            self:SetWidgetLuaBindingValue("TaskTag_Btn_Reward_Switcher_State_ActiveWidgetIndex", 1)
          end
        else
          self:SetWidgetLuaBindingValue("TaskTag_Btn_Reward_Switcher_State_ActiveWidgetIndex", 0)
        end
      else
        self:SetWidgetLuaBindingValue("TaskTag_Btn_Reward_Switcher_State_ActiveWidgetIndex", 3)
      end
    end
  end
end

function c_UMG_Achievement_List_Main:RefreshListLv3(delegateID, itemIndex, itemWidget)
  local LuaIndex = itemIndex + 1
  local ItemInfo = self.SysAchievementListUI:GetItemInfoByIndexNLv3(LuaIndex)
  if not ItemInfo then
    return
  end
  if ItemInfo.IconPath ~= "" then
    self.IconLoader:LoadIcon(ItemInfo.IconPath, self, self.OnLoadItemIcon, "UniFallView_Right", "Img_Icon", itemIndex)
  end
  local TempStr = ""
  if ItemInfo.NameId then
    TempStr = _SP.MultiLanguageManager:GetLanguageTransData(ItemInfo.NameId)
  end
  itemWidget.RhTxt_Name:SetText(TempStr)
  if ItemInfo.DescId then
    TempStr = _SP.MultiLanguageManager:GetLanguageTransData(ItemInfo.DescId)
    TempStr = UE.USPFunctionLibrary.FormatText_CPP(TempStr, ItemInfo.DescNum)
  else
    TempStr = ""
  end
  TempStr = _SP.RichTextUtil.TryRichTextConversation(TempStr)
  itemWidget.RhTxt_Desc:SetText(TempStr)
  itemWidget.HandleKey:SetVisibility(UE.ESlateVisibility.Collapsed)
  if ItemInfo.RewardStr then
    local args = {
      bShowMarkers = false,
      bShowItemNum = true,
      bShowSatiety = false
    }
    local SplitStrings = _SP.SPUtil.split(ItemInfo.RewardStr, "=")
    if #SplitStrings >= 2 then
      itemWidget.Reward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local RewardId = tonumber(SplitStrings[1])
      local RewardNumStr = SplitStrings[2]
      _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, itemWidget.Reward, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardId, tonumber(RewardNumStr), _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
      self.bindItemListRewardClick3[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Reward.Btn_ClickArea.OnClicked, self, self.OnClick_TaskListReward, RewardId)
    else
      itemWidget.Reward:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.bindItemListRewardHover3[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Reward.Btn_ClickArea.OnHovered, self, self.OnHoveredListItemLv3, itemIndex)
    self.bindItemListRewardUnHover3[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Reward.Btn_ClickArea.OnUnHovered, self, self.OnUnHoveredListItemLv3, itemIndex)
  else
    itemWidget.Reward:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if ItemInfo.ProgressText then
    itemWidget.Btn_Claim.Switcher_State:SetActiveWidgetIndex(0)
    itemWidget.Btn_Claim.Text_Progress:SetText(ItemInfo.ProgressText)
    if ItemInfo.bRewardGet then
    else
    end
  elseif ItemInfo.FinishTime then
    if ItemInfo.bRewardGet then
      itemWidget.Btn_Claim.Switcher_State:SetActiveWidgetIndex(2)
      itemWidget.Btn_Claim.Text_Complete:SetText(ItemInfo.FinishTime)
    else
      itemWidget.Btn_Claim.Switcher_State:SetActiveWidgetIndex(1)
      itemWidget.Btn_Claim.Text_Claim:SetText(self.TaskItemBtnGetStr)
      local AchievementId = self.SysAchievementListUI:GetLevelThreeIdByIndexN(LuaIndex)
      self.bindItemListRewardGetClick3[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_Claim.Btn_ClickArea.OnClicked, self, self.OnClick_TaskListRewardGet, AchievementId)
      self.bindItemListRewardGetHover3[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_Claim.Btn_ClickArea.OnHovered, self, self.OnHoveredListItemLv3, AchievementId)
      self.bindItemListRewardGetUnHover3[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_Claim.Btn_ClickArea.OnUnHovered, self, self.OnUnHoveredListItemLv3, AchievementId)
    end
  else
    _SP.Logger.LogError("[c_UMG_Achievement_List_Main] RefreshListLv3. not ProgressText and not FinishTime")
  end
  if ItemInfo.ProgressText or ItemInfo.FinishTime then
    self:PlayClaimBtnCommonIn(itemWidget.Btn_Claim)
  end
  itemWidget.Btn_Claim.InputPrompt:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
  if itemWidget.Btn_Point then
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      itemWidget.Btn_Point:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      itemWidget.Btn_Point:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  local Lv3ItemId = self.SysAchievementListUI:GetLevelThreeIdByIndexN(LuaIndex)
  self:RegisterRedDotLv3(LuaIndex, Lv3ItemId, itemWidget)
end

function c_UMG_Achievement_List_Main:BindEvent_UniFallView_Right_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
end

function c_UMG_Achievement_List_Main:ReleasedListLv3(delegateID, itemIndex, itemWidget)
  local LuaIndex = itemIndex + 1
  if self.bindItemListRewardClick3[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemListRewardClick3[LuaIndex])
    self.bindItemListRewardClick3[LuaIndex] = nil
  end
  if self.bindItemListRewardGetClick3[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemListRewardGetClick3[LuaIndex])
    self.bindItemListRewardGetClick3[LuaIndex] = nil
  end
  if self.bindItemListHover3[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemListHover3[LuaIndex])
    self.bindItemListHover3[LuaIndex] = nil
  end
  if self.bindItemListUnHover3[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemListUnHover3[LuaIndex])
    self.bindItemListUnHover3[LuaIndex] = nil
  end
  if self.bindItemListRewardHover3[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemListRewardHover3[LuaIndex])
    self.bindItemListRewardHover3[LuaIndex] = nil
  end
  if self.bindItemListRewardUnHover3[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemListRewardUnHover3[LuaIndex])
    self.bindItemListRewardUnHover3[LuaIndex] = nil
  end
  if self.bindItemListRewardGetHover3[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemListRewardGetHover3[LuaIndex])
    self.bindItemListRewardGetHover3[LuaIndex] = nil
  end
  if self.bindItemListRewardGetUnHover3[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemListRewardGetUnHover3[LuaIndex])
    self.bindItemListRewardGetUnHover3[LuaIndex] = nil
  end
  self:UnRegisterRedDotLv3(LuaIndex)
end

function c_UMG_Achievement_List_Main:AchievementUpdateLv3(ChangedIdsLv3)
  local ItemsInfo = self.SysAchievementListUI:GetItemChangedInfoByIdsLv3(ChangedIdsLv3)
  for _, ItemInfo in pairs(ItemsInfo) do
    local itemIndexN = ItemInfo.IndexN
    if itemIndexN then
      local itemIndex = itemIndexN - 1
      local itemWidget = self.WidgetBP.UniFallView_Right:GetEntryWidgetFromItem(itemIndex)
      if itemWidget then
        if ItemInfo.ProgressText then
          itemWidget.Btn_Claim.Switcher_State:SetActiveWidgetIndex(0)
          itemWidget.Btn_Claim.Text_Progress:SetText(ItemInfo.ProgressText)
        elseif ItemInfo.FinishTime then
          if ItemInfo.bRewardGet then
            itemWidget.Btn_Claim.Switcher_State:SetActiveWidgetIndex(2)
            itemWidget.Btn_Claim.Text_Complete:SetText(ItemInfo.FinishTime)
          else
            itemWidget.Btn_Claim.Switcher_State:SetActiveWidgetIndex(1)
            itemWidget.Btn_Claim.Text_Claim:SetText(self.TaskItemBtnGetStr)
            local AchievementId = self.SysAchievementListUI:GetLevelThreeIdByIndexN(itemIndexN)
            self.bindItemListRewardGetClick3[itemIndexN] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_Claim.Btn_ClickArea.OnClicked, self, self.OnClick_TaskListRewardGet, AchievementId)
            self.bindItemListRewardGetHover3[itemIndexN] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_Claim.Btn_ClickArea.OnHovered, self, self.OnHoveredListItemLv3, AchievementId)
            self.bindItemListRewardGetUnHover3[itemIndexN] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_Claim.Btn_ClickArea.OnUnHovered, self, self.OnUnHoveredListItemLv3, AchievementId)
          end
        else
          _SP.Logger.LogWarn("[c_UMG_Achievement_List_Main] AchievementUpdateLv3.not ProgressText and not FinishTime")
        end
        if ItemInfo.ProgressText or ItemInfo.FinishTime then
          self:PlayClaimBtnCommonIn(itemWidget.Btn_Claim)
        end
      end
    end
  end
  if ChangedIdsLv3 and #ChangedIdsLv3 > 0 then
    local AchieveID = ChangedIdsLv3[1]
    _SP.Logger.Log("[c_UMG_Achievement_List_Main] AchievementUpdateLv3 Update Search Result")
    for ItemIndexN, v in pairs(self.CustomViewInfoList) do
      if v.AchieveID and v.AchieveID == AchieveID then
        local itemWidget = self.WidgetBP.CustomView_Right:GetEntryWidgetFromItem(ItemIndexN - 1)
        if itemWidget then
          local AchieveInfo = self.SysAchievementListUI:GetItemInfoByAchieveID(AchieveID)
          self.CustomViewInfoList[ItemIndexN] = AchieveInfo
          self:UnBindSearch(ItemIndexN)
          self:RefreshSearchListLv3(AchieveInfo, itemWidget, ItemIndexN)
          break
        end
      end
    end
  end
end

function c_UMG_Achievement_List_Main:UpdateTitleName()
  local TitleStr = self.SysAchievementListUI:GetListNameLv1()
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", TitleStr)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1010100026)
end

function c_UMG_Achievement_List_Main:RefreshThreeListTopInfo()
  local CurItemIndexNLv2 = self.SysAchievementListUI:GetItemIndexNLv2()
  local ItemInfo = self.SysAchievementListUI:GetItemInfoByIndexNLv2(CurItemIndexNLv2)
  if ItemInfo.IconPath then
    self.IconLoader:LoadIcon(ItemInfo.IconPath, self, self.OnLoadIcon, "TaskTag_Img_Icon_SetBrushFromTexture")
  end
  if ItemInfo.hasReward and ItemInfo.RewardStr then
    self:SetWidgetLuaBindingValue("TaskTag_Box_Reward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    local SplitStrings = _SP.SPUtil.split(ItemInfo.RewardStr, "=")
    if #SplitStrings >= 2 then
      local RewardId = tonumber(SplitStrings[1])
      local RewardNumStr = SplitStrings[2]
      _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, self.WidgetBP.TaskTag.Reward, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, RewardId, tonumber(RewardNumStr), _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
    end
  else
    self:SetWidgetLuaBindingValue("TaskTag_Box_Reward_Visibility", UE.ESlateVisibility.Collapsed)
    self.WidgetBP.TaskTag.Btn_Reward.Switcher_State:SetActiveWidgetIndex(3)
  end
  self:UpdateThreeListTopInfo(ItemInfo)
  local Lv2ItemId = self.SysAchievementListUI:GetLevelTwoIdByIndexN(CurItemIndexNLv2)
  self:RegisterRedDotLv2Reward(Lv2ItemId, self.WidgetBP.TaskTag)
end

function c_UMG_Achievement_List_Main:UpdateThreeListTopInfo(ItemInfo, SearchWidget)
  if not ItemInfo then
    return
  end
  if ItemInfo.NameId then
    if SearchWidget then
      local LocalizedText = _SP.LocalizeUtil.GetLocalizeText(ItemInfo.NameId)
      SearchWidget.RhTxt_Name:SetText(LocalizedText)
    else
      self:SetWidgetLuaBindingLocalizedText("TaskTag_RhTxt_Name_Text", ItemInfo.NameId)
    end
  end
  if ItemInfo.PercentStr then
    if SearchWidget then
      SearchWidget.RhTxt_Loadding_Number:SetText(ItemInfo.PercentStr)
    else
      self:SetWidgetLuaBindingValue("TaskTag_RhTxt_Loadding_Number_Text", ItemInfo.PercentStr)
    end
  end
  if ItemInfo.PercentNum then
    if SearchWidget then
      SearchWidget.SPProgressBar:SetPercent(ItemInfo.PercentNum)
    else
      self:SetWidgetLuaBindingValue("TaskTag_SPProgressBar_Percent", ItemInfo.PercentNum)
    end
    local LinerColor
    if ItemInfo.PercentNum >= 1 then
      LinerColor = _SP.UIUtil.HexToFLinearColor("#EAC763FF")
    else
      LinerColor = _SP.UIUtil.HexToFLinearColor("#FFFFFFFF")
    end
  end
  local SwitcherIndex = 3
  if ItemInfo.hasReward then
    if ItemInfo.FinishTime then
      if ItemInfo.bRewardGet then
        SwitcherIndex = 2
        if SearchWidget then
          SearchWidget.Btn_Reward.Switcher_State:SetActiveWidgetIndex(2)
          SearchWidget.Btn_Reward.Text_Complete:SetText(ItemInfo.FinishTime)
        else
          self:SetWidgetLuaBindingValue("TaskTag_Btn_Reward_Switcher_State_ActiveWidgetIndex", 2)
          self:SetWidgetLuaBindingValue("TaskTag_Btn_Reward_Text_Complete_Text", ItemInfo.FinishTime)
        end
      else
        SwitcherIndex = 1
        if SearchWidget then
          SearchWidget.Btn_Reward.Switcher_State:SetActiveWidgetIndex(1)
        else
          if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
            self.WidgetBP.TaskTag.Btn_Reward.InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          end
          self:SetWidgetLuaBindingValue("TaskTag_Btn_Reward_Switcher_State_ActiveWidgetIndex", 1)
        end
      end
    else
      SwitcherIndex = 0
      if SearchWidget then
        SearchWidget.Btn_Reward.Switcher_State:SetActiveWidgetIndex(0)
      else
        self:SetWidgetLuaBindingValue("TaskTag_Btn_Reward_Switcher_State_ActiveWidgetIndex", 0)
      end
    end
  elseif SearchWidget then
    SearchWidget.Btn_Reward.Switcher_State:SetActiveWidgetIndex(3)
  else
    self:SetWidgetLuaBindingValue("TaskTag_Btn_Reward_Switcher_State_ActiveWidgetIndex", 3)
  end
  local RewardBtn
  if SearchWidget then
    RewardBtn = SearchWidget.Btn_Reward
  elseif self.WidgetBP and self.WidgetBP.TaskTag then
    RewardBtn = self.WidgetBP.TaskTag.Btn_Reward
  end
  self:UpdateRewardBtnLoop(RewardBtn, SwitcherIndex)
end

function c_UMG_Achievement_List_Main:OnClickListItemLv1(Index)
  local CurItemIndexNLv1 = Index
  self.SysAchievementListUI:SetItemIndexNLv1(Index)
  self:UpdateTitleName()
  self:RefreshListCountLv2()
  self.WidgetBP.UniFallView_TabList_Secondary_Tab:BP_SetSelectedItem(0)
  self.WidgetBP.UniFallView_Right:BP_SetSelectedItem(0)
  self:RefreshListCountLv3()
  local PrimaryCategoryId = self.SysAchievementListUI:GetLevelOneIdByIndexN(Index)
  self.SysAchievementListUI:TrackOnAchievementDetailClick("1", PrimaryCategoryId)
end

function c_UMG_Achievement_List_Main:OnPressedListItemLv1(delegateID, Index)
  local Item = self.WidgetBP.UniFallView_TabList_First_Level_Tab:GetEntryWidgetFromItem(Index)
  if Item then
    Item:PlayAnimation(Item.Click)
  end
end

function c_UMG_Achievement_List_Main:OnReleasedListItemLv1(delegateID, Index)
  local Item = self.WidgetBP.UniFallView_TabList_First_Level_Tab:GetEntryWidgetFromItem(Index)
  if Item then
    Item:PlayAnimation(Item.Click, 0, 1, 1)
  end
end

function c_UMG_Achievement_List_Main:OnHoveredListItemLv1(delegateID, Index)
  local Item = self.WidgetBP.UniFallView_TabList_First_Level_Tab:GetEntryWidgetFromItem(Index)
  if Item then
    Item.Img_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Item:PlayAnimation(Item.Hover)
  end
end

function c_UMG_Achievement_List_Main:OnUnHoveredListItemLv1(delegateID, Index)
  local Item = self.WidgetBP.UniFallView_TabList_First_Level_Tab:GetEntryWidgetFromItem(Index)
  if Item then
    Item:PlayAnimation(Item.Hover, 0, 1, 1)
  end
end

function c_UMG_Achievement_List_Main:OnClickListItemLv2(delegateID, Index)
  self.WidgetBP.UniFallView_TabList_Secondary_Tab:BP_SetSelectedItem(Index)
  self.WidgetBP.UniFallView_Right:BP_SetSelectedItem(0)
  self:SelectListItemLv2(Index)
end

function c_UMG_Achievement_List_Main:OnSelectListItemLv2(delegateID, Index, IsSelected)
  if false == IsSelected then
    return
  end
  local SelectIndex = Index
  if nil == SelectIndex then
    SelectIndex = self.WidgetBP.UniFallView_TabList_Secondary_Tab:BP_GetSelectedItem()
  end
  self:SelectListItemLv2(SelectIndex)
end

function c_UMG_Achievement_List_Main:SelectListItemLv2(Index)
  if nil == Index or Index < 0 then
    return
  end
  local CurItemIndexNLv2 = self.SysAchievementListUI:GetItemIndexNLv2()
  if CurItemIndexNLv2 == Index + 1 then
    return
  end
  if CurItemIndexNLv2 and CurItemIndexNLv2 > 0 then
    local CurItem = self.WidgetBP.UniFallView_TabList_Secondary_Tab:GetEntryWidgetFromItem(CurItemIndexNLv2 - 1)
    self:ApplySecondaryTabSelectAnim(CurItem, SecondaryTabSelectMode.UnSelect)
  end
  self.SysAchievementListUI:SetItemIndexNLv2(Index + 1)
  local NextItem = self.WidgetBP.UniFallView_TabList_Secondary_Tab:GetEntryWidgetFromItem(Index)
  self:ApplySecondaryTabSelectAnim(NextItem, SecondaryTabSelectMode.Select)
  self:RefreshListCountLv3()
  local PrimaryCategoryId = self.SysAchievementListUI:GetLevelOneIdByIndexN(self.SysAchievementListUI:GetItemIndexNLv1())
  local GroupId = self.SysAchievementListUI:GetLevelTwoIdByIndexN(Index + 1)
  self.SysAchievementListUI:TrackOnAchievementDetailClick("2", PrimaryCategoryId, GroupId)
end

function c_UMG_Achievement_List_Main:OnPressedListItemLv2(delegateID, Index)
  local Item = self.WidgetBP.UniFallView_TabList_Secondary_Tab:GetEntryWidgetFromItem(Index)
  if Item then
    local Ani = Item.Click
    if Ani then
      Item:PlayAnimation(Ani)
    end
  end
end

function c_UMG_Achievement_List_Main:OnReleasedListItemLv2(delegateID, Index)
  local Item = self.WidgetBP.UniFallView_TabList_Secondary_Tab:GetEntryWidgetFromItem(Index)
  if Item then
    local args = {
      WidgetBP = Item,
      AnimationName = "Click",
      LuaObject = self,
      Callback = self.OnAnimEnd_ReleasedListItemLv2,
      CallbackParams = {Index},
      AnimationParams = {PlayMode = 1}
    }
    self:PlayUserWidgetAnimation(args)
  end
end

function c_UMG_Achievement_List_Main:OnAnimEnd_ReleasedListItemLv2(Index)
  local Item = self.WidgetBP.UniFallView_TabList_Secondary_Tab:GetEntryWidgetFromItem(Index)
  if Item then
  end
end

function c_UMG_Achievement_List_Main:OnHoveredListItemLv2(delegateID, Index)
  local Item = self.WidgetBP.UniFallView_TabList_Secondary_Tab:GetEntryWidgetFromItem(Index)
  if Item then
    if Item.Plane_Select:IsVisible() then
      return
    end
    Item.Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Achievement_List_Main:OnUnHoveredListItemLv2(delegateID, Index)
  local Item = self.WidgetBP.UniFallView_TabList_Secondary_Tab:GetEntryWidgetFromItem(Index)
  if Item then
  end
end

function c_UMG_Achievement_List_Main:OnClick_TaskListRewardGet(delegateID, AchievementId)
  local PrimaryCategoryId = self.SysAchievementListUI:GetLevelOneIdByIndexN(self.SysAchievementListUI:GetItemIndexNLv1())
  local GroupId = self.SysAchievementListUI:GetLevelTwoIdByIndexN(self.SysAchievementListUI:GetItemIndexNLv2())
  self.SysAchievementListUI:TrackOnAchievementDetailClick("3", PrimaryCategoryId, GroupId, AchievementId)
  self.SysAchievementListUI:ReqClaimAchievementByIndexNLv3(AchievementId)
end

function c_UMG_Achievement_List_Main:OnClick_TaskListReward(delegateID, RewardId)
  self:OpenRewardUI(RewardId)
end

function c_UMG_Achievement_List_Main:OpenRewardUI(RewardId)
  if not self.PopupSystem or not RewardId then
    return
  end
  local RewardIdIntTab = {RewardId}
  local args = {ItemListIds = RewardIdIntTab, CurClickIndex = 1}
  self.PopupSystem:OnShowPropsTips(args, "c_UMG_Achievement_List_Main")
end

function c_UMG_Achievement_List_Main:OnHoveredListItemLv3(delegateID, Index)
end

function c_UMG_Achievement_List_Main:OnUnHoveredListItemLv3(delegateID, Index)
end

function c_UMG_Achievement_List_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.SysAchievementListUI:TrackOnAchievementDetailClick("4")
  self.SysAchievementListUI:TryExitSystem()
end

function c_UMG_Achievement_List_Main:OnClickTaskTagReWard()
  local ItemIndex = self.SysAchievementListUI:GetItemIndexNLv2()
  local ItemInfo = self.SysAchievementListUI:GetItemInfoByIndexNLv2(ItemIndex)
  if ItemInfo.hasReward and ItemInfo.RewardStr then
    local SplitStrings = _SP.SPUtil.split(ItemInfo.RewardStr, "=")
    if #SplitStrings >= 2 then
      local RewardId = tonumber(SplitStrings[1])
      self:OpenRewardUI(RewardId)
    end
  end
end

function c_UMG_Achievement_List_Main:BindEvent_TaskTag_Btn_Reward_Btn_ClickArea_OnClicked()
  local PrimaryCategoryId = self.SysAchievementListUI:GetLevelOneIdByIndexN(self.SysAchievementListUI:GetItemIndexNLv1())
  local GroupId = self.SysAchievementListUI:GetLevelTwoIdByIndexN(self.SysAchievementListUI:GetItemIndexNLv2())
  self.SysAchievementListUI:TrackOnAchievementDetailClick("6", PrimaryCategoryId, GroupId)
  self.SysAchievementListUI:ReqClaimAchievementLv2()
end

function c_UMG_Achievement_List_Main:OnLoadItemIcon(TextureAsset, ListName, IconName, ItemIndex)
  if not TextureAsset then
    return
  end
  local Item = self.WidgetBP[ListName]:GetEntryWidgetFromItem(ItemIndex)
  if Item then
    Item[IconName]:SetBrushFromTexture(TextureAsset)
  end
end

function c_UMG_Achievement_List_Main:OnLoadIcon(TextureAsset, BindName)
  if not TextureAsset then
    return
  end
  self:SetWidgetLuaBindingValue(BindName, TextureAsset)
end

function c_UMG_Achievement_List_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self.SysAchievementListUI:TrackOnAchievementDetailClick("4")
  self.SysAchievementListUI:TryExitSystem()
  return true
end

function c_UMG_Achievement_List_Main:BindEvent_Btn_Search_Text_Search_OnTextChanged(Text)
  _SP.Logger.Log("c_UMG_Achievement_List_Main:BindEvent_Btn_Search_Text_Search_OnTextChanged")
  local TextSearch = self:GetAchievementSearchTextWidget()
  local Keyword = TextSearch and TextSearch.GetText and tostring(TextSearch:GetText()) or ""
  self:UpdateAchieveSearchCloseBtnVisibility(Keyword)
  self:UpdateSearchSwitcherState()
  if TextSearch and TextSearch.IsComposing and TextSearch:IsComposing() then
    return
  end
  if "" == Keyword then
    self:OnAchieveSearchTextChanged()
  end
  self:SetSearchClearButtonVisibile()
end

function c_UMG_Achievement_List_Main:BindEvent_Btn_Search_Text_Search_OnTextCommitted()
  _SP.Logger.Log("c_UMG_Achievement_List_Main:BindEvent_Btn_Search_Text_Search_OnTextCommitted")
  self:OnAchieveSearchTextChanged()
end

function c_UMG_Achievement_List_Main:BindEvent_Btn_Search_Btn_Search_OnClicked()
  _SP.Logger.Log("[c_UMG_Achievement_List_Main] BindEvent_Btn_Search_Btn_Search_OnClicked")
  self:OnAchieveSearchTextChanged()
end

function c_UMG_Achievement_List_Main:BindEvent_Btn_Search_Btn_Close_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Achievement_List_Main_Base:BindEvent_Btn_Search_Btn_Close_ButtonClickedEvent Please override this function on Controller")
  self:ClearAchieveSearchInput()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
end

function c_UMG_Achievement_List_Main:GetAchievementSearchTextWidget()
  local SearchWidget = self.WidgetBP and self.WidgetBP.Btn_Search
  return SearchWidget and SearchWidget.Text_Search or nil
end

function c_UMG_Achievement_List_Main:UpdateAchieveSearchCloseBtnVisibility(Keyword)
  local bHasText = nil ~= Keyword and "" ~= Keyword
  self:SetWidgetLuaBindingValue("Btn_Search_WidgetSwitcher_State_Visibility", bHasText and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if not bHasText then
    self:SetWidgetLuaBindingLocalizedText("Btn_Search_Text_Search_HintText", 1010202005)
  end
  local AddSearchWidget = self.WidgetBP and self.WidgetBP.Btn_Search
  if AddSearchWidget then
    _SP.UIManager:SetNavigationContextId(AddSearchWidget, bHasText and 3 or 1, false, false)
  end
end

function c_UMG_Achievement_List_Main:UpdateSearchSwitcherState(SearchKeyword)
  local bHasText = nil ~= SearchKeyword and "" ~= SearchKeyword
  self:SetWidgetLuaBindingValue("Btn_Search_WidgetSwitcher_State_ActiveWidgetIndex", 0)
end

function c_UMG_Achievement_List_Main:OnAchieveSearchTextChanged()
  local TextSearch = self:GetAchievementSearchTextWidget()
  local Keyword = TextSearch and TextSearch.GetText and tostring(TextSearch:GetText()) or ""
  if self.LastKeyword == nil then
    self.LastKeyword = Keyword
  elseif self.LastKeyword == Keyword then
    local SearchCount = self.WidgetBP.CustomView_Right:GetListItems()
    if nil ~= Keyword and "" ~= Keyword then
      _SP.Logger.Log("c_UMG_Achievement_List_Main:OnAchieveSearchTextChanged Same Keyword")
      if SearchCount > 0 then
        _SP.Logger.Log("[c_UMG_Achievement_List_Main] SetNavigationContextId OnAchieveSearchTextChanged Same Keyword Has Result")
        _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
        _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, true)
      else
        _SP.Logger.Log("[c_UMG_Achievement_List_Main] SetNavigationContextId OnAchieveSearchTextChanged Same Keyword And Not Result")
      end
    end
    return
  else
    self.LastKeyword = Keyword
  end
  _SP.Logger.Log(string.format("[c_UMG_Achievement_List_Main] OnAchieveSearchTextChanged.Keyword:%s", Keyword))
  self.WidgetBP.CustomView_Right:ClearItems()
  if "" == Keyword then
    self:SetWidgetLuaBindingValue("TaskTag_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UniFallView_Right_Visibility", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("Switcher_SearchResult_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Switcher_State_ActiveWidgetIndex", 0)
  else
    self:SetWidgetLuaBindingValue("Switcher_SearchResult_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("TaskTag_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UniFallView_Right_Visibility", UE.ESlateVisibility.Collapsed)
    local AllLv2List = self.SysAchievementListUI:GetAllIdSortLv2()
    local WidgetTypeList = {}
    self.CustomViewInfoList = {}
    for IndexNLv2, GroupItemId in ipairs(AllLv2List) do
      local HasMatchLv3 = false
      local Lv3ItemList = self.SysAchievementListUI:GetLv3InfoByIndex2(GroupItemId)
      for _, AchieveID in ipairs(Lv3ItemList) do
        local Lv3ItemInfo = self.SysAchievementListUI:GetItemInfoByAchieveID(AchieveID)
        local Lv3TileName = _SP.MultiLanguageManager:GetLanguageTransData(Lv3ItemInfo.NameId)
        local Lv3Desc = _SP.MultiLanguageManager:GetLanguageTransData(Lv3ItemInfo.DescId)
        if string.find(Lv3TileName, Keyword) or string.find(Lv3Desc, Keyword) then
          if not HasMatchLv3 then
            HasMatchLv3 = true
            local Lv2ItemInfo = self.SysAchievementListUI:GetItemInfoByIndexNLv2(IndexNLv2, true, true)
            Lv2ItemInfo.IsTitle = true
            table.insert(self.CustomViewInfoList, Lv2ItemInfo)
            table.insert(WidgetTypeList, self.CustomeViewType.TaskTag)
          end
          table.insert(WidgetTypeList, self.CustomeViewType.TaskItem)
          table.insert(self.CustomViewInfoList, Lv3ItemInfo)
        end
      end
      _SP.Logger.Log(string.format("[c_UMG_Achievement_List_Main] OnAchieveSearchTextChanged GroupItemId:%s", GroupItemId))
    end
    if 0 == #WidgetTypeList then
      self:SetWidgetLuaBindingValue("Switcher_SearchResult_ActiveWidgetIndex", 1)
      self:SetWidgetLuaBindingValue("Switcher_State_ActiveWidgetIndex", 1)
      return
    end
    self:SetWidgetLuaBindingValue("Switcher_SearchResult_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("Switcher_State_ActiveWidgetIndex", 1)
    self.WidgetBP.CustomView_Right:SetEntryList(WidgetTypeList)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, false, true)
  end
end

function c_UMG_Achievement_List_Main:ClearAchieveSearchInput()
  local TextSearch = self:GetAchievementSearchTextWidget()
  if TextSearch and TextSearch.SetText then
    TextSearch:SetText("")
  end
  self:OnAchieveSearchTextChanged()
end

function c_UMG_Achievement_List_Main:OnEntryInitialized_CustomView(_DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local Info = self.CustomViewInfoList[LuaIndex]
  if not Info then
    return
  end
  if Info.IsTitle then
    self:RefreshSearchThreeListTopInfo(Info, Widget)
    _SP.UIManager:SetNavigationContextId(Widget, 1, false, false)
    _SP.Logger.Log("wjy _SP.UIManager:SetNavigationContextId")
  else
    self:RefreshSearchListLv3(Info, Widget, LuaIndex)
  end
end

function c_UMG_Achievement_List_Main:OnEntryReleased_CustomView(_DelegateID, _Index, Widget)
  if Widget and Widget.Btn_Reward then
    self:UpdateRewardBtnLoop(Widget.Btn_Reward, 0)
  end
  local itemIndexN = _Index + 1
  self:UnBindSearch(itemIndexN)
end

function c_UMG_Achievement_List_Main:UnBindSearch(itemIndexN)
  if self.bindSearchItemListRewardGetClick3[itemIndexN] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindSearchItemListRewardGetClick3[itemIndexN])
    self.bindSearchItemListRewardGetClick3[itemIndexN] = nil
  end
  if self.bindSearchItemListRewardGetHover3[itemIndexN] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindSearchItemListRewardGetHover3[itemIndexN])
    self.bindSearchItemListRewardGetHover3[itemIndexN] = nil
  end
  if self.bindSearchItemListRewardGetUnHover3[itemIndexN] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindSearchItemListRewardGetUnHover3[itemIndexN])
    self.bindSearchItemListRewardGetUnHover3[itemIndexN] = nil
  end
  if self.bindSearchItemListRewardClick3[itemIndexN] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindSearchItemListRewardClick3[itemIndexN])
    self.bindSearchItemListRewardClick3[itemIndexN] = nil
  end
  self:UnRegisterSearchRedDotLv3(itemIndexN)
end

function c_UMG_Achievement_List_Main:OnListInitFinished_CustomView()
end

function c_UMG_Achievement_List_Main:OnLoadLv3RareIcon(TextureAsset, Widget)
  Widget.Img_Icon:SetBrushFromTexture(TextureAsset)
end

function c_UMG_Achievement_List_Main:SearchTextHighLight(SourceText)
  local TextSearch = self:GetAchievementSearchTextWidget()
  local Keyword = TextSearch and TextSearch.GetText and tostring(TextSearch:GetText()) or ""
  if not (SourceText and "" ~= SourceText and Keyword) or "" == Keyword then
    return SourceText or ""
  end
  local LowerSourceText = string.lower(SourceText)
  local LowerKeyword = string.lower(Keyword)
  local ResultParts = {}
  local SearchStartIndex = 1
  while true do
    local MatchStartIndex, MatchEndIndex = string.find(LowerSourceText, LowerKeyword, SearchStartIndex, true)
    if not MatchStartIndex then
      break
    end
    local TextBeforeMatch = string.sub(SourceText, SearchStartIndex, MatchStartIndex - 1)
    local MatchedText = string.sub(SourceText, MatchStartIndex, MatchEndIndex)
    ResultParts[#ResultParts + 1] = TextBeforeMatch
    ResultParts[#ResultParts + 1] = "<Highlight>" .. MatchedText .. "</>"
    SearchStartIndex = MatchEndIndex + 1
  end
  ResultParts[#ResultParts + 1] = string.sub(SourceText, SearchStartIndex)
  return table.concat(ResultParts)
end

function c_UMG_Achievement_List_Main:RefreshSearchListLv3(ItemInfo, Widget, Index)
  if not ItemInfo then
    return
  end
  if ItemInfo.IconPath ~= "" then
    self.IconLoader:LoadIcon(ItemInfo.IconPath, self, self.OnLoadLv3RareIcon, Widget)
  end
  local TempStr = ""
  if ItemInfo.NameId then
    TempStr = _SP.MultiLanguageManager:GetLanguageTransData(ItemInfo.NameId)
  end
  local NameTxt = self:SearchTextHighLight(TempStr)
  Widget.RhTxt_Name:SetText(NameTxt)
  if ItemInfo.DescId then
    TempStr = _SP.MultiLanguageManager:GetLanguageTransData(ItemInfo.DescId)
    TempStr = UE.USPFunctionLibrary.FormatText_CPP(TempStr, ItemInfo.DescNum)
  else
    TempStr = ""
  end
  local DescTxt = self:SearchTextHighLight(TempStr)
  Widget.RhTxt_Desc:SetText(DescTxt)
  Widget.HandleKey:SetVisibility(UE.ESlateVisibility.Collapsed)
  if ItemInfo.RewardStr then
    local SplitStrings = _SP.SPUtil.split(ItemInfo.RewardStr, "=")
    if #SplitStrings >= 2 then
      Widget.Reward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local RewardId = tonumber(SplitStrings[1])
      local RewardNumStr = SplitStrings[2]
      _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget.Reward, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, RewardId, tonumber(RewardNumStr), _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
      self.bindSearchItemListRewardClick3[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Reward.Btn_ClickArea.OnClicked, self, self.OnClick_TaskListReward, RewardId)
    else
      Widget.Reward:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  else
    Widget.Reward:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if ItemInfo.ProgressText then
    Widget.Btn_Claim.Switcher_State:SetActiveWidgetIndex(0)
    Widget.Btn_Claim.Text_Progress:SetText(ItemInfo.ProgressText)
  elseif ItemInfo.FinishTime then
    if ItemInfo.bRewardGet then
      Widget.Btn_Claim.Switcher_State:SetActiveWidgetIndex(2)
      Widget.Btn_Claim.Text_Complete:SetText(ItemInfo.FinishTime)
    else
      Widget.Btn_Claim.Switcher_State:SetActiveWidgetIndex(1)
      Widget.Btn_Claim.Text_Claim:SetText(self.TaskItemBtnGetStr)
    end
    if ItemInfo.AchieveID then
      self.bindSearchItemListRewardGetClick3[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Claim.Btn_ClickArea.OnClicked, self, self.OnClick_TaskListRewardGet, ItemInfo.AchieveID)
      self.bindSearchItemListRewardGetHover3[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Claim.Btn_ClickArea.OnHovered, self, self.OnHoveredListItemLv3, ItemInfo.AchieveID)
      self.bindSearchItemListRewardGetUnHover3[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Claim.Btn_ClickArea.OnUnHovered, self, self.OnUnHoveredListItemLv3, ItemInfo.AchieveID)
      self:RegisterSearchRedDotLv3(Index, ItemInfo.AchieveID, Widget)
    end
  else
    _SP.Logger:LogError("[c_UMG_Achievement_List_Main] RefreshSearchListLv3.not ProgressText and FinishTime")
  end
  if ItemInfo.ProgressText or ItemInfo.FinishTime then
    self:PlayClaimBtnCommonIn(Widget.Btn_Claim)
  end
  Widget.Btn_Claim.InputPrompt:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
  if Widget.Btn_Point then
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      Widget.Btn_Point:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Btn_Point:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Achievement_List_Main:RefreshSearchThreeListTopInfo(ItemInfo, Widget)
  if not ItemInfo then
    return
  end
  if ItemInfo.IconPath then
    self.IconLoader:LoadIcon(ItemInfo.IconPath, self, function(self, TextureAsset, Widget)
      Widget.Img_Icon:SetBrushFromTexture(TextureAsset)
    end, Widget)
  end
  if ItemInfo.hasReward and ItemInfo.RewardStr then
    Widget.Box_Reward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local SplitStrings = _SP.SPUtil.split(ItemInfo.RewardStr, "=")
    if #SplitStrings >= 2 then
      local RewardId = tonumber(SplitStrings[1])
      local RewardNumStr = SplitStrings[2]
      _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget.Reward, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, RewardId, tonumber(RewardNumStr), _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
    end
  else
    Widget.Box_Reward:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Btn_Reward.Switcher_State:SetActiveWidgetIndex(3)
  end
  Widget.Ol_Bar:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.RhTxt_Loadding_Number:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Box_Reward:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Btn_Reward:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:UpdateThreeListTopInfo(ItemInfo, Widget)
end

function c_UMG_Achievement_List_Main:RegisterRedDotLv1(itemIndex, CategoryId, itemWidget)
  if not self.RedDotUIModule or not itemWidget then
    return
  end
  if self.RedDotLv1RegisterIdMap[itemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotLv1RegisterIdMap[itemIndex])
  end
  if itemWidget.UMG_Common_RedDot then
    self.RedDotLv1RegisterIdMap[itemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Achievement_CategoryTab_1, itemWidget.UMG_Common_RedDot, CategoryId)
  end
end

function c_UMG_Achievement_List_Main:UnRegisterRedDotLv1(itemIndex)
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotLv1RegisterIdMap[itemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotLv1RegisterIdMap[itemIndex])
    self.RedDotLv1RegisterIdMap[itemIndex] = nil
  end
end

function c_UMG_Achievement_List_Main:RegisterRedDotLv2(itemIndex, GroupId, itemWidget)
  if not self.RedDotUIModule or not itemWidget then
    return
  end
  if self.RedDotLv2RegisterIdMap[itemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotLv2RegisterIdMap[itemIndex])
  end
  if itemWidget.UMG_Common_RedDot then
    self.RedDotLv2RegisterIdMap[itemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Achievement_CategoryTab_2, itemWidget.UMG_Common_RedDot, GroupId)
  end
end

function c_UMG_Achievement_List_Main:UnRegisterRedDotLv2(itemIndex)
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotLv2RegisterIdMap[itemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotLv2RegisterIdMap[itemIndex])
    self.RedDotLv2RegisterIdMap[itemIndex] = nil
  end
end

function c_UMG_Achievement_List_Main:RegisterRedDotLv2Reward(GroupId, itemWidget)
  if not self.RedDotUIModule or not itemWidget then
    return
  end
  if self.RedDotLv2RewardRegisterId then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotLv2RewardRegisterId)
    self.RedDotLv2RewardRegisterId = nil
  end
  if itemWidget.Btn_Reward and itemWidget.Btn_Reward.UMG_Common_RedDot then
    self.RedDotLv2RewardRegisterId = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Achievement_CategoryTab_2_RewardItem, itemWidget.Btn_Reward.UMG_Common_RedDot, GroupId)
  end
end

function c_UMG_Achievement_List_Main:RegisterRedDotLv3(itemIndex, AchievementId, itemWidget)
  if not self.RedDotUIModule or not itemWidget then
    return
  end
  if self.RedDotLv3RegisterIdMap[itemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotLv3RegisterIdMap[itemIndex])
  end
  if itemWidget.Btn_Claim and itemWidget.Btn_Claim.UMG_Common_RedDot then
    self.RedDotLv3RegisterIdMap[itemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Achievement_CategoryTab_3_RewardItem, itemWidget.Btn_Claim.UMG_Common_RedDot, AchievementId)
  end
end

function c_UMG_Achievement_List_Main:UnRegisterRedDotLv3(itemIndex)
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotLv3RegisterIdMap[itemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotLv3RegisterIdMap[itemIndex])
    self.RedDotLv3RegisterIdMap[itemIndex] = nil
  end
end

function c_UMG_Achievement_List_Main:RegisterSearchRedDotLv3(itemIndex, AchievementId, itemWidget)
  if not self.RedDotUIModule or not itemWidget then
    return
  end
  if self.RedDotSearchLv3RegisterIdMap[itemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotSearchLv3RegisterIdMap[itemIndex])
  end
  if itemWidget.Btn_Claim and itemWidget.Btn_Claim.UMG_Common_RedDot then
    self.RedDotSearchLv3RegisterIdMap[itemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Achievement_CategoryTab_3_RewardItem, itemWidget.Btn_Claim.UMG_Common_RedDot, AchievementId)
  end
end

function c_UMG_Achievement_List_Main:UnRegisterSearchRedDotLv3(itemIndex)
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotSearchLv3RegisterIdMap[itemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotSearchLv3RegisterIdMap[itemIndex])
    self.RedDotSearchLv3RegisterIdMap[itemIndex] = nil
  end
end

function c_UMG_Achievement_List_Main:UnRegisterAllRedDotWidgets()
  if not self.RedDotUIModule then
    return
  end
  for _, RegisterId in pairs(self.RedDotLv1RegisterIdMap) do
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterId)
  end
  self.RedDotLv1RegisterIdMap = {}
  for _, RegisterId in pairs(self.RedDotLv2RegisterIdMap) do
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterId)
  end
  self.RedDotLv2RegisterIdMap = {}
  if self.RedDotLv2RewardRegisterId then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotLv2RewardRegisterId)
    self.RedDotLv2RewardRegisterId = nil
  end
  for _, RegisterId in pairs(self.RedDotLv3RegisterIdMap) do
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterId)
  end
  self.RedDotLv3RegisterIdMap = {}
  for _, RegisterId in pairs(self.RedDotSearchLv3RegisterIdMap) do
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterId)
  end
  self.RedDotSearchLv3RegisterIdMap = {}
end

return c_UMG_Achievement_List_Main
