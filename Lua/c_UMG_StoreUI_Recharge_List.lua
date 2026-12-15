local c_UMG_StoreUI_Recharge_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StoreUI_Recharge_List:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.SysUtilUI = self:GetSubModuleSystem("StoreUI_Util")
  self.SysRechargeGoodsUI = self:GetSubModuleSystem("RechargeGoodsSys")
  self.Handle_ItemListChild = {}
end

function c_UMG_StoreUI_Recharge_List:OnUnInitialize()
end

function c_UMG_StoreUI_Recharge_List:OnShow()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:RegisterHandles()
  self:RefreshItemListCount()
  self.IsMobile = false
end

function c_UMG_StoreUI_Recharge_List:OnHidden()
  self:UnRegisterHandles()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_StoreUI_Recharge_List:RegisterHandles()
  self.Handle_ItemList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.RefreshItemList)
  self.Handle_ItemListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Item.BP_OnEntryReleased, self, self.ReleasedItemList)
  self.Handle_GoodsListRefreshByIntervalTime = self.SysUtilUI:RegisterDelegate_GoodsListRefreshByIntervalTime(self, self.OnGoodsListRefreshByIntervalTime)
end

function c_UMG_StoreUI_Recharge_List:UnRegisterHandles()
  if self.Handle_ItemList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_ItemList)
    self.Handle_ItemList = nil
  end
  if self.Handle_ItemListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_ItemListReleased)
    self.Handle_ItemListReleased = nil
  end
  for _, v in pairs(self.Handle_ItemListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.Handle_ItemListChild = {}
  if self._GoodsRedDotRegisterIds then
    for _, Old in pairs(self._GoodsRedDotRegisterIds) do
      self.SysRechargeGoodsUI:UnRegisterGoodsRedDot(Old.RegId, Old.NewRegId)
    end
    self._GoodsRedDotRegisterIds = {}
  end
  if self.Handle_GoodsListRefreshByIntervalTime then
    self.SysUtilUI:UnRegisterDelegate_GoodsListRefreshByIntervalTime(self.Handle_GoodsListRefreshByIntervalTime)
    self.Handle_GoodsListRefreshByIntervalTime = nil
  end
end

function c_UMG_StoreUI_Recharge_List:OnGoodsListRefreshByIntervalTime()
end

function c_UMG_StoreUI_Recharge_List:RefreshItemListCount()
  local CurItemListCount = self.SysRechargeGoodsUI:GetCurGoodsCount()
  self.WidgetBP.UniFallView_Item:BP_SetListItems(CurItemListCount)
end

function c_UMG_StoreUI_Recharge_List:RefreshItemList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex
  local ItemInfo = self.SysRechargeGoodsUI:MakeSingleGoodsInfo(IndexNum)
  if nil == ItemInfo then
    return
  end
  self.IconLoader:LoadIcon(ItemInfo.Icon_Path, self, self.SysUtilUI.OnListLoadIcon, ItemListChild.Img_Item)
  if ItemListChild.Img_DecoVein and ItemInfo.DecoVeinIcon_Path then
    ItemListChild.Img_DecoVein:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoader:LoadIcon(ItemInfo.DecoVeinIcon_Path, self, self.SysUtilUI.OnListLoadIcon, ItemListChild.Img_DecoVein)
  end
  ItemListChild.SPTextBlock_Num1:SetText(tostring(ItemInfo.BaseNum or 0))
  local BonusText = _SP.MultiLanguageManager:GetLanguageTransData(1010700238)
  ItemListChild.TextBlock_ExceptTips:SetText(BonusText)
  local DoubleTipsText = _SP.MultiLanguageManager:GetLanguageTransData(1010900175)
  ItemListChild.Text_DoubleTips:SetText(DoubleTipsText)
  if ItemInfo.IsFirstCharge and ItemInfo.DoubleBonusNum then
    self:ShowBonusPresent(ItemListChild, ItemInfo.DoubleBonusNum, true)
  elseif ItemInfo.BonusNum and ItemInfo.BonusNum > 0 then
    self:ShowBonusPresent(ItemListChild, ItemInfo.BonusNum, false)
  else
    ItemListChild.CanvasPanel_ExceptTips:SetVisibility(UE.ESlateVisibility.Collapsed)
    ItemListChild.Panel_DoubleTips:SetVisibility(UE.ESlateVisibility.Collapsed)
    ItemListChild.Img_Plus:SetVisibility(UE.ESlateVisibility.Collapsed)
    ItemListChild.Panel_RightNum:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if ItemListChild.Panel_Abnormal then
    if ItemInfo.SystemDisable then
      ItemListChild.Panel_Abnormal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      ItemListChild.Panel_Abnormal:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self:ShowLevelPanel(ItemListChild, ItemInfo.GoodsId)
  local FiatCurrencyCostNum = self:InitItemIconByFiatCurrencyInfo(ItemListChild, ItemInfo)
  local GoodNameTextID = ItemInfo.Name_Key or 0
  local GoodName = _SP.MultiLanguageManager:GetLanguageTransData(GoodNameTextID)
  ItemListChild.Text_Name:SetText(GoodName)
  if self.Handle_ItemListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_ItemListChild[IndexNum])
  end
  self.Handle_ItemListChild[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnClicked, self, self.OnClicked_ItemListChild, ItemInfo.GoodsId)
  self._GoodsRedDotRegisterIds = self._GoodsRedDotRegisterIds or {}
  if self._GoodsRedDotRegisterIds[IndexNum] then
    local Old = self._GoodsRedDotRegisterIds[IndexNum]
    self.SysRechargeGoodsUI:UnRegisterGoodsRedDot(Old.RegId, Old.NewRegId)
  end
  local RegId, NewRegId = self.SysRechargeGoodsUI:RegisterGoodsRedDot(ItemInfo.GoodsId, ItemListChild.UMG_Common_RedDot)
  self._GoodsRedDotRegisterIds[IndexNum] = {RegId = RegId, NewRegId = NewRegId}
  ItemListChild:WBP_SetNotMobile(not self.IsMobile)
