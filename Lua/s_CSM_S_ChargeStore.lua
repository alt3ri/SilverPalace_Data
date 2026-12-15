local s_CSM_S_ChargeStore = _SP.MakeClass("Module/CommonSubModule/SubModule_StoreV2/ModuleSystem/s_CSM_S_StoreBaseCore")
local ChargeGoodsDataClass = require("Module/CommonSubModule/SubModule_StoreV2/ModuleSystem/Utils/ChargeGoodsDataClass")

local function _SortChargeByIdAsc(a, b)
  return a.GoodsId < b.GoodsId
end

function s_CSM_S_ChargeStore:_OnPostConstruct()
  self._GoodsList = {}
  self._GoodsCount = 0
  _SP.Logger.LogFormat("%s:_OnPostConstruct storage inited", self._LogTag)
end

function s_CSM_S_ChargeStore:_RebuildGoods(rawList)
  self:_ClearGoods()
  if nil == rawList then
    _SP.Logger.LogWarn("%s:_RebuildGoods rawList is nil, cleared to empty", self._LogTag)
    return
  end
  for k, v in pairs(rawList) do
    local goodsInfo = self:_ParseProtoData(v)
    if nil ~= goodsInfo then
      self._GoodsList[goodsInfo.GoodsId] = goodsInfo
      self._GoodsCount = self._GoodsCount + 1
    end
  end
  _SP.Logger.LogFormat("%s:_RebuildGoods done count[%s]", self._LogTag, tostring(self._GoodsCount))
  _SP.Logger.LogTable(self._LogTag .. ":_RebuildGoods GoodsList", self._GoodsList)
end

function s_CSM_S_ChargeStore:_ClearGoods()
  self._GoodsList = {}
  self._GoodsCount = 0
  _SP.Logger.LogFormat("%s:_ClearGoods done", self._LogTag)
end

function s_CSM_S_ChargeStore:_GetGoodsForBuy(goodsID)
  local goodsInfo = self._GoodsList[goodsID]
  if nil == goodsInfo then
    _SP.Logger.LogError("%s:_GetGoodsForBuy goods not found id[%s]", self._LogTag, tostring(goodsID))
  end
  return goodsInfo
end

function s_CSM_S_ChargeStore:GetGoodsList()
  _SP.Logger.LogFormat("%s:GetGoodsList count[%s]", self._LogTag, tostring(self._GoodsCount))
  return _SP.SPUtil.MakeDeepConst(self._GoodsList)
end

function s_CSM_S_ChargeStore:GetGoodsByID(goodsID)
  local one = self._GoodsList[goodsID]
  if nil == one then
    _SP.Logger.LogWarn("%s:GetGoodsByID not found id[%s]", self._LogTag, tostring(goodsID))
    return nil
  end
  _SP.Logger.LogFormat("%s:GetGoodsByID hit id[%s]", self._LogTag, tostring(goodsID))
  return _SP.SPUtil.MakeDeepConst(one)
end

function s_CSM_S_ChargeStore:_GetLogTag()
  return "s_CSM_S_ChargeStore"
end

function s_CSM_S_ChargeStore:_GetChargeType()
  return _SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney
end

function s_CSM_S_ChargeStore:_ParseProtoData(raw)
  local goodsInfo = ChargeGoodsDataClass.New(raw)
  goodsInfo.ChargeType = self.ChargeType
  local Payment = self:_GetPayment()
  if Payment then
    local payGoodsInfo = Payment:GetGoodsInfo(raw.charge_id)
    if nil ~= payGoodsInfo then
      goodsInfo.CurrencyRealPrice = Payment:GetGoodsPrice(raw.charge_id)
    else
      _SP.Logger.LogWarn("%s:_ParseProtoData fiat goods id[%s] payID[%s] GetGoodsInfo nil", self._LogTag, tostring(raw.id), tostring(raw.charge_id))
      goodsInfo.CurrencyRealPrice = 0
    end
    goodsInfo.CurrencyShowType = Payment:GetCurrencySymbol().ShowSymbol
  end
  return goodsInfo
