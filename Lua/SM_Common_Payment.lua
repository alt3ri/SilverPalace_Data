local SM_Common_Payment = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Payment.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Payment/SMC_Common_Payment"):New()
SM_Common_Payment.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Payment/SL_Common_Payment"):New()

function SM_Common_Payment:OnConstruct(MainModuleConfig)
end

function SM_Common_Payment:OnInitialize(MainModuleConfig)
end

function SM_Common_Payment:OnUnInitialize()
end

function SM_Common_Payment:QueryPayProductInfo()
  self.SubSystems.PaymentSystem:QueryPayProductInfo()
end

function SM_Common_Payment:Pay(goodsID)
  return self.SubSystems.PaymentSystem:Pay(goodsID)
end

function SM_Common_Payment:GetGoodsInfo(goodsID)
  return self.SubSystems.PaymentSystem:GetGoodsInfo(goodsID)
end

function SM_Common_Payment:GetGoodsID(chargeType, subID)
  return self.SubSystems.PaymentSystem:GetGoodsID(chargeType, subID)
end

function SM_Common_Payment:GetCurrencySymbol()
  return self.SubSystems.PaymentSystem:GetCurrencySymbol()
end

function SM_Common_Payment:RegisterPayDone(luaobject, callback, ...)
  return self.SubSystems.PaymentSystem:RegisterPayDone(luaobject, callback, ...)
end

function SM_Common_Payment:UnRegisterPayDone(bindID)
  self.SubSystems.PaymentSystem:UnRegisterPayDone(bindID)
end

function SM_Common_Payment:RegisterPayShipped(luaobject, callback, ...)
  return self.SubSystems.PaymentSystem:RegisterPayShipped(luaobject, callback, ...)
end

function SM_Common_Payment:UnRegisterPayShipped(bindID)
  self.SubSystems.PaymentSystem:UnRegisterPayShipped(bindID)
end

function SM_Common_Payment:RegisterQuertProductDelegate(luaobject, callback, ...)
  return self.SubSystems.PaymentSystem:RegisterQuertProductDelegate(luaobject, callback, ...)
end

function SM_Common_Payment:UnRegisterQuertProductDelegate(bindID)
  self.SubSystems.PaymentSystem:UnRegisterQuertProductDelegate(bindID)
end

function SM_Common_Payment:GetFakePriceByID(FakePriceID)
  return self.SubSystems.PaymentSystem:GetFakePriceByID(FakePriceID)
end

function SM_Common_Payment:GetPS5GoodsInfo(goodsID)
  return self.SubSystems.PaymentSystem:GetPS5GoodsInfo(goodsID)
end

function SM_Common_Payment:GetGoodsPrice(goodsID)
  return self.SubSystems.PaymentSystem:GetGoodsPrice(goodsID)
end

function SM_Common_Payment:GetFormattedPrice(Goods_id, Goods_id2)
  return self.SubSystems.PaymentSystem:GetFormattedPrice(Goods_id, Goods_id2)
end

return SM_Common_Payment
