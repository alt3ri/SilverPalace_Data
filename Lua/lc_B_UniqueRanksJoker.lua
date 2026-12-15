local lc_B_UniqueRanksJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_UniqueRanksJoker:InitializeByType()
  self.Addchip = self.Params[1] or 0
  self.CheckMinCount = 2
  self.Chips = 0
end

function lc_B_UniqueRanksJoker:CalcChips(ctx)
  if not ctx.cards then
    return false
  end
  local count = #ctx.cards
  if count < self.CheckMinCount then
    return false
  end
  local exitNumber = {}
  for i, value in ipairs(ctx.cards) do
    local joker = value
    if nil ~= joker then
      if exitNumber[joker.Number] then
        return false
      end
      exitNumber[joker.Number] = true
    end
  end
  return true
end

function lc_B_UniqueRanksJoker:OnJokerChips(ctx)
  local result = self:CalcChips(ctx)
  self.Chips = result and self.Addchip or 0
  return self.Chips
end

return lc_B_UniqueRanksJoker
