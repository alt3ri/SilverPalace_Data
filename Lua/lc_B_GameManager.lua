local lc_B_GameManager = {}
local PokerCls = require("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_Poker")
local SM_Balatro_ClientProto = require("Module/CommonSubModule/SubModule_Balatro/SM_Balatro_ClientProto")
local LiveEventBusCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_LiveEventBus")
local eHandsSortMode = {SuitPriority = 1, NumberPriority = 2}

function lc_B_GameManager:OnConstruct(LCGRandom, SubModuleConfig, InFieldID, playerID, round_index, bEnableDebug, effectIDs)
  self.Config = SubModuleConfig
  self.LCGRandom = LCGRandom
  self.BaseSeed = LCGRandom.seed
  self.EnableDebug = bEnableDebug
  local constants = self.Config.GameConstants
  self.PlayerID = playerID
  self.CurrentRound = round_index or 1
  self.CurrentMoney = constants.InitialMoney
  self.MoneyAtBlindStart = constants.InitialMoney
  self.MoneyAtBlindPlaySell = 0
  self.HandsRemaining = constants.InitialHands
  self.DiscardsRemaining = constants.InitialDiscards
  self.HandLimit = constants.HandLimit
  self.FieldID = InFieldID or 0
  self.RoundBounus = 0
  self.TargetScore = 100
  self.CustomDeckID = 0
  self.bFirstPlayRound = false
  self.GMForceRoundGoldReward = 0
  self:_InitPVEFieldConfig()
  self.FullDeckCards = {}
  self.FormalDeckCards = {}
  self.DeckCards = {}
  self.HandCards = {}
  self.PlayedCards = {}
  self.DiscardPile = {}
  self.DestructCards = {}
  self.JokerSlots = {}
  self.MaxJokerSlots = constants.MaxJokerSlots
  self.LiveEventBus = LiveEventBusCls.New()
  self.ConsumableSlots = {}
  self.MaxConsumableSlots = constants.MaxConsumableSlots
  self.PendingPlanets = {}
  self.HandLevels = {}
  self.HandLevelsPlanetType = 0
  self:_InitHandLevels()
  self.RunUid = 0
  self.TotalCardsDiscarded = 0
  self.TotalCardsPlayed = 0
  self.PlayedHands = {}
  self.EditionCards = {}
  self.MaxHandScore = 0
  self.UsedPlanetTypes = {}
  self._sortMode = eHandsSortMode.NumberPriority
  self.ShopRefreshCount = 0
  self._pendingGoldCardReward = 0
  self._BlindRewardCtx = nil
  self.JokerFactory = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerFactory").New(self.LCGRandom, SubModuleConfig)
  local LevelEffectFactory = require("Module/CommonSubModule/SubModule_Balatro/Logics/LevelEffects/lc_B_LevelEffectFactory")
  self.LevelEffects = LevelEffectFactory.CreateAll(effectIDs, self)
  self.PlayerEffectFactory = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/PlayerEffects/lc_B_PlayerFactory").New(self.LCGRandom, SubModuleConfig)
  self.PlayerEffect = self.PlayerEffectFactory:CreatePlayerEffect(playerID)
  self.CalcBlindIgnoreMoney = 0
end

function lc_B_GameManager:_InitHandLevels()
  local handLevelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroHandsTable)
  for _, row in pairs(handLevelTable) do
    self.HandLevels[row.Type] = 1
  end
end

function lc_B_GameManager:_InitPVEFieldConfig()
  self.PVEFieldCache = {}
  local fieldTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroPVEFieldTable)
  if fieldTable then
    for _, row in pairs(fieldTable) do
      if not self.PVEFieldCache[row.FieldID] then
        self.PVEFieldCache[row.FieldID] = {}
      end
      self.PVEFieldCache[row.FieldID][row.RoundIndex] = row
    end
  end
  local RoundCfg = self.PVEFieldCache[self.FieldID] and self.PVEFieldCache[self.FieldID][self.CurrentRound] or nil
  if RoundCfg then
    self.TargetScore = RoundCfg.GoalPoint or 100
    self.RoundBounus = RoundCfg.RewardID or 0
  end
end

