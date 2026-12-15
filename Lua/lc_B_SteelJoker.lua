local lc_B_SteelJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

local function _parseParamValue(v)
  if nil == v then
    return nil
  end
  local text = tostring(v):match("^%s*(.-)%s*$")
  return tonumber(text)
end

function lc_B_SteelJoker:InitializeByType()
  self.BuffTypeSet = {}
  for _, buffType in ipairs(self.Config and self.Config.Param1 or {}) do
    local parsed = _parseParamValue(buffType)
    if parsed then
      self.BuffTypeSet[parsed] = true
    end
  end
  local param1 = self.Config and self.Config.Param or {}
  self.TriggerCount = _parseParamValue(param1[1]) or 1
  self.MultPerCard = _parseParamValue(param1[2]) or 0
end

function lc_B_SteelJoker:_CountBuffCardsInFullDeck(gm)
  if not gm then
    return 0
  end
  local count = 0
  local containers = {
    gm.DeckCards,
    gm.HandCards,
    gm.PlayedCards,
    gm.DiscardPile
  }
  local buffTypeSet = self.BuffTypeSet or {}
  for _, cards in ipairs(containers) do
    for _, card in ipairs(cards or {}) do
      local buffType = card.BuffType
      if buffType and buffTypeSet[buffType] then
        count = count + 1
      end
    end
  end
  return count
end

function lc_B_SteelJoker:OnJokerMultMul(ctx)
  if (self.TriggerCount or 0) <= 0 then
    return 1.0
  end
  local count = self:_CountBuffCardsInFullDeck(ctx and ctx.gameManager)
  local times = math.floor(count / self.TriggerCount)
  if times <= 0 then
    return 1.0
  end
  return 1 + times * (self.MultPerCard or 0)
end

function lc_B_SteelJoker:_BuildTipDescEntries(gameManager, TipKey)
  if (self.TriggerCount or 0) <= 0 then
    return {
      {
        key = TipKey.MultMultiplier,
        attr = "MultMultiplier",
        value = 1.0
      }
    }
  end
  local count = self:_CountBuffCardsInFullDeck(gameManager)
  local times = math.floor(count / self.TriggerCount)
  local mul = 1 + times * (self.MultPerCard or 0)
  return {
    {
      key = TipKey.MultMultiplier,
      attr = "MultMultiplier",
      value = mul
    }
  }
end

return lc_B_SteelJoker
