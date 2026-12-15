local c_UMG_SelectGift_Popup_ListItem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_SelectGift_Popup_ListItem:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_CheckBox_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_OwnerNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.EntryWidgetIndex = nil
end

function c_UMG_SelectGift_Popup_ListItem:OnUnInitialize()
  self:ClearBindEvent()
end

function c_UMG_SelectGift_Popup_ListItem:OnShow()
end

function c_UMG_SelectGift_Popup_ListItem:OnHidden()
end

function c_UMG_SelectGift_Popup_ListItem:ClearBindEvent()
  if self.ClickAwardItemBindHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ClickAwardItemBindHandle)
    self.ClickAwardItemBindHandle = nil
  end
end

function c_UMG_SelectGift_Popup_ListItem:OnEntryWidgetReleased(index, widget)
  self.ItemData = nil
  self.EntryWidgetIndex = nil
  self:ClearBindEvent()
end

function c_UMG_SelectGift_Popup_ListItem:OnEntryWidgetInitialized(index, widget)
  self.ParentController = self:GetParentController()
  if not self.ParentController then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem:OnEntryWidgetInitialized: ParentController is nil ")
    return
  end
  self.EntryWidgetIndex = index
  self:SetItemData()
  self:UpdatGiftItemUIInfo()
end

function c_UMG_SelectGift_Popup_ListItem:SetItemData()
  self.ItemData = self.ParentController:GetSelectGiftDataByEntryIndex(self.EntryWidgetIndex)
  if not self.ItemData then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem:SetItemData: ItemData is nil ")
    return
  end
end

function c_UMG_SelectGift_Popup_ListItem:UpdatGiftItemUIInfo()
  local PlayerDetailDataModule = self.ParentController.PlayerDetailDataModule
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem:PlayerDetailDataModule is nil ")
    return
  end
  local ItemTableReader = self.ParentController.ItemTableReader
  if not ItemTableReader then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem:ItemTableReader is nil ")
    return
  end
  if not self.ItemData then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem:UpdatGiftItemUIInfo: ItemData is nil ")
    return
  end
  local ItemID = self.ItemData.ClaimItemID
  local ItemNum = self.ItemData.ItemCount
  local ItemData = ItemTableReader:GetItemInfoById(ItemID)
  if not ItemData then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem:ItemData is nil ItemID: " .. ItemID)
    return
  end
  local ItemCount = PlayerDetailDataModule:GetItemCount(ItemID)
  self.WidgetBinding.Text_OwnerNumber_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010700198) .. ItemCount
  local ItemName = ItemData.Name
  self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", ItemName)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, self.WidgetBP.UMG_Common_Item_Small, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemID, ItemNum, nil, true)
  self:ClearBindEvent()
  self.ClickAwardItemBindHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Item_Small.Btn_ClickArea.OnClicked, self, function()
    self:BindEvent_UMG_Common_Item_Small_ButtonClickedEvent()
  end)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Item_Small, 1, false)
  self.WidgetBinding.UMG_Common_CheckBox_bActive = false
end

function c_UMG_SelectGift_Popup_ListItem:UpdateSelectState(SelectState)
  self.WidgetBinding.UMG_Common_CheckBox_bActive = SelectState
end

function c_UMG_SelectGift_Popup_ListItem:BindEvent_Btn_Click_OnClicked()
  if not self.EntryWidgetIndex then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem:BindEvent_Btn_Click_OnClicked: EntryWidgetIndex is nil ")
    return
  end
  self.ParentController:TryToggleSelectIndex(self.EntryWidgetIndex)
end

function c_UMG_SelectGift_Popup_ListItem:BindEvent_UMG_Common_CheckBox_ButtonClickedEvent()
  if not self.EntryWidgetIndex then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem:BindEvent_UMG_Common_CheckBox_ButtonClickedEvent: EntryWidgetIndex is nil ")
    return
  end
  self.ParentController:TryToggleSelectIndex(self.EntryWidgetIndex)
end

function c_UMG_SelectGift_Popup_ListItem:BindEvent_UMG_Common_Item_Small_ButtonClickedEvent()
  if not self.EntryWidgetIndex then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem:BindEvent_UMG_Common_Item_Small_ButtonClickedEvent: EntryWidgetIndex is nil ")
    return
  end
  local PopupSystem = self.ParentController.PopupSystem
  if not PopupSystem then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem:PopupSystem is nil ")
    return
  end
  local args = {
    ItemListIds = self.ParentController:GetItemIDList(),
    CurClickIndex = self.EntryWidgetIndex + 1
  }
  PopupSystem:OnShowPropsTips(args, "SelectGiftUI")
end

return c_UMG_SelectGift_Popup_ListItem