end

function s_CSM_S_ChargeStore:_GetPayID(goodsID)
  local goodsInfo = self:_GetGoodsForBuy(goodsID)
  if nil == goodsInfo then
    return nil
  end
  return goodsInfo.CurrencyItemID
end

function s_CSM_S_ChargeStore:_IsGoodsValidForBuy(goodsID)
  local goodsInfo = self:_GetGoodsForBuy(goodsID)
  if nil == goodsInfo then
    return false
  end
  local chargeID = goodsInfo.CurrencyItemID
  if nil == chargeID or 0 == chargeID then
    _SP.Logger.LogError("%s:_IsGoodsValidForBuy invalid CurrencyItemID id[%s] chargeID[%s]", self._LogTag, tostring(goodsInfo.GoodsId), tostring(chargeID))
    return false
  end
  if goodsInfo.SystemDisable then
    _SP.Logger.LogWarn("%s:_IsGoodsValidForBuy goods system disabled id[%s]", self._LogTag, tostring(goodsInfo.GoodsId))
    self:ShowErrorMsg(_SP.MsgEnum.EnmTextCode.ENM_TEXT_SYSTEM_DISABLED_BY_ADMIN)
    return false
  end
  return true
end

function s_CSM_S_ChargeStore:_ReqGoodsList()
  if not _SP.NetWork:IsNetMode() then
    _SP.Logger.LogWarn("%s:_ReqGoodsList skip, not net mode", self._LogTag)
    return false
  end
  local MsgBody = {}
  _SP.Logger.LogFormat("%s:_ReqGoodsList send MONEY_CHARGE_GOODS_LIST_REQ", self._LogTag)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MONEY_CHARGE_GOODS_LIST_REQ, MsgBody, true)
  return true
end

function s_CSM_S_ChargeStore:_RegisterNetHandlers()
  self._NetHandlerListRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MONEY_CHARGE_GOODS_LIST_RSP.cmd, self, self.OnRecvChargeGoodsList)
  self._NetHandlerListNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MONEY_CHARGE_GOODS_LIST_NTF.cmd, self, self.OnRecvChargeGoodsListNtf)
  self._NetHandlerConfReload = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MONEY_CHARGE_CONF_RELOAD_NTF.cmd, self, self.OnRecvChargeConfReload)
  _SP.Logger.LogFormat("%s:_RegisterNetHandlers register 3 net handlers done", self._LogTag)
end

function s_CSM_S_ChargeStore:_UnRegisterNetHandlers()
  if self._NetHandlerListRsp then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandlerListRsp)
    self._NetHandlerListRsp = nil
  end
  if self._NetHandlerListNtf then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandlerListNtf)
    self._NetHandlerListNtf = nil
  end
  if self._NetHandlerConfReload then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandlerConfReload)
    self._NetHandlerConfReload = nil
  end
  _SP.Logger.LogFormat("%s:_UnRegisterNetHandlers done", self._LogTag)
end

