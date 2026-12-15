local c_UMG_Friend_ApplyPopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DEFAULT_APPLY_LIMIT = 50
local DEFAULT_SORT_ID = 1
local DEFAULT_SORT_ORDER = 2

local function BuildApplyCountText(CurrentCount, LimitCount)
  local FormatText = _SP.MultiLanguageManager:GetLanguageTransData(1011200093) or ""
  return _SP.LocalizeUtil.FormatText(FormatText, tostring(CurrentCount), tostring(LimitCount))
end

function c_UMG_Friend_ApplyPopup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Limit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ApplyNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Clear_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Clear_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_AllPassed_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_AllPassed_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.FriendUICommon = self:GetOtherSubModule("FriendUICommon")
  self.Socialization = self:GetOtherSubModule("Socialization")
  self.FriendApplyUI = self.ParentSubModule:GetSubModuleSystem("FriendApplyUI")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.SelectedSortID = DEFAULT_SORT_ID
  self.SortOrder = DEFAULT_SORT_ORDER
  self.bSkipReadReddot = false
  self.DisplayFriendApplyList = {}
  self.ReceivedFriendApplyListChangedBindID = nil
  self.HandleFriendApplyResultBindID = nil
  self.VisibleUIDSet = {}
  self.ReadUIDSet = {}
  self.VisibleIndexUIDMap = {}
end

function c_UMG_Friend_ApplyPopup:OnUnInitialize()
  self:UnBindReceivedFriendApplyListChangedDelegate()
  self:ClearHandleFriendApplyResultDelegate()
  self:ClearDisplayList()
  self.FriendUICommon = nil
  self.Socialization = nil
  self.FriendApplyUI = nil
  self.RedDotUIModule = nil
  self.SelectedSortID = nil
  self.SortOrder = nil
  self.DisplayFriendApplyList = nil
  self.VisibleUIDSet = nil
  self.ReadUIDSet = nil
  self.VisibleIndexUIDMap = nil
end

