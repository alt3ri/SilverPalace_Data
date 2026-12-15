local c_UMG_Friend_SearchResults = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Friend_SearchResults:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Friend_AddSearch_Text_Search_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_AddSearch_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_AddSearch_Key_View_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_AddSearch_Key_Close_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_AddSearch_Key_Paste_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_AddSearch_Key_Search_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.Socialization = self:GetOtherSubModule("Socialization")
  self.FriendUICommon = self:GetOtherSubModule("FriendUICommon")
  self.FriendSearchUI = self.ParentSubModule:GetSubModuleSystem("FriendSearchUI")
  self.FriendUI = self.ParentSubModule:GetSubModuleSystem("FriendUI")
  self.FriendRecommendedUI = self.ParentSubModule:GetSubModuleSystem("FriendRecommendedUI")
  self.DisplayFriendSearchResultList = {}
  self.SearchKeyword = ""
  self.FriendSearchResultChangedBindID = nil
  self.SearchResultListScrolledBindID = nil
  self.bHasNextSearchPage = true
  self.PendingRestoreSwitchParams = nil
  self:BindSearchResultListScrolled()
  self:UpdateSearchSwitcherState("")
end

function c_UMG_Friend_SearchResults:OnUnInitialize()
  self:UnBindSearchResultListScrolled()
  self:UnBindFriendSearchResultChangedDelegate()
  self:ClearDisplayList()
  self.Socialization = nil
  self.FriendUICommon = nil
  self.FriendSearchUI = nil
  self.FriendUI = nil
  self.FriendRecommendedUI = nil
  self.DisplayFriendSearchResultList = nil
  self.SearchKeyword = nil
  self.bHasNextSearchPage = nil
  self.PendingRestoreSwitchParams = nil
end

