local s_Common_ShopMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ShopTypeObjectMapping = {
  [_SP.DataManager.DataEnumTypeConfig.ShopType.Item] = "Module/CommonSubModule/SubModule_Shop/ModuleSystem/ShopType/lt_Common_Shop_ShopTypeItem",
  [_SP.DataManager.DataEnumTypeConfig.ShopType.Buff] = "Module/CommonSubModule/SubModule_Shop/ModuleSystem/ShopType/lt_Common_Shop_ShopTypeBuff"
}
local GoodsMetaObjectMapping = {
  [_SP.DataManager.DataEnumTypeConfig.ShopType.Item] = "Module/CommonSubModule/SubModule_Shop/ModuleSystem/GoodsMeta/lt_Common_Shop_GoodsMetaItem",
  [_SP.DataManager.DataEnumTypeConfig.ShopType.Buff] = "Module/CommonSubModule/SubModule_Shop/ModuleSystem/GoodsMeta/lt_Common_Shop_GoodsMetaBuff"
}
s_Common_ShopMain.ShopButtonType = {
  SwitchShopTab = 1,
  SwitchGoodsTab = 2,
  ClickGoodsDetail = 5,
  ClickBuyOrCart = 6,
  CloseShop = 7,
  ESCExit = 8,
  ForceCloseAfterBuy = 9
}

function s_Common_ShopMain:OnConstruct()
  self.OnShopCommodityUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBuyCommodityResultDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ShopGoodsListRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SHOP_GOODS.cmd, self, self.OnShopGoodsListRsp)
  self.MultiShopGoodsListRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MULTI_SHOP_GOODS.cmd, self, self.OnMultiShopGoodsListRsp)
  self.ShopCommodityBuyRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SHOP_BUY.cmd, self, self.OnShopCommodityBuyRsp)
  self.ShopValidMap = {}
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_Common_ShopMain:OnInitialize()
  self.GoodsMetaTable = {}
  self.RegisteredShops = {}
  self.CurrentShopInfo = {}
  self.SystemParamCheckComp = _SP.MakeClass("Module/CommonSubModule/SubModule_Shop/ModuleSystem/Component/Comp_ShopMain_SystemParamCheck").New(self)
  self.ItemGoodsGroupMap = {}
  local ItemGoodsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ShopGoodsTable)
  if ItemGoodsTable then
    for CommodityID, GoodsRow in pairs(ItemGoodsTable) do
      if not self.ItemGoodsGroupMap[GoodsRow.Group] then
        self.ItemGoodsGroupMap[GoodsRow.Group] = {}
      end
      self.ItemGoodsGroupMap[GoodsRow.Group][CommodityID] = GoodsRow
    end
  end
  self.BuffGoodsGroupMap = {}
  local BuffGoodsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ShopBuffTable)
  if BuffGoodsTable then
    for CommodityID, GoodsRow in pairs(BuffGoodsTable) do
      if not self.BuffGoodsGroupMap[GoodsRow.Group] then
        self.BuffGoodsGroupMap[GoodsRow.Group] = {}
      end
      self.BuffGoodsGroupMap[GoodsRow.Group][CommodityID] = GoodsRow
    end
  end
end

function s_Common_ShopMain:OnUnInitialize()
  self.GoodsMetaTable = nil
  self.RegisteredShops = nil
  self.CurrentShopInfo = nil
  self.ShopValidMap = nil
  self.ItemGoodsGroupMap = nil
  self.BuffGoodsGroupMap = nil
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
  _SP.NetWork:UnRegisterNetHandler(self.ShopGoodsListRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.MultiShopGoodsListRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.ShopCommodityBuyRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.NetEstablishEventID)
  self.SystemParamCheckComp:OnUnInitialize()
  self.SystemParamCheckComp = nil
end

function s_Common_ShopMain:OnEstablish()
  if not self.WaitingListHandle or not self.PendingShopRequest then
    return
  end
  _SP.Logger.Log("[Shop]s_Common_ShopMain:OnEstablish Re-send pending shop commodity list request")
  _SP.NetWork:SendPak(self.PendingShopRequest.MsgType, self.PendingShopRequest.Body, false)
