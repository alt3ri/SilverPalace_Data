local s_BW_H_HouseShop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_H_HouseShop:OnConstruct()
  self._shopData = {}
  self._vipLevel = 0
  self._vipExp = 0
  self._refreshCost = 0
  self.Handle_ShopInfo = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_SHOP_INFO_RSP.cmd, self, self.OnRecv_ShopInfo)
  self.Handle_ShopBuy = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BUY_HOUSE_SHOP_GOODS_RSP.cmd, self, self.OnRecv_ShopBuy)
  self.Handle_ShopRefresh = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_REFRESH_HOUSE_SHOP_GOODS_RSP.cmd, self, self.OnRecv_ShopRefresh)
  self.Handle_ShopCrossDay = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_UPDATE_HOUSE_SHOP_INFO_NTF.cmd, self, self.OnRecv_ShopCrossDay)
  self.GoodsInfoChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.VipInfoChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_BW_H_HouseShop:OnInitialize()
end

function s_BW_H_HouseShop:OnUnInitialize()
  if self.Handle_ShopBuy then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_ShopBuy)
    self.Handle_ShopBuy = nil
  end
  if self.Handle_ShopInfo then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_ShopInfo)
    self.Handle_ShopInfo = nil
  end
  if self.Handle_ShopRefresh then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_ShopRefresh)
    self.Handle_ShopRefresh = nil
  end
  if self.Handle_ShopCrossDay then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_ShopCrossDay)
    self.Handle_ShopCrossDay = nil
  end
  if self.GoodsInfoChangeDelegate then
    self.GoodsInfoChangeDelegate:RemoveAll()
    self.GoodsInfoChangeDelegate = nil
  end
  if self.VipInfoChangeDelegate then
    self.VipInfoChangeDelegate:RemoveAll()
    self.VipInfoChangeDelegate = nil
  end
end

function s_BW_H_HouseShop:ProcessNetMsg(msg)
  local ShopInfo = msg.house_shop_info
  local MemberShip = ShopInfo.member_ship
  local NewGoodsList = {}
  for _, GoodsInfo in ipairs(ShopInfo.goods_list) do
    local EachGoodsInfo = {
      ItemID = GoodsInfo.item_id,
      Price = GoodsInfo.price,
      ItemCount = GoodsInfo.item_count,
      RemainCnt = GoodsInfo.is_bought and 0 or 1,
      TotalCnt = 1
    }
    table.insert(NewGoodsList, EachGoodsInfo)
  end
  self._shopData = NewGoodsList
  self._vipLevel = MemberShip.level
  self._vipExp = MemberShip.exp
  self._refreshCost = MemberShip.refresh_cost
end

function s_BW_H_HouseShop:Req_ShopInfo()
  local ReqBody = {}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HOUSE_SHOP_INFO_REQ, ReqBody, false)
end

function s_BW_H_HouseShop:OnRecv_ShopInfo(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_BW_H_HouseShop:OnRecv_ShopInfo", msg.result)
    return
  end
  self:ProcessNetMsg(msg)
  self.GoodsInfoChangeDelegate:Broadcast()
end

function s_BW_H_HouseShop:Req_ShopBuy(ItemID, Num)
  local ReqBody = {item_id = ItemID, num = Num}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BUY_HOUSE_SHOP_GOODS_REQ, ReqBody, false)
end

function s_BW_H_HouseShop:OnRecv_ShopBuy(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_BW_H_HouseShop:OnRecv_ShopBuy", msg.result)
    return
  end
  self:ProcessNetMsg(msg)
  self.GoodsInfoChangeDelegate:Broadcast()
  self.VipInfoChangeDelegate:Broadcast()
end

function s_BW_H_HouseShop:Req_ShopRefresh()
  local ReqBody = {}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REFRESH_HOUSE_SHOP_GOODS_REQ, ReqBody, false)
end

function s_BW_H_HouseShop:OnRecv_ShopRefresh(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_BW_H_HouseShop:OnRecv_ShopRefresh", msg.result)
    return
  end
  self:ProcessNetMsg(msg)
  self.GoodsInfoChangeDelegate:Broadcast()
  self.VipInfoChangeDelegate:Broadcast()
end

function s_BW_H_HouseShop:OnRecv_ShopCrossDay(msg)
  local NewMemberShip = msg.member_ship
  self._vipLevel = NewMemberShip.level
  self._vipExp = NewMemberShip.exp
  self._refreshCost = NewMemberShip.refresh_cost
  self.VipInfoChangeDelegate:Broadcast()
end

function s_BW_H_HouseShop:GetShopDataConst()
  return _SP.SPUtil.MakeDeepConst(self._shopData)
end

function s_BW_H_HouseShop:GetVipLevel()
  return self._vipLevel
end

function s_BW_H_HouseShop:GetVipExp()
  return self._vipExp
end

function s_BW_H_HouseShop:GetRefreshCost()
  return self._refreshCost
end

function s_BW_H_HouseShop:GetGoodsInfoByItemID(ItemID)
  for _, GoodsInfo in ipairs(self._shopData) do
    if GoodsInfo.ItemID == ItemID then
      return GoodsInfo
    end
  end
  return nil
end

return s_BW_H_HouseShop
