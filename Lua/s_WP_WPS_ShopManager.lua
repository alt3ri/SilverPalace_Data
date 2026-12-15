local s_WP_WPS_ShopManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPS_ShopManager:OnConstruct()
  self.OnShopCommodityListDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBuyCommodityResultDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnShopOpenDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_WP_WPS_ShopManager:OnInitialize()
  self.RegisteredShops = {}
  self.CurrentShopInfo = {}
  self.ShopGoodsListRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_SHOP_RES.cmd, self, self.OnShopGoodsListRsp)
  self.ShopCommodityBuyRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_SHOP_BUY_RES.cmd, self, self.OnShopCommodityBuyRsp)
  self.ShopChangeNTF_Handler = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_SHOP_NTF.cmd, self, self.OnShopChangeNTF)
end

function s_WP_WPS_ShopManager:OnUnInitialize()
  self.RegisteredShops = nil
  self.CurrentShopInfo = nil
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
  if self.ShopGoodsListRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ShopGoodsListRspHandle)
    self.ShopGoodsListRspHandle = nil
  end
  if self.ShopCommodityBuyRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ShopCommodityBuyRspHandle)
    self.ShopCommodityBuyRspHandle = nil
  end
  if self.ShopChangeNTF_Handler then
    _SP.NetWork:UnRegisterNetHandler(self.ShopChangeNTF_Handler)
    self.ShopChangeNTF_Handler = nil
  end
end

function s_WP_WPS_ShopManager:OpenShop(ShopID)
  if nil == ShopID then
    _SP.Logger.LogWarn("s_WP_WPS_ShopManager:OpenShop ShopID is nil")
    return
  end
  local ShopInfo = self:GetShopInfoByID(ShopID)
  if nil == ShopInfo then
    _SP.Logger.LogWarn("s_WP_WPS_ShopManager:OpenShop -- Cannot find shop info for ShopID[%d]", ShopID)
    return
  end
  if self.SwitcherHandle then
    self:CloseShop()
  end
  if ShopInfo.ShopType == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Bless then
    self.SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterBlessingShopUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenShop", {ShopID = ShopID}, false)
  elseif ShopInfo.ShopType == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Creature then
    self.SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterBionicsShopUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenShop", {ShopID = ShopID}, false)
  elseif ShopInfo.ShopType == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Relic then
    self.SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterRelicShopUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenShop", {ShopID = ShopID}, false)
  elseif ShopInfo.ShopType == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem then
    self.SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterGemShopUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenShop", {ShopID = ShopID}, false)
  else
    _SP.Logger.LogWarn("s_WP_WPS_ShopManager:OpenShop -- Invalid ShopType[%s] for ShopID[%d]", ShopInfo.ShopType, ShopID)
    return
  end
  _SP.Logger.Log("s_WP_WPS_ShopManager:OpenShop Shop opened successfully")
  self.CurrentShopInfo = ShopInfo
  self.OnShopOpenDelegate:Broadcast(ShopID)
end

function s_WP_WPS_ShopManager:CloseShop()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
    self.CurrentShopInfo = nil
    _SP.Logger.Log("s_WP_WPS_ShopManager:CloseShop Shop closed successfully")
  end
end

function s_WP_WPS_ShopManager:RequestShopCommodityList(ShopID)
  local ShopInfo = self:GetShopInfoByID(ShopID)
  if nil == ShopInfo then
    _SP.Logger.LogWarn("s_WP_WPS_ShopManager:RequestShopCommodityList No shop info found for ShopID[%d]", ShopID)
    return
  end
  local RequestBody = {shop_id = ShopID}
  _SP.Logger.Log("s_WP_WPS_ShopManager:RequestShopCommodityList -- Requesting shop commodity list for ShopID[%d]", ShopID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_SHOP_REQ, RequestBody, false)
end