end

function s_Common_ShopMain:OpenShop(ShopID, NpcInstanceID)
  if nil == ShopID then
    _SP.Logger.LogWarn("[Shop]s_Common_ShopMain:OpenShop ShopID is nil")
    return
  end
  local ShopInfo = self:GetShopInfoByID(ShopID)
  if nil == ShopInfo then
    _SP.Logger.LogWarn("[Shop]s_Common_ShopMain:OpenShop -- Cannot find shop info for ShopID[%q]", ShopID)
    return
  end
  if ShopInfo.ShopType == "Buff" then
    self.SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("BuffShopUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenShop", {ShopID = ShopID, NpcInstanceID = NpcInstanceID}, false)
  elseif ShopInfo.ShopType == "Item" then
    self.SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("CommonShopUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenShop", {ShopID = ShopID, NpcInstanceID = NpcInstanceID}, false)
  elseif ShopInfo.ShopType == "Special" then
    self.SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("SpecialShopUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenShop", {ShopID = ShopID, NpcInstanceID = NpcInstanceID}, false)
  else
    _SP.Logger.LogWarn("[Shop]s_Common_ShopMain:OpenShop -- Invalid ShopType[%s] for ShopID[%q]", ShopInfo.ShopType, ShopID)
    return
  end
  _SP.Logger.LogFormat("[Shop]s_Common_ShopMain:OpenShop Shop opened successfully for ShopID[%q]", ShopID)
end

function s_Common_ShopMain:InitShopNetData(ShopID, WaitingList)
  local ShopInfo = self:GetShopInfoByID(ShopID)
  if nil == ShopInfo then
    _SP.Logger.LogWarn("[Shop]s_Common_ShopMain:RequestShopCommodityList No shop info found for ShopID[%q]", ShopID)
    return
  end
  self.CurrentShopInfo = ShopInfo
  if ShopInfo.ShopGroup then
    local ShopGroupData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ShopGroupTable, ShopInfo.ShopGroup)
    if not ShopGroupData then
      _SP.Logger.LogWarn("[Shop]s_Common_ShopMain:RequestShopCommodityList No ShopGroupData found for ShopGroup[%q]", ShopInfo.ShopGroup)
      return
    end
    local ShopIDs = {}
    _SP.CopyTable(ShopGroupData.ShopList, ShopIDs)
    if WaitingList then
      self.WaitingListHandle = WaitingList:RegisterWaitingList(self.SubSystemName .. "_InitShopNetData")
    end
    local RequestBody = {shop_ids = ShopIDs}
    self.PendingShopRequest = {
      MsgType = _SP.MsgInfo.MsgType.CS_MULTI_SHOP_GOODS,
      Body = RequestBody
    }
    _SP.Logger.LogFormat("[Shop]s_Common_ShopMain:RequestShopCommodityList -- Requesting multi shop commodity list for ShopGroup[%q]", ShopInfo.ShopGroup)
    for _, v in pairs(ShopIDs) do
      self.ShopValidMap[v] = false
    end
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MULTI_SHOP_GOODS, RequestBody, false)
  else
    if WaitingList then
      self.WaitingListHandle = WaitingList:RegisterWaitingList(self.SubSystemName .. "_InitShopNetData")
    end
    local RequestBody = {shop_id = ShopID}
    self.PendingShopRequest = {
      MsgType = _SP.MsgInfo.MsgType.CS_SHOP_GOODS,
      Body = RequestBody
    }
    _SP.Logger.LogFormat("[Shop]s_Common_ShopMain:RequestShopCommodityList -- Requesting shop commodity list for ShopID[%q]", ShopID)
    self.ShopValidMap[ShopID] = false
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_SHOP_GOODS, RequestBody, false)
  end
end

