local c_UMG_Chat_InitiateMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Chat_InitiateMain:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Friend_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_Search_Text_Search_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_Search_Horizontal_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.FriendUICommon = self:GetOtherSubModule("FriendUICommon")
  self.Socialization = self:GetOtherSubModule("Socialization")
  self.ChatInitiateUI = self:GetSubModuleSystem("ChatInitiateUI")
  self.SelectedSortID = 1
  self.SortOrder = 2
  self.DisplayFriendList = {}
  self.SearchKeyword = ""
  self.SearchTextChangedBindID = nil
  self.SearchTextCommittedBindID = nil
  self.FriendListChangedBindID = nil
  self.bSuppressSearchRefresh = false
  self:BindFriendSearchTextChanged()
  self:UpdateFriendSearchCloseBtnVisibility("")
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_Chat_InitiateMain:OnUnInitialize()
  if self.InputDeviceChangedHandle ~= nil then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self:UnBindFriendListChangedDelegate()
  self:UnBindFriendSearchTextChanged()
  self:ClearDisplayList()
  self.SelectedSortID = nil
  self.SortOrder = nil
  self.SearchKeyword = nil
  self.bSuppressSearchRefresh = nil
  self.FriendUICommon = nil
  self.Socialization = nil
  self.ChatInitiateUI = nil
end

function c_UMG_Chat_InitiateMain:OnShow()
  local TextID = self.ParentSubModule and self.ParentSubModule.SubModuleConfig and self.ParentSubModule.SubModuleConfig.TextID
  if nil ~= TextID then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", TextID.StartConversation)
    self:SetWidgetLuaBindingLocalizedText("UMG_Friend_Search_Text_Search_HintText", TextID.SearchFriendHint)
  end
  self:BindFriendListChangedDelegate()
  self:SetupFriendSort()
  self:RefreshFriendList()
end

function c_UMG_Chat_InitiateMain:OnHidden()
end

function c_UMG_Chat_InitiateMain:Common_Out_OnAnimationEnd()
  self:UnBindFriendListChangedDelegate()
  self:ClearFriendSearchInput(false)
  self:ClearDisplayList()
  c_UMG_Chat_InitiateMain.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_Chat_InitiateMain:BindFriendListChangedDelegate()
  local Socialization = self.Socialization
  if nil == Socialization then
    _SP.Logger.LogWarn("[c_UMG_Chat_InitiateMain:BindFriendListChangedDelegate] Socialization missing")
    return
  end
  if nil == self.FriendListChangedBindID and Socialization.RegisterOnFriendListChangedDelegate then
    self.FriendListChangedBindID = Socialization:RegisterOnFriendListChangedDelegate(self, self.OnFriendListChanged)
  end
end

function c_UMG_Chat_InitiateMain:UnBindFriendListChangedDelegate()
  local Socialization = self.Socialization
  if self.FriendListChangedBindID == nil then
    return
  end
  if Socialization and Socialization.UnRegisterOnFriendListChangedDelegate then
    Socialization:UnRegisterOnFriendListChangedDelegate(self.FriendListChangedBindID)
  end
  self.FriendListChangedBindID = nil
end

function c_UMG_Chat_InitiateMain:OnFriendListChanged()
  self:RefreshFriendList(false)
end

function c_UMG_Chat_InitiateMain:GetFriendLimit()
  local Socialization = self and self.Socialization
  if not Socialization or not Socialization.GetMaxFriendCount then
    return 50
  end
  local Limit = tonumber(Socialization:GetMaxFriendCount())
  if Limit and Limit > 0 then
    return Limit
  end
  return 50
end

function c_UMG_Chat_InitiateMain:GetFriendCount()
  local Socialization = self and self.Socialization
  if not Socialization or not Socialization.GetFriendList then
    return 0
  end
  local FriendList = Socialization:GetFriendList()
  return type(FriendList) == "table" and #FriendList or 0
end

function c_UMG_Chat_InitiateMain:RefreshFriendCountText()
  self:SetWidgetLuaBindingLocalizedText("Text_Friend_Text", 1011200058, nil, self:GetFriendCount(), self:GetFriendLimit())
end

