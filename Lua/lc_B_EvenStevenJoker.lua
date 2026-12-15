local lc_B_EvenStevenJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_EvenStevenJoker:OnCardMult(ctx)
  local multPerCard = self.Params[1] or 4
  if ctx.card.Number >= 2 and ctx.card.Number <= 10 and 0 == ctx.card.Number % 2 then
    return multPerCard
  end
  return 0
end

return lc_B_EvenStevenJoker
