local s_CSM_B_Network = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_B_Network:OnConstruct()
end

function s_CSM_B_Network:Req_BalatroStart(level_id)
  local reqBody = {level_id = level_id}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_START_REQ, reqBody, false)
end

function s_CSM_B_Network:Req_BalatroBlindStart(client_snapshot)
  local reqBody = {client_snapshot = client_snapshot}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_BLIND_START_REQ, reqBody, false)
end

function s_CSM_B_Network:Req_BalatroBlindEnd(is_win, gold_delta, client_snapshot, score, inventory)
  local reqBody = {
    is_win = is_win,
    gold_delta = gold_delta,
    client_snapshot = client_snapshot,
    score = score or 0,
    inventory = inventory or {}
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_BLIND_END_REQ, reqBody, false)
end

function s_CSM_B_Network:Req_BalatroShopBuy(item_index)
  local reqBody = {item_index = item_index}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_SHOP_BUY_REQ, reqBody, false)
end

function s_CSM_B_Network:Req_BalatroShopRefresh()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_SHOP_REFRESH_REQ, {}, false)
end

function s_CSM_B_Network:Req_BalatroUseItem(item_type, item_id)
  local reqBody = {item_type = item_type, item_id = item_id}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_USE_ITEM_REQ, reqBody, false)
end

function s_CSM_B_Network:Req_BalatroSellItem(item_type, item_id)
  local reqBody = {item_type = item_type, item_id = item_id}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_SELL_ITEM_REQ, reqBody, false)
end

function s_CSM_B_Network:Req_BalatroQuit()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_QUIT_REQ, {}, false)
end

function s_CSM_B_Network:Req_BalatroEnd(claim_count, played_hands, edition_cards, fail_reason)
  local reqBody = {
    repeated_claim_count = claim_count,
    played_hands = played_hands or {},
    edition_cards = edition_cards or {},
    fail_reason = fail_reason or 0
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_END_REQ, reqBody, true)
end

function s_CSM_B_Network:Req_BalatroSyncSnapshot(snapshotBytes)
  local reqBody = {client_snapshot = snapshotBytes}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_SYNC_SNAPSHOT_REQ, reqBody, false)
end

function s_CSM_B_Network:Req_BalatroQuery()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_QUERY_REQ, {}, false)
end

function s_CSM_B_Network:Req_BalatroHellContinue()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_HELL_CONTINUE_REQ, {}, false)
end

function s_CSM_B_Network:Req_BalatroShopSyncInventory(inventory)
  local reqBody = {
    inventory = inventory or {}
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_SHOP_SYNC_INVENTORY_REQ, reqBody, false)
end

return s_CSM_B_Network
