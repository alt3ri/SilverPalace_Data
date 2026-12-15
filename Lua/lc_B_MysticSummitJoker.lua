local lc_B_MysticSummitJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_MysticSummitJoker:OnJokerMult(ctx)
  if 0 == ctx.gameManager.DiscardsRemaining then
    return self.Params[1] or 15
  end
  return 0
end

function lc_B_MysticSummitJoker:_BuildTipDescEntries(gameManager, TipKey)
  local discards = gameManager and gameManager.DiscardsRemaining or 0
  local mult = 0 == discards and (self.Params[1] or 15) or 0
  return {
    {
      key = TipKey.Mult,
      attr = "Mult",
      value = mult
    }
  }
end

return lc_B_MysticSummitJoker
