local It_CSM_PUI_UMG_Common_Currency_Cell = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function It_CSM_PUI_UMG_Common_Currency_Cell:SetItemID(ItemID)
  self.ItemID = ItemID
  self:RefreshIcon()
  self:RefreshItemCount()
end

function It_CSM_PUI_UMG_Common_Currency_Cell:ShowAddButton(bShowAdd)
  self.bShowAdd = bShowAdd
  if self.bShowAdd then
    self.WidgetBP.Btn_Add:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.Btn_Add:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function It_CSM_PUI_UMG_Common_Currency_Cell:OnConstruct_Extend(ItemID, bShowAdd)
  self.DelegateHandleList = {}
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    return
  end
  self:SetItemID(ItemID)
  self:ShowAddButton(bShowAdd)
  self.OnItemDataChangedHandle = self.PlayerDetailDataModule:RegisterOnBagItemChanged(self, self.OnItemDataChanged)
  self.DelegateHandleList = {}
  self.DelegateHandleList[#self.DelegateHandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_ClickArea.OnClicked, self, self.OnClickedItemButton)
  self.DelegateHandleList[#self.DelegateHandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Add.Btn_ClickArea.OnClicked, self, self.OnClickedAddButton)
end

function It_CSM_PUI_UMG_Common_Currency_Cell:OnDestruct_Extend()
  if self.OnItemDataChangedHandle then
    self.PlayerDetailDataModule:UnRegisterOnBagItemChanged(self.OnItemDataChangedHandle)
    self.OnItemDataChangedHandle = nil
  end
  for _, Handle in pairs(self.DelegateHandleList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.DelegateHandleList = {}
end

function It_CSM_PUI_UMG_Common_Currency_Cell:OnCurrencyClicked()
  if not self.ItemID then
    return
  end
  local Popup = self.ParentSystem:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemListIds = {
    self.ItemID
  }
  local args = {ItemListIds = ItemListIds, CurClickIndex = 1}
  PopupSystem:OnShowPropsTips(args)
end

function It_CSM_PUI_UMG_Common_Currency_Cell:OnClickedItemButton()
  self:OnCurrencyClicked()
end

function It_CSM_PUI_UMG_Common_Currency_Cell:OnClickedAddButton()
  self:OnCurrencyClicked()
end

function It_CSM_PUI_UMG_Common_Currency_Cell:OnItemDataChanged(ItemDataList)
  if not self.ItemID then
    return
  end
  for _, ItemData in pairs(ItemDataList) do
    if ItemData.ItemID == self.ItemID then
      self:RefreshItemCount()
      break
    end
  end
end

function It_CSM_PUI_UMG_Common_Currency_Cell:RefreshItemCount()
  if not self.ItemID or not self.PlayerDetailDataModule then
    return
  end
  local Count = self.PlayerDetailDataModule:GetItemCount(self.ItemID)
  if Count then
    self.WidgetBP.Text_Num:SetText(Count)
  end
end

function It_CSM_PUI_UMG_Common_Currency_Cell:RefreshIcon()
  if not self.ItemID or not self.PlayerDetailDataModule then
    return
  end
  local ItemInfo = self:GetOtherSubModule("ItemTableReader"):GetItemInfoById(self.ItemID)
  if ItemInfo then
    self:LoadIcon(ItemInfo.Icon, self, self.OnLoadedIcon)
  end
end

function It_CSM_PUI_UMG_Common_Currency_Cell:OnLoadedIcon(Texture)
  if Texture then
    self.WidgetBP.Img_Icon:SetBrushFromTexture(Texture)
  end
end

return It_CSM_PUI_UMG_Common_Currency_Cell