function s_Common_ShopMain:OnShopGoodsListRsp(MsgInfo)
  if 0 == MsgInfo.result then
    self.ShopValidMap[MsgInfo.shop_id] = true
    self:UpdateShopCommodityList(MsgInfo.shop_id, MsgInfo.goods)
    self.OnShopCommodityUpdateDelegate:Broadcast({
      [MsgInfo.shop_id] = true
    })
  else
    _SP.Logger.LogWarn("[Shop]s_Common_ShopMain:OnShopGoodsListRsp, result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  self.PendingShopRequest = nil
end

function s_Common_ShopMain:OnMultiShopGoodsListRsp(MsgInfo)
  if 0 == MsgInfo.result then
    local ShopIDs = {}
    for _, v in pairs(MsgInfo.shop_infos or {}) do
      ShopIDs[v.shop_id] = true
      self.ShopValidMap[v.shop_id] = true
      self:UpdateShopCommodityList(v.shop_id, v.goods)
    end
    self.OnShopCommodityUpdateDelegate:Broadcast(ShopIDs)
  else
    _SP.Logger.LogWarn("[Shop]s_Common_ShopMain:OnMultiShopGoodsListRsp, result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  self.PendingShopRequest = nil
end

function s_Common_ShopMain:IsShopDataValid(ShopID)
  if self.ShopValidMap[ShopID] == true then
    return true
  end
  return false
end

function s_Common_ShopMain:UpdateShopCommodityList(ShopID, CommodityList)
  local ShopInfo = self:GetShopInfoByID(ShopID)
  if nil == ShopInfo then
    _SP.Logger.LogWarn("[Shop]s_Common_ShopMain:UpdateShopCommodityList -- Cannot find shop info for ShopID[%q]", ShopID)
    return
  end
  _SP.Logger.Log("[Shop]s_Common_ShopMain:UpdateCommodityServerData")
  ShopInfo:UpdateCommodityServerData(CommodityList)
end

function s_Common_ShopMain:RequestBuyShopItem(ShopID, ShopItemList)
  local ShopGoods_BuyList = {shop_id = ShopID, goods = ShopItemList}
  _SP.Logger.LogFormat("[Shop]s_Common_ShopMain:RequestBuyShopItem -- Sending buy request for ShopID[%q]", ShopID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_SHOP_BUY, ShopGoods_BuyList, true)
end

function s_Common_ShopMain:OnShopCommodityBuyRsp(MsgInfo)
  local BuyResult = {
    Result = true,
    ShopID = MsgInfo.shop_id,
    GoodsList = {}
  }
  if 0 == MsgInfo.result then
    for _, Commodity in pairs(MsgInfo.goods) do
      _SP.Logger.LogFormat("[Shop]s_Common_ShopMain:OnShopCommodityBuyRsp -- goodid[%q] num[%q]", Commodity.id, Commodity.num)
      table.insert(BuyResult.GoodsList, {
        ID = Commodity.id,
        Num = Commodity.num
      })
    end
    self:InitShopNetData(MsgInfo.shop_id)
  else
    BuyResult.Result = false
    if MsgInfo.result ~= _SP.MsgEnum.EnmTextCode.ENM_TEXT_ITEM_HOLD_MAX and MsgInfo.result ~= _SP.MsgEnum.EnmTextCode.ENM_TEXT_PACKAGE_FULL then
      _SP.Logger.LogWarn("[Shop]s_Common_ShopMain:OnShopCommodityBuyRsp, result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
      local PopupModule = self:GetOtherSubModule("Popup")
      if nil ~= PopupModule then
        PopupModule:ShowErrorCodeToast(MsgInfo.result)
      end
    end
  end
  self:TrackDataReport_Shop(2, {
    shop_id = MsgInfo.shop_id,
    result = MsgInfo.result,
    GoodsList = BuyResult.GoodsList
  })
  self.OnBuyCommodityResultDelegate:Broadcast(BuyResult)
end

function s_Common_ShopMain:GetShopInfoByID(ShopID)
  if self.RegisteredShops[ShopID] ~= nil then
    return self.RegisteredShops[ShopID]
  end
  self:InitShopTypeObject(ShopID)
  return self.RegisteredShops[ShopID]
end

function s_Common_ShopMain:GetCurrentShopInfo()
  return self.CurrentShopInfo
end

function s_Common_ShopMain:InitShopTypeObject(ShopID)
  local ShopTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopTable, ShopID)
  if not ShopTableRow then
    _SP.Logger.LogWarn("[Shop]Warning s_Common_ShopMain:InitShopTypeObject Cannot Find ShopTableInfo for ShopID %q", ShopID)
    return
  end
  local MetaDataObject = self:GetShopMetaData(ShopTableRow.Type)
  if nil == MetaDataObject then
    _SP.Logger.LogWarn("[Shop]Warning s_Common_ShopMain:InitShopTypeObject Cannot Find MetaDataObject %q", ShopTableRow.Type)
    return
  end
  local ObjectPath = ShopTypeObjectMapping[ShopTableRow.Type]
  if not ObjectPath then
    _SP.Logger.LogWarn("[Shop]Warning s_Common_ShopMain:InitShopTypeObject Cannot Find ShopType %q", ShopTableRow.Type)
    return
  end
  local ShopTypeObject = _SP.MakeClass(ObjectPath).New()
  ShopTypeObject:InitShopData(ShopTableRow, MetaDataObject)
  self.RegisteredShops[ShopTableRow.ID] = ShopTypeObject
end

function s_Common_ShopMain:GetShopMetaData(ShopType)
  if ShopType == _SP.DataManager.DataEnumTypeConfig.ShopType.Item then
    if self.GoodsMetaTable[_SP.DataManager.DataEnumTypeConfig.ShopType.Item] == nil then
      local ItemGoodsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ShopGoodsTable)
      local ItemGoodsMeta = _SP.MakeClass(GoodsMetaObjectMapping[_SP.DataManager.DataEnumTypeConfig.ShopType.Item]).New(ItemGoodsTable)
      self.GoodsMetaTable[_SP.DataManager.DataEnumTypeConfig.ShopType.Item] = ItemGoodsMeta
    end
    return self.GoodsMetaTable[_SP.DataManager.DataEnumTypeConfig.ShopType.Item]
  elseif ShopType == _SP.DataManager.DataEnumTypeConfig.ShopType.Buff then
    if nil == self.GoodsMetaTable[_SP.DataManager.DataEnumTypeConfig.ShopType.Buff] then
      local BuffGoodsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ShopBuffTable)
      local BuffGoodsMeta = _SP.MakeClass(GoodsMetaObjectMapping[_SP.DataManager.DataEnumTypeConfig.ShopType.Buff]).New(BuffGoodsTable)
      self.GoodsMetaTable[_SP.DataManager.DataEnumTypeConfig.ShopType.Buff] = BuffGoodsMeta
    end
    return self.GoodsMetaTable[_SP.DataManager.DataEnumTypeConfig.ShopType.Buff]
  else
    _SP.Logger.LogWarn("[Shop]Warning s_Common_ShopMain:GetShopMetaData Cannot Find ShopType %q", ShopType)
    return nil
  end
