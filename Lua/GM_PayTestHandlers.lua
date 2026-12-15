return function(GMSystem)
  function GMSystem:PayTest_EnsureListeners()
    if self.PayTest_Inited then
      return true
    end
    if _SP.PaymentSystem == nil then
      _SP.Logger.LogError("[payment] GMSystem:PayTest _SP.PaymentSystem is nil, payment system not initialized")
      return false
    end
    _SP.PaymentSystem:RegisterQuertProductDelegate(self, self.PayTest_OnQueryProductResult)
    _SP.PaymentSystem:RegisterPayDoneDelegate(self, self.PayTest_OnPayDone)
    _SP.PaymentSystem:RegisterPayShippedDelegate(self, self.PayTest_OnShipped)
    self.PayTest_Inited = true
    _SP.Logger.Log("[payment] GMSystem:PayTest listeners registered (query / pay / ship)")
    return true
  end
  
  function GMSystem:PayTest_OnQueryProductResult(PayTable)
    if nil == PayTable then
      _SP.Logger.LogError("[payment] GMSystem:PayTest query product failed / timeout, result is nil")
      return
    end
    _SP.Logger.Log(string.format([[
[payment] GMSystem:PayTest query product result PayTable =
%s]], _SP.TableToString(PayTable)))
  end
  
  function GMSystem:PayTest_OnPayDone(State, ErrorCode, Message, RemainPaymentAmount, PaymentSingleLimit, PaymentDailyAmount, PaymentMonthAmount)
    local stateDesc = 1 == State and "success" or 0 == State and "fail" or 2 == State and "cancel" or "other(" .. tostring(State) .. ")"
    _SP.Logger.Log(string.format("[payment] GMSystem:PayTest pay result State=%s(%s) ErrorCode=%s Message=%s | remain=%s singleLimit=%s dailyLimit=%s monthlyLimit=%s", tostring(State), stateDesc, tostring(ErrorCode), tostring(Message), tostring(RemainPaymentAmount), tostring(PaymentSingleLimit), tostring(PaymentDailyAmount), tostring(PaymentMonthAmount)))
  end
  
  function GMSystem:PayTest_OnShipped(Result, Goods_id)
    local desc = 0 == Result and "ship success" or -1 == Result and "ship timeout (local fallback)" or "ship fail / error"
    _SP.Logger.Log(string.format("[payment] GMSystem:PayTest ship result Result=%s(%s) Goods_id=%s", tostring(Result), desc, tostring(Goods_id)))
  end
  
  function GMSystem:PayTest_QueryProduct()
    if not self:PayTest_EnsureListeners() then
      return
    end
    _SP.Logger.Log("[payment] GMSystem:PayTest call QueryPayProductInfo() (server goods list + SDK product query)")
    _SP.PaymentSystem:QueryPayProductInfo()
  end
  
  function GMSystem:PayTest_Buy(Param1)
    if not self:PayTest_EnsureListeners() then
      return
    end
    local goodsId = tonumber(Param1 and Param1[1])
    if nil == goodsId then
      _SP.Logger.LogError("[payment] GMSystem:PayTest buy failed: fill a goods id in the input box (e.g. 100001)")
      return
    end
    _SP.Logger.Log(string.format("[payment] GMSystem:PayTest call PayCall(goods_id=%d) (create order -> cashier -> pay result -> ship)", goodsId))
    local ret = _SP.PaymentSystem:PayCall(goodsId)
    if -1 == ret then
      _SP.Logger.Log(string.format("[payment] GMSystem:PayTest PayCall pre-check failed (not sellable / not in sell time / not configured), goods_id=%d", goodsId))
    end
  end
  
  function GMSystem:PayTest_Buy100001()
    self:PayTest_Buy({"100001"})
  end
  
  function GMSystem:PayTest_Buy100002()
    self:PayTest_Buy({"100002"})
  end
  
  function GMSystem:PayTest_Buy100003()
    self:PayTest_Buy({"100003"})
  end
  
  function GMSystem:PayTest_DumpPayTable()
    if _SP.PaymentSystem == nil or nil == _SP.PaymentSystem.PayTable then
      _SP.Logger.LogError("[payment] GMSystem:PayTest PayTable is nil")
      return
    end
    _SP.Logger.Log(string.format([[
[payment] GMSystem:PayTest current PayTable =
%s]], _SP.TableToString(_SP.PaymentSystem.PayTable)))
  end
  
  function GMSystem:PayTest_DumpOrders()
    local ps = _SP.PaymentSystem
    if nil == ps then
      _SP.Logger.LogError("[payment] GMSystem:PayTest _SP.PaymentSystem is nil")
      return
    end
    _SP.Logger.Log(string.format("[payment] GMSystem:PayTest CurOrder = %s", ps.CurOrder and _SP.TableToString(ps.CurOrder) or "nil"))
    _SP.Logger.Log(string.format([[
[payment] GMSystem:PayTest WaitingList (waiting for ship) =
%s]], _SP.TableToString(ps.WaitingList or {})))
    _SP.Logger.Log(string.format([[
[payment] GMSystem:PayTest PaymentCompletedList (done) =
%s]], _SP.TableToString(ps.PaymentCompletedList or {})))
  end
end
