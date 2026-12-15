local lc_B_PlainCardsJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_PlainCardsJoker:InitializeByType()
  self.AddChips = self.Params[1] or 0
  self.AddMult = self.Params[2] or 0
  self.Chips = 0
  self.Mult = 0
end

function lc_B_PlainCardsJoker:OnJokerChips(ctx)
  local count = self:GetPlayCardsNoBuffTypeCount(ctx)
  self.Chips = count * self.AddChips
  return self.Chips
end

function lc_B_PlainCardsJoker:OnJokerMult(ctx)
  local count = self:GetPlayCardsNoBuffTypeCount(ctx)
  self.Mult = count * self.AddMult
  return self.Mult
end

function lc_B_PlainCardsJoker:GetPlayCardsNoBuffTypeCount(ctx)
  if not ctx.cards then
    return 0
  end
  local count = 0
  for i, card in ipairs(ctx.cards) do
    if card and (not card.BuffType or card.BuffType <= 0) then
      count = count + 1
    end
  end
  return count
end

function lc_B_PlainCardsJoker:_GetJokerDescParams(gameManager)
  return {
    self.AddChips or 0,
    self.AddMult or 0
  }
end

return lc_B_PlainCardsJoker
