local c_UMG_Regional_Progress_Reward = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local PLACEHOLDER_TRANS_ID = 1820100024

local function _AwardSortFunc(a, b)
  local ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable) or {}
  local idA = a.id or a.ItemID or 0
  local idB = b.id or b.ItemID or 0
  local rareA = ItemTable[idA] and ItemTable[idA].Rare or 0
  local rareB = ItemTable[idB] and ItemTable[idB].Rare or 0
  if rareA ~= rareB then
    return rareA > rareB
  end
  return idA < idB
end

function c_UMG_Regional_Progress_Reward:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Introduction_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Introduction_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Introduction_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Introduction_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Introduction_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Introduction_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Reward_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Reward_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Reward_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  local bottomPopupModule = self:GetOtherSubModule("BottomPopup")
  if bottomPopupModule then
    self.BottomPopupSystem = bottomPopupModule:GetSubModuleSystem("BottomPopup")
  end
  self.Info = {}
  self.bLoadFinished = false
  if self.WidgetBP.List_Reward and self.WidgetBP.List_Reward.BP_OnEntryInitialized then
    self.EntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.OnAwardListEntryInitialized)
  end
end

function c_UMG_Regional_Progress_Reward:OnUnInitialize()
  self.Info = nil
  self.BottomPopupSystem = nil
  self.AwardList = nil
  if self.EntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntryInitializedHandle)
    self.EntryInitializedHandle = nil
  end
end

function c_UMG_Regional_Progress_Reward:OnShow()
end

function c_UMG_Regional_Progress_Reward:OnHidden()
end

function c_UMG_Regional_Progress_Reward:OnLoadData(TipsInfo)
  self.Info = TipsInfo
  self.bLoadFinished = false
  local awardList = TipsInfo and TipsInfo.Data and TipsInfo.Data.AwardList
  if not awardList or _SP.SPUtil.CountTableNum(awardList) <= 0 then
    _SP.Logger.LogWarn("c_UMG_Regional_Progress_Reward:OnLoadData AwardList empty")
    self:CloseCurWidget()
    return
  end
  self.AwardList = awardList
  table.sort(self.AwardList, _AwardSortFunc)
  self:SetWidgetLuaBindingLocalizedText("Text_Introduction_Text", PLACEHOLDER_TRANS_ID)
  local listWidget = self.WidgetBP.List_Reward
  if not listWidget or not listWidget.BP_SetListItems then
    _SP.Logger.LogWarn("c_UMG_Regional_Progress_Reward:OnLoadData List_Reward invalid")
    self:CloseCurWidget()
    return
  end
  listWidget:BP_SetListItems(#awardList)
  self:NotifyLoadFinished()
end

function c_UMG_Regional_Progress_Reward:OnAwardListEntryInitialized(DelegateID, ItemIndex)
  local listIndex = (ItemIndex or 0) + 1
  local awardEntry = self.AwardList and self.AwardList[listIndex]
  local listWidget = self.WidgetBP.List_Reward
  if not (awardEntry and listWidget) or not listWidget.GetEntryWidgetFromItem then
    return
  end
  local entryWidget = listWidget:GetEntryWidgetFromItem(ItemIndex)
  if not entryWidget then
    return
  end
  local itemID = awardEntry.id or awardEntry.ItemID
  local itemNum = awardEntry.num or awardEntry.Count or 1
  if not itemID then
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, entryWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, itemID, tostring(itemNum), nil, true)
end

function c_UMG_Regional_Progress_Reward:NotifyLoadFinished()
  if self.bLoadFinished then
    return
  end
  if self.BottomPopupSystem then
    self.bLoadFinished = true
    self.BottomPopupSystem:OnLoadDataFinished()
  end
end

function c_UMG_Regional_Progress_Reward:CloseCurWidget()
  if self.BottomPopupSystem then
    self.BottomPopupSystem:TryCloseWidget(self.ControllerID)
  end
end

return c_UMG_Regional_Progress_Reward
