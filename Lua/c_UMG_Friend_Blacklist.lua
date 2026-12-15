local c_UMG_Friend_Blacklist = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DEFAULT_BLACKLIST_LIMIT = 50

local function BuildBlacklistCountText(CurrentCount, LimitCount)
  local FormatText = _SP.MultiLanguageManager:GetLanguageTransData(1011200098) or ""
  return _SP.LocalizeUtil.FormatText(FormatText, tostring(CurrentCount), tostring(LimitCount))
end

function c_UMG_Friend_Blacklist:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Number_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.Socialization = self:GetOtherSubModule("Socialization")
  self.FriendBlackUI = self.ParentSubModule:GetSubModuleSystem("FriendBlackUI")
  self.DisplayBlacklist = {}
  self.BlacklistChangedBindID = nil
  self.PSBlacklistChangedBindID = nil
  self.bIsPSBlacklist = false
end

function c_UMG_Friend_Blacklist:OnUnInitialize()
  self:UnBindBlacklistChangedDelegate()
  self:ClearDisplayList()
  self.Socialization = nil
  self.FriendBlackUI = nil
  self.DisplayBlacklist = nil
  self.bIsPSBlacklist = false
end

function c_UMG_Friend_Blacklist:SetIsPSBlacklist(bIsPSBlacklist)
  self.bIsPSBlacklist = true == bIsPSBlacklist
end

function c_UMG_Friend_Blacklist:OnShow()
  local TitleLocID = self.bIsPSBlacklist and 1011200090 or 1011200026
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", TitleLocID)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text", 1011200028)
  self:SetWidgetLuaBindingValue("Text_Number_Visibility", self.bIsPSBlacklist and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:BindBlacklistChangedDelegate()
  self:RefreshBlacklist()
  if self.WidgetBP and self.WidgetBP.UniFallView_List then
    self.WidgetBP.UniFallView_List:PlayAnimationByOrder(0.03)
  end
end

function c_UMG_Friend_Blacklist:OnHidden()
end

function c_UMG_Friend_Blacklist:Common_Out_OnAnimationEnd()
  self:UnBindBlacklistChangedDelegate()
  self:ClearDisplayList()
  self.bIsPSBlacklist = false
  c_UMG_Friend_Blacklist.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_Friend_Blacklist:BindBlacklistChangedDelegate()
  local Socialization = self.Socialization
  if nil == Socialization then
    _SP.Logger.LogWarn("[c_UMG_Friend_Blacklist:BindBlacklistChangedDelegate] Socialization missing")
    return
  end
  if self.bIsPSBlacklist then
    if nil == self.PSBlacklistChangedBindID and Socialization.RegisterOnPSBlacklistChangedDelegate then
      self.PSBlacklistChangedBindID = Socialization:RegisterOnPSBlacklistChangedDelegate(self, self.OnPSBlacklistChanged)
    end
  elseif nil == self.BlacklistChangedBindID and Socialization.RegisterOnBlacklistChangedDelegate then
    self.BlacklistChangedBindID = Socialization:RegisterOnBlacklistChangedDelegate(self, self.OnBlacklistChanged)
  end
end

function c_UMG_Friend_Blacklist:UnBindBlacklistChangedDelegate()
  local Socialization = self.Socialization
  if self.BlacklistChangedBindID ~= nil then
    if Socialization and Socialization.UnRegisterOnBlacklistChangedDelegate then
      Socialization:UnRegisterOnBlacklistChangedDelegate(self.BlacklistChangedBindID)
    end
    self.BlacklistChangedBindID = nil
  end
  if nil ~= self.PSBlacklistChangedBindID then
    if Socialization and Socialization.UnRegisterOnPSBlacklistChangedDelegate then
      Socialization:UnRegisterOnPSBlacklistChangedDelegate(self.PSBlacklistChangedBindID)
    end
    self.PSBlacklistChangedBindID = nil
  end
end

function c_UMG_Friend_Blacklist:OnBlacklistChanged()
  self:RefreshBlacklist(false)
end

function c_UMG_Friend_Blacklist:OnPSBlacklistChanged()
  self:RefreshBlacklist(false)
end

function c_UMG_Friend_Blacklist:ClearDisplayList()
  self.DisplayBlacklist = {}
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if List and List.ClearItems then
    List:ClearItems()
  end
  self:RefreshBlacklistCount()
  local StateSwitcher = self.WidgetBP and self.WidgetBP.WidgetSwitcher_State
  if StateSwitcher and StateSwitcher.SetActiveWidgetIndex then
    StateSwitcher:SetActiveWidgetIndex(1)
  end
  self:ApplyBlacklistNavigationContextId(false)
end

function c_UMG_Friend_Blacklist:GetBlacklistLimit()
  local Socialization = self and self.Socialization
  if Socialization and Socialization.GetMaxBlacklistCount then
    local Limit = tonumber(Socialization:GetMaxBlacklistCount())
    if Limit and Limit > 0 then
      return Limit
    end
  end
  return DEFAULT_BLACKLIST_LIMIT
end

function c_UMG_Friend_Blacklist:GetBlacklistCount()
  local Socialization = self and self.Socialization
  if not Socialization or not Socialization.GetBlacklistRelationCount then
    return 0
  end
  return Socialization:GetBlacklistRelationCount() or 0
end

function c_UMG_Friend_Blacklist:RefreshBlacklistCount()
  if self.bIsPSBlacklist then
    return
  end
  local CurrentCount = self:GetBlacklistCount()
  local LimitCount = self:GetBlacklistLimit()
  self:SetWidgetLuaBindingValue("Text_Number_Text", BuildBlacklistCountText(CurrentCount, LimitCount))
end

function c_UMG_Friend_Blacklist:ApplyBlacklistNavigationContextId(bHasItem)
  if not self.WidgetBP then
    return
  end
  local ContextId = bHasItem and 1 or 2
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, ContextId, true)
end

