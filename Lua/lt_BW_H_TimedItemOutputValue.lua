local lt_BW_H_TimedItemOutputValue = {}

function lt_BW_H_TimedItemOutputValue:Parse(effectRow)
  if not effectRow then
    return nil
  end
  local arr = effectRow.EffectValue1
  if type(arr) ~= "table" then
    _SP.Logger.LogError("lt_BW_H_TimedItemOutputValue:Parse EffectValue1 not array, ID=%s", tostring(effectRow.ID))
    return nil
  end
  if 5 ~= #arr then
    _SP.Logger.LogError("lt_BW_H_TimedItemOutputValue:Parse expect 5 elements, got %d, ID=%s", #arr, tostring(effectRow.ID))
    return nil
  end
  local produce_item_id = tonumber(arr[1])
  local produce_amount = tonumber(arr[2])
  local consume_money_id = tonumber(arr[3])
  local consume_amount = tonumber(arr[4])
  local interval_seconds = tonumber(arr[5])
  if not (produce_item_id and produce_amount and consume_money_id and consume_amount) or not interval_seconds then
    _SP.Logger.LogError("lt_BW_H_TimedItemOutputValue:Parse non-numeric element, arr=[%s,%s,%s,%s,%s], ID=%s", tostring(arr[1]), tostring(arr[2]), tostring(arr[3]), tostring(arr[4]), tostring(arr[5]), tostring(effectRow.ID))
    return nil
  end
  if interval_seconds <= 0 then
    _SP.Logger.LogError("lt_BW_H_TimedItemOutputValue:Parse interval_seconds <= 0, val=%s, ID=%s", tostring(arr[5]), tostring(effectRow.ID))
    return nil
  end
  return {
    produce_item_id = produce_item_id,
    produce_amount = produce_amount,
    consume_money_id = consume_money_id,
    consume_amount = consume_amount,
    interval_seconds = interval_seconds
  }
end

return lt_BW_H_TimedItemOutputValue