function s_WP_WPS_ShopManager:OnShopGoodsListRsp(MsgInfo)
  if nil == MsgInfo then
    _SP.Logger.LogError("s_WP_WPS_ShopManager:OnShopGoodsListRsp -- MsgInfo is nil")
    return
  end
  if 0 == MsgInfo.result then
    if nil == MsgInfo.shop then
      _SP.Logger.LogWarn("s_WP_WPS_ShopManager:OnShopGoodsListRsp -- Invalid MsgInfo, shop is nil")
      return
    end
    self:UpdateShopCommodityList(MsgInfo.shop.shop_id, MsgInfo.shop.goods_list)
  else
    _SP.Logger.LogWarn("s_WP_WPS_ShopManager:OnShopGoodsListRsp result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
  end
end

function s_WP_WPS_ShopManager:UpdateShopCommodityList(ShopID, CommodityList)
  local ShopInfo = self:GetShopInfoByID(ShopID)
  if nil == ShopInfo then
    _SP.Logger.LogWarn("s_WP_WPS_ShopManager:UpdateShopCommodityList -- Cannot find shop info for ShopID[%d]", ShopID)
    return
  end
  ShopInfo.GoodsList = {}
  if nil == CommodityList then
    _SP.Logger.LogWarn("s_WP_WPS_ShopManager:UpdateShopCommodityList -- CommodityList is nil")
    return
  end
  for _, Commodity in pairs(CommodityList) do
    local ShopItem = {
      ID = Commodity.goods_id,
      BuyCount = Commodity.buy_count,
      Price = Commodity.price
    }
    table.insert(ShopInfo.GoodsList, ShopItem)
  end
  _SP.Logger.Log("s_WP_WPS_ShopManager:UpdateCommodityServerData")
  self.OnShopCommodityListDelegate:Broadcast(ShopID, ShopInfo.GoodsList)
end

function s_WP_WPS_ShopManager:RequestBuyShopItem(ShopID, CommodityID, CommodityNum)
  local ShopInfo = self:GetCurrentShopInfo()
  if nil == ShopInfo or ShopInfo.ShopID ~= ShopID then
    _SP.Logger.LogWarn("s_WP_WPS_ShopManager:RequestBuyShopItem -- Cannot find active shop info for ShopID[%d]", ShopID)
    return
  end
  local ShopGoods_BuyParam = {
    shop_id = ShopID,
    goods_id = CommodityID,
    buy_count = CommodityNum
  }
  _SP.Logger.Log("s_WP_WPS_ShopManager:RequestBuyShopItem -- Sending buy request for ShopID[%q]", ShopID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_SHOP_BUY_REQ, ShopGoods_BuyParam, true)
end

function s_WP_WPS_ShopManager:OnShopCommodityBuyRsp(MsgInfo)
  if nil == MsgInfo then
    _SP.Logger.LogError("s_WP_WPS_ShopManager:OnShopCommodityBuyRsp -- MsgInfo is nil")
    return
  end
  local BuyResult = {
    Result = true,
    ShopID = MsgInfo.shop_id
  }
  if 0 == MsgInfo.result then
    self:RequestShopCommodityList(MsgInfo.shop_id)
  else
    BuyResult.Result = false
    _SP.Logger.LogWarn("s_WP_WPS_ShopManager:OnShopCommodityBuyRsp result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
  end
  self.OnBuyCommodityResultDelegate:Broadcast(BuyResult)
end

function s_WP_WPS_ShopManager:OnShopChangeNTF(msg)
  if msg.shop ~= nil then
    self:UpdateShopCommodityList(msg.shop.shop_id, msg.shop.goods_list)
  end
end

function s_WP_WPS_ShopManager:GetShopInfoByID(ShopID)
  if self.RegisteredShops[ShopID] ~= nil then
    return self.RegisteredShops[ShopID]
  end
  self:InitShopTypeObject(ShopID)
  return self.RegisteredShops[ShopID]
end

function s_WP_WPS_ShopManager:GetCurrentShopInfo()
  return self.CurrentShopInfo
end

function s_WP_WPS_ShopManager:InitShopTypeObject(ShopID)
  local ShopTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterShop, ShopID)
  if nil == ShopTableRow then
    _SP.Logger.LogCfgError("P_WantedPosterShop", ShopID, nil, "s_WP_WPS_ShopManager:InitShopTypeObject -- Cannot find shop table row for ShopID[%q]", ShopID)
    return
  end
  local ShopTypeItem = {
    ShopID = ShopID,
    ShopType = ShopTableRow.Type,
    GoodsList = {}
  }
  self.RegisteredShops[ShopID] = ShopTypeItem
end

return s_WP_WPS_ShopManager