end

function s_Common_ShopMain:GetValidCommodityIDsByTime(ShopID)
  local ShopTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopTable, ShopID)
  if not ShopTableRow then
    _SP.Logger.LogWarn("[Shop]s_Common_ShopMain:GetValidCommodityIDsByTime Cannot Find ShopTableInfo for ShopID %q", ShopID)
    return nil
  end
  local ShopType = ShopTableRow.Type
  local GoodsGroupMap
  if ShopType == _SP.DataManager.DataEnumTypeConfig.ShopType.Item then
    GoodsGroupMap = self.ItemGoodsGroupMap
  elseif ShopType == _SP.DataManager.DataEnumTypeConfig.ShopType.Buff then
    GoodsGroupMap = self.BuffGoodsGroupMap
  else
    _SP.Logger.LogWarn("[Shop]s_Common_ShopMain:GetValidCommodityIDsByTime Unknown ShopType %q for ShopID %q", ShopType, ShopID)
    return nil
  end
  local CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not CurTime then
    _SP.Logger.LogWarn("[Shop]s_Common_ShopMain:GetValidCommodityIDsByTime Cannot Get CurrentTime")
    return nil
  end
  local ValidCommodityIDs = {}
  for _, GroupID in pairs(ShopTableRow.GoodsGroupArray) do
    local GroupGoods = GoodsGroupMap[GroupID]
    if GroupGoods then
      for CommodityID, GoodsRow in pairs(GroupGoods) do
        local EndTime = GoodsRow.EndTime
        if not EndTime or EndTime <= 0 or CurTime < EndTime then
          table.insert(ValidCommodityIDs, CommodityID)
        end
      end
    end
  end
  return ValidCommodityIDs
