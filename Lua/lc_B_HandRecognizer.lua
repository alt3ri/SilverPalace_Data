local lc_B_HandRecognizer = {}
local EBalatroPorkerHand = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerHand
local _minCardNumCache

local function _BuildMinCardNumMap()
  if _minCardNumCache then
    return _minCardNumCache
  end
  _minCardNumCache = {}
  local handCfgs = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroHandsTable)
  if handCfgs then
    for _, cfg in pairs(handCfgs) do
      if cfg.Type and cfg.MinumCardNum then
        _minCardNumCache[cfg.Type] = cfg.MinumCardNum
      end
    end
  end
  return _minCardNumCache
end

local function _GetNumber(Card)
  if not Card then
    return 0
  end
  if not Card.Number or Card:IsStoneCard() then
    return -1
  elseif 0 == Card.Number then
    return -1
  else
    return Card.Number
  end
end

function lc_B_HandRecognizer.GetMinCardNum(handType, fallback)
  local map = _BuildMinCardNumMap()
  return map[handType] or fallback
end

function lc_B_HandRecognizer.HasVisionJoker(jokers)
  if not jokers or 0 == #jokers then
    return false
  end
  local EJokerType = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType
  local visionType = EJokerType and EJokerType.Vision
  if not visionType then
    return false
  end
  for _, joker in ipairs(jokers) do
    if joker.JokerType == visionType then
      return true
    end
  end
  return false
end

function lc_B_HandRecognizer.IsCardConsideredFace(card, jokers)
  if card and card.IsFaceCard and card:IsFaceCard() then
    return true
  end
  return lc_B_HandRecognizer.HasVisionJoker(jokers)
end

function lc_B_HandRecognizer.HasSplashJoker(jokers)
  if not jokers or 0 == #jokers then
    return false
  end
  local EJokerType = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType
  local splashType = EJokerType and EJokerType.Splash
  if not splashType then
    return false
  end
  for _, joker in ipairs(jokers) do
    if joker.JokerType == splashType then
      return true
    end
  end
  return false
end

