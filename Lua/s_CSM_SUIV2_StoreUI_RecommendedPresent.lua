local s_CSM_SUIV2_StoreUI_RecommendedPresent = _SP.MakeClass("Module/CommonSubModule/SubModule_StoreUIV2/ModuleSystem/MainSystem/s_CSM_SUIV2_StoreUI_SpecificSystemBase")
s_CSM_SUIV2_StoreUI_RecommendedPresent.GoodsBoxType = "RecommendedPresent"
local RecommendedPresent_WIDGET_NAME = "UMG_StoreUI_RecommendedPresent_Main"

function s_CSM_SUIV2_StoreUI_RecommendedPresent:OnConstruct(waitingList)
  self.RecommendGoodsIDs = {}
  self.CurSubStoreID = nil
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:OnInitChargeType()
  self.ChargeType = _SP.DataManager.DataEnumTypeConfig.ChargeType.StoreGift
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:OnInitialize(waitingList)
  self:OnInitChargeType()
  self.SysUtilUI = self.ParentSubModule:GetSubModuleSystem("StoreUI_Util")
  self.SysStoreUI = self.ParentSubModule:GetSubModuleSystem("CommonSys")
  local StoreModule = _SP.ModuleManager.CurrentModule.SubModules.StoreModule
  if not StoreModule then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_GiftGoods:OnInitialize StoreModule is nil (%s)", tostring(self.SubSystemName))
    return
  end
  self.StoreModule = StoreModule
  self.HandleStoreUpdate = StoreModule:RegisterOnStoreDataUpdate(self, self.OnStoreInfoUpdate)
  self.HandleStoreDataChange = StoreModule:RegisterOnStoreDataChange(self, self.OnStoreDataChange)
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:OnUnInitialize()
  self:OnDeActivateBySubPage()
  self.SysUtilUI = nil
  self.SysStoreUI = nil
  local StoreModule = self.StoreModule
  if StoreModule then
    self.bGoodsDataReady = false
    if self.HandleStoreUpdate then
      StoreModule:UnRegisterOnStoreDataUpdate(self.HandleStoreUpdate)
      self.HandleStoreUpdate = nil
    end
    if self.HandleStoreDataChange then
      StoreModule:UnRegisterOnStoreDataChange(self.HandleStoreDataChange)
      self.HandleStoreDataChange = nil
    end
  end
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:OnActivateByTab(StoreID, SubStoreID)
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:OnDeActivateByTab()
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:OnActivateBySubPage(SubStoreID, Main)
  self.CurSubStoreID = SubStoreID
  local MainController = Main or self:GetMainUMGController()
  if not MainController then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_RecommendedPresent:OnActivateBySubPage MainController is nil")
    return
  end
  if not self.SysUtilUI then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_RecommendedPresent:OnActivateBySubPage SysUtilUI is nil")
    return
  end
  MainController:ClearMountedGoodsList()
  self.bGoodsDataReady = false
  local bMounted = self.SysUtilUI:RegisterGoodsUMGByType(self.GoodsBoxType, RecommendedPresent_WIDGET_NAME, MainController, MainController.WidgetBP.Slot_List)
  if bMounted then
    MainController:NotifyGoodsListMounted(self.GoodsBoxType)
  else
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_RecommendedPresent:OnActivateBySubPage mount goods list failed, widget=%s", RecommendedPresent_WIDGET_NAME)
  end
  MainController:UpdateShopBg("Recommended")
  MainController:UpdateNavigationState(1, false)
  MainController:UpdateRulesFeatureKey(self:_GetFeatureKey())
  self:RequestStoreData()
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:OnDeActivateBySubPage()
  local MainController = self:GetMainUMGController()
  if MainController then
    MainController:ClearMountedGoodsList()
    MainController:UpdateNavigationState(0, false)
    MainController:UpdateRulesFeatureKey(nil)
  end
  self.CurSubStoreID = nil
  self.RecommendGoodsIDs = {}
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:GetCurSubStoreId()
  return self.CurSubStoreID
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:GetCurChargeType()
  return self.ChargeType
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:IsGoodsDataPending()
  return self.CurSubStoreID ~= nil and not self.bGoodsDataReady
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:RequestStoreData()
  if self.StoreModule then
    self.StoreModule:OpenStore(self.ChargeType)
  end
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:OnStoreInfoUpdate(chargeType)
  if chargeType ~= self.ChargeType then
    return
  end
  if not self.CurSubStoreID then
    return
  end
  self.bGoodsDataReady = true
  self:RefreshMainContent()
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:OnStoreDataChange(chargeType)
  if chargeType ~= self.ChargeType then
    return
  end
  if not self.CurSubStoreID or not self.bGoodsDataReady then
    return
  end
  self:RefreshMainContent()
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:RefreshMainContent()
  self:MakeRecommendGoodsIds()
  local Main = self:GetMainUMGController()
  if not Main then
    return
  end
  Main:SetEmptyPlaceholderVisible(false)
  local Panel = self.SysUtilUI and self.SysUtilUI:GetMountedGoodsListPanel()
  if Panel and Panel.RefreshItemsData then
    Panel:RefreshItemsData()
  end
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:GetGoodsDataById(GoodsID)
  if not self.StoreModule then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_RecommendedPresent:GetGoodsDataById StoreModule is nil (%s)", tostring(self.SubSystemName))
    return nil
  end
  return self.StoreModule:GetGoodsByID(self.ChargeType, GoodsID)
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:GetGoodsPriceText(GoodsInfo)
  local StoreCurrencyType = _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType
  if GoodsInfo.CurrencyType == StoreCurrencyType.FiatCurrency then
    return GoodsInfo.CurrencyRealPrice and tostring(GoodsInfo.CurrencyRealPrice) or ""
  end
  local CostNum = GoodsInfo.IsDiscount and (tonumber(GoodsInfo.DiscountPrice) or 0) or GoodsInfo.OriginalPrice or 0
  return CostNum > 0 and tostring(CostNum) or ""
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:GetCurGoodsIdList()
  return self.RecommendGoodsIDs
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:GetCurGoodsIdByIndex(Index)
  return self.RecommendGoodsIDs and self.RecommendGoodsIDs[Index + 1] or nil
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:GetCurRawGoodsInfoById(GoodsID)
  return self:GetGoodsDataById(GoodsID)
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:MakeSingleGoodsInfo(EntryIndex)
  local CurGoodId = self:GetCurGoodsIdByIndex(EntryIndex)
  if not CurGoodId then
    return nil
  end
  local RawInfo = self:GetCurRawGoodsInfoById(CurGoodId)
  local Info = self:OnBuildGoodsInfo(RawInfo)
  if not Info then
    return nil
  end
  Info.GoodsId = Info.GoodsId or Info.ID or CurGoodId
  Info.PriceText = self:GetGoodsPriceText(Info)
  return Info
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:CopyRawGoodsInfo(RawGoodsInfo)
  if not RawGoodsInfo then
    return nil
  end
  local Info = {}
  for Key, Value in pairs(RawGoodsInfo) do
    Info[Key] = Value
  end
  return Info
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:OnBuildGoodsInfo(RawGoodsInfo)
  local Info = self:CopyRawGoodsInfo(RawGoodsInfo)
  if not Info then
    return nil
  end
  local GoodsID = RawGoodsInfo.GoodsId or RawGoodsInfo.ID
  local GoodsCfg = GoodsID and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_StoreTable_Gift, GoodsID) or nil
  if GoodsCfg then
    Info.Tag_CP_Original = GoodsCfg.Tag_CP_Original
    Info.Tag_CP_On_Sale = GoodsCfg.Tag_CP_On_Sale
  end
  local ItemTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, Info.ItemId)
  if nil ~= ItemTableInfo then
    Info.Name_Key = ItemTableInfo.Name
  end
  return Info
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:GetNameBoardGoodsId(NameBoardIndex)
  local GoodsIDs = self.RecommendGoodsIDs
  if not GoodsIDs or NameBoardIndex > _SP.SPUtil.CountTableNum(GoodsIDs) then
    return nil
  end
  return GoodsIDs[NameBoardIndex]
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:GetRecommendGoodsInfoList()
  local Result = {}
  local GoodsIDs = self.RecommendGoodsIDs or {}
  for Index = 1, _SP.SPUtil.CountTableNum(GoodsIDs) do
    local Info = self:MakeSingleGoodsInfo(Index - 1)
    if Info then
      Result[#Result + 1] = Info
    end
  end
  return Result
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:MakeRecommendGoodsIds()
  local SubStoreInfo = self.SysStoreUI and self.SysStoreUI:GetSubStoreInfoById(self.CurSubStoreID)
  local ShowGoodsList = SubStoreInfo and SubStoreInfo.ShowGoodsList
  local GoodsIDs = {}
  if type(ShowGoodsList) == "table" then
    for _, GoodsID in ipairs(ShowGoodsList) do
      local GoodsNum = tonumber(GoodsID)
      if GoodsNum then
        GoodsIDs[_SP.SPUtil.CountTableNum(GoodsIDs) + 1] = GoodsNum
      end
    end
  elseif type(ShowGoodsList) == "string" then
    for GoodsID in string.gmatch(ShowGoodsList, "[^#]+") do
      local GoodsNum = tonumber(GoodsID)
      if GoodsNum then
        GoodsIDs[_SP.SPUtil.CountTableNum(GoodsIDs) + 1] = GoodsNum
      end
    end
  else
    local GoodsNum = tonumber(ShowGoodsList)
    if GoodsNum then
      GoodsIDs[1] = GoodsNum
    end
  end
  self.RecommendGoodsIDs = GoodsIDs
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:GetActivityEndTimestamp()
  if not self.CurSubStoreID then
    return nil
  end
  local SubStoreInfo = self.SysStoreUI and self.SysStoreUI:GetSubStoreInfoById(self.CurSubStoreID)
  local EndTimeStr = SubStoreInfo and SubStoreInfo.End_Time
  if not EndTimeStr or "" == EndTimeStr then
    return nil
  end
  local EndTime = _SP.GameTimeClockSystem:TimeStringToStamp(EndTimeStr)
  if not EndTime or EndTime <= 0 then
    return nil
  end
  return EndTime
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:GoToGiftStore(GoodsID, SubStoreID)
  local StoreGift = _SP.DataManager.DataEnumTypeConfig.ChargeType.StoreGift
  local GoodsInfo = self:GetCurRawGoodsInfoById(GoodsID)
  if not (GoodsID and GoodsInfo) or GoodsInfo.SystemDisable then
    self.SysStoreUI:GoToTargetChargeTypeTab(StoreGift)
    return
  end
  self.SysStoreUI:GoToStoreAndOpenGoodsPopup(StoreGift, GoodsID, SubStoreID)
end

function s_CSM_SUIV2_StoreUI_RecommendedPresent:_GetFeatureKey()
  local FeatureInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_FeatureInfoTable, RecommendedPresent_WIDGET_NAME)
  if FeatureInfo then
    return FeatureInfo.FeatureKey
  end
end

return s_CSM_SUIV2_StoreUI_RecommendedPresent