function c_UMG_Friend_SearchResults:OnShow()
  local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
  local PrimaryTitleTextID = MainFrameModule and MainFrameModule.SubModuleConfig and MainFrameModule.SubModuleConfig.PrimaryTitleTextID
  if PrimaryTitleTextID then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", PrimaryTitleTextID)
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1011200092)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text", 1011200101)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex", 1)
  self:SetWidgetLuaBindingLocalizedText("UMG_Friend_AddSearch_Text_Search_HintText", 1011200021)
  self:SetWidgetLuaBindingLocalizedText("UMG_Friend_AddSearch_Key_View_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("UMG_Friend_AddSearch_Key_Close_Txt_Key_Text", 1000001029)
  self:SetWidgetLuaBindingLocalizedText("UMG_Friend_AddSearch_Key_Paste_Txt_Key_Text", 1000001029)
  self:SetWidgetLuaBindingLocalizedText("UMG_Friend_AddSearch_Key_Search_Txt_Key_Text", 1000001003)
  local FriendSearchUI = self.FriendSearchUI
  local CachedSwitchParams = FriendSearchUI and FriendSearchUI.ConsumeCachedSwitchParams and FriendSearchUI:ConsumeCachedSwitchParams()
  if nil ~= CachedSwitchParams then
    self.SearchKeyword = CachedSwitchParams.Keyword or ""
    self.PendingRestoreSwitchParams = CachedSwitchParams
  else
    self.SearchKeyword = FriendSearchUI and FriendSearchUI.GetSearchKeyword and FriendSearchUI:GetSearchKeyword() or ""
    self.PendingRestoreSwitchParams = nil
  end
  local TextSearch = self:GetSearchTextWidget()
  if TextSearch and TextSearch.SetText then
    TextSearch:SetText(self.SearchKeyword)
  end
  self:OnSearchTextChanged()
  self:ClearDisplayList()
  self:BindFriendSearchResultChangedDelegate()
  self:RefreshSearchResultList()
end

function c_UMG_Friend_SearchResults:OnHidden()
  local FriendRecommendedUI = self.FriendRecommendedUI
  if FriendRecommendedUI and FriendRecommendedUI.SetPendingAddSearchKeyword then
    FriendRecommendedUI:SetPendingAddSearchKeyword(self:GetSearchText())
  end
end

function c_UMG_Friend_SearchResults:Common_Out_OnAnimationEnd()
  self:UnBindFriendSearchResultChangedDelegate()
  self:ClearDisplayList()
  self.PendingRestoreSwitchParams = nil
  self.SearchKeyword = ""
  local TextSearch = self:GetSearchTextWidget()
  if TextSearch and TextSearch.SetText then
    TextSearch:SetText("")
  end
  self:UpdateSearchSwitcherState("")
  c_UMG_Friend_SearchResults.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_Friend_SearchResults:BindFriendSearchResultChangedDelegate()
  local Socialization = self.Socialization
  if nil == Socialization then
    _SP.Logger.LogWarn("[c_UMG_Friend_SearchResults:BindFriendSearchResultChangedDelegate] Socialization missing")
    return
  end
  if nil == self.FriendSearchResultChangedBindID and Socialization.RegisterOnFriendSearchResultChangedDelegate then
    self.FriendSearchResultChangedBindID = Socialization:RegisterOnFriendSearchResultChangedDelegate(self, self.OnFriendSearchResultChanged)
  end
end

function c_UMG_Friend_SearchResults:UnBindFriendSearchResultChangedDelegate()
  local Socialization = self.Socialization
  if self.FriendSearchResultChangedBindID == nil then
    return
  end
  if Socialization and Socialization.UnRegisterOnFriendSearchResultChangedDelegate then
    Socialization:UnRegisterOnFriendSearchResultChangedDelegate(self.FriendSearchResultChangedBindID)
  end
  self.FriendSearchResultChangedBindID = nil
end

function c_UMG_Friend_SearchResults:OnFriendSearchResultChanged()
  local FriendSearchUI = self.FriendSearchUI
  if FriendSearchUI and FriendSearchUI.TrackDataReport_Friend_FriendSearch then
    FriendSearchUI:TrackDataReport_Friend_FriendSearch()
  end
  self:RefreshSearchResultList()
end

function c_UMG_Friend_SearchResults:RequestSearchFriend(Keyword)
  local SearchKeyword = Keyword and tostring(Keyword) or self:GetSearchText()
  SearchKeyword = string.gsub(SearchKeyword, "^%s+", "")
  SearchKeyword = string.gsub(SearchKeyword, "%s+$", "")
  self.SearchKeyword = SearchKeyword
  if "" == SearchKeyword then
    self:ClearDisplayList()
    return
  end
  local Socialization = self.Socialization
  if not Socialization or not Socialization.Request_SearchFriend then
    _SP.Logger.LogWarn("[c_UMG_Friend_SearchResults:RequestSearchFriend] Socialization missing")
    return
  end
  local FriendSearchUI = self.FriendSearchUI
  if FriendSearchUI and FriendSearchUI.BeginFriendSearchTrack then
    FriendSearchUI:BeginFriendSearchTrack(SearchKeyword)
  end
  Socialization:Request_SearchFriend(SearchKeyword)
end

function c_UMG_Friend_SearchResults:RequestNextSearchFriendPage()
  local Socialization = self.Socialization
  if Socialization and Socialization.Request_NextSearchFriendPage then
    return Socialization:Request_NextSearchFriendPage()
  end
  return false
end

function c_UMG_Friend_SearchResults:BindSearchResultListScrolled()
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if nil == List then
    _SP.Logger.LogWarn("[c_UMG_Friend_SearchResults:BindSearchResultListScrolled] UniFallView_List missing")
    return
  end
  if nil == self.SearchResultListScrolledBindID and List.BP_OnListViewScrolled then
    self.SearchResultListScrolledBindID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(List.BP_OnListViewScrolled, self, self.OnSearchResultListScrolled)
  end
end

function c_UMG_Friend_SearchResults:UnBindSearchResultListScrolled()
  if self.SearchResultListScrolledBindID ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SearchResultListScrolledBindID)
    self.SearchResultListScrolledBindID = nil
  end
end

