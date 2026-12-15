local lt_Common_Shop_ShopTypeItem = _SP.MakeClass("Module/CommonSubModule/SubModule_Shop/ModuleSystem/ShopType/lt_Common_Shop_ShopTypeInterface")

function lt_Common_Shop_ShopTypeItem:OnConstruct()
end

function lt_Common_Shop_ShopTypeItem:InitShopData(ShopTableRow, MetaObj)
  self.ShopID = ShopTableRow.ID
  local ShopGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ShopGroupTable)
  for _, v in pairs(ShopGroupTable or {}) do
    for _, ShopID in pairs(v.ShopList) do
      if ShopID == ShopTableRow.ID then
        self.ShopGroup = v.ID
        break
      end
    end
  end
  local ShopUITableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ShopUITable, self.ShopID)
  if not ShopUITableRow then
    _SP.Logger.LogCfgError("C_ShopUITable", self.ShopID, nil, "[Shop]lt_Common_Shop_ShopTypeItem:InitShopData No ShopUITableRow for ShopID: %s", tostring(self.ShopID))
    return
  end
  if 1 == ShopUITableRow.UIType then
    self.ShopType = "Item"
  elseif 2 == ShopUITableRow.UIType then
    self.ShopType = "Special"
  else
    _SP.Logger.LogError("[Shop]lt_Common_Shop_ShopTypeItem:InitShopData Invalid UIType: %s for ShopID: %s", tostring(ShopUITableRow.UIType), tostring(self.ShopID))
    return
  end
  self.CommodityInfos = {}
  for _, GroupID in pairs(ShopTableRow.GoodsGroupArray) do
    local CommodityMetaDataList = MetaObj:GetGoodsMetaDataByGroup(GroupID)
    if not CommodityMetaDataList then
      _SP.Logger.LogWarn("[Shop]lt_Common_Shop_ShopTypeItem:InitShopData No CommodityMetaDataList for GroupID: %s", tostring(GroupID))
      return
    end
    for _, CommodityMetaData in pairs(CommodityMetaDataList) do
      local TempCommodityInfo = {
        CommodityID = CommodityMetaData.CommodityID,
        Group = CommodityMetaData.Group,
        ItemID = CommodityMetaData.ItemID,
        ItemNum = CommodityMetaData.ItemNum,
        LimitType = CommodityMetaData.LimitType,
        StoreMaxNum = CommodityMetaData.LimitNum,
        StoreNum = CommodityMetaData.LimitNum,
        CostID = CommodityMetaData.CostID,
        CostNum = CommodityMetaData.CostNum,
        Priority = CommodityMetaData.Priority,
        RedPointWhenRefresh = CommodityMetaData.RedPointWhenRefresh,
        PreCondition = 0
      }
      local ItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, TempCommodityInfo.ItemID)
      if ItemInfo then
        if ItemInfo.Param and ItemInfo.Param[1] then
          local ItemAttrInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemEffectTable, tonumber(ItemInfo.Param[1]))
          if ItemAttrInfo then
            TempCommodityInfo.Satiety = ItemAttrInfo.Satiety
            local BuffInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemEffectTypeTable, ItemAttrInfo.TypeID)
            if BuffInfo then
              TempCommodityInfo.BuffIcon = BuffInfo.BuffIcon
            end
            TempCommodityInfo.ItemTipsList = {}
            TempCommodityInfo.ItemTipsParamsList = {}
            TempCommodityInfo.ItemTipsParamsSeparator = "$"
            local DescTab = ItemAttrInfo.Desc
            local DescParamsTab = ItemAttrInfo.DescParams
            DescTab = type(DescTab) == "table" and DescTab or nil ~= DescTab and {DescTab} or {}
            DescParamsTab = type(DescParamsTab) == "table" and DescParamsTab or nil ~= DescParamsTab and {DescParamsTab} or {}
            if DescTab then
              for i = 1, #DescTab do
                TempCommodityInfo.ItemTipsList[i] = DescTab[i]
                TempCommodityInfo.ItemTipsParamsList[i] = type(DescParamsTab) == "table" and DescParamsTab[i] or nil
              end
            end
          else
            _SP.Logger.LogFormat("[Shop]lt_Common_Shop_ShopTypeItem:InitShopData Get P_ItemEffectTable Info failed by ID: %q", ItemInfo.Param[1])
          end
        else
          _SP.Logger.LogFormat("[Shop]lt_Common_Shop_ShopTypeItem:InitShopData Get P_ItemTable Info:Param failed by ID: %q", TempCommodityInfo.ItemID)
        end
      else
        _SP.Logger.LogWarn("[Shop]lt_Common_Shop_ShopTypeItem:InitShopData Get P_ItemTable Info failed by ID: %q", TempCommodityInfo.ItemID)
      end
      self.CommodityInfos[TempCommodityInfo.CommodityID] = TempCommodityInfo
    end
  end
  self._OriginalCommodityInfos = {}
  _SP.CopyTable(self.CommodityInfos, self._OriginalCommodityInfos)
end

function lt_Common_Shop_ShopTypeItem:UpdateCommodityServerData(CommodityInfo)
  if not CommodityInfo then
    _SP.Logger.LogWarn("[Shop]lt_Common_Shop_ShopTypeItem:UpdateCommodityServerData GoodsInfo is nil")
    return
  end
  local ServerGoodsList = {}
  for _, v in pairs(CommodityInfo) do
    ServerGoodsList[v.id] = v
  end
  local NewCommodityInfos = {}
  if not self._OriginalCommodityInfos then
    return
  end
  for CommodityID, CommodityInfo in pairs(self._OriginalCommodityInfos) do
    if ServerGoodsList[CommodityID] then
      local ServerGoodInfo = ServerGoodsList[CommodityID]
      CommodityInfo.CostID = ServerGoodInfo.money_id
      CommodityInfo.CostNum = ServerGoodInfo.money_num
      CommodityInfo.StoreNum = ServerGoodInfo.period_num
      CommodityInfo.LimitType = ServerGoodInfo.period_type
      CommodityInfo.StartTime = ServerGoodInfo.start_time
      CommodityInfo.EndTime = ServerGoodInfo.end_time
      if ServerGoodInfo.precond_met ~= false then
        CommodityInfo.PreCondition = 0
      else
        CommodityInfo.PreCondition = 1
      end
      NewCommodityInfos[CommodityID] = CommodityInfo
    end
  end
  self:_FillPeriodRefreshEndTime(NewCommodityInfos)
  self.CommodityInfos = NewCommodityInfos
end

return lt_Common_Shop_ShopTypeItem