function c_UMG_Friend_Blacklist:GetBlacklistUID(Friend)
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

function c_UMG_Friend_Blacklist:CollectBlacklistRemoveIndexes(OldList, NewList)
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
    local OldUID = self:GetBlacklistUID(OldList[OldIdx])
    local NewUID = NewCount >= NewIdx and self:GetBlacklistUID(NewList[NewIdx]) or nil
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

function c_UMG_Friend_Blacklist:TryRestoreBlacklistSelectionAfterRemove(List, RemoveIndexes, NewListCount)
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

function c_UMG_Friend_Blacklist:RefreshBlacklist(bMoveToTop)
  local Socialization = self.Socialization
  local GetListFunc = self.bIsPSBlacklist and Socialization and Socialization.GetPSBlacklist or Socialization and Socialization.GetInGameBlacklist
  if not Socialization or not GetListFunc then
    _SP.Logger.LogWarn("[c_UMG_Friend_Blacklist:RefreshBlacklist] Socialization missing")
    return
  end
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if not List or not List.BP_SetListItems then
    _SP.Logger.LogWarn("[c_UMG_Friend_Blacklist:RefreshBlacklist] UniFallView_List missing")
    return
  end
  local OldList = self.DisplayBlacklist or {}
  local NewList = GetListFunc(Socialization) or {}
  local RemoveIndexes = self:CollectBlacklistRemoveIndexes(OldList, NewList)
  self.DisplayBlacklist = NewList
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
      self:TryRestoreBlacklistSelectionAfterRemove(List, RemoveIndexes, #NewList)
    end
  end
  local bHasBlacklist = #self.DisplayBlacklist > 0
  if not bUseIncrementalRemove then
    local Count = #NewList
    local ListLen = List.GetListItems and List:GetListItems() or 0
    if ListLen <= 0 then
      List:BP_SetListItems(Count)
    elseif Count ~= ListLen then
      List:BP_ResetItems(Count)
    elseif List.ResetAllItems then
      List:ResetAllItems()
    end
    if bHasBlacklist then
      List:BP_SetSelectedItem(0)
    end
  end
  if false ~= bMoveToTop and List.ScrollToTop then
    List:ScrollToTop()
  end
  self:RefreshBlacklistCount()
  local StateSwitcher = self.WidgetBP and self.WidgetBP.WidgetSwitcher_State
  if StateSwitcher and StateSwitcher.SetActiveWidgetIndex then
    StateSwitcher:SetActiveWidgetIndex(bHasBlacklist and 0 or 1)
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_Blacklist:RefreshBlacklist] WidgetSwitcher_State missing")
  end
  self:ApplyBlacklistNavigationContextId(bHasBlacklist)
end

function c_UMG_Friend_Blacklist:GetFriendDataByIndex(Index)
  if nil == Index then
    return nil
  end
  local Friend = (self.DisplayBlacklist or {})[Index + 1]
  if nil == Friend then
    return nil
  end
  return {
    SourceType = self.bIsPSBlacklist and "BlacklistPSList" or "BlacklistList",
    Data = Friend,
    SearchKeyword = ""
  }
end

function c_UMG_Friend_Blacklist:CloseBlacklistWidget()
  local ViewModel = not self.ViewModel and self.ParentSubModule and self.ParentSubModule.GetViewModel and self.ParentSubModule:GetViewModel()
  local WidgetName = self.ParentSubModule and self.ParentSubModule.GetTabWidgetName and self.ParentSubModule:GetTabWidgetName() or "UMG_Friend_Management"
  local Management = ViewModel and ViewModel:GetWidgetLuaObject(WidgetName)
  if nil ~= Management and nil ~= Management.ClearNeedRestoreBlacklistUI then
    Management:ClearNeedRestoreBlacklistUI()
  end
  local FriendBlackUI = self.FriendBlackUI
  if FriendBlackUI and FriendBlackUI.TryExitSystem then
    FriendBlackUI:TryExitSystem()
  end
end

function c_UMG_Friend_Blacklist:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self:CloseBlacklistWidget()
end

function c_UMG_Friend_Blacklist:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:CloseBlacklistWidget()
end

function c_UMG_Friend_Blacklist:BindEvent_UniFallView_List_BP_OnEntryInitialized(_, _, _)
end

function c_UMG_Friend_Blacklist:BindEvent_UniFallView_List_BP_OnEntryReleased(_, _, _)
end

return c_UMG_Friend_Blacklist
