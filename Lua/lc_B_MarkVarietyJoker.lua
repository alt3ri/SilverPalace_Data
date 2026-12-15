local lc_B_MarkVarietyJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_MarkVarietyJoker:InitializeByType()
  self.GrowthMult = self.Params[1] or 0
  self.MultMultiplier = 0
end

function lc_B_MarkVarietyJoker:OnJokerMultMul(ctx)
  local gm = ctx.gameManager
  local hasBuffType = {}
  local hasBuffCount = 0
  
  local function countInList(list)
    if not list then
      return
    end
    for _, card in ipairs(list) do
      if card and card.BuffType and card.BuffType > 0 and not hasBuffType[card.BuffType] then
        hasBuffType[card.BuffType] = 1
        hasBuffCount = hasBuffCount + 1
      end
    end
  end
  
  if nil ~= gm then
    countInList(gm.DeckCards)
    countInList(gm.HandCards)
    countInList(gm.DiscardPile)
    countInList(gm.PlayedCards)
  end
  if hasBuffCount > 0 then
    self.MultMultiplier = 1 + hasBuffCount * self.GrowthMult
    return self.MultMultiplier
  end
  return 1.0
end

function lc_B_MarkVarietyJoker:_BuildTipDescEntries(gameManager, TipKey)
  local hasBuffType = {}
  local hasBuffCount = 0
  
  local function countInList(list)
    if not list then
      return
    end
    for _, card in ipairs(list) do
      if card.BuffType and card.BuffType > 0 and not hasBuffType[card.BuffType] then
        hasBuffType[card.BuffType] = 1
        hasBuffCount = hasBuffCount + 1
      end
    end
  end
  
  if gameManager then
    countInList(gameManager.DeckCards)
    countInList(gameManager.HandCards)
    countInList(gameManager.DiscardPile)
    countInList(gameManager.PlayedCards)
  end
  return {
    {
      key = TipKey.MultMultiplier,
      attr = "MultMultiplier",
      value = 1 + hasBuffCount * self.GrowthMult
    }
  }
end

function lc_B_MarkVarietyJoker:_GetJokerDescParams(gameManager)
  return {
    self.GrowthMult or 1.0
  }
end

return lc_B_MarkVarietyJoker