function c_UMG_Chat_InitiateMain:ClearDisplayList()
  self.DisplayFriendList = {}
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if List and List.ClearItems then
    List:ClearItems()
  end
  local StateSwitcher = self.WidgetBP and self.WidgetBP.WidgetSwitcher_State
  if StateSwitcher and StateSwitcher.SetActiveWidgetIndex then
    StateSwitcher:SetActiveWidgetIndex(1)
  end
end

function c_UMG_Chat_InitiateMain:GetFriendDataByIndex(Index)
  if nil == Index then
    return nil
  end
  local Friend = (self.DisplayFriendList or {})[Index + 1]
  if nil == Friend then
    return nil
  end
  return {
    SourceType = "ChatInitiateFriendList",
    Data = Friend,
    SearchKeyword = self.SearchKeyword or ""
  }
end

function c_UMG_Chat_InitiateMain:GetFriendSearchTextWidget()
  local SearchWidget = self.WidgetBP and self.WidgetBP.UMG_Friend_Search
  return SearchWidget and SearchWidget.Text_Search or nil
end

function c_UMG_Chat_InitiateMain:BindFriendSearchTextChanged()
  local TextSearch = self:GetFriendSearchTextWidget()
  if not TextSearch then
    _SP.Logger.LogWarn("[c_UMG_Chat_InitiateMain:BindFriendSearchTextChanged] Text_Search missing")
    return
  end
  if self.SearchTextChangedBindID == nil and TextSearch.OnTextChanged then
    self.SearchTextChangedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(TextSearch.OnTextChanged, self, self.OnFriendSearchTextChangedDelegate)
  end
  if nil == self.SearchTextCommittedBindID and TextSearch.OnTextCommitted then
    self.SearchTextCommittedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(TextSearch.OnTextCommitted, self, self.OnFriendSearchTextCommittedDelegate)
  end
end

function c_UMG_Chat_InitiateMain:UnBindFriendSearchTextChanged()
  if self.SearchTextChangedBindID ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SearchTextChangedBindID)
    self.SearchTextChangedBindID = nil
  end
  if nil ~= self.SearchTextCommittedBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SearchTextCommittedBindID)
    self.SearchTextCommittedBindID = nil
  end
end

function c_UMG_Chat_InitiateMain:OnFriendSearchTextChangedDelegate(_)
  local TextSearch = self:GetFriendSearchTextWidget()
  if TextSearch and TextSearch.IsComposing and TextSearch:IsComposing() then
    return
  end
  self:OnFriendSearchTextChanged()
end

function c_UMG_Chat_InitiateMain:OnFriendSearchTextCommittedDelegate(_)
  self:OnFriendSearchTextChanged()
end

function c_UMG_Chat_InitiateMain:OnFriendSearchTextChanged()
  local TextSearch = self:GetFriendSearchTextWidget()
  local Keyword = TextSearch and TextSearch.GetText and tostring(TextSearch:GetText()) or ""
  self:UpdateFriendSearchCloseBtnVisibility(Keyword)
  if self.SearchKeyword == Keyword then
    return
  end
  self.SearchKeyword = Keyword
  if self.bSuppressSearchRefresh then
    return
  end
  self:RefreshFriendList()
end

