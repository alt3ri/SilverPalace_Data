local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local RunStatusMap = ProtoCommMacroEnum.EnmBalatroRunStatus
local BlindStatusMap = ProtoCommMacroEnum.EnmBalatroBlindStatus
local lc_B_GameController = {}

function lc_B_GameController:OnConstruct(LCGRandom, SubModuleConfig, playerID, LevelID, round_index, bEnableDebug)
  self.Config = SubModuleConfig
  self.SubModuleConfig = SubModuleConfig
  self.LCGRandom = LCGRandom
  local field_id, effect_ids = self:_InitPVEConfig(LevelID)
  self.GameManager = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_GameManager").New(self.LCGRandom, SubModuleConfig, field_id, playerID, round_index, bEnableDebug, effect_ids)
  self.ConsumableFactory = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ConsumableFactory").New(SubModuleConfig)
  self.GameState = RunStatusMap.BALATRO_RUN_STATUS_NONE
  self.BlindState = BlindStatusMap.BALATRO_BLIND_STATUS_READY
  self.TotalScore = 0
  self.PlayerID = playerID
  self.LevelId = LevelID
  self.ShopItems = {}
  self.ScoreData = {}
  self.OnHandCardsChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHandsRemainingChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDiscardsRemainingChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPlayHandResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnMoneyChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnJokerSlotsChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnConsumablesChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnShopItemsChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDeckChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHandLevelUpgrade = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function lc_B_GameController:_SnapshotJokerSig()
  local parts = {}
  for i, joker in ipairs(self.GameManager.JokerSlots or {}) do
    parts[i] = tostring(joker.JokerID or 0)
  end
  return table.concat(parts, "|")
end

function lc_B_GameController:_SnapshotHandLevelsSig()
  local handLevels = self.GameManager.HandLevels or {}
  local handTypes = {}
  for handType in pairs(handLevels) do
    handTypes[#handTypes + 1] = handType
  end
  table.sort(handTypes)
  local parts = {}
  for i, handType in ipairs(handTypes) do
    parts[i] = string.format("%s:%s", tostring(handType), tostring(handLevels[handType]))
  end
  return table.concat(parts, "|")
end

function lc_B_GameController:_SnapshotGMState()
  return {
    money = self.GameManager.CurrentMoney,
    jokerSig = self:_SnapshotJokerSig(),
    handCardsSig = self:_SnapshotHandCardsSig(),
    handsRemaining = self.GameManager.HandsRemaining,
    discardsRemaining = self.GameManager.DiscardsRemaining,
    handLimit = self.GameManager.HandLimit,
    consumableCount = #self.GameManager.ConsumableSlots,
    pendingPlanets = #(self.GameManager.PendingPlanets or {}),
    deckCount = #self.GameManager.DeckCards,
    HandLevelsSig = self:_SnapshotHandLevelsSig(),
    HandLevels = _SP.CopyTable(self.GameManager.HandLevels, {})
  }
end

function lc_B_GameController:_DiffAndBroadcast(prev, bForceHandCards)
  if self:_SnapshotHandCardsSig() ~= prev.handCardsSig or bForceHandCards then
    self.OnHandCardsChanged:Broadcast(self.GameManager.HandCards)
  end
  if self.GameManager.CurrentMoney ~= prev.money then
    self.OnMoneyChanged:Broadcast({
      currentMoney = self.GameManager.CurrentMoney,
      delta = self.GameManager.CurrentMoney - prev.money
    })
  end
  if self:_SnapshotJokerSig() ~= prev.jokerSig then
    self.OnJokerSlotsChanged:Broadcast(self.GameManager.JokerSlots)
  end
  if self.GameManager.HandsRemaining ~= prev.handsRemaining or self.GameManager.HandLimit ~= prev.handLimit then
    self.OnHandsRemainingChanged:Broadcast(self.GameManager.HandsRemaining)
  end
  if self.GameManager.DiscardsRemaining ~= prev.discardsRemaining then
    self.OnDiscardsRemainingChanged:Broadcast(self.GameManager.DiscardsRemaining)
  end
  if #self.GameManager.ConsumableSlots ~= prev.consumableCount or #(self.GameManager.PendingPlanets or {}) ~= prev.pendingPlanets then
    self.OnConsumablesChanged:Broadcast(self.GameManager.ConsumableSlots, self.GameManager.PendingPlanets)
  end
  if self:_SnapshotHandLevelsSig() ~= prev.HandLevelsSig then
    for handTypeEnum, level in pairs(self.GameManager.HandLevels) do
      if prev.HandLevels[handTypeEnum] then
        local addLevel = level - prev.HandLevels[handTypeEnum]
        if addLevel > 0 then
          self.OnHandLevelUpgrade:Broadcast(handTypeEnum, addLevel, self.GameManager.HandLevelsPlanetType)
        end
      end
    end
  end
end

function lc_B_GameController:_InitPVEConfig(level_id)
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, level_id)
  local field_id = 0
  local effect_ids = {}
  if levelRow then
    field_id = levelRow.FieldID
    effect_ids = levelRow.EffectID or {}
    local effectStr = ""
    if #effect_ids > 0 then
      local parts = {}
      for _, v in ipairs(effect_ids) do
        table.insert(parts, tostring(v))
      end
      effectStr = table.concat(parts, ".")
    end
    _SP.Logger.LogFormat("[PVE] FieldID=%d, EffectID=%s, Reward=%s", levelRow.FieldID, effectStr, tostring(levelRow.Reward))
  else
    _SP.Logger.LogFormat("[PVE] level_id=%d \230\156\170\230\137\190\229\136\176 PVE \233\133\141\231\189\174\239\188\140\228\189\191\231\148\168\233\187\152\232\174\164\229\128\188", level_id)
  end
  return field_id, effect_ids
