local s_CSM_S_StoreBaseCore = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_S_StoreBaseCore:_GetLogTag()
  return "s_CSM_S_StoreBaseCore"
end

function s_CSM_S_StoreBaseCore:_GetChargeType()
  _SP.Logger.LogError("s_CSM_S_StoreBaseCore:_GetChargeType NOT overridden by subclass")
  return nil
end

function s_CSM_S_StoreBaseCore:_GetPayID(goodsID)
  _SP.Logger.LogError("%s:_GetPayID NOT overridden by subclass", self._LogTag)
  return nil
end

function s_CSM_S_StoreBaseCore:_OnPostConstruct()
  _SP.Logger.LogError("%s:_OnPostConstruct NOT overridden by subclass", self._LogTag)
end

function s_CSM_S_StoreBaseCore:_ClearGoods()
  _SP.Logger.LogError("%s:_ClearGoods NOT overridden by subclass", self._LogTag)
end

function s_CSM_S_StoreBaseCore:_IsGoodsValidForBuy(goodsID)
  return true
end

function s_CSM_S_StoreBaseCore:_ReqGoodsList()
  _SP.Logger.LogWarn("%s:_ReqGoodsList not overridden, request skipped", self._LogTag)
  return false
end

function s_CSM_S_StoreBaseCore:_RegisterNetHandlers()
end

function s_CSM_S_StoreBaseCore:_UnRegisterNetHandlers()
end

function s_CSM_S_StoreBaseCore:_OnPostInitialize()
end

function s_CSM_S_StoreBaseCore:OnConstruct()
  self._LogTag = self:_GetLogTag()
  self.ChargeType = self:_GetChargeType()
  self:_OnPostConstruct()
  self.bActive = false
  self._PayDoneBindID = nil
  self._PayShippedBindID = nil
  self._PayGoodsIDByPayID = {}
  _SP.Logger.LogFormat("%s:OnConstruct done chargeType[%s]", self._LogTag, tostring(self.ChargeType))
end

function s_CSM_S_StoreBaseCore:OnInitialize()
  _SP.Logger.LogFormat("%s:OnInitialize ChargeType[%s]", self._LogTag, tostring(self.ChargeType))
  self:_RegisterNetHandlers()
  self:_OnPostInitialize()
end

function s_CSM_S_StoreBaseCore:OnUnInitialize()
  _SP.Logger.LogFormat("%s:OnUnInitialize begin", self._LogTag)
  self:_UnsubscribePayment()
  self:_UnRegisterNetHandlers()
  self:_ClearGoods()
  self._PayGoodsIDByPayID = {}
  self.bActive = false
  _SP.Logger.LogFormat("%s:OnUnInitialize done", self._LogTag)
end

function s_CSM_S_StoreBaseCore:_GetManager()
  local Manager = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("StoreDataManager")
  if not Manager then
    _SP.Logger.LogWarn("%s:_GetManager StoreDataManager is nil", self._LogTag)
  end
  return Manager
end

function s_CSM_S_StoreBaseCore:_GetPayment()
  local Payment = self:GetOtherSubModule("Payment")
  if not Payment then
    _SP.Logger.LogWarn("%s:_GetPayment Payment module is nil", self._LogTag)
  end
  return Payment
end

function s_CSM_S_StoreBaseCore:OnStoreActivate(chargeType)
  if chargeType ~= self.ChargeType then
    _SP.Logger.LogFormat("%s:OnStoreActivate ignore, chargeType[%s] ~= self.ChargeType[%s]", self._LogTag, tostring(chargeType), tostring(self.ChargeType))
    return
  end
  _SP.Logger.LogFormat("%s:OnStoreActivate hit chargeType[%s]", self._LogTag, tostring(chargeType))
  self.bActive = true
  self:_SubscribePayment()
  self:_ReqGoodsList()
end

function s_CSM_S_StoreBaseCore:OnStoreDeactivate(chargeType)
  if chargeType ~= self.ChargeType then
    _SP.Logger.LogFormat("%s:OnStoreDeactivate ignore, chargeType[%s] ~= self.ChargeType[%s]", self._LogTag, tostring(chargeType), tostring(self.ChargeType))
    return
  end
  _SP.Logger.LogFormat("%s:OnStoreDeactivate hit chargeType[%s]", self._LogTag, tostring(chargeType))
  self.bActive = false
  self:_UnsubscribePayment()
  self:_ClearGoods()
end

function s_CSM_S_StoreBaseCore:OnStoreReconnect(currentStoreType)
  if not self.bActive or currentStoreType ~= self.ChargeType then
    return
  end
  _SP.Logger.LogFormat("%s:OnStoreReconnect re-request goods chargeType[%s]", self._LogTag, tostring(self.ChargeType))
  self:_ReqGoodsList()
end

