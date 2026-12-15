local lc_B_TribouletJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_TribouletJoker:InitializeByType()
  self.MultValue = self.Params[#self.Params] or 2.0
  self.TriggerNumbers = {}
  for i = 1, #self.Params - 1 do
    table.insert(self.TriggerNumbers, self.Params[i] or 0)
  end
  if 0 == #self.TriggerNumbers then
    self.TriggerNumbers = {12, 13}
  end
end

function lc_B_TribouletJoker:OnCardMultMul(ctx)
  local cardNumber = ctx.card and ctx.card.Number
  if not cardNumber then
    return 1.0
  end
  for _, num in ipairs(self.TriggerNumbers) do
    if cardNumber == num then
      return self.MultValue
    end
  end
  return 1.0
end

function lc_B_TribouletJoker:_GetJokerDescParams(gameManager)
  return {
    self.MultValue
  }
end

return lc_B_TribouletJoker