end

function lc_B_GameController:PlayHand(cardIndices)
  if self.BlindState ~= BlindStatusMap.BALATRO_BLIND_STATUS_PLAYING then
    _SP.Logger.LogFormat("\229\189\147\229\137\141\230\151\160\230\179\149\229\135\186\231\137\140")
    return {success = false, score = 0}
  end
  local prev = self:_SnapshotGMState()
  local success, score, scoreDetails, calcuSteps = self.GameManager:PlayCards(cardIndices)
  if success then
    self:_DiffAndBroadcast(prev)
    self.TotalScore = self.TotalScore + score
    _SP.Logger.LogFormat("\n========== \229\135\186\231\137\140\231\187\147\231\174\151 ==========")
    if scoreDetails then
      _SP.Logger.LogFormat("\231\137\140\229\158\139: " .. (scoreDetails.handName or "\230\156\170\231\159\165"))
      _SP.Logger.LogFormat("\229\159\186\231\161\128\231\173\185\231\160\129: " .. (scoreDetails.baseChips or 0))
      _SP.Logger.LogFormat("\231\137\140\233\157\162\231\173\185\231\160\129: " .. (scoreDetails.cardChips or 0))
      _SP.Logger.LogFormat("\230\128\187\231\173\185\231\160\129: " .. (scoreDetails.totalChips or 0))
      _SP.Logger.LogFormat("\229\159\186\231\161\128\229\128\141\231\142\135: " .. (scoreDetails.baseMult or 0))
      _SP.Logger.LogFormat("\229\128\141\231\142\135\229\138\160\230\136\144: " .. (scoreDetails.multBonus or 0))
      _SP.Logger.LogFormat("\230\128\187\229\128\141\231\142\135: " .. (scoreDetails.totalMult or 0))
      _SP.Logger.LogFormat("\229\128\141\231\142\135\228\185\152\230\149\176: " .. (scoreDetails.multMultiplier or 0))
    end
    _SP.Logger.LogFormat("\230\156\172\230\172\161\229\190\151\229\136\134: " .. score)
    _SP.Logger.LogFormat("\231\180\175\232\174\161\229\190\151\229\136\134: " .. self.TotalScore .. " / " .. self.GameManager.TargetScore)
    _SP.Logger.LogFormat("============================\n")
    local scoreData = self:_BuildScoreData(self.TotalScore, score, self.GameManager.TargetScore, scoreDetails, calcuSteps)
    self.ScoreData = scoreData
    local roundWon = self.TotalScore >= self.GameManager.TargetScore
    local roundLost = not roundWon and (self.GameManager.HandsRemaining <= 0 or self.GameManager:GetHasDeckCardsCount() <= 0)
    local resultType = "Normal"
    local roundResult
    if roundWon then
      resultType = "Win"
      roundResult = {
        isWin = true,
        totalScore = self.TotalScore,
        targetScore = self.GameManager.TargetScore
      }
    elseif roundLost then
      resultType = "Lose"
      roundResult = {
        isWin = false,
        totalScore = self.TotalScore,
        targetScore = self.GameManager.TargetScore
      }
    end
    if "Normal" == resultType and self.GameManager.HandsRemaining > 0 then
      self.GameManager:RefillHand()
    end
    self.OnPlayHandResult:Broadcast(scoreData, self.GameManager.HandCards, self.GameManager.HandsRemaining)
    self:PrintGameStatus()
    return {
      success = true,
      score = score,
      resultType = resultType,
      scoreData = scoreData,
      handCards = self.GameManager.HandCards,
      handsRemaining = self.GameManager.HandsRemaining,
      roundResult = roundResult
    }
  else
    _SP.Logger.LogFormat("\229\135\186\231\137\140\229\164\177\232\180\165")
    return {success = false, score = 0}
  end
