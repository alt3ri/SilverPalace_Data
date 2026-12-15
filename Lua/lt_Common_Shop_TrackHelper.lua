local lt_Common_Shop_TrackHelper = {}

function lt_Common_Shop_TrackHelper:OnConstruct()
end

function lt_Common_Shop_TrackHelper:BuildBaseEventData(ShopTypeStr, ShopID, ActionID)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = ActionID or _SP.TrackSystem:GetActionID("Shop") or -1
  if ShopID then
    event_data.shop_id = tonumber(ShopID)
  end
  if "Buff" == ShopTypeStr or "1" == ShopTypeStr then
    event_data.shop_type = "1"
  elseif "Item" == ShopTypeStr or "2" == ShopTypeStr then
    event_data.shop_type = "2"
  end
  return event_data
end

function lt_Common_Shop_TrackHelper:ExtractGoodsInfo(GoodsList)
  if not GoodsList then
    return "", 0
  end
  local ids, total = {}, 0
  for _, v in pairs(GoodsList) do
    local id = v.id or v.ID
    local num = tonumber(v.num or v.Num or 0)
    if id then
      table.insert(ids, tostring(id))
    end
    total = total + num
  end
  return table.concat(ids, "_"), total
end

function lt_Common_Shop_TrackHelper:Send(SubCategory, event_data, DebugTag, log_ctx)
  local config = _SP.TrackSystem.Config
  event_data = event_data or {}
  log_ctx = log_ctx or {}
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Shop, SubCategory, event_data)
end

function lt_Common_Shop_TrackHelper:TrackShopSeqStart(SequenceID, GoodsId, ActionID)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = ActionID or _SP.TrackSystem:GetActionID("Shop") or -1
  event_data.shopui_id = tostring(SequenceID or "")
  if nil ~= GoodsId then
    event_data.goods_id = tostring(GoodsId)
  end
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Shop, config.SubCategoryType.Shop_Seq_Start, event_data)
end

function lt_Common_Shop_TrackHelper:TrackShopSeqEnd(SequenceID, GoodsId, EndType, DurationSec, ActionID)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = ActionID or _SP.TrackSystem:GetActionID("Shop") or -1
  event_data.shopui_id = tostring(SequenceID or "")
  if nil ~= GoodsId then
    event_data.goods_id = tostring(GoodsId)
  end
  event_data.end_type = tostring(EndType or "")
  if nil ~= DurationSec then
    event_data.duration = string.format("%.1f", DurationSec)
  end
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Shop, config.SubCategoryType.Shop_Seq_End, event_data)
end

return lt_Common_Shop_TrackHelper
