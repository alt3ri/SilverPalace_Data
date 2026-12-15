local lc_B_TheBannerJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_TheBannerJoker:OnJokerChips(ctx)
  local chipsPerDiscard = self.Params[1] or 30
  local discards = ctx.gameManager and ctx.gameManager.DiscardsRemaining or 0
  return discards * chipsPerDiscard
end

function lc_B_TheBannerJoker:_BuildTipDescEntries(gameManager, TipKey)
  local discards = gameManager and gameManager.DiscardsRemaining or 0
  local chipsPerDiscard = self.Params[1] or 30
  return {
    {
      key = TipKey.Chips,
      attr = "Chips",
      value = discards * chipsPerDiscard
    }
  }
end

return lc_B_TheBannerJoker