end

function lc_B_GameController:DiscardCards(cardIndices)
  if self.BlindState ~= BlindStatusMap.BALATRO_BLIND_STATUS_PLAYING then
    _SP.Logger.LogFormat("\229\189\147\229\137\141\230\151\160\230\179\149\229\188\131\231\137\140")
    return false
  end
  local prev = self:_SnapshotGMState()
  local success = self.GameManager:DiscardCards(cardIndices)
  if success then
    _SP.Logger.LogFormat("\229\183\178\229\188\131\230\142\137 " .. #cardIndices .. " \229\188\160\231\137\140")
    _SP.Logger.LogFormat("\229\137\169\228\189\153\229\188\131\231\137\140\230\172\161\230\149\176: " .. self.GameManager.DiscardsRemaining)
    self:_DiffAndBroadcast(prev)
    self:PrintGameStatus()
    return true
  else
    _SP.Logger.LogFormat("\229\188\131\231\137\140\229\164\177\232\180\165")
    return false
  end
end

function lc_B_GameController:LeaveShop()
  self.BlindState = BlindStatusMap.BALATRO_BLIND_STATUS_PLAYING
  self.TotalScore = 0
  self.GameManager:MarkBlindStart()
  local prev = self:_SnapshotGMState()
  self.GameManager:StartRound()
  self.GameManager:ShuffleDeck()
  self.GameManager:RefillHand()
  self:_DiffAndBroadcast(prev)
  _SP.Logger.LogFormat("\n========== \230\150\176\229\155\158\229\144\136\229\188\128\229\167\139 ==========")
  _SP.Logger.LogFormat("\229\155\158\229\144\136: " .. self.GameManager.CurrentRound)
  _SP.Logger.LogFormat("\231\155\174\230\160\135\229\136\134\230\149\176: " .. self.GameManager.TargetScore)
  self:PrintGameStatus()
end

function lc_B_GameController:UseConsumable(consumableIndex, selectedCardIndices)
  local consumable = self.GameManager.ConsumableSlots[consumableIndex]
  if not consumable then
    _SP.Logger.LogFormat("\230\151\160\230\149\136\231\154\132\230\182\136\232\128\151\229\147\129")
    return false, {}
  end
  local instance = self.ConsumableFactory:CreateConsumable(consumable.Type, consumable.Data)
  if not instance then
    _SP.Logger.LogFormat("\230\156\170\231\159\165\231\154\132\230\182\136\232\128\151\229\147\129\231\177\187\229\158\139")
    return false, {}
  end
  selectedCardIndices = selectedCardIndices or {}
  local min = instance:MinumSelectedCardIndices()
  local max = instance:MaximumSelectedCardIndices()
  if min > 0 then
    local count = #selectedCardIndices
    if min > count or max < count then
      if min == max then
        _SP.Logger.LogFormat("\233\156\128\232\166\129\233\128\137\228\184\173\230\129\176\229\165\189 %d \229\188\160\231\137\140\239\188\140\229\189\147\229\137\141\233\128\137\228\184\173 %d \229\188\160", min, count)
      else
        _SP.Logger.LogFormat("\233\156\128\232\166\129\233\128\137\228\184\173 %d~%d \229\188\160\231\137\140\239\188\140\229\189\147\229\137\141\233\128\137\228\184\173 %d \229\188\160", min, max, count)
      end
      return false, {}
    end
  end
  local selectedCards = {}
  for _, index in ipairs(selectedCardIndices) do
    if self.GameManager.HandCards[index] then
      table.insert(selectedCards, self.GameManager.HandCards[index])
    end
  end
  local prev = self:_SnapshotGMState()
  local success = instance:Use(selectedCards, self.GameManager)
  if success then
    table.remove(self.GameManager.ConsumableSlots, consumableIndex)
    _SP.Logger.LogFormat("\230\182\136\232\128\151\229\147\129\228\189\191\231\148\168\230\136\144\229\138\159")
    local gm = self.GameManager
    for _, joker in ipairs(gm.JokerSlots) do
      joker:EmitOnItemUsedEvents(gm.LiveEventBus, consumable.Type, gm, consumable.Data, selectedCards)
    end
    self:_DiffAndBroadcast(prev, true)
  else
    _SP.Logger.LogFormat("\230\182\136\232\128\151\229\147\129\228\189\191\231\148\168\229\164\177\232\180\165")
  end
  return success, {
    item_type = consumable.Type,
    item_id = consumable.Data.ID
  }
end

function lc_B_GameController:UsePendingPlanets(count)
  local pending = self.GameManager.PendingPlanets
  local total = count or #pending
  local EShopItemType = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType
  local result = {}
  local prev = self:_SnapshotGMState()
  for _ = 1, total do
    if 0 == #pending then
      break
    end
    local planet = pending[1]
    local instance = self.ConsumableFactory:CreateConsumable(EShopItemType.Planet, planet.Data)
    if instance and instance:Use({}, self.GameManager) then
      table.remove(pending, 1)
      table.insert(result, {
        item_type = EShopItemType.Planet,
        item_id = planet.Data.ID
      })
    else
      break
    end
  end
  if #result > 0 then
    self:_DiffAndBroadcast(prev)
  end
  self:PrintGameStatus()
  return result
end

function lc_B_GameController:Serialize()
  return {
    run_status = self.GameState,
    seed = self.GameManager.BaseSeed,
    level_id = self.LevelId or 0,
    round_index = self.GameManager.CurrentRound,
    blind_status = self.BlindState,
    gold = self.GameManager.CurrentMoney,
    inventory = self.GameManager:_BuildInventory(),
    client_snapshot = "",
    shop_items = self.ShopItems
  }
end

function lc_B_GameController:Deserialize(runInfo, bApplySnapshot, source)
  if not runInfo then
    return
  end
  _SP.Logger.LogFormat("[Balatro] Controller:Deserialize source=%s, run_status=%s, round=%s, gold=%s", tostring(source or "unknown"), tostring(runInfo.run_status), tostring(runInfo.round_index), tostring(runInfo.gold))
  local prevMoney = self.GameManager.CurrentMoney
  if runInfo.run_uid and 0 ~= runInfo.run_uid then
    self.GameManager.RunUid = runInfo.run_uid
  end
  self.GameManager.CurrentRound = runInfo.round_index
  self.GameManager.CurrentMoney = runInfo.gold
  self.GameManager.bFirstPlayRound = runInfo.is_first_play
  self.GameState = runInfo.run_status
  self.BlindState = runInfo.blind_status
  self.GameManager.ShopRefreshCount = runInfo.shop_refresh_count or 0
  if runInfo.shop_items then
    self.ShopItems = runInfo.shop_items
  end
  if runInfo.inventory then
    self:_RebuildInventory(runInfo.inventory)
  end
  if bApplySnapshot then
    self.GameManager:ApplySnapshot(runInfo.client_snapshot)
  end
  if self.GameManager.CurrentMoney ~= prevMoney then
    self.OnMoneyChanged:Broadcast({
      currentMoney = self.GameManager.CurrentMoney,
      delta = self.GameManager.CurrentMoney - prevMoney
    })
  end
  self.OnJokerSlotsChanged:Broadcast(self.GameManager.JokerSlots)
  self.OnConsumablesChanged:Broadcast(self.GameManager.ConsumableSlots, self.GameManager.PendingPlanets)
  if runInfo.shop_items then
    self.OnShopItemsChanged:Broadcast(self.ShopItems)
  end
  if "Start" == source or "Query" == source or "BlindEnd" == source then
    self.GameManager:InitializeDeck()
  end
  self:PrintGameStatus()
end

local function _ReconcileJokers(self, inventory)
  local EShopItemType = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType
  local currentByID = {}
  for _, joker in ipairs(self.GameManager.JokerSlots) do
    local id = joker.JokerID or 0
    currentByID[id] = currentByID[id] or {}
    table.insert(currentByID[id], joker)
  end
  local newSlots = {}
  for _, item in ipairs(inventory) do
    if item.item_type == EShopItemType.Joker then
      for _ = 1, item.count do
        local bucket = currentByID[item.item_id]
        local existing = bucket and table.remove(bucket, 1)
        if existing then
          existing.Edition = item.edition or 1
          existing.IsEternal = item.is_eternal or false
          table.insert(newSlots, existing)
        else
          local joker = self.GameManager.JokerFactory:CreateJoker(item.item_id, item.edition)
          if joker then
            joker:EmitOnAddToHandEvents(self.GameManager.LiveEventBus, self.GameManager)
            joker.IsEternal = item.is_eternal or false
            table.insert(newSlots, joker)
          end
        end
      end
    end
  end
  self.GameManager.JokerSlots = newSlots
end

function lc_B_GameController:_RebuildInventory(inventory)
  local EShopItemType = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType
  _ReconcileJokers(self, inventory)
  local consumables = {}
  local pendingPlanets = {}
  for _, item in ipairs(inventory) do
    for _ = 1, item.count do
      if item.item_type == EShopItemType.Planet then
        local consumable = self:_RestoreConsumable(item.item_type, item.item_id)
        if consumable then
          table.insert(pendingPlanets, consumable)
        end
      elseif item.item_type ~= EShopItemType.Joker then
        local consumable = self:_RestoreConsumable(item.item_type, item.item_id)
        if consumable then
          table.insert(consumables, consumable)
        end
      end
    end
  end
  self.GameManager.ConsumableSlots = consumables
  self.GameManager.PendingPlanets = pendingPlanets
  self.GameManager:RecalcHandLimit()
  self.GameManager:RecalcMaxJokerSlots()
end

function lc_B_GameController:_RestoreConsumable(item_type, item_id)
  local EShopItemType = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType
  if item_type == EShopItemType.Tarot then
    local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroTarotsTable, item_id)
    if row then
      return {
        Type = item_type,
        Data = {
          ID = item_id,
          TarotType = row.Type,
          Quality = row.Quality,
          Price = row.BuyPrice,
          Sale = row.Sale or 0,
          Cfg = row
        }
      }
    end
  elseif item_type == EShopItemType.Planet then
    local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPlanetsTable, item_id)
    if row then
      return {Type = item_type, Data = row}
    end
  elseif item_type == EShopItemType.Spectral then
    local spectralsTable = self.Config.SpectralsTable
    if spectralsTable then
      for _, row in pairs(spectralsTable) do
        if row.Type == item_id then
          return {
            Type = item_type,
            Data = {
              ID = item_id,
              SpectralType = row.Type,
              Quality = row.Quality,
              Price = row.Price,
              Sale = row.Sale or 0
            }
          }
        end
      end
    end
  end
  return nil