function c_UMG_Friend_SearchResults:OnSearchResultListScrolled(_, _ItemOffset, _DistanceRemaining)
  if not self.bHasNextSearchPage then
    return
  end
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if nil == List or not List.BP_IsItemVisible then
    return
  end
  local ItemCount = #(self.DisplayFriendSearchResultList or {})
  if ItemCount <= 0 and List.GetListItems then
    ItemCount = List:GetListItems() or 0
  end
  local LastIndex = ItemCount - 1
  if LastIndex < 0 or not List:BP_IsItemVisible(LastIndex) then
    return
  end
  if not self:RequestNextSearchFriendPage() then
    self.bHasNextSearchPage = false
  end
end

function c_UMG_Friend_SearchResults:GetSwitchParams()
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  local ListOffset = 0
  if List and List.GetScrollOffset then
    ListOffset = List:GetScrollOffset()
  end
  local SelectItemIndex
  if List and List.BP_GetSelectedItem then
    SelectItemIndex = List:BP_GetSelectedItem()
  end
  return {
    Keyword = self.SearchKeyword or self:GetSearchText() or "",
    ListOffset = tonumber(ListOffset) or 0,
    SelectItemIndex = SelectItemIndex
  }
end

function c_UMG_Friend_SearchResults:RestoreListSwitchState(ListOffset, SelectItemIndex)
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if nil == List then
    return
  end
  local Offset = tonumber(ListOffset)
  if nil ~= Offset and List.SetScrollOffset then
    List:SetScrollOffset(Offset)
  end
  local Index = tonumber(SelectItemIndex)
  if nil ~= Index and List.BP_SetSelectedItem then
    List:BP_SetSelectedItem(Index)
  end
end

function c_UMG_Friend_SearchResults:TryRestoreListSwitchStateOnListInitFinished()
  local Pending = self.PendingRestoreSwitchParams
  if nil == Pending then
    return
  end
  self.PendingRestoreSwitchParams = nil
  self:RestoreListSwitchState(Pending.ListOffset, Pending.SelectItemIndex)
end

function c_UMG_Friend_SearchResults:SetSearchKeyword(SearchKeyword)
  self.SearchKeyword = SearchKeyword and tostring(SearchKeyword) or ""
end

function c_UMG_Friend_SearchResults:GetSearchTextWidget()
  local SearchWidget = self.WidgetBP and self.WidgetBP.UMG_Friend_AddSearch
  return SearchWidget and SearchWidget.Text_Search or nil
end

function c_UMG_Friend_SearchResults:GetSearchText()
  local TextSearch = self:GetSearchTextWidget()
  if TextSearch and TextSearch.GetText then
    return tostring(TextSearch:GetText()) or ""
  end
  return ""
end

function c_UMG_Friend_SearchResults:BindEvent_UMG_Friend_AddSearch_Text_Search_OnTextChanged(Text)
  local TextSearch = self:GetSearchTextWidget()
  if TextSearch and TextSearch.IsComposing and TextSearch:IsComposing() then
    return
  end
  self:OnSearchTextChanged()
end

function c_UMG_Friend_SearchResults:BindEvent_UMG_Friend_AddSearch_Text_Search_OnTextCommitted(Text, CommitMethod)
  self:OnSearchTextChanged()
  if CommitMethod == UE.ETextCommit.OnEnter then
    self:BindEvent_UMG_Friend_AddSearch_Btn_Search_OnClicked()
  end
end

function c_UMG_Friend_SearchResults:OnSearchTextChanged()
  self:UpdateSearchSwitcherState(self:GetSearchText())
end

function c_UMG_Friend_SearchResults:UpdateSearchSwitcherState(SearchKeyword)
  local bHasText = nil ~= SearchKeyword and "" ~= SearchKeyword
  self:SetWidgetLuaBindingValue("UMG_Friend_AddSearch_WidgetSwitcher_State_ActiveWidgetIndex", bHasText and 0 or 1)
  local AddSearchWidget = self.WidgetBP and self.WidgetBP.UMG_Friend_AddSearch
  if AddSearchWidget then
    _SP.UIManager:SetNavigationContextId(AddSearchWidget, bHasText and 2 or 1, false, false)
  end
end

function c_UMG_Friend_SearchResults:ClearSearchInput()
  local TextSearch = self:GetSearchTextWidget()
  if TextSearch and TextSearch.SetText then
    TextSearch:SetText("")
  end
  self:OnSearchTextChanged()
