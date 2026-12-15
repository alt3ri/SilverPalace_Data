local lc_B_StoneJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_StoneJoker:InitializeByType()
  self.BuffTypeID = self.Params[1] or 0
  self.ChipsPerCard = self.Params[2] or 25
end

function lc_B_StoneJoker:OnJokerChips(ctx)
  local gm = ctx.gameManager
  local buffTypeID = self.BuffTypeID
  local chipsPerCard = self.ChipsPerCard
  local count = 0
  
  local function countInList(list)
    if not list then
      return
    end
    for _, card in ipairs(list) do
      if card.BuffType == buffTypeID then
        count = count + 1
      end
    end
  end
  
  countInList(gm.DeckCards)
  countInList(gm.HandCards)
  countInList(gm.DiscardPile)
  countInList(gm.PlayedCards)
  return count * chipsPerCard
end

function lc_B_StoneJoker:_BuildTipDescEntries(gameManager, TipKey)
  local count = 0
  if gameManager then
    local function _scan(list)
      if not list then
        return
      end
      for _, card in ipairs(list) do
        if card.BuffType == self.BuffTypeID then
          count = count + 1
        end
      end
    end
    
    _scan(gameManager.DeckCards)
    _scan(gameManager.HandCards)
    _scan(gameManager.DiscardPile)
    _scan(gameManager.PlayedCards)
  end
  return {
    {
      key = TipKey.Chips,
      attr = "Chips",
      value = count * (self.ChipsPerCard or 0)
    }
  }
end

function lc_B_StoneJoker:_GetJokerDescParams(gameManager)
  return {
    self.ChipsPerCard or 1.0
  }
end

return lc_B_StoneJoker