end

function lc_B_GameController:_BuildJokerSlotDataList()
  local result = {}
  for _, joker in ipairs(self.GameManager.JokerSlots) do
    table.insert(result, {
      jokerID = joker.JokerID,
      edition = joker.Edition or 1,
      isEternal = joker.IsEternal or false,
      debugName = joker.ToDebugName and joker:ToDebugName() or tostring(joker.JokerID)
    })
  end
  return result
end

function lc_B_GameController:_BuildConsumableDataList(slots)
  local result = {}
  for _, slot in ipairs(slots) do
    table.insert(result, {
      itemType = slot.Type,
      itemId = slot.Data and slot.Data.ID or 0
    })
  end
  return result
end

function lc_B_GameController:_BuildScoreData(totalScore, deltaScore, targetScore, scoreDetails, calcuSteps)
  local scoreSteps = {}
  local runningChips = 0
  local runningMult = 0
  if calcuSteps then
    for _, step in ipairs(calcuSteps) do
      runningChips = runningChips + (step.ChipsDelta or 0)
      if 1.0 ~= (step.MultFactor or 1.0) then
        runningMult = 0 == runningMult and step.MultFactor or runningMult * step.MultFactor
      else
        runningMult = runningMult + (step.MultDelta or 0)
      end
      local cardInfo
      if step.Card then
        cardInfo = {
          index = step.CardIndex or 0,
          number = step.Card.Number,
          suit = step.Card.Suit,
          buffType = step.Card.BuffType or 0,
          buffValue = step.Card.BuffValue or 0
        }
      end
      local jokerInfo
      if step.Joker then
        jokerInfo = {
          index = step.JokerIndex or 0,
          jokerID = step.Joker.JokerID,
          debugName = step.Joker.ToDebugName and step.Joker:ToDebugName() or ""
        }
      end
      table.insert(scoreSteps, {
        phase = step.Phase or "Unknown",
        stepType = step.Type or "",
        chipsDelta = step.ChipsDelta or 0,
        multDelta = step.MultDelta or 0,
        multFactor = step.MultFactor or 1.0,
        chipsAfter = runningChips,
        multAfter = runningMult,
        label = step.Label or "",
        cardInfo = cardInfo,
        jokerInfo = jokerInfo,
        isBroken = step.IsBroken,
        moneyBonus = step.MoneyBonus,
        finalScore = step.FinalScore
      })
    end
  end
  return {
    totalScore = totalScore,
    deltaScore = deltaScore,
    targetScore = targetScore,
    handName = scoreDetails and scoreDetails.handName or "",
    handType = scoreDetails and scoreDetails.handType or 0,
    handLevel = scoreDetails and scoreDetails.handLevel or 1,
    scoreSteps = scoreSteps,
    calcuSteps = calcuSteps
  }