function c_UMG_Chat_InitiateMain:UpdateFriendSearchCloseBtnVisibility(Keyword)
  local bHasText = nil ~= Keyword and "" ~= Keyword
  self:SetWidgetLuaBindingValue("UMG_Friend_Search_Horizontal_Close_Visibility", bHasText and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Chat_InitiateMain:OnInputDeviceChanged(DeviceType)
end

function c_UMG_Chat_InitiateMain:ClearFriendSearchInput(bRefreshList)
  local bShouldRefresh = false ~= bRefreshList
  self.bSuppressSearchRefresh = not bShouldRefresh
  local TextSearch = self:GetFriendSearchTextWidget()
  if TextSearch and TextSearch.SetText then
    TextSearch:SetText("")
  end
  self:OnFriendSearchTextChanged()
  self.bSuppressSearchRefresh = false
end

function c_UMG_Chat_InitiateMain:SetupFriendSort()
  local FilterWidget = self.WidgetBP and self.WidgetBP.UMG_Common_Filter_Group
  local FilterController = self.ViewModel:GetWidgetLuaObjectByUserWidget(FilterWidget)
  local FriendConfig = self.FriendUICommon and self.FriendUICommon.SubModuleConfig
  if not (FilterController and FilterController.SetShowData) or not FriendConfig then
    _SP.Logger.LogWarn("[c_UMG_Chat_InitiateMain:SetupFriendSort] filter controller or FriendUICommon missing")
    return
  end
  self.SelectedSortID = FriendConfig.FriendListSortID.LastOnline or 1
  self.SortOrder = FriendConfig.SortOrder.Desc or 2
  FilterController:SetShowData({
    OptionList = FriendConfig.FriendListSortOptionList,
    SelectedID = self.SelectedSortID,
    SortOrder = self.SortOrder,
    bShowFilter = false,
    bShowReverse = true,
    OnFilterRuleChanged = function(Rule)
      if type(Rule) ~= "table" then
        _SP.Logger.LogWarn("[c_UMG_Chat_InitiateMain:SetupFriendSort] invalid filter rule")
        return
      end
      local SelectedSortID = Rule.SelectedID
      local SortOrder = Rule.SortOrder
      if self.SelectedSortID == SelectedSortID and self.SortOrder == SortOrder then
        return
      end
      self.SelectedSortID = SelectedSortID
      self.SortOrder = SortOrder
      self:RefreshFriendList()
    end
  })
end

function c_UMG_Chat_InitiateMain:ApplyNavigationContextId(bHasItem)
  if not self.WidgetBP then
    return
  end
  local ContextId = bHasItem and 1 or 2
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, ContextId, true)
end

function c_UMG_Chat_InitiateMain:GetFriendListUID(Friend)
  local UID = Friend
  if type(Friend) == "table" then
    UID = Friend.Profile and Friend.Profile.UID
  end
  local NumberUID = tonumber(UID)
  if nil == NumberUID or NumberUID <= 0 then
    return nil
  end
  return math.floor(NumberUID)
end

