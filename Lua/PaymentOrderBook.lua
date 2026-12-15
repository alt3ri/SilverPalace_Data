local PaymentOrderBook = {}
PaymentOrderBook.__index = PaymentOrderBook

function PaymentOrderBook.New()
  local book = setmetatable({}, PaymentOrderBook)
  book:Clear()
  return book
end

function PaymentOrderBook:Clear()
  self.PendingOrder = nil
  self.CurrentOrder = nil
  self.WaitingOrders = {}
  self.CompletedOrders = {}
end

function PaymentOrderBook:IsBusy()
  return self.CurrentOrder ~= nil or nil ~= self.PendingOrder
end

function PaymentOrderBook:BeginRequest(Goods_id, GoodsName, RequestTime, RequestId)
  if self:IsBusy() then
    return false
  end
  self.PendingOrder = {
    goods_id = Goods_id,
    name = GoodsName or "",
    RequestTime = RequestTime,
    request_id = RequestId
  }
  return true
end

function PaymentOrderBook:TakeRequest()
  local pending = self.PendingOrder
  self.PendingOrder = nil
  return pending
end

function PaymentOrderBook:GetPendingRequest()
  return self.PendingOrder
end

function PaymentOrderBook:OpenOrder(Order)
  if nil == Order or nil == Order.developer_payload or Order.developer_payload == "" then
    return false
  end
  self.CurrentOrder = Order
  self.WaitingOrders[Order.developer_payload] = Order
  return true
end

function PaymentOrderBook:GetCurrentOrder()
  return self.CurrentOrder
end

function PaymentOrderBook:CloseCurrentOrder()
  self.CurrentOrder = nil
end

function PaymentOrderBook:FindWaiting(DeveloperPayload)
  return self.WaitingOrders[DeveloperPayload]
end

function PaymentOrderBook:DropWaiting(DeveloperPayload)
  self.WaitingOrders[DeveloperPayload] = nil
end

function PaymentOrderBook:MarkShipped(DeveloperPayload)
  local order = self.WaitingOrders[DeveloperPayload]
  if nil == order then
    return nil
  end
  self.WaitingOrders[DeveloperPayload] = nil
  self.CompletedOrders[DeveloperPayload] = order
  return order
end

function PaymentOrderBook:FindCompleted(DeveloperPayload)
  return self.CompletedOrders[DeveloperPayload]
end

function PaymentOrderBook:HasWaiting()
  return next(self.WaitingOrders) ~= nil
end

function PaymentOrderBook:EachWaiting()
  return pairs(self.WaitingOrders)
end

return PaymentOrderBook
