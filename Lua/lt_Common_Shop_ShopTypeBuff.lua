local lt_Common_Shop_ShopTypeBuff = _SP.MakeClass("Module/CommonSubModule/SubModule_Shop/ModuleSystem/ShopType/lt_Common_Shop_ShopTypeInterface")

function lt_Common_Shop_ShopTypeBuff:OnConstruct()
end

function lt_Common_Shop_ShopTypeBuff:InitShopData(ShopTableRow, MetaObj)
  self.ShopID = ShopTableRow.ID
  self.ShopType = "Buff"
  local ShopGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ShopGroupTable)
  for _, v in pairs(ShopGroupTable or {}) do
    for _, ShopID in pairs(v.ShopList) do
      if ShopID == ShopTableRow.ID then
        self.ShopGroup = v.ID
        break
      end
    end
  end
  self.CommodityInfos = {}
  for _, GroupID in pairs(ShopTableRow.GoodsGroupArray) do
    local CommodityMetaDataList = MetaObj:GetGoodsMetaDataByGroup(GroupID)
    if not CommodityMetaDataList then
      _SP.Logger.LogWarn("[Shop]lt_Common_Shop_ShopTypeBuff:InitShopData No CommodityMetaDataList for GroupID: %s", tostring(GroupID))
      return
    end
    for _, CommodityMetaData in pairs(CommodityMetaDataList) do
      local TempCommodityInfo = {
        CommodityID = CommodityMetaData.CommodityID,
        Group = CommodityMetaData.Group,
        ItemID = CommodityMetaData.ItemID,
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
          local ItemBuffInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemEffectTable, tonumber(ItemInfo.Param[1]))
          if ItemBuffInfo then
            TempCommodityInfo.Satiety = ItemBuffInfo.Satiety
            TempCommodityInfo.BuffList = {}
            local ItemEffectTypeInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemEffectTypeTable, ItemBuffInfo.TypeID)
            if ItemEffectTypeInfo then
              TempCommodityInfo.BuffIcon = ItemEffectTypeInfo.BuffIcon
            end
            if ItemBuffInfo.BuffList ~= nil then
              TempCommodityInfo.ItemTipsList = {}
              TempCommodityInfo.ItemTipsParamsList = {}
              TempCommodityInfo.ItemTipsParamsSeparator = "#"
              for _, BuffID in pairs(ItemBuffInfo.BuffList) do
                TempCommodityInfo.BuffList[BuffID] = {}
                TempCommodityInfo.BuffList[BuffID].ID = BuffID
                local BuyBuffUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuyBuffUITable, BuffID)
                if BuyBuffUIInfo then
                  table.insert(TempCommodityInfo.ItemTipsList, BuyBuffUIInfo.ShopDescID)
                  table.insert(TempCommodityInfo.ItemTipsParamsList, BuyBuffUIInfo.ShopDescParams or "")
                else
                  _SP.Logger.LogWarn("[Shop]lt_Common_Shop_ShopTypeBuff:InitShopData Get BuyBuffUITable Info failed by ID: %s", tostring(BuffID))
                end
                local OutsideBuffInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_OutsideBuffTable, BuffID)
                if OutsideBuffInfo then
                  local BuffEffectID = OutsideBuffInfo.BuffEffectID
                  if BuffEffectID then
                    local BuffUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuffUITable, BuffEffectID)
                    if BuffUIInfo then
                      TempCommodityInfo.BuffList[BuffID].IconPath = BuffUIInfo.IconPath
                    end
                  end
                end
              end
            end
          else
            _SP.Logger.LogWarn("[Shop]lt_Common_Shop_ShopTypeBuff:InitShopData Get P_ItemEffectTable Info failed by ID: %s", tostring(ItemInfo.Param[1]))
          end
        else
          _SP.Logger.LogWarn("[Shop]lt_Common_Shop_ShopTypeBuff:InitShopData Get P_ItemTable Info:Param failed by ID: %s", tostring(TempCommodityInfo.ItemID))
        end
      else
        _SP.Logger.LogWarn("[Shop]lt_Common_Shop_ShopTypeBuff:InitShopData Get P_ItemTable Info failed by ID: %s", tostring(TempCommodityInfo.ItemID))
      end
      self.CommodityInfos[TempCommodityInfo.CommodityID] = TempCommodityInfo
    end
  end
  self._OriginalCommodityInfos = {}
  _SP.CopyTable(self.CommodityInfos, self._OriginalCommodityInfos)
end

function lt_Common_Shop_ShopTypeBuff:UpdateCommodityServerData(CommodityInfo)
  if not CommodityInfo then
    _SP.Logger.LogWarn("[Shop]lt_Common_Shop_ShopTypeBuff:UpdateCommodityServerData GoodsInfo is nil")
    return
  end
  local ServerGoodsList = {}
  for _, v in pairs(CommodityInfo) do
    ServerGoodsList[v.id] = v
  end
  local NewCommodityInfos = {}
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

return lt_Common_Shop_ShopTypeBuff