function lc_B_GameManager:InitializeCustomDeck()
  self.CustomDeckID = 0
  _SP.Logger.LogFormat("lc_B_GameManager:InitializeCustomDeck bFirstPlayRound: %s", tostring(self.bFirstPlayRound))
  if not self.bFirstPlayRound then
    return nil
  end
  if not (self.PVEFieldCache and self.PVEFieldCache[self.FieldID]) or not self.PVEFieldCache[self.FieldID][self.CurrentRound] then
    return nil
  end
  local roundCfg = self.PVEFieldCache[self.FieldID][self.CurrentRound]
  if not roundCfg.DecKID or roundCfg.DecKID <= 0 then
    return nil
  end
  local customDeckCfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroDeckTable)
  if not customDeckCfg then
    return nil
  end
  local customDeckCards = {}
  for ID, rowData in pairs(customDeckCfg) do
    if rowData and rowData.DeckID and rowData.DeckID == roundCfg.DecKID then
      customDeckCards[#customDeckCards + 1] = {
        ID = ID,
        suit = rowData.PokerSuit,
        number = rowData.PokerPoint
      }
    end
  end
  table.sort(customDeckCards, function(a, b)
    return a.ID < b.ID
  end)
  local deckCount = #customDeckCards
  if deckCount <= 0 then
    return nil
  end
  local customDeckCardsReverse = {}
  for i = deckCount, 1, -1 do
    customDeckCardsReverse[#customDeckCardsReverse + 1] = customDeckCards[i]
  end
  self.CustomDeckID = roundCfg.DecKID
  _SP.Logger.LogFormat("lc_B_GameManager:InitializeCustomDeck CustomDeckID: %s", tostring(self.CustomDeckID))
  return customDeckCardsReverse
end

function lc_B_GameManager:InitializeDeck()
  self.DeckCards = {}
  if not self.FullDeckCards or 0 == #self.FullDeckCards then
    local bModifier = false
    local ModifyDeckCards
    if self.PlayerEffect ~= nil then
      bModifier, ModifyDeckCards = self.PlayerEffect:InitializeDeckModifier(self)
    end
    if bModifier and nil ~= ModifyDeckCards then
      self.FormalDeckCards = ModifyDeckCards
    else
      local constants = self.Config.GameConstants
      for suit = 1, constants.PokerSuitCount do
        for number = 1, constants.PokerNumberCount do
          local card = PokerCls.New(number, suit)
          table.insert(self.FormalDeckCards, card)
        end
      end
    end
    self.FullDeckCards = _SP.CopyTable(self.FormalDeckCards, {})
  end
  local customDeckCards = self:InitializeCustomDeck()
  if customDeckCards and #customDeckCards > 0 then
    for i, cardData in ipairs(customDeckCards) do
      local card = PokerCls.New(cardData.number, cardData.suit)
      table.insert(self.DeckCards, card)
    end
  end
  if nil == self.CustomDeckID or self.CustomDeckID <= 0 then
    self.DeckCards = self.FormalDeckCards
  end
  self:ShuffleDeck()
end

function lc_B_GameManager:InitializeTestDeck()
  self.DeckCards = {}
  local constants = self.Config.GameConstants
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  for suit = 1, constants.PokerSuitCount do
    for number = 1, constants.PokerNumberCount do
      local card = PokerCls.New(number, 1)
      if math.random(100) < 50 then
        card:ApplyBuff(EBalatroPorkerBuff.StoneCard)
      end
      table.insert(self.DeckCards, card)
    end
  end
  self:ShuffleDeck()
end

function lc_B_GameManager:RandomPoker()
  local constants = self.Config.GameConstants
  local suit = math.random(1, constants.PokerSuitCount)
  local number = math.random(1, constants.PokerNumberCount)
  return number, suit
end

function lc_B_GameManager:ShuffleDeck()
  if self.CustomDeckID ~= nil and self.CustomDeckID > 0 then
    return
  end
  local seedMod = 2147483647
  local roundSeed = (self.BaseSeed * 2654435761 + self.CurrentRound) % seedMod
  local ShuffleRng = _SP.MakeClass(self.Config.RandomObjectPath).New(roundSeed)
  for i = #self.DeckCards, 2, -1 do
    local j = ShuffleRng:randomInt(i)
    self.DeckCards[i], self.DeckCards[j] = self.DeckCards[j], self.DeckCards[i]
  end
end

function lc_B_GameManager:DrawCards(count)
  for i = 1, count do
    if #self.DeckCards > 0 and #self.HandCards < self.HandLimit then
      table.insert(self.HandCards, table.remove(self.DeckCards))
    end
  end
  self:SortHandCards()
end

function lc_B_GameManager:RefillHand()
  local cardsNeeded = self.HandLimit - #self.HandCards
  self:DrawCards(cardsNeeded)
  self:SortHandCards()
end

function lc_B_GameManager:SetSortMode(mode)
  self._sortMode = mode
  self:SortHandCards()
end

function lc_B_GameManager:SortHandCards()
  local function _GetSortWeight(card)
    if not card.Number then
      return 0
    elseif 1 == card.Number then
      return 14
    else
      return card.Number
    end
  end
  
  if self._sortMode == eHandsSortMode.NumberPriority then
    table.sort(self.HandCards, function(a, b)
      local a_Number = _GetSortWeight(a)
      local b_Number = _GetSortWeight(b)
      if a_Number ~= b_Number then
        return a_Number > b_Number
      end
      if (a.Suit or 0) ~= (b.Suit or 0) then
        return (a.Suit or 0) < (b.Suit or 0)
      end
      if (a.BuffType or 0) ~= (b.BuffType or 0) then
        return (a.BuffType or 0) > (b.BuffType or 0)
      end
      return (a.Edition or 0) > (b.Edition or 0)
    end)
  else
    table.sort(self.HandCards, function(a, b)
      if (a.Suit or 0) ~= (b.Suit or 0) then
        return (a.Suit or 0) < (b.Suit or 0)
      end
      local a_Number = _GetSortWeight(a)
      local b_Number = _GetSortWeight(b)
      if a_Number ~= b_Number then
        return a_Number > b_Number
      end
      if (a.BuffType or 0) ~= (b.BuffType or 0) then
        return (a.BuffType or 0) > (b.BuffType or 0)
      end
      return (a.Edition or 0) > (b.Edition or 0)
    end)
  end
end

function lc_B_GameManager:RandomJoker()
  local JokersTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroJokersTable)
  if not JokersTable then
    _SP.Logger.LogCfgError("P_BalatroJokersTable", nil, nil, "\230\156\170\230\137\190\229\136\176\229\176\143\228\184\145\231\137\140\230\149\176\230\141\174\232\161\168")
    return
  end
  local EBalatroJokerType = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType
  self:AddJokerByType(EBalatroJokerType.HappyAndy)
  self:AddJokerByType(EBalatroJokerType.HandGrow)
  self:AddJokerByType(EBalatroJokerType.FourFinger)
  self:AddJokerByType(EBalatroJokerType.Tribe)
  self:AddJokerByType(EBalatroJokerType.BlurredJoker)
  for _, joker in pairs(self.JokerSlots) do
    joker.IsEternal = math.random(100) < 50
  end
end