function lc_B_HandRecognizer.RecognizeHand(config, cards, jokers)
  if 0 == #cards then
    return nil, {}, {}, {}
  end
  local modifiedRules = lc_B_HandRecognizer.GetModifiedRules(jokers)
  local handType, primaryHandCards = lc_B_HandRecognizer.DetectPrimaryHand(config, cards, modifiedRules)
  if not handType then
    return nil, {}, {}, {}
  end
  local allHandTypes = lc_B_HandRecognizer.GetAllContainedHandTypes(config, primaryHandCards, modifiedRules)
  if 0 == #allHandTypes then
    allHandTypes = {handType}
  end
  local origIdxByCard = {}
  for i, c in ipairs(cards) do
    origIdxByCard[c] = i
  end
  local scoringCards = primaryHandCards
  if lc_B_HandRecognizer.HasSplashJoker(jokers) then
    scoringCards = cards
  else
    local selected = {}
    for _, c in ipairs(scoringCards) do
      selected[c] = true
    end
    for _, c in ipairs(cards) do
      if c.IsStoneCard and c:IsStoneCard() then
        selected[c] = true
      end
    end
    local reordered = {}
    for _, c in ipairs(cards) do
      if selected[c] then
        table.insert(reordered, c)
      end
    end
    scoringCards = reordered
  end
  local scoringCardOrigIndices = {}
  for _, c in ipairs(scoringCards) do
    scoringCardOrigIndices[#scoringCardOrigIndices + 1] = origIdxByCard[c]
  end
  return handType, scoringCards, allHandTypes, scoringCardOrigIndices
end

function lc_B_HandRecognizer.DetectPrimaryHand(config, cards, modifiedRules)
  local result, scoringCards = nil, {}
  result, scoringCards = lc_B_HandRecognizer.CheckStraightFlush(config, cards, modifiedRules)
  if result then
    return result, scoringCards
  end
  result, scoringCards = lc_B_HandRecognizer.CheckFourOfAKind(config, cards, modifiedRules)
  if result then
    return result, scoringCards
  end
  result, scoringCards = lc_B_HandRecognizer.CheckFullHouse(config, cards, modifiedRules)
  if result then
    return result, scoringCards
  end
  result, scoringCards = lc_B_HandRecognizer.CheckFlush(config, cards, modifiedRules)
  if result then
    return result, scoringCards
  end
  result, scoringCards = lc_B_HandRecognizer.CheckStraight(config, cards, modifiedRules)
  if result then
    return result, scoringCards
  end
  result, scoringCards = lc_B_HandRecognizer.CheckThreeOfAKind(config, cards, modifiedRules)
  if result then
    return result, scoringCards
  end
  result, scoringCards = lc_B_HandRecognizer.CheckTwoPair(config, cards, modifiedRules)
  if result then
    return result, scoringCards
  end
  result, scoringCards = lc_B_HandRecognizer.CheckPair(config, cards, modifiedRules)
  if result then
    return result, scoringCards
  end
  return lc_B_HandRecognizer.CheckHighCard(config, cards, modifiedRules)
end

function lc_B_HandRecognizer.GetAllContainedHandTypes(config, scoringCards, rules)
  local result = {}
  local checkers = {
    lc_B_HandRecognizer.CheckStraightFlush,
    lc_B_HandRecognizer.CheckFourOfAKind,
    lc_B_HandRecognizer.CheckFullHouse,
    lc_B_HandRecognizer.CheckFlush,
    lc_B_HandRecognizer.CheckStraight,
    lc_B_HandRecognizer.CheckThreeOfAKind,
    lc_B_HandRecognizer.CheckTwoPair,
    lc_B_HandRecognizer.CheckPair
  }
  for _, checker in ipairs(checkers) do
    local handType = checker(config, scoringCards, rules)
    if handType then
      table.insert(result, handType)
    end
  end
  return result
end

function lc_B_HandRecognizer.GetModifiedRules(jokers)
  local result = {
    fourFingerFlush = false,
    blurredSuits = false,
    shortcut = false
  }
  if not jokers or 0 == #jokers then
    return result
  end
  for _, joker in ipairs(jokers) do
    if joker.JokerType == _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.FourFinger then
      result.fourFingerFlush = true
    elseif joker.JokerType == _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.BlurredJoker then
      result.blurredSuits = true
    elseif joker.JokerType == _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Shortcut then
      result.shortcut = true
    end
  end
  return result
end

function lc_B_HandRecognizer.CheckFlushFive(config, cards, rules)
  local minCards = lc_B_HandRecognizer.GetMinCardNum(EBalatroPorkerHand.FlushFive, 5)
  if minCards > #cards then
    return nil, {}
  end
  local countMap = lc_B_HandRecognizer.GetNumberCountMap(cards)
  for number, count in pairs(countMap) do
    if count >= minCards then
      local result = lc_B_HandRecognizer.GetCardsWithNumber(cards, number, minCards)
      if lc_B_HandRecognizer.IsSameSuit(result, rules) then
        return EBalatroPorkerHand.FlushFive, result
      end
    end
  end
  return nil, {}
end

function lc_B_HandRecognizer.CheckFlushHouse(config, cards, rules)
  local minCards = lc_B_HandRecognizer.GetMinCardNum(EBalatroPorkerHand.FlushHouse, 5)
  if minCards > #cards then
    return nil, {}
  end
  local countMap = lc_B_HandRecognizer.GetNumberCountMap(cards)
  local threeNumber, twoNumber
  for number, count in pairs(countMap) do
    if 3 == count then
      threeNumber = number
    end
    if 2 == count then
      twoNumber = number
    end
  end
  if threeNumber and twoNumber then
    local result = {}
    for _, card in ipairs(cards) do
      if _GetNumber(card) == threeNumber or _GetNumber(card) == twoNumber then
        table.insert(result, card)
      end
    end
    if minCards <= #result and lc_B_HandRecognizer.IsSameSuit(result, rules) then
      return EBalatroPorkerHand.FlushHouse, result
    end
  end
  return nil, {}
end

function lc_B_HandRecognizer.CheckFiveOfAKind(config, cards, rules)
  local minCards = lc_B_HandRecognizer.GetMinCardNum(EBalatroPorkerHand.FiveOfAKind, 5)
  if minCards > #cards then
    return nil, {}
  end
  local countMap = lc_B_HandRecognizer.GetNumberCountMap(cards)
  for number, count in pairs(countMap) do
    if count >= minCards then
      return EBalatroPorkerHand.FiveOfAKind, lc_B_HandRecognizer.GetCardsWithNumber(cards, number, minCards)
    end
  end
  return nil, {}
end

function lc_B_HandRecognizer.CheckRoyalFlush(config, cards, rules)
  local minCards = lc_B_HandRecognizer.GetMinCardNum(EBalatroPorkerHand.RoyalFlush, 5)
  if rules.fourFingerFlush then
    minCards = math.min(minCards, 4)
  end
  if minCards > #cards then
    return nil, {}
  end
  local isStraight, result = lc_B_HandRecognizer.CheckIsStraight(cards, rules)
  if isStraight and lc_B_HandRecognizer.IsSameSuit(result, rules, minCards) then
    local hasTen = false
    local hasAce = false
    for _, card in ipairs(result) do
      if 1 == _GetNumber(card) then
        hasAce = true
      end
      if 10 == _GetNumber(card) then
        hasTen = true
      end
    end
    if hasTen and hasAce then
      return EBalatroPorkerHand.RoyalFlush, result
    end
  end
  return nil, {}
end

function lc_B_HandRecognizer.CheckStraightFlush(config, cards, rules)
  local minCards = lc_B_HandRecognizer.GetMinCardNum(EBalatroPorkerHand.StraightFlush, 5)
  if rules.fourFingerFlush then
    minCards = math.min(minCards, 4)
  end
  if minCards > #cards then
    return nil, {}
  end
  local isStraight, result = lc_B_HandRecognizer.CheckIsStraight(cards, rules)
  if isStraight and lc_B_HandRecognizer.IsSameSuit(result, rules, minCards) then
    return EBalatroPorkerHand.StraightFlush, result
  end
  return nil, {}
end

function lc_B_HandRecognizer.CheckFourOfAKind(config, cards, rules)
  local minCards = lc_B_HandRecognizer.GetMinCardNum(EBalatroPorkerHand.FourOfAKind, 4)
  if minCards > #cards then
    return nil, {}
  end
  local countMap = lc_B_HandRecognizer.GetNumberCountMap(cards)
  for number, count in pairs(countMap) do
    if count >= minCards then
      local result = lc_B_HandRecognizer.GetCardsWithNumber(cards, number, minCards)
      return EBalatroPorkerHand.FourOfAKind, result
    end
  end
  return nil, {}
end

function lc_B_HandRecognizer.CheckFullHouse(config, cards, rules)
  local minCards = lc_B_HandRecognizer.GetMinCardNum(EBalatroPorkerHand.FullHouse, 5)
  if minCards > #cards then
    return nil, {}
  end
  local countMap = lc_B_HandRecognizer.GetNumberCountMap(cards)
  local threeNumber, twoNumber
  for number, count in pairs(countMap) do
    if 3 == count then
      threeNumber = number
    end
    if 2 == count then
      twoNumber = number
    end
  end
  if threeNumber and twoNumber then
    local result = {}
    for _, card in ipairs(cards) do
      if _GetNumber(card) == threeNumber or _GetNumber(card) == twoNumber then
        table.insert(result, card)
      end
    end
    return EBalatroPorkerHand.FullHouse, result
  end
  return nil, {}
end

function lc_B_HandRecognizer.CheckFlush(config, cards, rules)
  local minCards = lc_B_HandRecognizer.GetMinCardNum(EBalatroPorkerHand.Flush, 5)
  if rules.fourFingerFlush then
    minCards = math.min(minCards, 4)
  end
  if minCards > #cards then
    return nil, {}
  end
  local ok, suitCards = lc_B_HandRecognizer.IsSameSuit(cards, rules, minCards)
  if ok then
    return EBalatroPorkerHand.Flush, suitCards
  end
  return nil, {}
end

function lc_B_HandRecognizer.CheckStraight(config, cards, rules)
  local minCards = lc_B_HandRecognizer.GetMinCardNum(EBalatroPorkerHand.Straight, 5)
  if rules.fourFingerFlush then
    minCards = math.min(minCards, 4)
  end
  if minCards > #cards then
    return nil, {}
  end
  local isStraight, result = lc_B_HandRecognizer.CheckIsStraight(cards, rules)
  if isStraight then
    return EBalatroPorkerHand.Straight, result
  end
  return nil, {}
end

function lc_B_HandRecognizer.CheckThreeOfAKind(config, cards, rules)
  local minCards = lc_B_HandRecognizer.GetMinCardNum(EBalatroPorkerHand.ThreeOfAKind, 3)
  if minCards > #cards then
    return nil, {}
  end
  local countMap = lc_B_HandRecognizer.GetNumberCountMap(cards)
  for number, count in pairs(countMap) do
    if count >= minCards then
      local result = lc_B_HandRecognizer.GetCardsWithNumber(cards, number, minCards)
      return EBalatroPorkerHand.ThreeOfAKind, result
    end
  end
  return nil, {}
end

function lc_B_HandRecognizer.CheckTwoPair(config, cards, rules)
  local minCards = lc_B_HandRecognizer.GetMinCardNum(EBalatroPorkerHand.TwoPair, 4)
  if minCards > #cards then
    return nil, {}
  end
  local countMap = lc_B_HandRecognizer.GetNumberCountMap(cards)
  local pairs_result = {}
  for number, count in pairs(countMap) do
    if count >= 2 then
      table.insert(pairs_result, number)
    end
  end
  if #pairs_result >= 2 then
    local result = {}
    for i = 1, 2 do
      local pairCards = lc_B_HandRecognizer.GetCardsWithNumber(cards, pairs_result[i], 2)
      for _, card in ipairs(pairCards) do
        table.insert(result, card)
      end
    end
    return EBalatroPorkerHand.TwoPair, result
  end
  return nil, {}
end

function lc_B_HandRecognizer.CheckPair(config, cards, rules)
  local minCards = lc_B_HandRecognizer.GetMinCardNum(EBalatroPorkerHand.Pair, 2)
  if minCards > #cards then
    return nil, {}
  end
  local countMap = lc_B_HandRecognizer.GetNumberCountMap(cards)
  for number, count in pairs(countMap) do
    if count >= minCards then
      local result = lc_B_HandRecognizer.GetCardsWithNumber(cards, number, minCards)
      return EBalatroPorkerHand.Pair, result
    end
  end
  return nil, {}
end

function lc_B_HandRecognizer.CheckHighCard(config, cards, rules)
  local minCards = lc_B_HandRecognizer.GetMinCardNum(EBalatroPorkerHand.HighCard, 1)
  if minCards > #cards then
    return nil, {}
  end
  local result = cards[1]
  for _, card in ipairs(cards) do
    if 1 == _GetNumber(card) then
      result = card
      break
    end
    if _GetNumber(card) > _GetNumber(result) then
      result = card
    end
  end
  return EBalatroPorkerHand.HighCard, {result}
end

function lc_B_HandRecognizer.GetNumberCountMap(cards)
  local result = {}
  for _, card in ipairs(cards) do
    local number = _GetNumber(card)
    if nil ~= number and number > 0 then
      local count = (result[number] or 0) + 1
      result[number] = math.min(count, 5)
    end
  end
  return result
end

function lc_B_HandRecognizer.GetCardsWithNumber(cards, number, maxCount)
  local result = {}
  for _, card in ipairs(cards) do
    if _GetNumber(card) == number then
      table.insert(result, card)
      if maxCount and maxCount <= #result then
        break
      end
    end
  end
  return result
end

function lc_B_HandRecognizer.IsSameSuit(cards, rules, minCount)
  if 0 == #cards then
    return false, {}
  end
  local EBalatroPorkerSuit = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit
  local suitGroups = {}
  local wildcardCards = {}
  local totalSuited = 0
  for _, card in ipairs(cards) do
    if card:IsStoneCard() then
    elseif 0 == card.Suit or card:SuitDismissed() then
      table.insert(wildcardCards, card)
    else
      local key
      if rules.blurredSuits then
        key = (card.Suit == EBalatroPorkerSuit.Hearts or card.Suit == EBalatroPorkerSuit.Spades) and 1 or 2
      else
        key = card.Suit
      end
      suitGroups[key] = suitGroups[key] or {}
      table.insert(suitGroups[key], card)
      totalSuited = totalSuited + 1
    end
  end
  local bestGroup, bestCount = nil, 0
  for _, g in pairs(suitGroups) do
    if bestCount < #g then
      bestGroup = g
      bestCount = #g
    end
  end
  
  local function buildResult()
    local r = {}
    if bestGroup then
      for _, c in ipairs(bestGroup) do
        table.insert(r, c)
      end
    end
    for _, c in ipairs(wildcardCards) do
      table.insert(r, c)
    end
    return r
  end
  
  if minCount then
    if minCount <= bestCount + #wildcardCards then
      return true, buildResult()
    end
    return false, {}
  else
    if bestCount == totalSuited then
      if 0 == totalSuited then
        return true, wildcardCards
      end
      return true, buildResult()
    end
    return false, {}
  end
end

local function _GreedyScan(sortedCards, minCards, maxGap)
  if minCards > #sortedCards then
    return false, {}
  end
  local current = {
    sortedCards[1]
  }
  local best = current
  for i = 2, #sortedCards do
    local prev = current[#current]
    local curr = sortedCards[i]
    local gap = _GetNumber(curr) - _GetNumber(prev)
    if gap >= 1 and maxGap >= gap then
      table.insert(current, curr)
      if #current > #best then
        best = current
      end
    elseif maxGap < gap then
      current = {curr}
    end
  end
  if minCards <= #best then
    local out = {}
    for _, c in ipairs(best) do
      table.insert(out, c)
    end
    return true, out
  end
  return false, {}
end

function lc_B_HandRecognizer.CheckIsStraight(cards, rules)
  local minCards = lc_B_HandRecognizer.GetMinCardNum(EBalatroPorkerHand.Straight, 5)
  if rules.fourFingerFlush then
    minCards = math.min(minCards, 4)
  end
  if minCards > #cards then
    return false, {}
  end
  local maxGap = rules.shortcut and 2 or 1
  local sortedLow = {}
  for _, card in ipairs(cards) do
    table.insert(sortedLow, card)
  end
  table.sort(sortedLow, function(a, b)
    return _GetNumber(a) < _GetNumber(b)
  end)
  local ok1, result1 = _GreedyScan(sortedLow, minCards, maxGap)
  local hasAce = false
  for _, card in ipairs(cards) do
    if 1 == _GetNumber(card) then
      hasAce = true
      break
    end
  end
  local ok2, result2 = false, {}
  if hasAce then
    local sortedHigh = {}
    for _, card in ipairs(cards) do
      table.insert(sortedHigh, card)
    end
    table.sort(sortedHigh, function(a, b)
      local na = _GetNumber(a)
      if 1 == na then
        na = 14
      end
      local nb = _GetNumber(b)
      if 1 == nb then
        nb = 14
      end
      return na < nb
    end)
    
    local function _num(c)
      local n = _GetNumber(c)
      if 1 == n then
        return 14
      end
      return n
    end
    
    local current = {
      sortedHigh[1]
    }
    local best = current
    for i = 2, #sortedHigh do
      local prev = current[#current]
      local curr = sortedHigh[i]
      local gap = _num(curr) - _num(prev)
      if gap >= 1 and maxGap >= gap then
        table.insert(current, curr)
        if #current > #best then
          best = current
        end
      elseif maxGap < gap then
        current = {curr}
      end
    end
    if minCards <= #best then
      local out = {}
      for _, c in ipairs(best) do
        table.insert(out, c)
      end
      ok2, result2 = true, out
    end
  end
  local result
  if ok1 and ok2 then
    result = #result1 >= #result2 and result1 or result2
  elseif ok1 then
    result = result1
  elseif ok2 then
    result = result2
  end
  if not result then
    return false, {}
  end
  if rules.fourFingerFlush then
    local EBalatroPorkerSuit = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit
    local effectiveSuit, suitCount = {}, {}
    for _, card in ipairs(cards) do
      if card:IsStoneCard() then
        effectiveSuit[card] = -1
      elseif 0 == card.Suit or card:SuitDismissed() then
        effectiveSuit[card] = math.huge
      else
        local key = card.Suit
        if rules.blurredSuits then
          key = (key == EBalatroPorkerSuit.Hearts or key == EBalatroPorkerSuit.Spades) and 1 or 2
        end
        effectiveSuit[card] = key
        suitCount[key] = (suitCount[key] or 0) + 1
      end
    end
    local inResult = {}
    for _, card in ipairs(result) do
      inResult[card] = true
    end
    for _, candidate in ipairs(cards) do
      if not inResult[candidate] then
        for i = 1, #result do
          if _GetNumber(result[i]) == _GetNumber(candidate) then
            local candidateSuit, currentSuit = effectiveSuit[candidate], effectiveSuit[result[i]]
            local candidateWeight = suitCount[candidateSuit] or candidateSuit
            local currentWeight = suitCount[currentSuit] or currentSuit
            if candidateWeight > currentWeight then
              inResult[result[i]] = nil
              inResult[candidate] = true
              result[i] = candidate
            end
            break
          end
        end
      end
    end
  end
  return true, result
end

function lc_B_HandRecognizer.CheckNormalStraight(sortedCards, minCards)
  return _GreedyScan(sortedCards, minCards, 1)
end

function lc_B_HandRecognizer.CheckStraightWithGap(sortedCards, minCards)
  return _GreedyScan(sortedCards, minCards, 2)
end

return lc_B_HandRecognizer
