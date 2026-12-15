local s_CSM_SUIV2_StoreUI_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local StoreTrackHelper = require("Module.CommonSubModule.SubModule_StoreUIV2.ModuleSystem.lt_Common_Store_TrackHelper")

function s_CSM_SUIV2_StoreUI_Popup:OnConstruct(waitingList)
  self.SysStoreUI = self.ParentSubModule:GetSubModuleSystem("CommonSys")
  self.SysUtilUI = self.ParentSubModule:GetSubModuleSystem("StoreUI_Util")
  self.PayLimitErrorCodeTransTab = self.ParentSubModule.SubModuleConfig.PayLimitErrorCodeTransTab
  self.GoodsClickPopupCD = self.ParentSubModule.SubModuleConfig.GoodsClickPopupCD or 1
  self.LastPopupOpenTime = nil
end

function s_CSM_SUIV2_StoreUI_Popup:OnInitialize(waitingList)
  self.CurPopupGoodsID = nil
  self.CurPopupStoreID = nil
  self.CurPopupSubStoreID = nil
end

function s_CSM_SUIV2_StoreUI_Popup:OnActive()
end

function s_CSM_SUIV2_StoreUI_Popup:OnClear(waitingList)
end

function s_CSM_SUIV2_StoreUI_Popup:OnUnInitialize()
end

function s_CSM_SUIV2_StoreUI_Popup:PopupGoodsContent(ItemIndex)
  local ActiveTabSystem = self.SysStoreUI:GetActiveTabSystem()
  if not ActiveTabSystem or not ActiveTabSystem.MakeSingleGoodsInfo then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Popup:PopupGoodsContent ActiveTabSystem/MakeSingleGoodsInfo is nil")
    return
  end
  local GoodsInfo = ActiveTabSystem:MakeSingleGoodsInfo(ItemIndex)
  if not GoodsInfo then
    return
  end
  if GoodsInfo.SystemDisable then
    self:ShowGoodsSystemDisabledToast()
    return
  end
  local CurTime = os.clock()
  if self.LastPopupOpenTime and CurTime - self.LastPopupOpenTime < self.GoodsClickPopupCD then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Popup:PopupGoodsContent in click CD, reject")
    return
  end
  self.LastPopupOpenTime = CurTime
  local StoreCurrencyType = _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType
  local DisplayPrice, OriginalPrice
  if GoodsInfo.CurrencyType == StoreCurrencyType.GameCurrency then
    OriginalPrice = GoodsInfo.OriginalPrice or 0
    if GoodsInfo.IsDiscount then
      local SalePrice = tonumber(GoodsInfo.DiscountPrice) or 0
      DisplayPrice = SalePrice > 0 and SalePrice or OriginalPrice
    else
      DisplayPrice = OriginalPrice
    end
  else
    DisplayPrice = tostring(GoodsInfo.CurrencyRealPrice or 0)
    OriginalPrice = DisplayPrice
    local Payment = self:GetOtherSubModule("Payment")
    if Payment then
      local NormalPrice = GoodsInfo.CurrencyItemID and Payment:GetGoodsPrice(GoodsInfo.CurrencyItemID)
      if nil ~= NormalPrice then
        OriginalPrice = tostring(NormalPrice)
      end
    end
  end
  local args = {
    GoodsID = GoodsInfo.GoodsId,
    ItemID = GoodsInfo.ItemId,
    Name = GoodsInfo.Name_Key,
    ItemNum = GoodsInfo.ItemNum,
    CurrencyType = GoodsInfo.CurrencyType,
    CurrencyItemID = GoodsInfo.CurrencyItemID,
    Price = DisplayPrice,
    OriginalPrice = OriginalPrice,
    RemainingCount = GoodsInfo.RemainingCount,
    LimitCount = GoodsInfo.LimitCount,
    LimitType = GoodsInfo.LimitType,
    MaxCountOnce = GoodsInfo.MaxItemsPerPurchase,
    OnShelfTime = GoodsInfo.OnShelfTime,
    TakeDownTime = GoodsInfo.TakeDownTime,
    RequirementMet = GoodsInfo.RequirementMet,
    RequirementType = GoodsInfo.RequirementType,
    RequirementParam = GoodsInfo.RequirementParam,
    IsDiscount = GoodsInfo.IsDiscount,
    DiscountStartTime = GoodsInfo.DiscountStartTime,
    DiscountEndTime = GoodsInfo.DiscountEndTime,
    Tag_Discount = GoodsInfo.Tag_Discount,
    SystemDisable = GoodsInfo.SystemDisable or false,
    ConfirmCallBack = self.OnGoodsContentPopupConfirm,
    BindLuaObject = self,
    CancelCallBack = self.OnGoodsContentPopupCancel,
    CloseCallBack = self.OnGoodsContentPopupClose
  }
  self.SysStoreUI:TrackDataReport_Store_PayExposure({
    product_id = GoodsInfo.GoodsId,
    goods_id = StoreTrackHelper.GetPayGoodsId(GoodsInfo)
  })
  self.CurPopupGoodsID = GoodsInfo.GoodsId
  self.CurPopupStoreID = ActiveTabSystem.StoreID
  self.CurPopupSubStoreID = ActiveTabSystem.GetCurSubStoreId and ActiveTabSystem:GetCurSubStoreId() or nil
  _SP.SystemFunctionController:SwitchFloatingGroup("GoodsClickPopupUI", "GoodsClickPopupUI", args, false)
