local s_CSM_B_FakeNetwork = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_B_FakeNetwork:OnConstruct()
  self._serverRandom = nil
  self._serverGM = nil
  self._serverShopMgr = nil
  self._serverCF = nil
  self._serverGameState = nil
  self._serverLevelId = 0
  self._serverBaseSeed = 0
  self._serverSnapshot = ""
  self._serverHellModeStart = 0
end

function s_CSM_B_FakeNetwork:_BuildRunInfo()
  return {
    run_status = self:_GetRunStatus(),
    seed = self._serverBaseSeed,
    level_id = self._serverLevelId,
    round_index = self._serverGM.CurrentRound,
    blind_status = self:_GetBlindStatus(),
    gold = self._serverGM.CurrentMoney,
    inventory = self._serverGM:_BuildInventory(),
    client_snapshot = self._serverSnapshot or "",
    shop_items = self:_BuildShopItems(),
    shop_refresh_count = self._serverShopMgr and self._serverShopMgr.RefreshTimes or 0,
    is_first_play = true
  }
end

function s_CSM_B_FakeNetwork:_GetRunStatus()
  local map = {
    Menu = 1,
    Playing = 1,
    Shop = 1,
    RoundEnd = 1,
    GameWin = 2,
    GameLose = 3,
    HellGateway = 4
  }
  return map[self._serverGameState] or 0
end

function s_CSM_B_FakeNetwork:_GetBlindStatus()
  local map = {
    Menu = 0,
    Playing = 1,
    Shop = 2,
    RoundEnd = 2,
    GameWin = 0,
    GameLose = 0,
    HellGateway = 2
  }
  return map[self._serverGameState] or 0
end

function s_CSM_B_FakeNetwork:_BuildShopItems()
  local shopItems = {}
  if not self._serverShopMgr then
    return shopItems
  end
  for i, item in ipairs(self._serverShopMgr.ShopItems) do
    table.insert(shopItems, {
      item_type = item.Type,
      item_id = item.Data and item.Data.ID or 0,
      is_sold = false,
      edition = item.Data and item.Data.Edition or 0,
      is_eternal = false
    })
  end
  return shopItems
end

function s_CSM_B_FakeNetwork:_InitPVEConfig(level_id)
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, level_id)
  local field_id = 0
  self._serverHellModeStart = 0
  if levelRow then
    field_id = levelRow.FieldID
    self._serverHellModeStart = levelRow.HellStartRoundIndex or 0
    local effectStr = ""
    if levelRow.EffectID then
      local parts = {}
      for _, v in ipairs(levelRow.EffectID) do
        table.insert(parts, tostring(v))
      end
      effectStr = table.concat(parts, ".")
    end
    _SP.Logger.LogFormat("[PVE] FieldID=%d, EffectID=%s, HellModeStart=%d", levelRow.FieldID, effectStr, self._serverHellModeStart)
  else
    _SP.Logger.LogFormat("[PVE] level_id=%d \230\156\170\230\137\190\229\136\176 PVE \233\133\141\231\189\174\239\188\140\228\189\191\231\148\168\233\187\152\232\174\164\229\128\188", level_id)
  end
  return field_id
end

function s_CSM_B_FakeNetwork:Req_BalatroStart(level_id)
  local config = self.ParentSubModule.SubModuleConfig
  local seed = os.time()
  local fieldid = self:_InitPVEConfig(level_id)
  local playerId = math.floor(level_id / 100)
  self._serverRandom = _SP.MakeClass(config.RandomObjectPath).New(seed)
  self._serverGM = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_GameManager").New(self._serverRandom, config, fieldid, playerId, 1, true, nil)
  self._serverShopMgr = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ShopManager").New(self._serverRandom, config)
  self._serverCF = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ConsumableFactory").New(config)
  self._serverLevelId = level_id
  self._serverBaseSeed = seed
  self._serverGameState = "Menu"
  self._serverSnapshot = ""
  self._serverGM:InitializeDeck()
  self._serverGM:RefillHand()
  self._serverGM:RandomJoker()
  self._serverGM:RandomConsumable()
  local msg = {
    result = 0,
    run_info = self:_BuildRunInfo()
  }
  local response = {
    id = _SP.MsgInfo.MsgType.SC_BALATRO_START_RSP.cmd,
    msg = msg
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_START_REQ, {level_id = level_id}, false, true, response)
end