end

function s_Common_ShopMain:ConcatCommodityIDs(CommodityIDs)
  if not CommodityIDs or 0 == #CommodityIDs then
    return ""
  end
  local StrTab = {}
  for i = 1, #CommodityIDs do
    StrTab[i] = tostring(CommodityIDs[i])
  end
  return table.concat(StrTab, "_")
end

function s_Common_ShopMain:GetShop_TrackHelper()
  if self.Shop_TrackHelper then
    return self.Shop_TrackHelper
  end
  self.Shop_TrackHelper = _SP.MakeClass("Module/CommonSubModule/SubModule_Shop/ModuleSystem/lt_Common_Shop_TrackHelper").New()
  return self.Shop_TrackHelper
end

function s_Common_ShopMain:TrackDataReport_Shop(ReportType, Params)
  Params = Params or {}
  if not (self.CurrentShopInfo and self.CurrentShopInfo.ShopType) or self.CurrentShopInfo.ShopType == "Special" then
    return
  end
  local TrackHelper = self:GetShop_TrackHelper()
  local config = _SP.TrackSystem.Config
  if 1 == ReportType then
    local ShopActionID = _SP.TrackSystem:UpdateActionID("Shop")
    local event_data = TrackHelper:BuildBaseEventData(self.CurrentShopInfo.ShopType, Params.shop_id, ShopActionID)
    local coin_info = self:_GetCoinInfoJSON(tonumber(Params.shop_id))
    if coin_info then
      event_data.coin_info = coin_info
    end
    if Params.GoodsList and #Params.GoodsList > 0 then
      local GoodsStrTab = {}
      for i = 1, #Params.GoodsList do
        GoodsStrTab[i] = tostring(Params.GoodsList[i])
      end
      event_data.goods_info = table.concat(GoodsStrTab, "_")
    end
    if Params.Source then
      event_data.source = tostring(Params.Source)
    end
    if Params.shop_group_id then
      event_data.shop_group_id = tostring(Params.shop_group_id)
    end
    local log_ctx = {
      report_type = "shop_pay_start",
      source = Params.Source,
      shop_group_id = Params.shop_group_id
    }
    TrackHelper:Send(config.SubCategoryType.Shop_Pay_Start, event_data, "pay_start", log_ctx)
  elseif 2 == ReportType then
    if not Params.shop_id or not Params.GoodsList then
      return
    end
    local ShopActionID = _SP.TrackSystem:GetActionID("Shop") or -1
    local event_data = TrackHelper:BuildBaseEventData(self.CurrentShopInfo.ShopType, Params.shop_id, ShopActionID)
    local goods_id, goods_num = TrackHelper:ExtractGoodsInfo(Params.GoodsList)
    event_data.goods_id = goods_id
    event_data.goods_num = goods_num
    event_data.result = tonumber(Params.result)
    if 0 ~= event_data.result then
      event_data.message = tostring(event_data.result)
    end
    local log_ctx = {
      report_type = "shop_pay_result"
    }
    TrackHelper:Send(config.SubCategoryType.Shop_Pay_Result, event_data, "pay_result", log_ctx)
  end
end