end

function lc_B_GameController:_SnapshotHandCardsSig()
  local parts = {}
  for i, card in ipairs(self.GameManager.HandCards or {}) do
    parts[i] = string.format("%s:%s:%s:%s:%s:%s:%s", tostring(card.Number), tostring(card.Suit), tostring(card.BuffType or 0), tostring(card.BuffValue or 0), tostring(card.Edition or 0), tostring(card.IsBroken or false), tostring(card.Seal or 0))
  end
  return table.concat(parts, "|")
end

function lc_B_GameController:GetMoney()
  return self.GameManager.CurrentMoney
end

function lc_B_GameController:GetCurrentRoundID()
  local levelID = self.LevelId or 0
  local cound = self.GameManager.CurrentRound or 0
  return levelID * 100 + cound
end

function lc_B_GameController:GetRound()
  return self.GameManager.CurrentRound
end

function lc_B_GameController:GetTargetScore()
  return self.GameManager.TargetScore
end

function lc_B_GameController:GetTotalScore()
  return self.TotalScore
end

function lc_B_GameController:GetMaxHandScore()
  return self.GameManager.MaxHandScore
end

function lc_B_GameController:GetHandCards()
  return self.GameManager.HandCards
end

function lc_B_GameController:GetHandsRemaining()
  return self.GameManager.HandsRemaining
