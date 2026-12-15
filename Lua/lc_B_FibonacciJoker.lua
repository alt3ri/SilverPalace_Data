local lc_B_FibonacciJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_FibonacciJoker:InitializeByType()
  self.MultBonusPerCard = self.Params[#self.Params] or 8
  self.TriggerNumbers = {}
  for i = 1, #self.Params - 1 do
    table.insert(self.TriggerNumbers, self.Params[i] or 0)
  end
  if 0 == #self.TriggerNumbers then
    self.TriggerNumbers = {
      1,
      2,
      3,
      5,
      8
    }
  end
end

function lc_B_FibonacciJoker:OnCardMult(ctx)
  for _, num in ipairs(self.TriggerNumbers) do
    if ctx.card.Number == num then
      return self.MultBonusPerCard
    end
  end
  return 0
end

return lc_B_FibonacciJoker