function c_UMG_Chat_InitiateMain:CompareFriendListUIDDiff(OldList, NewList)
  if type(OldList) ~= "table" or type(NewList) ~= "table" then
    return false, nil
  end
  local OldCount = #OldList
  local NewCount = #NewList
  if OldCount <= 0 then
    return false, nil
  end
  if NewCount == OldCount then
    for Index = 1, OldCount do
      local OldUID = self:GetFriendListUID(OldList[Index])
      local NewUID = self:GetFriendListUID(NewList[Index])
      if nil == OldUID or nil == NewUID or OldUID ~= NewUID then
        return false, nil
      end
    end
    return true, nil
  end
  if OldCount <= NewCount then
    return false, nil
  end
  local RemoveIndexes = {}
  local NewIdx = 1
  for OldIdx = 1, OldCount do
    local OldUID = self:GetFriendListUID(OldList[OldIdx])
    local NewUID = NewCount >= NewIdx and self:GetFriendListUID(NewList[NewIdx]) or nil
    if NewCount >= NewIdx and nil ~= OldUID and OldUID == NewUID then
      NewIdx = NewIdx + 1
    else
      RemoveIndexes[#RemoveIndexes + 1] = OldIdx - 1
    end
  end
  if NewCount >= NewIdx or #RemoveIndexes + NewCount ~= OldCount then
    return false, nil
  end
  return false, RemoveIndexes
end

function c_UMG_Chat_InitiateMain:TryRestoreFriendListSelectionAfterRemove(List, RemoveIndexes, NewListCount)
  if nil == List or nil == RemoveIndexes or 0 == #RemoveIndexes or NewListCount <= 0 then
    return
  end
  if not List.BP_SetSelectedItem or not List.GetEntryIndex then
    return
  end
  local ListIndex = 0
  local bIsGamepad = _SP.GameSettingSystem and nil ~= _SP.GameSettingSystem.GetCurrentInputDevice and 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
  if bIsGamepad then
    ListIndex = RemoveIndexes[1]
    if NewListCount <= ListIndex then
      ListIndex = NewListCount - 1
    end
  end
  if ListIndex < 0 then
    return
  end
  local EntryIndex = List:GetEntryIndex(ListIndex)
  if nil == EntryIndex or EntryIndex < 0 then
    return
  end
  List:BP_SetSelectedItem(EntryIndex)
end

function c_UMG_Chat_InitiateMain:RefreshFriendList(bMoveToTop)
  if not self.FriendUICommon or not self.FriendUICommon.GetSortedFriendList then
    _SP.Logger.LogWarn("[c_UMG_Chat_InitiateMain:RefreshFriendList] FriendUICommon missing")
    return
  end
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if not List or not List.BP_SetListItems then
    _SP.Logger.LogWarn("[c_UMG_Chat_InitiateMain:RefreshFriendList] UniFallView_List missing")
    return
  end
  local OldList = self.DisplayFriendList or {}
  local NewList = self.FriendUICommon:GetSortedFriendList(self.SelectedSortID, self.SortOrder, self.SearchKeyword) or {}
  local bSameUIDOrder, RemoveIndexes = self:CompareFriendListUIDDiff(OldList, NewList)
  self.DisplayFriendList = NewList
  local bUseVisibleItemRefresh = false
  if bSameUIDOrder and self.FriendUICommon and self.FriendUICommon.NotifyFriendListItemInfoUpdate then
    bUseVisibleItemRefresh = true
    self.FriendUICommon:NotifyFriendListItemInfoUpdate()
  end
  local bUseIncrementalRemove = false
  if not bUseVisibleItemRefresh and #NewList > 0 and nil ~= RemoveIndexes and 1 == #RemoveIndexes and List.RemoveItemByIndexArray then
    local EntryIndexes = {}
    for _, IndexInList in ipairs(RemoveIndexes) do
      local EntryIndex = List.GetEntryIndex and List:GetEntryIndex(IndexInList)
      if nil ~= EntryIndex and EntryIndex >= 0 then
        EntryIndexes[#EntryIndexes + 1] = EntryIndex
      end
    end
    if #EntryIndexes > 0 then
      bUseIncrementalRemove = true
      List:RemoveItemByIndexArray(EntryIndexes)
      self:TryRestoreFriendListSelectionAfterRemove(List, RemoveIndexes, #NewList)
    end
  end
  local bHasFriend = #self.DisplayFriendList > 0
  if not bUseVisibleItemRefresh and not bUseIncrementalRemove then
    local Count = #NewList
    local ListLen = List.GetListItems and List:GetListItems() or 0
    if ListLen <= 0 then
      List:BP_SetListItems(Count)
    elseif Count ~= ListLen then
      List:BP_ResetItems(Count)
    elseif List.ResetAllItems then
      List:ResetAllItems()
    end
    if bHasFriend then
      List:BP_SetSelectedItem(0)
    end
  end
  if not bUseVisibleItemRefresh and false ~= bMoveToTop and List.ScrollToTop then
    List:ScrollToTop()
  end
  self:RefreshFriendCountText()
  if not bHasFriend then
    local EmptyTipTextID = self.SearchKeyword and self.SearchKeyword ~= "" and 1011200066 or 1011200067
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text", EmptyTipTextID)
  end
  local StateSwitcher = self.WidgetBP and self.WidgetBP.WidgetSwitcher_State
  if StateSwitcher and StateSwitcher.SetActiveWidgetIndex then
    StateSwitcher:SetActiveWidgetIndex(bHasFriend and 0 or 1)
  else
    _SP.Logger.LogWarn("[c_UMG_Chat_InitiateMain:RefreshFriendList] WidgetSwitcher_State missing")
  end
  self:ApplyNavigationContextId(bHasFriend)
end

function c_UMG_Chat_InitiateMain:CloseInitiateWidget()
  if self.ChatInitiateUI and self.ChatInitiateUI.TryExitSystem then
    self.ChatInitiateUI:TryExitSystem()
  else
    _SP.Logger.LogWarn("[c_UMG_Chat_InitiateMain:CloseInitiateWidget] ChatInitiateUI.TryExitSystem missing")
  end
end

function c_UMG_Chat_InitiateMain:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:CloseInitiateWidget()
end

function c_UMG_Chat_InitiateMain:BindEvent_UMG_Friend_Search_Btn_Close_ButtonClickedEvent()
  self:ClearFriendSearchInput()
end

function c_UMG_Chat_InitiateMain:BindEvent_UniFallView_List_BP_OnEntryInitialized(_, _, _)
end

function c_UMG_Chat_InitiateMain:BindEvent_UniFallView_List_BP_OnEntryReleased(_, _, _)
end

return c_UMG_Chat_InitiateMain