function c_UMG_Friend_ApplyPopup:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1011200027)
  self:SetWidgetLuaBindingLocalizedText("Btn_Clear_Text_Info_Text", 1011200094)
  self:SetWidgetLuaBindingLocalizedText("Btn_Clear_Key_Console_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("Btn_AllPassed_Text_Info_Text", 1011200095)
  self:SetWidgetLuaBindingLocalizedText("Btn_AllPassed_Key_Console_Txt_Key_Text", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("Text_Limit_Text", 1011200097)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text", 1011200029)
  self:BindReceivedFriendApplyListChangedDelegate()
  self:SetupFriendApplySort()
  self:RefreshFriendApplyList()
  if self.WidgetBP and self.WidgetBP.UniFallView_List then
    self.WidgetBP.UniFallView_List:PlayAnimationByOrder(0.03)
  end
end

function c_UMG_Friend_ApplyPopup:OnHidden()
end

function c_UMG_Friend_ApplyPopup:Common_Out_OnAnimationEnd()
  self:UnBindReceivedFriendApplyListChangedDelegate()
  self:ClearHandleFriendApplyResultDelegate()
  self:ClearDisplayList()
  c_UMG_Friend_ApplyPopup.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_Friend_ApplyPopup:GetFriendApplyRedDotConfig()
  local Config = _SP.DataManager.DataEnumTypeConfig
  return Config and Config.RedDotClientConfigType and Config.RedDotClientConfigType.Socialization_Friend_ApplyItem
end

function c_UMG_Friend_ApplyPopup:GetFriendApplyRedDotIndicator()
  local WidgetBP = self.WidgetBP
  if not (WidgetBP and self.ViewModel) or not self.ViewModel.GetWidgetLuaObjectByUserWidget then
    return nil
  end
  local IndicatorWidget = WidgetBP.RedDotIndicator
  if IndicatorWidget then
    local Controller = self.ViewModel:GetWidgetLuaObjectByUserWidget(IndicatorWidget)
    if Controller and Controller.AddEntryRedDotInfo and Controller.UpdateRedDot then
      return Controller
    end
  end
  return nil
end

function c_UMG_Friend_ApplyPopup:IsFriendApplyUIDRead(UID)
  return self.ReadUIDSet[UID] == true
end

function c_UMG_Friend_ApplyPopup:MarkFriendApplyUIDsRead(UIDList)
  if self.bSkipReadReddot then
    return
  end
  local ConfigType = self:GetFriendApplyRedDotConfig()
  local ValidUIDList = {}
  local ValidUIDSet = {}
  for _, RawUID in ipairs(UIDList or {}) do
    local UID = self:GetApplyUID(RawUID)
    if UID and not ValidUIDSet[UID] then
      ValidUIDSet[UID] = true
      ValidUIDList[#ValidUIDList + 1] = UID
      self.ReadUIDSet[UID] = true
      self.VisibleUIDSet[UID] = nil
      for Index, VisibleUID in pairs(self.VisibleIndexUIDMap) do
        if VisibleUID == UID then
          self.VisibleIndexUIDMap[Index] = nil
        end
      end
    end
  end
  if 0 == #ValidUIDList then
    return
  end
  if self.RedDotUIModule and ConfigType and self.RedDotUIModule.MarkDynamicRedDotRead then
    self.RedDotUIModule:MarkDynamicRedDotRead(ConfigType, ValidUIDList)
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_ApplyPopup:MarkFriendApplyUIDsRead] RedDotUI/config missing")
  end
end

function c_UMG_Friend_ApplyPopup:OnFriendApplyEntryLeaving(UID)
  UID = self:GetApplyUID(UID)
  if not UID then
    return
  end
  self.VisibleUIDSet[UID] = nil
  if not self:IsFriendApplyUIDRead(UID) then
    self:MarkFriendApplyUIDsRead({UID})
  end
end

function c_UMG_Friend_ApplyPopup:OnFriendApplyEntryInitialized(EntryIndex, EntryWidget, EntryControllerID)
  local Index = tonumber(EntryIndex)
  if nil == Index then
    return
  end
  Index = math.floor(Index)
  local UID
  if EntryControllerID and self.ViewModel and self.ViewModel.GetWidgetLuaObjectByID then
    local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
    if EntryController and EntryController.GetFriendUID then
      UID = self:GetApplyUID(EntryController:GetFriendUID())
    end
  end
  if not UID then
    local Friend = (self.DisplayFriendApplyList or {})[Index + 1]
    UID = self:GetApplyUID(Friend)
  end
  local PreviousUID = self.VisibleIndexUIDMap[Index]
  if PreviousUID and PreviousUID ~= UID then
    self:OnFriendApplyEntryLeaving(PreviousUID)
  end
  self.VisibleIndexUIDMap[Index] = UID
  if not UID then
    _SP.Logger.LogWarn("[c_UMG_Friend_ApplyPopup:OnFriendApplyEntryInitialized] invalid UID, index=%s", tostring(Index))
    return
  end
  self.VisibleUIDSet[UID] = true
end

function c_UMG_Friend_ApplyPopup:OnFriendApplyEntryReleased(EntryIndex, EntryControllerID)
  local Index = tonumber(EntryIndex)
  if nil == Index then
    return
  end
  Index = math.floor(Index)
  local UID = self.VisibleIndexUIDMap[Index]
  if not UID and EntryControllerID and self.ViewModel and self.ViewModel.GetWidgetLuaObjectByID then
    local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
    if EntryController and EntryController.GetFriendUID then
      UID = self:GetApplyUID(EntryController:GetFriendUID())
    end
  end
  self.VisibleIndexUIDMap[Index] = nil
  if UID then
    self:OnFriendApplyEntryLeaving(UID)
  end
end

function c_UMG_Friend_ApplyPopup:BindReceivedFriendApplyListChangedDelegate()
  local Socialization = self.Socialization
  if nil == Socialization then
    _SP.Logger.LogWarn("[c_UMG_Friend_ApplyPopup:BindReceivedFriendApplyListChangedDelegate] Socialization missing")
    return
  end
  if nil == self.ReceivedFriendApplyListChangedBindID and Socialization.RegisterOnReceivedFriendApplyListChangedDelegate then
    self.ReceivedFriendApplyListChangedBindID = Socialization:RegisterOnReceivedFriendApplyListChangedDelegate(self, self.OnReceivedFriendApplyListChanged)
  end
end

function c_UMG_Friend_ApplyPopup:UnBindReceivedFriendApplyListChangedDelegate()
  local Socialization = self.Socialization
  if self.ReceivedFriendApplyListChangedBindID == nil then
    return
  end
  if Socialization and Socialization.UnRegisterOnReceivedFriendApplyListChangedDelegate then
    Socialization:UnRegisterOnReceivedFriendApplyListChangedDelegate(self.ReceivedFriendApplyListChangedBindID)
  end
  self.ReceivedFriendApplyListChangedBindID = nil
end

function c_UMG_Friend_ApplyPopup:OnReceivedFriendApplyListChanged()
  self:RefreshFriendApplyList(false)
end

function c_UMG_Friend_ApplyPopup:ClearDisplayList()
  local VisibleUIDList = {}
  for UID in pairs(self.VisibleUIDSet or {}) do
    VisibleUIDList[#VisibleUIDList + 1] = UID
  end
  self:MarkFriendApplyUIDsRead(VisibleUIDList)
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if List and List.ClearItems then
    List:ClearItems()
  end
  self.VisibleUIDSet = {}
  self.ReadUIDSet = {}
  self.VisibleIndexUIDMap = {}
  self.DisplayFriendApplyList = {}
  local IndicatorController = self:GetFriendApplyRedDotIndicator()
  if IndicatorController then
    if IndicatorController.CleanRedDotEntryInfo then
      IndicatorController:CleanRedDotEntryInfo()
    end
    if IndicatorController.CleanRedDot then
      IndicatorController:CleanRedDot()
    end
  end
  self:RefreshApplyCount()
  local StateSwitcher = self.WidgetBP and self.WidgetBP.WidgetSwitcher_State
  if StateSwitcher and StateSwitcher.SetActiveWidgetIndex then
    StateSwitcher:SetActiveWidgetIndex(1)
  end
  self:SetWidgetLuaBindingValue("Overlay_Bottom_Visibility", UE.ESlateVisibility.Collapsed)
  self:ApplyApplyPopupNavigationContextId(false)
end

function c_UMG_Friend_ApplyPopup:GetFriendApplyLimit()
  local Socialization = self and self.Socialization
  if Socialization and Socialization.GetMaxFriendApplyCount then
    local Limit = tonumber(Socialization:GetMaxFriendApplyCount())
    if Limit and Limit > 0 then
      return Limit
    end
  end
  return DEFAULT_APPLY_LIMIT
end

function c_UMG_Friend_ApplyPopup:RefreshApplyCount()
  local CurrentCount = #(self.DisplayFriendApplyList or {})
  local LimitCount = self:GetFriendApplyLimit()
  self:SetWidgetLuaBindingValue("Text_ApplyNumber_Text", BuildApplyCountText(CurrentCount, LimitCount))
  self:SetWidgetLuaBindingValue("Overlay_Limit_Visibility", CurrentCount >= LimitCount and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Friend_ApplyPopup:SetupFriendApplySort()
  local FilterWidget = self.WidgetBP and self.WidgetBP.UMG_Common_Filter_Group
  local FilterController = self.ViewModel:GetWidgetLuaObjectByUserWidget(FilterWidget)
  local Config = self.FriendUICommon and self.FriendUICommon.SubModuleConfig
  if not (FilterController and FilterController.SetShowData) or not Config then
    _SP.Logger.LogWarn("[c_UMG_Friend_ApplyPopup:SetupFriendApplySort] filter controller or FriendUICommon missing")
    return
  end
  self.SelectedSortID = Config.FriendApplySortID.ApplyFriend or DEFAULT_SORT_ID
  self.SortOrder = Config.SortOrder.Desc or DEFAULT_SORT_ORDER
  FilterController:SetShowData({
    OptionList = Config.FriendApplySortOptionList,
    SelectedID = self.SelectedSortID,
    SortOrder = self.SortOrder,
    bShowFilter = false,
    bShowReverse = true,
    OnFilterRuleChanged = function(Rule)
      if type(Rule) ~= "table" then
        _SP.Logger.LogWarn("[c_UMG_Friend_ApplyPopup:SetupFriendApplySort] invalid filter rule")
        return
      end
      local SelectedSortID = Rule.SelectedID
      local SortOrder = Rule.SortOrder
      if self.SelectedSortID == SelectedSortID and self.SortOrder == SortOrder then
        return
      end
      self.SelectedSortID = SelectedSortID
      self.SortOrder = SortOrder
      self:RefreshFriendApplyList()
    end
  })
end

function c_UMG_Friend_ApplyPopup:ApplyApplyPopupNavigationContextId(bHasItem)
  if not self.WidgetBP then
    return
  end
  local ContextId = bHasItem and 1 or 2
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, ContextId, true)
end

function c_UMG_Friend_ApplyPopup:GetApplyUID(Friend)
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

function c_UMG_Friend_ApplyPopup:CollectFriendApplyRemoveIndexes(OldList, NewList)
  if type(OldList) ~= "table" or type(NewList) ~= "table" then
    return nil
  end
  local OldCount = #OldList
  local NewCount = #NewList
  if OldCount <= 0 or OldCount <= NewCount then
    return nil
  end
  local RemoveIndexes = {}
  local NewIdx = 1
  for OldIdx = 1, OldCount do
    local OldUID = self:GetApplyUID(OldList[OldIdx])
    local NewUID = NewCount >= NewIdx and self:GetApplyUID(NewList[NewIdx]) or nil
    if NewCount >= NewIdx and nil ~= OldUID and OldUID == NewUID then
      NewIdx = NewIdx + 1
    else
      RemoveIndexes[#RemoveIndexes + 1] = OldIdx - 1
    end
  end
  if NewCount >= NewIdx or #RemoveIndexes + NewCount ~= OldCount then
    return nil
  end
  return RemoveIndexes
end

function c_UMG_Friend_ApplyPopup:TryRestoreApplyListSelectionAfterRemove(List, RemoveIndexes, NewListCount)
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

function c_UMG_Friend_ApplyPopup:MarkFriendApplyUIDsLeavingAfterRefresh(NewDisplayFriendApplyList, bMoveToTop)
  local NewIndexByUID = {}
  for Index, Friend in ipairs(NewDisplayFriendApplyList or {}) do
    local UID = self:GetApplyUID(Friend)
    if UID then
      NewIndexByUID[UID] = Index - 1
    end
  end
  local VisibleIndexSet = {}
  local VisibleCount = 0
  for Index in pairs(self.VisibleIndexUIDMap or {}) do
    VisibleIndexSet[Index] = true
    VisibleCount = VisibleCount + 1
  end
  if false ~= bMoveToTop then
    VisibleIndexSet = {}
    for Index = 0, VisibleCount - 1 do
      VisibleIndexSet[Index] = true
    end
  end
  local LeavingUIDList = {}
  for UID in pairs(self.VisibleUIDSet or {}) do
    local NewIndex = NewIndexByUID[UID]
    if nil == NewIndex or not VisibleIndexSet[NewIndex] then
      LeavingUIDList[#LeavingUIDList + 1] = UID
    end
  end
  self:MarkFriendApplyUIDsRead(LeavingUIDList)
end

function c_UMG_Friend_ApplyPopup:RefreshFriendApplyList(bMoveToTop)
  if not self.FriendUICommon or not self.FriendUICommon.GetSortedFriendApplyList then
    _SP.Logger.LogWarn("[c_UMG_Friend_ApplyPopup:RefreshFriendApplyList] FriendUICommon missing")
    return
  end
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if not List or not List.BP_SetListItems then
    _SP.Logger.LogWarn("[c_UMG_Friend_ApplyPopup:RefreshFriendApplyList] UniFallView_List missing")
    return
  end
  local OldList = self.DisplayFriendApplyList or {}
  local NewList = self.FriendUICommon:GetSortedFriendApplyList(self.SelectedSortID, self.SortOrder) or {}
  self:MarkFriendApplyUIDsLeavingAfterRefresh(NewList, bMoveToTop)
  local RemoveIndexes = self:CollectFriendApplyRemoveIndexes(OldList, NewList)
  self.DisplayFriendApplyList = NewList
  local bUseIncrementalRemove = false
  if #NewList > 0 and nil ~= RemoveIndexes and List.RemoveItemByIndexArray then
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
      self:TryRestoreApplyListSelectionAfterRemove(List, RemoveIndexes, #NewList)
    end
  end
  local bHasApply = #self.DisplayFriendApplyList > 0
  if not bUseIncrementalRemove then
    local Count = #NewList
    local ListLen = List.GetEntryListNum and List:GetEntryListNum() or 0
    if ListLen <= 0 then
      List:BP_SetListItems(Count)
    elseif Count ~= ListLen then
      List:BP_ResetItems(Count)
    elseif List.ResetAllItems then
      List:ResetAllItems()
    end
    if bHasApply then
      List:BP_SetSelectedItem(0)
    end
  end
  if false ~= bMoveToTop and List.ScrollToTop then
    List:ScrollToTop()
  end
  self:RefreshApplyCount()
  self:RefreshFriendApplyRedDotIndicator()
  local StateSwitcher = self.WidgetBP and self.WidgetBP.WidgetSwitcher_State
  if StateSwitcher and StateSwitcher.SetActiveWidgetIndex then
    StateSwitcher:SetActiveWidgetIndex(bHasApply and 0 or 1)
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_ApplyPopup:RefreshFriendApplyList] WidgetSwitcher_State missing")
  end
  self:SetWidgetLuaBindingValue("Overlay_Bottom_Visibility", bHasApply and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:ApplyApplyPopupNavigationContextId(bHasApply)
end

function c_UMG_Friend_ApplyPopup:RefreshFriendApplyRedDotIndicator()
  local IndicatorController = self:GetFriendApplyRedDotIndicator()
  if not IndicatorController then
    return
  end
  if IndicatorController.CleanRedDotEntryInfo then
    IndicatorController:CleanRedDotEntryInfo()
  end
  local ConfigType = self:GetFriendApplyRedDotConfig()
  if not ConfigType then
    _SP.Logger.LogWarn("[c_UMG_Friend_ApplyPopup:RefreshFriendApplyRedDotIndicator] config missing")
    return
  end
  if 0 == #(self.DisplayFriendApplyList or {}) then
    if IndicatorController.CleanRedDot then
      IndicatorController:CleanRedDot()
    end
    return
  end
  for Index, Friend in ipairs(self.DisplayFriendApplyList or {}) do
    local UID = self:GetApplyUID(Friend)
    if UID then
      IndicatorController:AddEntryRedDotInfo(ConfigType, Index - 1, UID)
    end
  end
  IndicatorController:UpdateRedDot()
end

function c_UMG_Friend_ApplyPopup:GetFriendDataByIndex(Index)
  if nil == Index then
    return nil
  end
  local Friend = (self.DisplayFriendApplyList or {})[Index + 1]
  if nil == Friend then
    return nil
  end
  return {
    SourceType = "FriendApplyList",
    Data = Friend,
    SearchKeyword = ""
  }
end

function c_UMG_Friend_ApplyPopup:CloseApplyPopupWidget()
  local ViewModel = not self.ViewModel and self.ParentSubModule and self.ParentSubModule.GetViewModel and self.ParentSubModule:GetViewModel()
  local WidgetName = self.ParentSubModule and self.ParentSubModule.GetTabWidgetName and self.ParentSubModule:GetTabWidgetName() or "UMG_Friend_Management"
  local Management = ViewModel and ViewModel:GetWidgetLuaObject(WidgetName)
  if nil ~= Management and nil ~= Management.ClearNeedRestoreApplyUI then
    Management:ClearNeedRestoreApplyUI()
  end
  local FriendApplyUI = self.FriendApplyUI
  if FriendApplyUI and FriendApplyUI.TryExitSystem then
    FriendApplyUI:TryExitSystem()
  end
end

function c_UMG_Friend_ApplyPopup:GetReceivedFriendApplyUIDList()
  local UIDList = {}
  local UIDSet = {}
  for _, Friend in ipairs(self.DisplayFriendApplyList or {}) do
    local UID = self:GetApplyUID(Friend)
    if UID and not UIDSet[UID] then
      UIDSet[UID] = true
      UIDList[#UIDList + 1] = UID
    end
  end
  return UIDList
end

function c_UMG_Friend_ApplyPopup:RequestHandleAllFriendApply(bAccept)
  local Socialization = self.Socialization
  if not Socialization or not Socialization.Request_HandleFriendApply then
    _SP.Logger.LogWarn("[c_UMG_Friend_ApplyPopup:RequestHandleAllFriendApply] Socialization missing")
    return
  end
  local UIDList = self:GetReceivedFriendApplyUIDList()
  if 0 == #UIDList then
    _SP.Logger.LogWarn("[c_UMG_Friend_ApplyPopup:RequestHandleAllFriendApply] empty UIDList")
    return
  end
  self:MarkFriendApplyUIDsRead(UIDList)
  _SP.Logger.LogFormat("[c_UMG_Friend_ApplyPopup:RequestHandleAllFriendApply] count=%s bAccept=%s", tostring(#UIDList), tostring(true == bAccept))
  Socialization:Request_HandleFriendApply(UIDList, true == bAccept)
end

function c_UMG_Friend_ApplyPopup:ClearHandleFriendApplyResultDelegate()
  if self.HandleFriendApplyResultBindID == nil then
    return
  end
  local Socialization = self.Socialization
  if Socialization and Socialization.UnRegisterOnHandleFriendApplyResultDelegate then
    Socialization:UnRegisterOnHandleFriendApplyResultDelegate(self.HandleFriendApplyResultBindID)
  end
  self.HandleFriendApplyResultBindID = nil
end

function c_UMG_Friend_ApplyPopup:OnHandleFriendApplyResult(UIDList, bAccept, bSuccess)
  if not bAccept then
    return
  end
  self:ClearHandleFriendApplyResultDelegate()
  if not bSuccess then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if Popup and Popup.ShowToastWidgetByID then
    Popup:ShowToastWidgetByID(1011200112)
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_ApplyPopup:OnHandleFriendApplyResult] ShowToastWidgetByID missing")
  end
end

function c_UMG_Friend_ApplyPopup:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self:CloseApplyPopupWidget()
end

function c_UMG_Friend_ApplyPopup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:CloseApplyPopupWidget()
end

function c_UMG_Friend_ApplyPopup:BindEvent_UniFallView_List_BP_OnEntryInitialized(EntryIndex, EntryWidget, EntryControllerID)
  self:OnFriendApplyEntryInitialized(EntryIndex, EntryWidget, EntryControllerID)
end

function c_UMG_Friend_ApplyPopup:BindEvent_UniFallView_List_BP_OnEntryReleased(EntryIndex, EntryWidget, EntryControllerID)
  self:OnFriendApplyEntryReleased(EntryIndex, EntryControllerID)
end

function c_UMG_Friend_ApplyPopup:BindEvent_UniFallView_List_BP_OnListInitFinished()
  self:RefreshApplyCount()
end

function c_UMG_Friend_ApplyPopup:BindEvent_Btn_Clear_ButtonClickedEvent()
  if 0 == #self:GetReceivedFriendApplyUIDList() then
    return
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  if not PopupModule then
    _SP.Logger.LogWarn("[c_UMG_Friend_ApplyPopup:BindEvent_Btn_Clear_ButtonClickedEvent] Popup missing")
    return
  end
  local PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    _SP.Logger.LogWarn("[c_UMG_Friend_ApplyPopup:BindEvent_Btn_Clear_ButtonClickedEvent] PopupSystem missing")
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1019900004)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1011200108)
  
  function args.confirmCallBack()
    self:RequestHandleAllFriendApply(false)
  end
  
  function args.cancelCallBack()
  end
  
  args.luaObject = self
  PopupSystem:OnOpenDialog(args)
end

function c_UMG_Friend_ApplyPopup:BindEvent_Btn_AllPassed_ButtonClickedEvent()
  local Socialization = self.Socialization
  self:ClearHandleFriendApplyResultDelegate()
  if Socialization and Socialization.RegisterOnHandleFriendApplyResultDelegate then
    self.HandleFriendApplyResultBindID = Socialization:RegisterOnHandleFriendApplyResultDelegate(self, self.OnHandleFriendApplyResult)
  end
  self:RequestHandleAllFriendApply(true)
end

return c_UMG_Friend_ApplyPopup
