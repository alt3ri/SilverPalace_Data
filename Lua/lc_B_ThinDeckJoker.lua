local lc_B_ThinDeckJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_ThinDeckJoker:InitializeByType()
  self.GrowthMult = self.Params[1] or 0
  self.Mult = 0
end

function lc_B_ThinDeckJoker:OnItemUsed(itemType, gameManager, data, selectedCards)
  if itemType ~= _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Tarot then
    return
  end
  self.Mult = self:CalcMult(gameManager)
end

function lc_B_ThinDeckJoker:OnJokerMult(ctx)
  if ctx.gameManager == nil then
    return 0
  end
  local gm = ctx.gameManager
  self.Mult = self:CalcMult(gm)
  return self.Mult
end

function lc_B_ThinDeckJoker:CalcMult(gm)
  if not gm then
    return 0
  end
  local deckCount = gm and gm.GetAllDeckCardsCount and gm:GetAllDeckCardsCount() or 0
  if deckCount > 0 then
    local constants = gm.Config.GameConstants
    local standardFullDeckCount = constants.PokerSuitCount * constants.PokerNumberCount
    local Mult = math.max(standardFullDeckCount - deckCount, 0) * self.GrowthMult
    return Mult
  end
  return 0
end

function lc_B_ThinDeckJoker:GetTrackedScoringAttributes()
  return {"Mult"}
end

function lc_B_ThinDeckJoker:_GetJokerDescParams(gameManager)
  return {
    self.GrowthMult or 0
  }
end

return lc_B_ThinDeckJoker