function s_Common_ShopMain:TrackShopChange(ButtonName, Params)
  if not (self.CurrentShopInfo and self.CurrentShopInfo.ShopType) or self.CurrentShopInfo.ShopType == "Special" then
    return
  end
  Params = Params or {}
  local TrackHelper = self:GetShop_TrackHelper()
  local ShopActionID = _SP.TrackSystem:GetActionID("Shop") or -1
  local event_data = TrackHelper:BuildBaseEventData(self.CurrentShopInfo.ShopType, Params.shop_id, ShopActionID)
  event_data.button_name = tostring(ButtonName)
  if self.CurrentShopInfo.ShopGroup then
    event_data.shop_group_id = self.CurrentShopInfo.ShopGroup
  end
  if 1 == ButtonName or 2 == ButtonName or 5 == ButtonName or 6 == ButtonName then
    local coin_info = self:_GetCoinInfoJSON(Params.shop_id)
    if coin_info then
      event_data.coin_info = coin_info
    end
  end
  if Params.shop_tab_id then
    event_data.shop_tab_id = Params.shop_tab_id
  end
  if Params.shop_id then
    event_data.shop_id = Params.shop_id
  end
  if 1 == ButtonName then
    if Params.before_shop_id then
      event_data.before_shop_id = tostring(Params.before_shop_id)
    end
    if Params.goods_info then
      event_data.goods_info = Params.goods_info
    end
  elseif 2 == ButtonName then
    if Params.before_shop_tab_id then
      event_data.before_shop_tab_id = Params.before_shop_tab_id
    end
    if Params.goods_info then
      event_data.goods_info = Params.goods_info
    end
  elseif 5 == ButtonName or 6 == ButtonName then
    if Params.goods_id then
      event_data.goods_id = tostring(Params.goods_id)
    end
    if Params.discount_num then
      event_data.discount_num = Params.discount_num
    end
    if Params.duration then
      event_data.duration = Params.duration
    end
    if Params.cost_num then
      event_data.cost_num = Params.cost_num
    end
  end
  local ButtonNameMap = {
    [1] = "\229\136\135\230\141\162\229\149\134\229\186\151",
    [2] = "\229\136\135\230\141\162\233\161\181\231\173\190",
    [5] = "\231\130\185\229\135\187\229\149\134\229\147\129\232\175\166\230\131\133",
    [6] = "\231\130\185\229\135\187\229\149\134\229\147\129\229\142\187\232\180\173\228\185\176/\232\180\173\231\137\169\232\189\166",
    [7] = "\229\133\179\233\151\173\229\149\134\229\186\151",
    [8] = "ESC\233\128\128\229\135\186",
    [9] = "\232\180\173\228\185\176\230\136\144\229\138\159\229\144\142\230\146\173\230\148\190\229\174\140\229\138\168\231\148\187\228\188\154\229\188\186\229\136\182\229\133\179\233\151\173"
  }
  local config = _SP.TrackSystem.Config
  local log_ctx = {
    button_name_desc = ButtonNameMap[ButtonName] or "unknown"
  }
  TrackHelper:Send(config.SubCategoryType.Shop_Change, event_data, "shop_change", log_ctx)
end

function s_Common_ShopMain:_GetCoinInfoJSON(ShopID)
  local ShopInfo = self:GetShopInfoByID(ShopID)
  if not ShopInfo or not ShopInfo.CommodityInfos then
    return nil
  end
  local BagDataModule = self.ParentSubModule.MainModule.SubModules.PlayerDetailDataModule
  if not BagDataModule then
    return nil
  end
  local CostIDSet = {}
  for _, v in pairs(ShopInfo.CommodityInfos) do
    if v.CostID and not CostIDSet[v.CostID] then
      CostIDSet[v.CostID] = true
    end
  end
  local parts = {}
  for CostID, _ in pairs(CostIDSet) do
    local count = BagDataModule:GetItemCount(CostID)
    table.insert(parts, string.format("\"%d\":%d", tonumber(CostID), tonumber(count)))
  end
  if 0 == #parts then
    return nil
  end
  return "{" .. table.concat(parts, ",") .. "}"
end

return s_Common_ShopMain