end

function lc_B_GameController:GetDiscardsRemaining()
  return self.GameManager.DiscardsRemaining
end

function lc_B_GameController:GetJokerSlots()
  return self.GameManager.JokerSlots
end

function lc_B_GameController:GetMaxJokerSlots()
  return self.GameManager.MaxJokerSlots
end

function lc_B_GameController:GetSortMode()
  return self.GameManager._sortMode
end

function lc_B_GameController:GetConsumableSlots()
  return self.GameManager.ConsumableSlots
end

function lc_B_GameController:GetMaxConsumableSlots()
  return self.GameManager.MaxConsumableSlots
end

function lc_B_GameController:GetPendingPlanets()
  return self.GameManager.PendingPlanets
end

function lc_B_GameController:GetHandLevels()
  return self.GameManager.HandLevels
end

function lc_B_GameController:GetShopItems()
  return self.ShopItems
end

function lc_B_GameController:GetGameState()
  return self.GameState
end

function lc_B_GameController:GetBlindState()
  return self.BlindState
end

function lc_B_GameController:SetHandCards(HandList)
  self.GameManager.HandCards = HandList
end

function lc_B_GameController:SetJokerCards(JokerList)
  self.GameManager.JokerSlots = JokerList
end

function lc_B_GameController:SetTarotCards(TarotList)
  self.GameManager.ConsumableSlots = TarotList