function s_CSM_S_StoreBaseCore:_NotifyGoodsRefreshed()
  local Manager = self:_GetManager()
  if not Manager then
    return
  end
  _SP.Logger.LogFormat("%s:_NotifyGoodsRefreshed broadcast DataUpdate chargeType[%s]", self._LogTag, tostring(self.ChargeType))
  Manager:BroadcastStoreDataUpdate(self.ChargeType)
end

function s_CSM_S_StoreBaseCore:_NotifyGoodsChanged()
  local Manager = self:_GetManager()
  if not Manager then
    return
  end
  _SP.Logger.LogFormat("%s:_NotifyGoodsRefreshed broadcast DataChange chargeType[%s]", self._LogTag, tostring(self.ChargeType))
  Manager:BroadcastStoreDataChange(self.ChargeType)
end

function s_CSM_S_StoreBaseCore:BuyChargeGoods(goodsID)
  _SP.Logger.LogFormat("%s:BuyChargeGoods enter goodsID[%s]", self._LogTag, tostring(goodsID))
  if not self:_IsGoodsValidForBuy(goodsID) then
    _SP.Logger.LogError("%s:BuyChargeGoods invalid goods id[%s], abort", self._LogTag, tostring(goodsID))
    return false
  end
  local Payment = self:_GetPayment()
  if not Payment then
    _SP.Logger.LogError("%s:BuyChargeGoods Payment module is nil", self._LogTag)
    return false
  end
  local payID = self:_GetPayID(goodsID)
  _SP.Logger.LogFormat("%s:BuyChargeGoods goodsID[%s] payID[%s]", self._LogTag, tostring(goodsID), tostring(payID))
  local payKey = tonumber(payID)
  if payKey then
    self._PayGoodsIDByPayID[payKey] = goodsID
  end
  Payment:Pay(payID)
  return true
end

function s_CSM_S_StoreBaseCore:_SubscribePayment()
  local Payment = self:_GetPayment()
  if not Payment then
    return
  end
  if not self._PayDoneBindID then
    self._PayDoneBindID = Payment:RegisterPayDone(self, self.OnPayDone)
  end
  if not self._PayShippedBindID then
    self._PayShippedBindID = Payment:RegisterPayShipped(self, self.OnPayShipped)
  end
  _SP.Logger.LogFormat("%s:_SubscribePayment payDoneBindID[%s] payShippedBindID[%s]", self._LogTag, tostring(self._PayDoneBindID), tostring(self._PayShippedBindID))
end

function s_CSM_S_StoreBaseCore:_UnsubscribePayment()
  local Payment = self:_GetPayment()
  if not Payment then
    return
  end
  if self._PayDoneBindID then
    Payment:UnRegisterPayDone(self._PayDoneBindID)
    self._PayDoneBindID = nil
  end
  if self._PayShippedBindID then
    Payment:UnRegisterPayShipped(self._PayShippedBindID)
    self._PayShippedBindID = nil
  end
  _SP.Logger.LogFormat("%s:_UnsubscribePayment done", self._LogTag)
end

function s_CSM_S_StoreBaseCore:OnPayDone(ret)
  if not self.bActive then
    _SP.Logger.LogWarn("%s:OnPayDone skip, store inactive", self._LogTag)
    return
  end
  _SP.Logger.LogTable(self._LogTag .. ":OnPayDone", ret)
  local Manager = self:_GetManager()
  if Manager then
    _SP.Logger.LogFormat("%s:OnPayDone broadcast PayResult chargeType[%s]", self._LogTag, tostring(self.ChargeType))
    Manager:BroadcastStorePayResult(self.ChargeType, ret)
  end
end

function s_CSM_S_StoreBaseCore:OnPayShipped(result, payID)
  if not self.bActive then
    _SP.Logger.LogWarn("%s:OnPayShipped skip, store inactive result[%s] payID[%s]", self._LogTag, tostring(result), tostring(payID))
    return
  end
  local payKey = tonumber(payID)
  local goodsID = payKey and self._PayGoodsIDByPayID[payKey] or nil
  if payKey and -1 ~= result then
    self._PayGoodsIDByPayID[payKey] = nil
  end
  _SP.Logger.LogFormat("%s:OnPayShipped result[%s] payID[%s] goodsID[%s]", self._LogTag, tostring(result), tostring(payID), tostring(goodsID))
  self:_NotifyShipped(result, goodsID, 1)
end

function s_CSM_S_StoreBaseCore:_NotifyShipped(result, goodsID, num)
  local Manager = self:_GetManager()
  if Manager then
    _SP.Logger.LogFormat("%s:_NotifyShipped broadcast chargeType[%s] goodsID[%s] result[%s]", self._LogTag, tostring(self.ChargeType), tostring(goodsID), tostring(result))
    local ret = {
      ret = result,
      chargeType = self.ChargeType,
      goodsID = goodsID,
      num = num
    }
    Manager:BroadcastStoreShipped(ret)
  end
end

return s_CSM_S_StoreBaseCore