function lc_B_GameManager:RandomConsumable()
  local EShopItemType = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType
  local ETarotType = _SP.DataManager.DataEnumTypeConfig.EBalatroTarotType
  local EPlanetType = _SP.DataManager.DataEnumTypeConfig.EBalatroPlanetType
  local ESpectralType = _SP.DataManager.DataEnumTypeConfig.EBalatroSpectralCards
  
  local function findRowByType(tbl, targetType)
    if not tbl then
      return nil
    end
    for _, row in pairs(tbl) do
      if row.Type == targetType then
        return row
      end
    end
    return nil
  end
  
  local function addTarot(tarotType)
    local row = findRowByType(_SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroTarotsTable), tarotType)
    if row and #self.ConsumableSlots < self.MaxConsumableSlots then
      table.insert(self.ConsumableSlots, {
        Type = EShopItemType.Tarot,
        Data = {
          ID = row.ID,
          TarotType = row.Type,
          Quality = row.Quality,
          Price = row.BuyPrice,
          Sale = row.SellPrice or 0
        }
      })
    end
  end
  
  local function addPlanet(planetType)
    local row = findRowByType(_SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroPlanetsTable), planetType)
    if row then
      table.insert(self.PendingPlanets, {
        Type = EShopItemType.Planet,
        Data = {
          ID = row.ID,
          PlanetType = row.Type,
          Quality = row.Quality,
          Price = row.BuyPrice,
          Sale = row.SellPrice or 0,
          TargetHandType = row.TargetHandType
        }
      })
    end
  end
  
  local function addSpectral(spectralType)
    local row = findRowByType(self.Config.SpectralsTable, spectralType)
    if row and #self.ConsumableSlots < self.MaxConsumableSlots then
      table.insert(self.ConsumableSlots, {
        Type = EShopItemType.Spectral,
        Data = {
          ID = row.ID,
          SpectralType = row.Type,
          Quality = row.Quality,
          Price = row.Price,
          Sale = row.Sale or 0
        }
      })
    end
  end
  
  addTarot(ETarotType.TheDestruct)
  addTarot(ETarotType.TheMagic)
  _SP.Logger.LogFormat("[Balatro_Info] RandomConsumable: ConsumableSlots=%d, PendingPlanets=%d", #self.ConsumableSlots, #self.PendingPlanets)
end

function lc_B_GameManager:InitializeBlindEndAnimTestSet()
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  local EBalatroJokerType = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType
  local constants = self.Config.GameConstants
  self.DeckCards = {}
  self.DeckCardsNum = 0
  for suit = 1, constants.PokerSuitCount do
    for number = 1, constants.PokerNumberCount do
      local card = PokerCls.New(number, suit)
      card:ApplyBuff(EBalatroPorkerBuff.GoldCard)
      table.insert(self.DeckCards, card)
    end
  end
  self.DeckCardsNum = #self.DeckCards
  self:ShuffleDeck()
  _SP.Logger.LogFormat("[Balatro_BlindEndTest] deck=AllGoldCard, jokers=Golden+Castle+DiscordGrow")
end

function lc_B_GameManager:DiscardCards(cardIndices)
  if self.DiscardsRemaining <= 0 then
    return false
  end
  table.sort(cardIndices, function(a, b)
    return b < a
  end)
  local discardedCards = {}
  for _, index in ipairs(cardIndices) do
    if self.HandCards[index] then
      table.insert(discardedCards, self.HandCards[index])
      table.insert(self.DiscardPile, self.HandCards[index])
      table.remove(self.HandCards, index)
      self.TotalCardsDiscarded = self.TotalCardsDiscarded + 1
    end
  end
  self.DiscardsRemaining = self.DiscardsRemaining - 1
  self:RefillHand()
  self:TriggerJokerOnDiscard(discardedCards)
  return true
end

function lc_B_GameManager:PlayCards(cardIndices)
  if self.HandsRemaining <= 0 then
    return false, 0, nil, {}
  end
  local selectedCards = {}
  for _, index in ipairs(cardIndices) do
    if self.HandCards[index] then
      table.insert(selectedCards, self.HandCards[index])
    end
  end
  if 0 == #selectedCards then
    return false, 0, nil, {}
  end
  local score, scoreDetails, retriggerScoreDetails, steps = self:CalculateScore(selectedCards)
  if scoreDetails and scoreDetails.handType then
    table.insert(self.PlayedHands, scoreDetails.handType)
  end
  for _, card in ipairs(selectedCards) do
    local edition = card.Edition or 0
    if 0 ~= edition then
      self.EditionCards[edition] = (self.EditionCards[edition] or 0) + 1
    end
  end
  score = math.floor(score)
  if score > self.MaxHandScore then
    self.MaxHandScore = score
  end
  if _SP.ReporterUtil then
    _SP.ReporterUtil:ReportEvent(_SP.DataManager.DataEnumTypeConfig.GlobalEventSub.GES_BalatroSingleHandScore, {
      self.FieldID .. "",
      score .. ""
    })
  end
  local sorted_toremove = {}
  for _, index in ipairs(cardIndices) do
    sorted_toremove[#sorted_toremove + 1] = index
  end
  table.sort(sorted_toremove, function(a, b)
    return b < a
  end)
  for _, index in ipairs(sorted_toremove) do
    if self.HandCards[index] then
      table.insert(self.PlayedCards, self.HandCards[index])
      table.remove(self.HandCards, index)
      self.TotalCardsPlayed = self.TotalCardsPlayed + 1
    end
  end
  self.HandsRemaining = self.HandsRemaining - 1
  return true, score, scoreDetails, steps
end

function lc_B_GameManager:CalculateScore(cards)
  local ScoreCalculator = require("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ScoreCalculator").New(self.LCGRandom, self.EnableDebug)
  local playedSet = {}
  for _, card in ipairs(cards) do
    playedSet[card] = true
  end
  local heldCards = {}
  local heldCardOrigIndices = {}
  for handIdx, card in ipairs(self.HandCards) do
    if not playedSet[card] then
      table.insert(heldCards, card)
      table.insert(heldCardOrigIndices, handIdx)
    end
  end
  return ScoreCalculator:CalculateWithSteps(self, self.Config, cards, self.JokerSlots, self.HandLevels, heldCards, heldCardOrigIndices)
end

function lc_B_GameManager:AddJokerByType(jokerType, edition)
  if not jokerType then
    _SP.Logger.LogError("[Balatro] AddJokerByType: jokerType is nil")
    return false
  end
  local jokersTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroJokersTable)
  if not jokersTable then
    _SP.Logger.LogError("[Balatro] AddJokerByType: P_BalatroJokersTable not loaded")
    return false
  end
  for _, cfg in pairs(jokersTable) do
    if cfg.Type == jokerType then
      return self:AddJoker(cfg.ID, edition)
    end
  end
  _SP.Logger.LogWarn(string.format("[Balatro] AddJokerByType: no config row found for jokerType=%s", tostring(jokerType)))
  return false
end

function lc_B_GameManager:AddJoker(jokerID, edition)
  local EEdition = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerEdition
  local prospectiveMax = self.MaxJokerSlots
  if edition == EEdition.Negative then
    prospectiveMax = prospectiveMax + (self.Config.GameConstants.NegativeSlot or 1)
  end
  if prospectiveMax <= #self.JokerSlots then
    return false
  end
  local Joker = self.JokerFactory:CreateJoker(jokerID, edition)
  if not Joker then
    _SP.Logger.LogError(string.format("\230\151\160\230\179\149\229\136\155\229\187\186\229\176\143\228\184\145\231\137\140\239\188\140ID: %d", jokerID))
    return false
  end
  Joker:EmitOnAddToHandEvents(self.LiveEventBus, self)
  table.insert(self.JokerSlots, Joker)
  self:RecalcHandLimit()
  self:RecalcMaxJokerSlots()
  return true
end

function lc_B_GameManager:RecalcHandLimit()
  local base = self.Config.GameConstants.HandLimit
  local delta = 0
  if self.PlayerEffect ~= nil then
    delta = delta + (self.PlayerEffect:GetHandLimitModifier() or 0)
  end
  for _, joker in ipairs(self.JokerSlots) do
    delta = delta + (joker:GetHandLimitModifier() or 0)
  end
  for _, le in ipairs(self.LevelEffects or {}) do
    delta = delta + (le:GetHandLimitModifier() or 0)
  end
  self.HandLimit = base + delta
  if self.HandLimit < 1 then
    self.HandLimit = 1
  end
end

function lc_B_GameManager:RecalcMaxJokerSlots()
  local base = self.Config.GameConstants.MaxJokerSlots
  local perNegative = self.Config.GameConstants.NegativeSlot or 1
  local EEdition = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerEdition
  local negativeCount = 0
  for _, joker in ipairs(self.JokerSlots) do
    if joker.Edition == EEdition.Negative then
      negativeCount = negativeCount + 1
    end
  end
  local delta = 0
  if self.PlayerEffect ~= nil then
    delta = delta + (self.PlayerEffect:GetJokerSlotLimitModifier() or 0)
  end
  self.MaxJokerSlots = base + delta + negativeCount * perNegative
end

function lc_B_GameManager:_ComputeInitialDiscards()
  local base = self.Config.GameConstants.InitialDiscards
  if self.PlayerEffect ~= nil then
    base = base + (self.PlayerEffect:GetDiscardsPerRoundModifier() or 0)
  end
  for _, joker in ipairs(self.JokerSlots) do
    base = base + (joker:GetDiscardsPerRoundModifier() or 0)
  end
  for _, le in ipairs(self.LevelEffects or {}) do
    base = base + (le:GetDiscardsModifier() or 0)
  end
  if base < 0 then
    base = 0
  end
  return base
end

function lc_B_GameManager:_ComputeInitialHands()
  local base = self.Config.GameConstants.InitialHands
  if self.PlayerEffect ~= nil then
    base = base + (self.PlayerEffect:GetHandsPerRoundModifier() or 0)
  end
  for _, joker in ipairs(self.JokerSlots) do
    base = base + (joker:GetHandsPerRoundModifier() or 0)
  end
  for _, le in ipairs(self.LevelEffects or {}) do
    base = base + (le:GetHandsModifier() or 0)
  end
  if base < 0 then
    base = 0
  end
  return base
end

function lc_B_GameManager:BuildScoringContext(scoringCards, allHandTypes)
  return {
    gameManager = self,
    config = self.Config,
    cards = scoringCards,
    allHandTypes = allHandTypes,
    LCGRandom = nil,
    card = nil,
    cardIndex = nil,
    currentChips = nil,
    heldCards = nil,
    totalChips = nil,
    totalMult = nil,
    score = nil,
    scoreDetails = nil,
    jokerIndex = nil,
    luckyTriggerCount = nil
  }
end

function lc_B_GameManager:_ReorderArray(arr, origOrder, newOrder, tag)
  tag = tag or "Reorder"
  local count = #arr
  if type(origOrder) ~= "table" or type(newOrder) ~= "table" or #origOrder ~= count or #newOrder ~= count then
    _SP.Logger.LogWarn("[Balatro_Info] %s: \229\143\130\230\149\176\233\157\158\230\179\149 #orig=%s #new=%s count=%d", tag, tostring(origOrder and #origOrder or "nil"), tostring(newOrder and #newOrder or "nil"), count)
    return false
  end
  for i = 1, count do
    if origOrder[i] ~= i then
      _SP.Logger.LogWarn("[Balatro_Info] %s: origOrder \232\183\159\229\189\147\229\137\141\231\138\182\230\128\129\228\184\141\228\184\128\232\135\180 (orig[%d]=%s)", tag, i, tostring(origOrder[i]))
      return false
    end
  end
  local seen = {}
  for i = 1, count do
    local v = newOrder[i]
    if type(v) ~= "number" or v < 1 or count < v or seen[v] then
      _SP.Logger.LogWarn("[Balatro_Info] %s: newOrder \233\157\158\230\179\149 (idx=%d val=%s)", tag, i, tostring(v))
      return false
    end
    seen[v] = true
  end
  local snapshot = {}
  for i = 1, count do
    snapshot[i] = arr[i]
  end
  for i = 1, count do
    arr[i] = snapshot[newOrder[i]]
  end
  return true
end

function lc_B_GameManager:ReorderHandCards(origOrder, newOrder)
  return self:_ReorderArray(self.HandCards, origOrder, newOrder, "ReorderHandCards")
end

function lc_B_GameManager:ReorderJokers(newJokerIDs)
  local count = #self.JokerSlots
  if type(newJokerIDs) ~= "table" or #newJokerIDs ~= count then
    _SP.Logger.LogWarn("[Balatro_Info] ReorderJokers: \229\143\130\230\149\176\233\157\158\230\179\149 #newJokerIDs=%s count=%d", tostring(newJokerIDs and #newJokerIDs or "nil"), count)
    return false
  end
  if 0 == count then
    return true
  end
  local idMap = {}
  for _, joker in ipairs(self.JokerSlots) do
    idMap[joker.JokerID] = joker
  end
  local seen = {}
  for i = 1, count do
    local id = newJokerIDs[i]
    if not idMap[id] then
      _SP.Logger.LogWarn("[Balatro_Info] ReorderJokers: newJokerIDs \229\144\171\230\156\170\231\159\165 JokerID (idx=%d id=%s)", i, tostring(id))
      return false
    end
    if seen[id] then
      _SP.Logger.LogWarn("[Balatro_Info] ReorderJokers: newJokerIDs \229\144\171\233\135\141\229\164\141 JokerID (idx=%d id=%s)", i, tostring(id))
      return false
    end
    seen[id] = true
  end
  for i = 1, count do
    self.JokerSlots[i] = idMap[newJokerIDs[i]]
  end
  return true
end

function lc_B_GameManager:ReorderConsumables(origOrder, newOrder)
  return self:_ReorderArray(self.ConsumableSlots, origOrder, newOrder, "ReorderConsumables")
end

function lc_B_GameManager:TriggerJokerOnDiscard(discardedCards)
  for _, joker in ipairs(self.JokerSlots) do
    joker:EmitOnDiscardEvents(self.LiveEventBus, discardedCards, self)
  end
end

function lc_B_GameManager:DestroyHandCards(count)
  local destroyedCards = {}
  local actualCount = math.min(count, #self.HandCards)
  for _ = 1, actualCount do
    if 0 == #self.HandCards then
      break
    end
    local index = self.LCGRandom:randomInt(#self.HandCards)
    local card = table.remove(self.HandCards, index)
    table.insert(destroyedCards, card)
    table.insert(self.DestructCards, card)
  end
  return destroyedCards
end

function lc_B_GameManager:DestroySpecifyHandCards(destructCards)
  if not destructCards then
    return false
  end
  local destructCount = #destructCards
  local handCount = #self.HandCards
  if destructCount > handCount then
    _SP.Logger.LogWarn("lc_B_GameManager:DestroySpecifyHandCards destructCount is Invalid destructCount > handCount ! handCount: %d, destructCount: %d ", handCount, destructCount)
    return false
  end
  local destructIndex = {}
  local destructIndexMap = {}
  for _, destructCard in ipairs(destructCards) do
    for j, handCard in ipairs(self.HandCards) do
      if destructCard == handCard and not destructIndexMap[j] then
        destructIndex[#destructIndex + 1] = j
        destructIndexMap[j] = true
        break
      end
    end
  end
  table.sort(destructIndex, function(a, b)
    return b < a
  end)
  for _, index in ipairs(destructIndex) do
    local destructCard = table.remove(self.HandCards, index)
    if destructCard then
      table.insert(self.DestructCards, destructCard)
    end
  end
  return true
end

function lc_B_GameManager:_CreatePoker(number, suit, buffType)
  local card = PokerCls.New(number, suit)
  if buffType then
    card:ApplyBuff(buffType)
  end
  return card
end

function lc_B_GameManager:CopyPokerToDeck(source)
  local Poker = self:_CreatePoker(source.Number, source.Suit, source.BuffType)
  Poker.BuffValue = source.BuffValue or 0
  Poker.Edition = source.Edition or 0
  Poker.Seal = source.Seal or 0
  self:_AddPokerToDeck(Poker)
  return Poker
end

function lc_B_GameManager:AddPokerToDeck(number, suit, buffType)
  self:_AddPokerToDeck(self:_CreatePoker(number, suit, buffType))
end

function lc_B_GameManager:_AddPokerToDeck(card)
  table.insert(self.DeckCards, card)
  self.DeckCardsNum = #self.DeckCards
  self:_NotifyHologramJokers()
end

function lc_B_GameManager:GetAllDeckCardsCount()
  return #self.DeckCards + #self.HandCards + #self.PlayedCards + #self.DiscardPile
end

function lc_B_GameManager:GetHasDeckCardsCount()
  return #self.DeckCards + #self.HandCards
end

function lc_B_GameManager:_NotifyHologramJokers()
  local EJokerType = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType
  for _, joker in ipairs(self.JokerSlots) do
    if joker.JokerType == EJokerType.Hologram then
      joker:EmitOnCardAddedToDeckEvents(self.LiveEventBus)
    end
  end
end

function lc_B_GameManager:AddPokerToHand(number, suit, buffType)
  table.insert(self.HandCards, self:_CreatePoker(number, suit, buffType))
end

function lc_B_GameManager:ReturnCards()
  local function _moveOrDiscard(srcContainer)
    for i = #srcContainer, 1, -1 do
      local card = srcContainer[i]
      
      table.remove(srcContainer, i)
      if not card.IsBroken then
        table.insert(self.DeckCards, card)
      else
        table.insert(self.DestructCards, card)
      end
    end
  end
  
  _moveOrDiscard(self.HandCards)
  _moveOrDiscard(self.PlayedCards)
  _moveOrDiscard(self.DiscardPile)
end

function lc_B_GameManager:EndRound(scoreAchieved)
  self:_SettleHandCardBuffs()
  self:ReturnCards()
  self._lastScoreAchieved = scoreAchieved or 0
  if self.PlayerEffect ~= nil then
    self.PlayerEffect:EmitOnRoundEndEvents(self.LiveEventBus, self)
  end
  for jokerIndex, joker in ipairs(self.JokerSlots) do
    joker:EmitOnRoundEndEvents(self.LiveEventBus, self, jokerIndex)
  end
  self:FreezeBlindRewardContext()
  self.GMForceRoundGoldReward = 0
  if scoreAchieved >= self.TargetScore then
    self.CurrentRound = self.CurrentRound + 1
    local pveCache = self.PVEFieldCache
    local nextRoundConfig = pveCache and pveCache[self.FieldID] and pveCache[self.FieldID][self.CurrentRound]
    if nextRoundConfig then
      self.TargetScore = nextRoundConfig.GoalPoint
      return true, nextRoundConfig.ShopID or 0
    else
      self.TargetScore = math.floor(self.TargetScore * self.Config.GameConstants.TargetScoreMultiplier)
      return false, 0
    end
  end
  return false, 0
end

function lc_B_GameManager:MarkBlindStart()
  self.MoneyAtBlindStart = self.CurrentMoney
  self.MoneyAtBlindPlaySell = 0
end

function lc_B_GameManager:StartRound()
  if self.PlayerEffect ~= nil then
    self.PlayerEffect:EmitOnRoundStartEvents(self.LiveEventBus, self)
  end
  for _, joker in ipairs(self.JokerSlots) do
    joker:EmitOnRoundStartEvents(self.LiveEventBus, self)
  end
  self:RecalcHandLimit()
  self.HandsRemaining = self:_ComputeInitialHands()
  self.DiscardsRemaining = self:_ComputeInitialDiscards()
end

function lc_B_GameManager:CalcBlindReward(isWin)
  if not isWin then
    return {
      goldDelta = 0,
      moneyProfit = 0,
      handsRemaining = 0,
      roundBonus = 0,
      breakdown = {},
      playerEffectBonus = 0
    }
  end
  local ctx = self._BlindRewardCtx
  if not ctx then
    _SP.Logger.LogWarn("[Balatro] CalcBlindReward called without frozen context, return zeros")
    return {
      goldDelta = 0,
      moneyProfit = 0,
      handsRemaining = 0,
      roundBonus = 0,
      breakdown = {},
      playerEffectBonus = 0
    }
  end
  local constants = self.Config.GameConstants
  local leftHandsReward = constants.LeftHandsReward or 0
  local moneyProfit = math.floor((ctx.currentMoney + ctx.goldCardReward) / (constants.MoneyProfit or 1))
  moneyProfit = math.min(moneyProfit, constants.MoneyPointMax)
  if self.PlayerEffect and not self.PlayerEffect:OnBlindAwardCalcMoneyProfit() then
    moneyProfit = 0
  end
  local playerEffectBonus = ctx.playerEffectBonus or 0
  local jokerReward = 0
  local jokerBreakdown = {}
  for _, jr in ipairs(ctx.jokerRewards) do
    jokerReward = jokerReward + jr.bonus
    jokerBreakdown[#jokerBreakdown + 1] = {
      type = "Joker",
      value = jr.bonus,
      jokerType = jr.jokerType,
      jokerName = jr.jokerName
    }
  end
  local inGameDelta = ctx.currentMoney - ctx.moneyAtBlindStart - ctx.MoneyAtBlindPlaySell
  local handsRemainingValue = leftHandsReward * ctx.handsRemaining
  local rewardDelta = moneyProfit + handsRemainingValue + ctx.roundBonus + ctx.goldCardReward + ctx.gmForceReward + jokerReward + playerEffectBonus
  local breakdown = {
    {
      type = "WinReward",
      value = ctx.roundBonus
    },
    {
      type = "HandsRemaining",
      value = handsRemainingValue,
      hidden = 0 == handsRemainingValue
    },
    {
      type = "Interest",
      value = moneyProfit,
      cap = constants.MoneyPointMax
    },
    {
      type = "CharacterAbility",
      value = playerEffectBonus
    }
  }
  for _, row in ipairs(jokerBreakdown) do
    breakdown[#breakdown + 1] = row
  end
  return {
    goldDelta = rewardDelta + inGameDelta,
    moneyProfit = moneyProfit,
    handsRemaining = ctx.handsRemaining,
    roundBonus = ctx.roundBonus,
    breakdown = breakdown,
    goldCardReward = ctx.goldCardReward,
    playerEffectBonus = playerEffectBonus,
    IgnoreMoney = ctx.IgnoreMoney
  }
end

function lc_B_GameManager:FreezeBlindRewardContext()
  local playerEffectBonus = 0
  if self.PlayerEffect ~= nil then
    playerEffectBonus = playerEffectBonus + (self.PlayerEffect:OnBlindSettle(self) or 0)
  end
  local jokerRewards = {}
  for _, joker in ipairs(self.JokerSlots) do
    if joker.OnBlindSettle then
      local bonus = joker:OnBlindSettle(self) or 0
      if bonus and bonus > 0 then
        local jokerName = joker.Config and joker.Config.CardName or 0
        jokerRewards[#jokerRewards + 1] = {
          bonus = bonus,
          jokerType = joker.JokerType,
          jokerName = jokerName
        }
      end
    end
  end
  self._BlindRewardCtx = {
    currentMoney = self.CurrentMoney,
    moneyAtBlindStart = self.MoneyAtBlindStart or self.CurrentMoney,
    handsRemaining = self.HandsRemaining,
    roundBonus = self.RoundBounus or 0,
    goldCardReward = self._pendingGoldCardReward or 0,
    gmForceReward = self.GMForceRoundGoldReward or 0,
    jokerRewards = jokerRewards,
    playerEffectBonus = playerEffectBonus,
    IgnoreMoney = self.CalcBlindIgnoreMoney,
    MoneyAtBlindPlaySell = self.MoneyAtBlindPlaySell
  }
  self._pendingGoldCardReward = 0
  self.CalcBlindIgnoreMoney = 0
end

function lc_B_GameManager:_SettleHandCardBuffs()
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  local SMC = self.Config
  local goldMoney = SMC.GameConstants.GoldCardMoney or 10
  local total = 0
  local runningMoney = self.CurrentMoney
  for cardIndex, card in ipairs(self.HandCards) do
    if card.BuffType == EBalatroPorkerBuff.GoldCard then
      total = total + goldMoney
      local oldVal = runningMoney
      runningMoney = runningMoney + goldMoney
      self.LiveEventBus:Emit({
        Type = SMC.LiveEventType.MoneyChanged,
        Source = {
          Kind = SMC.LiveEventSourceKind.Buff,
          BuffType = EBalatroPorkerBuff.GoldCard
        },
        OldValue = oldVal,
        NewValue = runningMoney,
        Delta = goldMoney,
        Reason = "GoldCardReward",
        Card = card,
        CardIndex = cardIndex
      })
    end
  end
  if total > 0 then
    _SP.Logger.LogFormat("[Balatro_Info] \230\137\139\231\137\140\228\184\173\233\135\145\231\174\148\231\137\140\229\165\150\229\138\177: +$%d", total)
  end
  self._pendingGoldCardReward = total
end

function lc_B_GameManager:UpgradeHand(handTypeEnum, planetType, cardID)
  if self.HandLevels[handTypeEnum] then
    local oldLevel = self.HandLevels[handTypeEnum] or -1
    self.HandLevels[handTypeEnum] = self.HandLevels[handTypeEnum] + 1
    self.HandLevelsPlanetType = planetType
    local resource = planetType > 0 and 2 or 1
    self:TrackDataReport_Balatro_ResourceChangeCard({
      action_id = self.RunUid,
      card_id = cardID,
      resource_type = resource,
      stage_id = self.FieldID,
      round_id = self.CurrentRound,
      card_character_id = self.PlayerID,
      card_list = tostring(handTypeEnum),
      level_before = oldLevel,
      level = self.HandLevels[handTypeEnum] or 1
    })
    return true
  end
  return false
end

function lc_B_GameManager:_BuildInventory()
  local inventory = {}
  for _, joker in ipairs(self.JokerSlots) do
    table.insert(inventory, {
      item_type = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Joker,
      item_id = joker.Config.ID or 0,
      count = 1,
      edition = joker.Edition or 1,
      is_eternal = joker.IsEternal or false
    })
  end
  local merged = {}
  
  local function tryMergeIntoInventory(entry)
    local key = tostring(entry.item_type) .. "_" .. tostring(entry.item_id)
    local existingIdx = merged[key]
    if existingIdx then
      inventory[existingIdx].count = inventory[existingIdx].count + 1
      _SP.Logger.LogWarn(string.format("[Balatro_Info] _BuildInventory: \229\143\145\231\142\176\233\135\141\229\164\141\229\143\175\229\144\136\229\185\182 item type=%s id=%s count=%d", tostring(entry.item_type), tostring(entry.item_id), inventory[existingIdx].count))
    else
      local idx = #inventory + 1
      merged[key] = idx
      table.insert(inventory, entry)
    end
  end
  
  for _, consumable in ipairs(self.ConsumableSlots) do
    tryMergeIntoInventory({
      item_type = consumable.Type,
      item_id = consumable.Data and consumable.Data.ID or 0,
      count = 1,
      edition = 0,
      is_eternal = false
    })
  end
  for _, planet in ipairs(self.PendingPlanets) do
    tryMergeIntoInventory({
      item_type = planet.Type,
      item_id = planet.Data and planet.Data.ID or 0,
      count = 1,
      edition = 0,
      is_eternal = false
    })
  end
  return inventory
end

function lc_B_GameManager:_BuildHandLevelDiffs()
  local handLevels = {}
  for _type, level in pairs(self.HandLevels) do
    if level and level > 1 then
      table.insert(handLevels, {hand_type = _type, level = level})
    end
  end
  return handLevels
end

function lc_B_GameManager:SellJokerByID(JokerID)
  for index, joker in ipairs(self.JokerSlots) do
    if joker.JokerID == JokerID then
      return self:SellJoker(index)
    end
  end
  return false, 0
end

function lc_B_GameManager:SellJoker(jokerIndex)
  local joker = self.JokerSlots[jokerIndex]
  if not joker then
    return false, 0
  end
  if joker.IsEternal then
    _SP.Logger.LogFormat("[Balatro_Info] \229\176\143\228\184\145\231\137\140[%d]%s \228\184\186\230\176\184\230\129\146\229\176\143\228\184\145\239\188\140\230\151\160\230\179\149\229\148\174\229\135\186", jokerIndex, joker:ToDebugName())
    return false, 0
  end
  local salePrice = joker:GetSalePrice()
  joker:EmitOnRemoveFromHandEvents(self.LiveEventBus, self)
  table.remove(self.JokerSlots, jokerIndex)
  self:RecalcMaxJokerSlots()
  for _, j in ipairs(self.JokerSlots) do
    j:EmitOnSomethingSellEvents(self.LiveEventBus, self)
  end
  local oldMoney = self.CurrentMoney
  self.CurrentMoney = self.CurrentMoney + salePrice
  self.MoneyAtBlindPlaySell = self.MoneyAtBlindPlaySell + salePrice
  local SMC = self.Config
  self.LiveEventBus:Emit({
    Type = SMC.LiveEventType.MoneyChanged,
    Source = {
      Kind = SMC.LiveEventSourceKind.System,
      Tag = "SellJoker"
    },
    OldValue = oldMoney,
    NewValue = self.CurrentMoney,
    Delta = salePrice,
    Reason = "SellJoker"
  })
  _SP.Logger.LogFormat("[Balatro_Info] \229\135\186\229\148\174\229\176\143\228\184\145\231\137\140[%d]%s\239\188\140\232\142\183\229\190\151 $%d", jokerIndex, joker:ToDebugName(), salePrice)
  return true, salePrice
end

function lc_B_GameManager:SellConsumable(slotIndex)
  local item = self.ConsumableSlots[slotIndex]
  if not item then
    return false, 0
  end
  local salePrice = item.Data.Sale or 0
  table.remove(self.ConsumableSlots, slotIndex)
  for _, j in ipairs(self.JokerSlots) do
    j:EmitOnSomethingSellEvents(self.LiveEventBus, self)
  end
  local oldMoney = self.CurrentMoney
  self.CurrentMoney = self.CurrentMoney + salePrice
  self.MoneyAtBlindPlaySell = self.MoneyAtBlindPlaySell + salePrice
  local SMC = self.Config
  self.LiveEventBus:Emit({
    Type = SMC.LiveEventType.MoneyChanged,
    Source = {
      Kind = SMC.LiveEventSourceKind.System,
      Tag = "SellConsumable"
    },
    OldValue = oldMoney,
    NewValue = self.CurrentMoney,
    Delta = salePrice,
    Reason = "SellConsumable"
  })
  _SP.Logger.LogFormat("[Balatro_Info] \229\135\186\229\148\174\230\182\136\232\128\151\229\147\129[%s] %s\239\188\140\232\142\183\229\190\151 $%d", item.Type, tostring(item.Data.TarotType or item.Data.PlanetType), salePrice)
  return true, salePrice
end

local function _IsCardModified(card)
  return card.BuffType ~= nil or 0 ~= card.BuffValue or 0 ~= card.Edition or 0 ~= card.Seal or 0 ~= card.ExtraBonus
end

local function _SerializeCard(card)
  return {
    number = card.Number,
    suit = card.Suit,
    buff_type = card.BuffType or 0,
    buff_value = card.BuffValue,
    edition = card.Edition,
    seal = card.Seal,
    extra_bonus = card.ExtraBonus
  }
end

function lc_B_GameManager:_BuildDeckDiff()
  if self.CustomDeckID ~= nil and self.CustomDeckID > 0 then
    return {}
  end
  local fullDeckCards = self.FullDeckCards or {}
  local fullDeckCardSet = {}
  for _, card in ipairs(fullDeckCards) do
    fullDeckCardSet[card] = true
  end
  local activeCardSet = {}
  local added = {}
  local modified = {}
  local containers = {
    self.DeckCards,
    self.HandCards,
    self.PlayedCards,
    self.DiscardPile
  }
  for _, container in ipairs(containers) do
    for _, card in ipairs(container or {}) do
      if not activeCardSet[card] then
        activeCardSet[card] = true
        if fullDeckCardSet[card] then
          if _IsCardModified(card) then
            modified[#modified + 1] = _SerializeCard(card)
          end
        else
          added[#added + 1] = _SerializeCard(card)
        end
      end
    end
  end
  local removed = {}
  for _, card in ipairs(fullDeckCards) do
    if not activeCardSet[card] then
      removed[#removed + 1] = {
        number = card.Number,
        suit = card.Suit
      }
    end
  end
  return {
    added = added,
    removed = removed,
    modified = modified
  }
end

function lc_B_GameManager:_BuildJokerMods()
  local mods = {}
  for i, joker in ipairs(self.JokerSlots) do
    local mm = math.floor((joker.MultMultiplier or 1.0) * 1000 + 0.5)
    local customState
    if joker.SerializeCustomState then
      customState = joker:SerializeCustomState()
    end
    table.insert(mods, {
      slot_index = i,
      joker_id = joker.JokerID or 0,
      chips = joker.Chips or 0,
      mult = joker.Mult or 0,
      mult_multiplier = mm,
      money = joker.Money or 0,
      custom_state = customState or {}
    })
  end
  return mods
end

function lc_B_GameManager:BuildSnapshot()
  local editionCardsArr = {}
  for edition, count in pairs(self.EditionCards or {}) do
    table.insert(editionCardsArr, {edition = edition, count = count})
  end
  local usedPlanetTypesArr = {}
  for type, count in pairs(self.UsedPlanetTypes or {}) do
    table.insert(usedPlanetTypesArr, {type = type, count = count})
  end
  local snapshot = {
    deck_diff = self:_BuildDeckDiff(),
    joker_mods = self:_BuildJokerMods(),
    hand_levels = self:_BuildHandLevelDiffs(),
    played_hands = self.PlayedHands,
    edition_cards = editionCardsArr,
    max_hand_score = self.MaxHandScore,
    total_played = self.TotalCardsPlayed or 0,
    total_discarded = self.TotalCardsDiscarded or 0,
    used_planet = usedPlanetTypesArr
  }
  return _SP.pb.encode(SM_Balatro_ClientProto.SnapshotProtoMessage, snapshot)
end

function lc_B_GameManager:_ApplyDeckDiff(deckDiff)
  if not deckDiff then
    return
  end
  if self.FullDeckCards and #self.FullDeckCards > 0 then
    self.FormalDeckCards = _SP.CopyTable(self.FullDeckCards, {})
  else
    self.FormalDeckCards = {}
    local constants = self.Config.GameConstants
    for suit = 1, constants.PokerSuitCount do
      for number = 1, constants.PokerNumberCount do
        table.insert(self.FormalDeckCards, PokerCls.New(number, suit))
      end
    end
    self.FullDeckCards = _SP.CopyTable(self.FormalDeckCards, {})
    _SP.Logger.LogWarn("lc_B_GameManager:_ApplyDeckDiff FullDeckCards is nil! Rebuild DeckCards")
  end
  local deck = self.FormalDeckCards
  local removedList = deckDiff.removed
  if removedList then
    for _, entry in ipairs(removedList) do
      local rn, rs = entry.number, entry.suit
      for i = #deck, 1, -1 do
        if deck[i].Number == rn and deck[i].Suit == rs then
          table.remove(deck, i)
          break
        end
      end
    end
  end
  local modifiedList = deckDiff.modified
  if modifiedList then
    local modifiedCandidates = _SP.CopyTable(deck, {})
    for _, entry in ipairs(modifiedList) do
      local mn, ms = entry.number, entry.suit
      for i, card in ipairs(modifiedCandidates) do
        if card.Number == mn and card.Suit == ms then
          card.BuffType = 0 ~= entry.buff_type and entry.buff_type or nil
          card.BuffValue = entry.buff_value or 0
          card.Edition = entry.edition or 0
          card.Seal = entry.seal or 0
          card.ExtraBonus = entry.extra_bonus or 0
          table.remove(modifiedCandidates, i)
          break
        end
      end
    end
  end
  local addedList = deckDiff.added
  if addedList then
    for _, entry in ipairs(addedList) do
      local card = PokerCls.New(entry.number, entry.suit)
      card.BuffType = 0 ~= entry.buff_type and entry.buff_type or nil
      card.BuffValue = entry.buff_value or 0
      card.Edition = entry.edition or 0
      card.Seal = entry.seal or 0
      card.ExtraBonus = entry.extra_bonus or 0
      table.insert(deck, card)
    end
  end
end

function lc_B_GameManager:_ApplyJokerMods(jokerMods)
  if not jokerMods or 0 == #jokerMods then
    return
  end
  local available = {}
  for _, joker in ipairs(self.JokerSlots) do
    local id = joker.JokerID or 0
    available[id] = available[id] or {}
    table.insert(available[id], joker)
  end
  table.sort(jokerMods, function(a, b)
    return (a.slot_index or 0) < (b.slot_index or 0)
  end)
  local newSlots = {}
  for _, entry in ipairs(jokerMods) do
    local id = entry.joker_id or 0
    local bucket = available[id]
    local joker = bucket and table.remove(bucket, 1)
    if joker then
      if 0 ~= entry.chips then
        joker.Chips = entry.chips
      end
      if 0 ~= entry.mult then
        joker.Mult = entry.mult
      end
      if 0 ~= entry.mult_multiplier and entry.mult_multiplier ~= 1000 then
        joker.MultMultiplier = entry.mult_multiplier / 1000
      end
      if 0 ~= entry.money then
        joker.Money = entry.money
      end
      if entry.custom_state and #entry.custom_state > 0 and joker.DeserializeCustomState then
        joker:DeserializeCustomState(entry.custom_state)
      end
      table.insert(newSlots, joker)
    else
      _SP.Logger.LogWarn("[Balatro_Info] _ApplyJokerMods: \230\137\190\228\184\141\229\136\176 joker_id=%s \229\140\185\233\133\141\233\161\185", tostring(id))
    end
  end
  for _, bucket in pairs(available) do
    for _, leftover in ipairs(bucket) do
      table.insert(newSlots, leftover)
    end
  end
  self.JokerSlots = newSlots
end

function lc_B_GameManager:ApplySnapshot(snapshotBytes)
  if not snapshotBytes or "" == snapshotBytes then
    return
  end
  local snapshot = _SP.pb.decode(SM_Balatro_ClientProto.SnapshotProtoMessage, snapshotBytes)
  if not snapshot then
    return
  end
  self:_ApplyJokerMods(snapshot.joker_mods)
  self:_ApplyDeckDiff(snapshot.deck_diff)
  local handLevels = snapshot.hand_levels
  if handLevels then
    for _, entry in ipairs(handLevels) do
      if entry.hand_type and entry.level then
        self.HandLevels[entry.hand_type] = entry.level
      end
    end
  end
  self.PlayedHands = snapshot.played_hands or {}
  self.EditionCards = {}
  if snapshot.edition_cards then
    for _, entry in ipairs(snapshot.edition_cards) do
      if entry.edition and entry.count then
        self.EditionCards[entry.edition] = entry.count
      end
    end
  end
  self.UsedPlanetTypes = {}
  if snapshot.used_planet then
    for _, entry in ipairs(snapshot.used_planet) do
      if entry.type and entry.count then
        self.UsedPlanetTypes[entry.type] = entry.count
      end
    end
  end
  self.MaxHandScore = snapshot.max_hand_score or 0
  if snapshot.total_played and snapshot.total_played > 0 then
    self.TotalCardsPlayed = snapshot.total_played
  end
  if snapshot.total_discarded and snapshot.total_discarded > 0 then
    self.TotalCardsDiscarded = snapshot.total_discarded
  end
end

function lc_B_GameManager:TrackDataReport_Balatro_ResourceChangeCard(Params)
  if not _SP.TrackSystem then
    return
  end
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = tonumber(Params.action_id) or 0
  event_data.card_id = tonumber(Params.card_id)
  event_data.resource_type = tonumber(Params.resource_type)
  event_data.stage_id = tonumber(Params.stage_id)
  event_data.round_id = tonumber(Params.round_id)
  event_data.card_character_id = tonumber(Params.card_character_id)
  event_data.card_list = tostring(Params.card_list)
  event_data.level_before = tonumber(Params.level_before)
  event_data.level = tonumber(Params.level)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Game_Card_Play, config.SubCategoryType.Resource_Change_Card, event_data)
end

function lc_B_GameManager:SetCurrentMoney(addMoney, resource)
  self.CurrentMoney = self.CurrentMoney + addMoney
  if "LuckyCard" == resource then
    self.CalcBlindIgnoreMoney = self.CalcBlindIgnoreMoney + addMoney
  end
end

return lc_B_GameManager