end

function s_CSM_SUIV2_StoreUI_Popup:_ClearCurPopupGoods()
  self.CurPopupGoodsID = nil
  self.CurPopupStoreID = nil
  self.CurPopupSubStoreID = nil
end

function s_CSM_SUIV2_StoreUI_Popup:ShowGoodsSystemDisabledToast()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Popup:ShowGoodsSystemDisabledToast Popup is nil")
    return
  end
  Popup:ShowToastWidgetByID(1011220083)
end

function s_CSM_SUIV2_StoreUI_Popup:_FetchGoodsSystemDisable(GoodsID)
  local TabSystem = self.SysStoreUI:GetActiveTabSystem()
  if not TabSystem or TabSystem.GetCurRawGoodsInfoById == nil then
    return nil
  end
  local RawInfo = TabSystem:GetCurRawGoodsInfoById(GoodsID)
  return RawInfo and RawInfo.SystemDisable
end

function s_CSM_SUIV2_StoreUI_Popup:OnStoreGoodsDataChanged()
  self:_PushCurPopupGoodsRefresh()
end

function s_CSM_SUIV2_StoreUI_Popup:OnTabVisibilityChanged()
  self:_PushCurPopupGoodsRefresh()
end

function s_CSM_SUIV2_StoreUI_Popup:IsCurPopupGoodsDisabledByTab()
  if self.CurPopupGoodsID == nil or nil == self.CurPopupStoreID then
    return false
  end
  if not self.SysStoreUI:IsStoreTabVisible(self.CurPopupStoreID) then
    return true
  end
  if nil ~= self.CurPopupSubStoreID and not self.SysStoreUI:IsSubStoreVisible(self.CurPopupSubStoreID) then
    return true
  end
  return false
end

function s_CSM_SUIV2_StoreUI_Popup:_PushCurPopupGoodsRefresh()
  local GoodsID = self.CurPopupGoodsID
  if not GoodsID then
    return
  end
  local GoodsClickPopupModule = self:GetOtherSubModule("GoodsClickPopupUIModule")
  if nil == GoodsClickPopupModule or nil == GoodsClickPopupModule.OnServerRefreshGoodsData then
    return
  end
  local bDisabled
  if self:IsCurPopupGoodsDisabledByTab() then
    bDisabled = true
  else
    bDisabled = self:_FetchGoodsSystemDisable(GoodsID)
  end
  GoodsClickPopupModule:OnServerRefreshGoodsData({GoodsID = GoodsID, SystemDisable = bDisabled})
end