function s_CSM_S_ChargeStore:OnRecvChargeGoodsList(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("%s:OnRecvChargeGoodsList result = %q", self._LogTag, _SP.NetWork:GetErrorMessage(Msg.result))
    return
  end
  _SP.Logger.LogFormat("%s:OnRecvChargeGoodsList ok goodsCount[%s]", self._LogTag, tostring(Msg.goods_list and #Msg.goods_list or 0))
  self:_RebuildGoods(Msg.goods_list)
  self:_NotifyGoodsRefreshed()
end

function s_CSM_S_ChargeStore:OnRecvChargeGoodsListNtf(Msg)
  if not self.bActive then
    return
  end
  _SP.Logger.LogFormat("%s:OnRecvChargeGoodsListNtf goodsCount[%s]", self._LogTag, tostring(Msg.goods_list and #Msg.goods_list or 0))
  self:_RebuildGoods(Msg.goods_list)
  self:_NotifyGoodsChanged()
end

function s_CSM_S_ChargeStore:OnRecvChargeConfReload()
  local Payment = self:_GetPayment()
  if nil == Payment then
    return
  end
  Payment:QueryPayProductInfo()
  _SP.Logger.LogFormat("%s:OnRecvChargeConfReload active, re-request goods list", self._LogTag)
end

function s_CSM_S_ChargeStore:GetChargeGoodsList()
  return self:GetGoodsList()
end

function s_CSM_S_ChargeStore:GetChargeGoodsByID(goodsID)
  return self:GetGoodsByID(goodsID)
end

function s_CSM_S_ChargeStore:CalcMaxBuyCount(goodsID)
  local goodsInfo = self:_GetGoodsForBuy(goodsID)
  if nil == goodsInfo then
    return 0
  end
  return 1
end

function s_CSM_S_ChargeStore:CheckCanBuy(goodsID, num)
  local _ = num
  local goodsInfo = self:_GetGoodsForBuy(goodsID)
  if nil == goodsInfo then
    return false, 0, 0
  end
  return true, 0, 0
end

function s_CSM_S_ChargeStore:_GetChargeSubStoreID()
  local tableMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NewSubStoreTable)
  if nil == tableMap then
    _SP.Logger.LogWarn("%s:_GetChargeSubStoreID C_NewSubStoreTable is nil", self._LogTag)
    return nil
  end
  local subID
  for id, row in pairs(tableMap) do
    if row.ChargeType == self.ChargeType and (nil == subID or id < subID) then
      subID = id
    end
  end
  if nil == subID then
    _SP.Logger.LogWarn("%s:_GetChargeSubStoreID no row with ChargeType[%s]", self._LogTag, tostring(self.ChargeType))
  end
  return subID
end

function s_CSM_S_ChargeStore:GetGoodsGroupedByTab()
  local subID = self:_GetChargeSubStoreID()
  if nil == subID then
    _SP.Logger.LogWarn("%s:GetGoodsGroupedByTab no charge sub store id, return empty", self._LogTag)
    return _SP.SPUtil.MakeDeepConst({})
  end
  local list = {}
  for _, goods in pairs(self._GoodsList) do
    list[#list + 1] = goods
  end
  table.sort(list, _SortChargeByIdAsc)
  _SP.Logger.LogFormat("%s:GetGoodsGroupedByTab subID[%s] size[%s]", self._LogTag, tostring(subID), tostring(#list))
  return _SP.SPUtil.MakeDeepConst({
    [subID] = list
  })
end

function s_CSM_S_ChargeStore:GetGoodsBySubTab(subStoreID)
  local chargeSubID = self:_GetChargeSubStoreID()
  if nil == chargeSubID or subStoreID ~= chargeSubID then
    _SP.Logger.LogFormat("%s:GetGoodsBySubTab subStoreID[%s] ~= chargeSubID[%s], return empty", self._LogTag, tostring(subStoreID), tostring(chargeSubID))
    return _SP.SPUtil.MakeDeepConst({})
  end
  local list = {}
  for _, goods in pairs(self._GoodsList) do
    list[#list + 1] = goods
  end
  table.sort(list, _SortChargeByIdAsc)
  _SP.Logger.LogFormat("%s:GetGoodsBySubTab subStoreID[%s] size[%s]", self._LogTag, tostring(subStoreID), tostring(#list))
  return _SP.SPUtil.MakeDeepConst(list)
end

function s_CSM_S_ChargeStore:ShowErrorMsg(result)
  _SP.Logger.LogError("s_CSM_S_ChargeStore:ShowErrorMsg result = %q", _SP.NetWork:GetErrorMessage(result))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowErrorCodeToast(result)
  end
end

return s_CSM_S_ChargeStore
