local lc_B_AcrobatJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_AcrobatJoker:OnJokerMultMul(ctx)
  if 1 == ctx.gameManager.HandsRemaining then
    return self.Params[1] or 3
  end
  return 1.0
end

return lc_B_AcrobatJoker