end

function lc_B_GameController:GetShopRefreshCount()
  return self.GameManager.ShopRefreshCount
end

function lc_B_GameController:CalcBlindReward(isWin)
  local result = self.GameManager:CalcBlindReward(isWin)
  local goldDelta = result and result.goldDelta or 0
  _SP.Logger.LogFormat("CalcBlindReward isWin=%s, goldDelta=%d", tostring(isWin), goldDelta)
  return goldDelta
end

function lc_B_GameController:EndRound(totalScore)
  local prev = self:_SnapshotGMState()
  local events = {}
  local handleId = self.GameManager.LiveEventBus:Subscribe(self, function(event)
    table.insert(events, event)
  end)
  local ok, shopID = self.GameManager:EndRound(totalScore)
  self.GameManager.LiveEventBus:Unsubscribe(handleId)
  self:_DiffAndBroadcast(prev)
  return {
    ok = ok,
    shopID = shopID,
    events = events
  }
end

function lc_B_GameController:GetRoundScoreData()
  return self.ScoreData
end

function lc_B_GameController:GetDeckCardCount()
  return #self.GameManager.DeckCards
end

function lc_B_GameController:GetAllDeckCardsCount()
  return self.GameManager:GetAllDeckCardsCount()
end

function lc_B_GameController:GetDeckCards()
  return self.GameManager.DeckCards
end

function lc_B_GameController:GetDeckCardsBuffCount()
  if not self.GameManager or not self.GameManager.DeckCards then
    return nil
  end
  local buffCountInfo = {}
  for i, value in ipairs(self.GameManager.DeckCards) do
    local poker = value
    if nil ~= poker then
      local buffType, buffValue = poker:GetBuff()
      if buffType and buffType > 0 then
        buffCountInfo[buffType] = buffCountInfo[buffType] and buffCountInfo[buffType] + 1 or 1
      end
    end
  end
  return buffCountInfo
end

function lc_B_GameController:GetDeckSuitCount(suit)
  local count = 0
  for _, card in ipairs(self.GameManager.DeckCards) do
    if card.SuitDismissed and card:SuitDismissed() then
      count = count + 1
    elseif card.Suit == suit and card.BuffType ~= _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff.StoneCard then
      count = count + 1
    end
  end
  return count
end

function lc_B_GameController:GetDeckNumberCount(number)
  local count = 0
  for _, card in ipairs(self.GameManager.DeckCards) do
    if card.Number == number and card.BuffType ~= _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff.StoneCard then
      count = count + 1
    end
  end
  return count
end

function lc_B_GameController:GetDeckHeadCount()
  local count = 0
  for _, card in ipairs(self.GameManager.DeckCards) do
    if 11 == card.Number or 12 == card.Number or 13 == card.Number then
      count = count + 1
    end
  end
  return count
end

function lc_B_GameController:GetHandLimit()
  return self.GameManager.HandLimit
end

function lc_B_GameController:GetPlayedHandsRecord()
  local result = {}
  for _, _type in ipairs(self.GameManager.PlayedHands) do
    result[_type] = result[_type] or 0
    result[_type] = result[_type] + 1
  end
  return result
end

function lc_B_GameController:GetGameManager()
  return self.GameManager
end

function lc_B_GameController:GetPlayedHandsRecordForProto()
  local arr = {}
  local record = self:GetPlayedHandsRecord()
  for handType, count in pairs(record) do
    table.insert(arr, {type = handType, count = count})
  end
  return arr
end

function lc_B_GameController:GetEditionCardsRecord()
  local arr = {}
  local map = self.GameManager and self.GameManager.EditionCards or {}
  for edition, count in pairs(map) do
    table.insert(arr, {edition = edition, count = count})
  end
  return arr
end

function lc_B_GameController:SortHandCards(mode)
  self.GameManager:SetSortMode(mode)
  return self.GameManager.HandCards
end

function lc_B_GameController:GetFieldID()
  return self.GameManager.FieldID
end

function lc_B_GameController:GetCurPlayerID()
  return self.GameManager.PlayerID
end

function lc_B_GameController:GetLastRound()
  local PVEFieldCache = self.GameManager.PVEFieldCache
  local FieldID = self.GameManager.FieldID
  local CurrentRound = self.GameManager.CurrentRound
  local RoundCfg = PVEFieldCache[FieldID] or nil
  if not RoundCfg then
    return 0
  end
  local Len = #RoundCfg
  return RoundCfg[Len].RoundIndex
