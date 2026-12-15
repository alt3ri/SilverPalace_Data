local json = require("Util/Json/dkjson")
local PaymentTrack = {}
PaymentTrack.Step = {
  QueryStart = "query_product_start",
  QueryCache = "query_product_cache",
  QuerySDKSuccess = "query_product_sdk_success",
  QuerySDKFail = "query_product_sdk_fail",
  QueryServerSuccess = "query_product_server_success",
  QueryServerFail = "query_product_server_fail",
  QueryFinish = "query_product_finish",
  QueryTimeout = "query_product_timeout",
  PayCall = "pay_call",
  PayRejectBusy = "pay_reject_busy",
  PayRejectNoGoods = "pay_reject_no_goods",
  PayRejectNoPrice = "pay_reject_no_price",
  OrderReq = "create_order_req",
  OrderSuccess = "create_order_success",
  OrderFail = "create_order_fail",
  OrderInvalid = "create_order_invalid",
  OrderInterrupted = "create_order_interrupted",
  OrderTimeout = "create_order_timeout",
  CashierCall = "cashier_call",
  PaySuccess = "pay_success",
  PayFail = "pay_fail",
  PayCancel = "pay_cancel",
  PayUnknown = "pay_unknown",
  PayDuplicate = "pay_duplicate",
  PayOrderMissing = "pay_order_missing",
  PayResultMissing = "pay_result_missing",
  ShipSuccess = "ship_success",
  ShipFail = "ship_fail",
  ShipTimeout = "ship_result_timeout",
  OrderResOrphan = "order_res_orphan"
}

function PaymentTrack.Report(Step, Goods_id, OrderId, Details)
  if _SP.TrackSystem == nil or nil == _SP.TrackSystem.EventDataPool or nil == _SP.TrackSystem.Config then
    return
  end
  local eventData = _SP.TrackSystem:GetEventDataFromPool()
  eventData.pay_step = tostring(Step)
  eventData.goods_id = nil ~= Goods_id and tostring(Goods_id) or ""
  eventData.order_id = nil ~= OrderId and tostring(OrderId) or ""
  local details = ""
  if nil ~= Details and nil ~= next(Details) then
    local ok, encoded = pcall(json.encode, Details)
    if ok then
      details = encoded
    else
      _SP.Logger.LogError("[payment] PaymentTrack.Report encode goods_details failed, pay_step=%s", tostring(Step))
    end
  end
  eventData.goods_details = details
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Payment, config.CategoryType.Payment, config.SubCategoryType.Payment, eventData)
end

return PaymentTrack