end

function c_UMG_StoreUI_Recharge_List:BindEvent_UniFallView_Item_BP_OnListInitFinished()
  local Common = self:GetSubModuleSystem("CommonSys")
  if not Common or not Common.bPendingFocusRechargeFirstGoods then
    return
  end
  Common.bPendingFocusRechargeFirstGoods = nil
  local FirstItemWidget = self.WidgetBP and self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(0)
  if FirstItemWidget then
    _SP.UIManager:SwitchFocus(FirstItemWidget)
  end
end

function c_UMG_StoreUI_Recharge_List:ReleasedItemList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex
  if self.Handle_ItemListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_ItemListChild[IndexNum])
    self.Handle_ItemListChild[IndexNum] = nil
  end
  if self._GoodsRedDotRegisterIds and self._GoodsRedDotRegisterIds[IndexNum] then
    local Old = self._GoodsRedDotRegisterIds[IndexNum]
    self.SysRechargeGoodsUI:UnRegisterGoodsRedDot(Old.RegId, Old.NewRegId)
    self._GoodsRedDotRegisterIds[IndexNum] = nil
  end
end

function c_UMG_StoreUI_Recharge_List:OnClicked_ItemListChild(delegateID, GoodId)
  self.SysRechargeGoodsUI:OnItemClickPopup(GoodId)
end

function c_UMG_StoreUI_Recharge_List:InitItemIconByFiatCurrencyInfo(ItemListChild, ItemInfo)
  local ShowPrice = ItemInfo.CurrencyRealPrice or 0
  ItemListChild.Text_Price:SetText(ShowPrice)
  return ShowPrice
end

function c_UMG_StoreUI_Recharge_List:ShowLevelPanel(ItemListChild, GoodsId)
  for Index = 1, 6 do
    local Panel = ItemListChild["Panel_" .. string.format("%02d", Index)]
    if Panel then
      if GoodsId == 1000 + Index then
        Panel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Panel:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_StoreUI_Recharge_List:ShowBonusPresent(ItemListChild, BonusNum, bDoubleTips)
  if bDoubleTips then
    ItemListChild.Panel_DoubleTips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    ItemListChild.Panel_DoubleTips:SetVisibility(UE.ESlateVisibility.Hidden)
  end
  ItemListChild.CanvasPanel_ExceptTips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  ItemListChild.Img_Plus:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  ItemListChild.Panel_RightNum:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  ItemListChild.SPTextBlock_Num2:SetText(tostring(BonusNum or 0))
end

return c_UMG_StoreUI_Recharge_List