end

function lc_B_GameController:GetRoundRewardTimes(RoundIndex, IsWin)
  local PVEFieldCache = self.GameManager.PVEFieldCache
  local FieldID = self.GameManager.FieldID
  local RoundCfg = PVEFieldCache[FieldID] or nil
  if not RoundCfg then
    return 0
  end
  local TargetRoundIndex = IsWin and RoundIndex or RoundIndex - 1
  for _, v in pairs(RoundCfg) do
    if v.RoundIndex == TargetRoundIndex and v.RepeatedDropNum then
      return v.RepeatedDropNum
    end
  end
  return 0
end

function lc_B_GameController:GetRoundReward()
  local PVEFieldCache = self.GameManager.PVEFieldCache
  local FieldID = self.GameManager.FieldID
  local CurrentRound = self.GameManager.CurrentRound
  local RoundCfg = PVEFieldCache[FieldID] and PVEFieldCache[FieldID][CurrentRound] or nil
  if not RoundCfg then
    return 0
  end
  return RoundCfg.RewardID
end

function lc_B_GameController:SellConsumable(slotIndex)
  local prev = self:_SnapshotGMState()
  local success, salePrice = self.GameManager:SellConsumable(slotIndex)
  if success then
    self:_DiffAndBroadcast(prev)
  end
  return success, salePrice
end

function lc_B_GameController:SellJokerByID(jokerID)
  local prev = self:_SnapshotGMState()
  local success, salePrice = self.GameManager:SellJokerByID(jokerID)
  if success then
    self:_DiffAndBroadcast(prev)
  end
  return success, salePrice
end

function lc_B_GameController:SellJoker(jokerIndex)
  local prev = self:_SnapshotGMState()
  local success, salePrice = self.GameManager:SellJoker(jokerIndex)
  if success then
    self:_DiffAndBroadcast(prev)
  end
  return success, salePrice
end

function lc_B_GameController:ReorderHandCards(origOrder, newOrder)
  local prev = self:_SnapshotGMState()
  local success = self.GameManager:ReorderHandCards(origOrder, newOrder)
  return success
end

function lc_B_GameController:ReorderJokers(newJokerIDs)
  local prev = self:_SnapshotGMState()
  local success = self.GameManager:ReorderJokers(newJokerIDs)
  return success
end

function lc_B_GameController:ReorderConsumables(origOrder, newOrder)
  local prev = self:_SnapshotGMState()
  local success = self.GameManager:ReorderConsumables(origOrder, newOrder)
  return success
end

function lc_B_GameController:GM_AddDiscardsAndHandsRemaining(Discard, Hands)
  self.GameManager.DiscardsRemaining = self.GameManager.DiscardsRemaining + Discard
  self.GameManager.HandsRemaining = self.GameManager.HandsRemaining + Hands
  self.OnHandsRemainingChanged:Broadcast(self.GameManager.HandsRemaining)
  self.OnDiscardsRemainingChanged:Broadcast(self.GameManager.DiscardsRemaining)
  self:PrintGameStatus()
end

function lc_B_GameController:GMAddGoldReward(money)
  self.GameManager.CurrentMoney = money + self.GameManager.CurrentMoney
  self.GameManager.GMForceRoundGoldReward = money + self.GameManager.GMForceRoundGoldReward
  self.OnMoneyChanged:Broadcast({
    currentMoney = self.GameManager.CurrentMoney,
    delta = money
  })
  self:PrintGameStatus()
end

function lc_B_GameController:PrintGameStatus()
end

function lc_B_GameController:Destroy()
  self.OnHandCardsChanged:RemoveAll()
  self.OnHandsRemainingChanged:RemoveAll()
  self.OnDiscardsRemainingChanged:RemoveAll()
  self.OnMoneyChanged:RemoveAll()
  self.OnJokerSlotsChanged:RemoveAll()
  self.OnConsumablesChanged:RemoveAll()
  self.OnShopItemsChanged:RemoveAll()
  self.OnPlayHandResult:RemoveAll()
  self.OnDeckChanged:RemoveAll()
  self.OnHandLevelUpgrade:RemoveAll()
end

return lc_B_GameController