function s_CSM_B_FakeNetwork:Req_BalatroBlindStart(client_snapshot)
  self._serverGM:ShuffleDeck()
  self._serverGM:RefillHand()
  self._serverGameState = "Playing"
  local msg = {result = 0}
  local response = {
    id = _SP.MsgInfo.MsgType.SC_BALATRO_BLIND_START_RSP.cmd,
    msg = msg
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_BLIND_START_REQ, {}, false, true, response)
end

function s_CSM_B_FakeNetwork:Req_BalatroBlindEnd(is_win, gold_delta, client_snapshot, score, inventory)
  self._serverSnapshot = client_snapshot or ""
  if self._serverGM and type(inventory) == "table" and #inventory > 0 then
    local newJokerIDs = {}
    for _, item in ipairs(inventory) do
      if 1 == item.item_type then
        newJokerIDs[#newJokerIDs + 1] = item.item_id
      end
    end
    if #newJokerIDs > 0 then
      self._serverGM:ReorderJokers(newJokerIDs)
    end
  end
  self._serverGM.CurrentMoney = self._serverGM.CurrentMoney + (gold_delta or 0)
  local hellStart = self._serverHellModeStart or 0
  local currentRound = self._serverGM.CurrentRound
  local effectiveIsWin = is_win
  if not is_win and hellStart > 0 and hellStart <= currentRound then
    effectiveIsWin = true
    _SP.Logger.LogFormat("[FakeNet] \229\153\169\230\162\166\230\174\181\229\164\177\232\180\165\239\188\140\230\140\137\232\131\156\229\136\169\229\164\132\231\144\134\239\188\136round=%d, hellStart=%d\239\188\137", currentRound, hellStart)
  end
  local success, shopID = self._serverGM:EndRound(effectiveIsWin and self._serverGM.TargetScore or 0)
  if effectiveIsWin and not success then
    self._serverGameState = "GameWin"
  elseif success then
    if hellStart > 0 and self._serverGM.CurrentRound == hellStart then
      self._serverShopMgr.RefreshTimes = 0
      self._serverGameState = "HellGateway"
      _SP.Logger.LogFormat("[FakeNet] \230\153\174\233\128\154\230\174\181\229\133\168\230\184\133\239\188\140\232\191\155\229\133\165 HellGateway\239\188\136nextRound=%d, hellStart=%d\239\188\137", self._serverGM.CurrentRound, hellStart)
    else
      local actualShopID = shopID and shopID > 0 and shopID or self.ParentSubModule.SubModuleConfig.GameConstants.ShopID or 100
      self._serverShopMgr:RefreshShop(actualShopID, self._serverGM)
      self._serverShopMgr.RefreshTimes = 0
      self._serverGameState = "Shop"
    end
  elseif effectiveIsWin then
    self._serverGameState = "GameWin"
  else
    self._serverGameState = "GameLose"
  end
  local msg = {
    result = 0,
    run_info = self:_BuildRunInfo()
  }
  local response = {
    id = _SP.MsgInfo.MsgType.SC_BALATRO_BLIND_END_RSP.cmd,
    msg = msg
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_BLIND_END_REQ, {
    is_win = is_win,
    gold_delta = gold_delta,
    client_snapshot = client_snapshot,
    score = score or 0,
    inventory = inventory or {}
  }, false, true, response)
end

function s_CSM_B_FakeNetwork:Req_BalatroShopBuy(item_index)
  local _item_index = item_index + 1
  self._serverShopMgr:BuyItem(_item_index, self._serverGM)
  local msg = {
    result = 0,
    run_info = self:_BuildRunInfo()
  }
  local response = {
    id = _SP.MsgInfo.MsgType.SC_BALATRO_SHOP_BUY_RSP.cmd,
    msg = msg
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_SHOP_BUY_REQ, {item_index = item_index}, false, true, response)
end

function s_CSM_B_FakeNetwork:Req_BalatroShopRefresh()
  self._serverShopMgr:RefreshShopManual(self._serverGM)
  local msg = {
    result = 0,
    run_info = self:_BuildRunInfo()
  }
  local response = {
    id = _SP.MsgInfo.MsgType.SC_BALATRO_SHOP_REFRESH_RSP.cmd,
    msg = msg
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_SHOP_REFRESH_REQ, {}, false, true, response)
end

function s_CSM_B_FakeNetwork:Req_BalatroUseItem(item_type, item_id)
  local EShopItemType = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType
  local ETarotType = _SP.DataManager.DataEnumTypeConfig.EBalatroTarotType
  local isShopPhase = self._serverGameState ~= "Playing"
  if item_type == EShopItemType.Tarot and item_id == ETarotType.TheHermit and isShopPhase then
    local HermitMoneyBonusLimit = 20
    local gold = self._serverGM.CurrentMoney
    local bonus = math.min(gold, HermitMoneyBonusLimit)
    self._serverGM.CurrentMoney = gold + bonus
  end
  if item_type == EShopItemType.Planet then
    for i, planet in ipairs(self._serverGM.PendingPlanets) do
      if planet.Data and planet.Data.ID == item_id then
        table.remove(self._serverGM.PendingPlanets, i)
        break
      end
    end
  else
    for i, consumable in ipairs(self._serverGM.ConsumableSlots) do
      local cId = consumable.Data and (consumable.Data.TarotType or consumable.Data.SpectralType or 0) or 0
      if cId == item_id then
        table.remove(self._serverGM.ConsumableSlots, i)
        break
      end
    end
  end
  local msg = {
    result = 0,
    run_info = self:_BuildRunInfo()
  }
  local response = {
    id = _SP.MsgInfo.MsgType.SC_BALATRO_USE_ITEM_RSP.cmd,
    msg = msg
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_USE_ITEM_REQ, {item_type = item_type, item_id = item_id}, false, true, response)
end

function s_CSM_B_FakeNetwork:Req_BalatroSellItem(item_type, item_id)
  local sellSuccess = false
  if 1 == item_type then
    for i, joker in ipairs(self._serverGM.JokerSlots) do
      if joker.JokerID == item_id then
        sellSuccess = self._serverGM:SellJoker(i)
        break
      end
    end
  else
    for i, consumable in ipairs(self._serverGM.ConsumableSlots) do
      local cId = consumable.Data and (consumable.Data.TarotType or consumable.Data.PlanetType or consumable.Data.SpectralType or 0) or 0
      if cId == item_id then
        sellSuccess = self._serverGM:SellConsumable(i)
        break
      end
    end
  end
  local msg = {
    result = 0,
    run_info = self:_BuildRunInfo()
  }
  local response = {
    id = _SP.MsgInfo.MsgType.SC_BALATRO_SELL_ITEM_RSP.cmd,
    msg = msg
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_SELL_ITEM_REQ, {item_type = item_type, item_id = item_id}, false, true, response)
end

function s_CSM_B_FakeNetwork:Req_BalatroQuit()
  local msg = {result = 0}
  local response = {
    id = _SP.MsgInfo.MsgType.SC_BALATRO_QUIT_RSP.cmd,
    msg = msg
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_QUIT_REQ, {}, false, true, response)
end

function s_CSM_B_FakeNetwork:Req_BalatroEnd(claim_count, played_hands, edition_cards, fail_reason)
  local msg = {
    result = 0,
    first_pass_rewards = {},
    repeated_rewards = {
      {item_id = 770002, count = 100},
      {item_id = 21100002, count = 1},
      {item_id = 13000005, count = 50},
      {item_id = 1, count = 2000}
    }
  }
  local response = {
    id = _SP.MsgInfo.MsgType.SC_BALATRO_END_RSP.cmd,
    msg = msg
  }
  local reqBody = {
    repeated_claim_count = claim_count,
    played_hands = played_hands or {},
    edition_cards = edition_cards or {},
    fail_reason = fail_reason or 0
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_END_REQ, reqBody, false, true, response)
end

function s_CSM_B_FakeNetwork:Req_BalatroSyncSnapshot(snapshotBytes)
  self._serverSnapshot = snapshotBytes or ""
  local msg = {result = 0}
  local response = {
    id = _SP.MsgInfo.MsgType.SC_BALATRO_SYNC_SNAPSHOT_RSP.cmd,
    msg = msg
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_SYNC_SNAPSHOT_REQ, {client_snapshot = snapshotBytes}, false, true, response)
end

function s_CSM_B_FakeNetwork:Req_BalatroHellContinue()
  local RunStatus = _SP.DataManager.DataEnumTypeConfig and require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum").EnmBalatroRunStatus
  if self._serverGameState ~= "HellGateway" then
    local errMsg = {
      result = _SP.DataManager.DataEnumTypeConfig and require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum").EnmTextCode.ENM_TEXT_BALATRO_WRONG_RUN_STATUS or 5813
    }
    local errResp = {
      id = _SP.MsgInfo.MsgType.SC_BALATRO_HELL_CONTINUE_RSP.cmd,
      msg = errMsg
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_HELL_CONTINUE_REQ, {}, false, true, errResp)
    return
  end
  local hellStart = self._serverHellModeStart or 0
  self._serverGM.CurrentRound = hellStart
  self._serverShopMgr.RefreshTimes = 0
  local config = self.ParentSubModule.SubModuleConfig
  local shopID = config.GameConstants.ShopID or 100
  self._serverShopMgr:RefreshShop(shopID, self._serverGM)
  self._serverGameState = "Shop"
  _SP.Logger.LogFormat("[FakeNet] HellContinue\239\188\154\232\191\155\229\133\165\229\153\169\230\162\166\230\174\181 round=%d", hellStart)
  local msg = {
    result = 0,
    run_info = self:_BuildRunInfo()
  }
  local response = {
    id = _SP.MsgInfo.MsgType.SC_BALATRO_HELL_CONTINUE_RSP.cmd,
    msg = msg
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_HELL_CONTINUE_REQ, {}, false, true, response)
end

function s_CSM_B_FakeNetwork:Req_BalatroQuery()
  self._FakeQueryScenario = (self._FakeQueryScenario or 0) % 2 + 1
  local unlockedCount = 1 == self._FakeQueryScenario and 4 or 6
  local unlockedPlayerIDs = {}
  for playerID = 1, unlockedCount do
    unlockedPlayerIDs[#unlockedPlayerIDs + 1] = playerID
  end
  local passLevels = {}
  local levelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable)
  local passCount = 1 == self._FakeQueryScenario and 1 or 2
  for playerID = 1, math.min(unlockedCount, 2) do
    local playerLevels = {}
    for _, levelConfig in pairs(levelTable or {}) do
      if tonumber(levelConfig.CharacterID) == playerID then
        playerLevels[#playerLevels + 1] = levelConfig
      end
    end
    table.sort(playerLevels, function(left, right)
      return (left.ID or 0) < (right.ID or 0)
    end)
    for index = 1, math.min(passCount, #playerLevels) do
      passLevels[#passLevels + 1] = playerLevels[index].ID
    end
  end
  local msg = {
    result = 0,
    has_run = self._serverGM ~= nil,
    run_info = self._serverGM and self:_BuildRunInfo() or nil,
    pass_levels = passLevels,
    unlocked_character_ids = unlockedPlayerIDs
  }
  local response = {
    id = _SP.MsgInfo.MsgType.SC_BALATRO_QUERY_RSP.cmd,
    msg = msg
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_QUERY_REQ, {}, false, true, response)
end

function s_CSM_B_FakeNetwork:Req_BalatroShopSyncInventory(inventory)
  if self._serverGM and type(inventory) == "table" and #inventory > 0 then
    local newJokerIDs = {}
    for _, item in ipairs(inventory) do
      if 1 == item.item_type then
        newJokerIDs[#newJokerIDs + 1] = item.item_id
      end
    end
    if #newJokerIDs > 0 then
      self._serverGM:ReorderJokers(newJokerIDs)
    end
  end
  local msg = {
    result = 0,
    run_info = self:_BuildRunInfo()
  }
  local response = {
    id = _SP.MsgInfo.MsgType.SC_BALATRO_SHOP_SYNC_INVENTORY_RSP.cmd,
    msg = msg
  }
  local reqBody = {
    inventory = inventory or {}
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_SHOP_SYNC_INVENTORY_REQ, reqBody, false, true, response)
end

return s_CSM_B_FakeNetwork