function s_CSM_SUIV2_StoreUI_Popup:OnGoodsContentPopupConfirm(Data)
  local GoodsID = Data and Data.GoodsID
  if not GoodsID then
    return
  end
  local BuyCount = Data.BuyCount or 1
  local ActiveTabSystem = self.SysStoreUI:GetActiveTabSystem()
  if not ActiveTabSystem then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Popup:OnGoodsContentPopupConfirm ActiveTabSystem is nil")
    return
  end
  local StoreModule = ActiveTabSystem.StoreModule
  local ChargeType = ActiveTabSystem:GetCurChargeType()
  if not StoreModule or not ChargeType then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Popup:OnGoodsContentPopupConfirm StoreModule/ChargeType is nil")
    return
  end
  local GoodsInfo = ActiveTabSystem:GetCurRawGoodsInfoById(GoodsID)
  local PayGoodsID = StoreTrackHelper.GetPayGoodsId(GoodsInfo)
  self.SysStoreUI:TrackDataReport_Store_PayClick({
    product_id = GoodsID,
    goods_id = PayGoodsID,
    goods_num = BuyCount,
    button_name = "1"
  })
  local CurrencyType = GoodsInfo and GoodsInfo.CurrencyType
  local bGameCurrency = CurrencyType == _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.GameCurrency
  self.SysStoreUI:RecordTrackPendingPurchase(ChargeType, GoodsID, PayGoodsID, BuyCount, not bGameCurrency)
  if bGameCurrency then
    StoreModule:BuyItemGoods(ChargeType, GoodsID, BuyCount)
  else
    StoreModule:BuyChargeGoods(ChargeType, GoodsID)
  end
end

function s_CSM_SUIV2_StoreUI_Popup:OnGoodsContentPopupCancel(WholeInfo)
  self.SysStoreUI:TrackDataReport_Store_PayClick({
    product_id = WholeInfo and WholeInfo.GoodsID,
    button_name = "3"
  })
  self:_ClearCurPopupGoods()
end

function s_CSM_SUIV2_StoreUI_Popup:OnGoodsContentPopupClose(WholeInfo)
  self.SysStoreUI:TrackDataReport_Store_PayClick({
    product_id = WholeInfo and WholeInfo.GoodsID,
    button_name = "4"
  })
  self:_ClearCurPopupGoods()
end

function s_CSM_SUIV2_StoreUI_Popup:FinishGoodsContentPopupPurchaseWait()
  self:_ClearCurPopupGoods()
  self:CloseGoodsContentPopup()
end

function s_CSM_SUIV2_StoreUI_Popup:OnStoreShippedClosePopup(ret)
  self.SysStoreUI:OnTrackShipped(ret)
  if nil == ret or nil == ret.goodsID or ret.goodsID ~= self.CurPopupGoodsID then
    return
  end
  self:FinishGoodsContentPopupPurchaseWait()
end

function s_CSM_SUIV2_StoreUI_Popup:OnStorePayResultClosePopup(chargeType, payRet)
  self.SysStoreUI:OnTrackPayResult(chargeType, payRet)
  self:FinishGoodsContentPopupPurchaseWait()
end

function s_CSM_SUIV2_StoreUI_Popup:CloseGoodsContentPopup()
  self:_ClearCurPopupGoods()
  local GoodsClickPopupModule = self:GetOtherSubModule("GoodsClickPopupUIModule")
  if GoodsClickPopupModule and GoodsClickPopupModule.CloseGoodsClickPopup then
    _SP.Logger.Log("s_CSM_SUIV2_StoreUI_Popup:CloseGoodsContentPopup close GoodsClickPopupUI")
    GoodsClickPopupModule:CloseGoodsClickPopup()
  else
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Popup:CloseGoodsContentPopup GoodsClickPopupUIModule is nil")
  end
end

function s_CSM_SUIV2_StoreUI_Popup:ShowPopupPurchaseSuccess(GoodsID, ChargeType, Num)
end

function s_CSM_SUIV2_StoreUI_Popup:AddGoods(GoodsTab, ItemID, ItemNum)
  if not GoodsTab then
    return
  end
  local ItemUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ItemID)
  if ItemUIInfo then
    local TempItemInfo = {}
    TempItemInfo.id = ItemID
    TempItemInfo.num = ItemNum or 1
    table.insert(GoodsTab, TempItemInfo)
  end
end

function s_CSM_SUIV2_StoreUI_Popup:ShowPopupTipsPurchaseFailed(LimitErrorCode, ParamTab)
end

function s_CSM_SUIV2_StoreUI_Popup:PopUpTipsClose()
end

function s_CSM_SUIV2_StoreUI_Popup:SetIsPopUpShow(IsShow)
  self.SysStoreUI.isPopUpShow = IsShow
end

function s_CSM_SUIV2_StoreUI_Popup:GetIsPopUpShow()
  return self.SysStoreUI.isPopUpShow
end

return s_CSM_SUIV2_StoreUI_Popup