end

function c_UMG_Friend_SearchResults:PasteSearchInput()
  local ClipboardText = ""
  if UE.USPUIFunctionLibrary and UE.USPUIFunctionLibrary.ClipboardPaste then
    ClipboardText = tostring(UE.USPUIFunctionLibrary.ClipboardPaste() or "")
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_SearchResults:PasteSearchInput] ClipboardPaste missing")
    return
  end
  ClipboardText = string.gsub(ClipboardText, "%s", "")
  if "" == ClipboardText then
    local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
    if MainFrameModule and MainFrameModule.ShowToastWidgetByID then
      MainFrameModule:ShowToastWidgetByID(1011200109)
    else
      _SP.Logger.LogWarn("[c_UMG_Friend_SearchResults:PasteSearchInput] ShowToastWidgetByID missing")
    end
    return
  end
  local TextSearch = self:GetSearchTextWidget()
  if not TextSearch or not TextSearch.SetText then
    _SP.Logger.LogWarn("[c_UMG_Friend_SearchResults:PasteSearchInput] Text_Search missing")
    return
  end
  local FriendUI = self.FriendUI
  if not FriendUI or not FriendUI.ClipFriendAddSearchKeyword then
    _SP.Logger.LogWarn("[c_UMG_Friend_SearchResults:PasteSearchInput] FriendUI missing")
    return
  end
  TextSearch:SetText(FriendUI:ClipFriendAddSearchKeyword(ClipboardText))
  self:OnSearchTextChanged()
end

function c_UMG_Friend_SearchResults:ClearDisplayList()
  self.DisplayFriendSearchResultList = {}
  self.bHasNextSearchPage = true
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if List and List.ClearItems then
    List:ClearItems()
  end
  local StateSwitcher = self.WidgetBP and self.WidgetBP.WidgetSwitcher_State
  if StateSwitcher and StateSwitcher.SetActiveWidgetIndex then
    StateSwitcher:SetActiveWidgetIndex(1)
  end
  self:ApplySearchResultsNavigationContextId(false)
end

function c_UMG_Friend_SearchResults:ApplySearchResultsNavigationContextId(bHasItem)
  if not self.WidgetBP then
    return
  end
  local ContextId = bHasItem and 1 or 2
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, ContextId, true)
end

function c_UMG_Friend_SearchResults:GetFriendListUID(Friend)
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

function c_UMG_Friend_SearchResults:CompareFriendListUIDDiff(OldList, NewList)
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

function c_UMG_Friend_SearchResults:IsFriendListUIDPrefixMatch(OldList, NewList)
  local OldCount = #OldList
  local NewCount = #NewList
  if OldCount <= 0 or OldCount >= NewCount then
    return false
  end
  for Index = 1, OldCount do
    local OldUID = self:GetFriendListUID(OldList[Index])
    local NewUID = self:GetFriendListUID(NewList[Index])
    if nil == OldUID or nil == NewUID or OldUID ~= NewUID then
      return false
    end
  end
  return true
end

function c_UMG_Friend_SearchResults:TryRestoreFriendListSelectionAfterRemove(List, RemoveIndexes, NewListCount)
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

function c_UMG_Friend_SearchResults:RefreshSearchResultList()
  local Socialization = self.Socialization
  if not Socialization or not Socialization.GetFriendSearchResultList then
    _SP.Logger.LogWarn("[c_UMG_Friend_SearchResults:RefreshSearchResultList] Socialization missing")
    return
  end
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if not List or not List.BP_SetListItems then
    _SP.Logger.LogWarn("[c_UMG_Friend_SearchResults:RefreshSearchResultList] UniFallView_List missing")
    return
  end
  local OldList = self.DisplayFriendSearchResultList or {}
  local NewList = Socialization:GetFriendSearchResultList() or {}
  local bSameUIDOrder, RemoveIndexes = self:CompareFriendListUIDDiff(OldList, NewList)
  self.DisplayFriendSearchResultList = NewList
  local NewCount = #NewList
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
      self:TryRestoreFriendListSelectionAfterRemove(List, RemoveIndexes, NewCount)
    end
  end
  local bUseIncrementalAppend = false
  if not bUseVisibleItemRefresh and not bUseIncrementalRemove and List.AddItems and self:IsFriendListUIDPrefixMatch(OldList, NewList) then
    bUseIncrementalAppend = true
    List:AddItems(NewCount - #OldList)
  end
  if not bUseVisibleItemRefresh and not bUseIncrementalRemove and not bUseIncrementalAppend then
    local ListLen = List.GetEntryListNum and List:GetEntryListNum() or 0
    if ListLen <= 0 then
      List:BP_SetListItems(NewCount)
    elseif NewCount ~= ListLen then
      List:BP_ResetItems(NewCount)
    elseif List.ResetAllItems then
      List:ResetAllItems()
    end
  end
  if not bUseVisibleItemRefresh and not bUseIncrementalRemove and not bUseIncrementalAppend and List.ScrollToTop then
    List:ScrollToTop()
  end
  local bHasResult = NewCount > 0
  local StateSwitcher = self.WidgetBP and self.WidgetBP.WidgetSwitcher_State
  if StateSwitcher and StateSwitcher.SetActiveWidgetIndex then
    StateSwitcher:SetActiveWidgetIndex(bHasResult and 0 or 1)
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_SearchResults:RefreshSearchResultList] WidgetSwitcher_State missing")
  end
  self:ApplySearchResultsNavigationContextId(bHasResult)
  if Socialization.GetFriendSearchHasMore then
    self.bHasNextSearchPage = Socialization:GetFriendSearchHasMore()
  end
end

function c_UMG_Friend_SearchResults:GetFriendDataByIndex(Index)
  if nil == Index then
    return nil
  end
  local Friend = (self.DisplayFriendSearchResultList or {})[Index + 1]
  if nil == Friend then
    return nil
  end
  return {
    SourceType = "FriendSearchResultList",
    Data = Friend,
    SearchKeyword = self.SearchKeyword or ""
  }
end

function c_UMG_Friend_SearchResults:CloseSearchResults()
  local FriendSearchUI = self.FriendSearchUI
  if FriendSearchUI and FriendSearchUI.TryExitSystem then
    FriendSearchUI:TryExitSystem()
  end
end

function c_UMG_Friend_SearchResults:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:CloseSearchResults()
end

function c_UMG_Friend_SearchResults:BindEvent_UMG_Friend_AddSearch_Btn_Close_ButtonClickedEvent()
  self:ClearSearchInput()
end

function c_UMG_Friend_SearchResults:BindEvent_UMG_Friend_AddSearch_Btn_Paste_OnClicked()
  self:PasteSearchInput()
end

function c_UMG_Friend_SearchResults:BindEvent_UMG_Friend_AddSearch_Btn_Search_OnClicked()
  local Keyword = self:GetSearchText()
  if "" == Keyword then
    local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
    if MainFrameModule and MainFrameModule.ShowToastWidgetByID then
      MainFrameModule:ShowToastWidgetByID(1011200102)
    end
    return
  else
    local FriendUI = self.FriendUI
    local MaxLength = FriendUI and FriendUI.GetFriendAddSearchKeywordMaxLength and FriendUI:GetFriendAddSearchKeywordMaxLength() or 20
    local KeywordLength = FriendUI and FriendUI.GetFriendAddSearchKeywordLength and FriendUI:GetFriendAddSearchKeywordLength(Keyword) or 0
    if MaxLength < KeywordLength then
      local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
      if MainFrameModule and MainFrameModule.ShowToastWidgetByID then
        MainFrameModule:ShowToastWidgetByID(6436)
      end
      return
    end
  end
  self:RequestSearchFriend(Keyword)
end

function c_UMG_Friend_SearchResults:BindEvent_UniFallView_List_BP_OnEntryInitialized(_, _, _)
end

function c_UMG_Friend_SearchResults:BindEvent_UniFallView_List_BP_OnEntryReleased(_, _, _)
end

function c_UMG_Friend_SearchResults:BindEvent_UniFallView_List_BP_OnListInitFinished()
  self:TryRestoreListSwitchStateOnListInitFinished()
end

return c_UMG_Friend_SearchResults
