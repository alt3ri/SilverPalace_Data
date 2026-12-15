local lc_B_OrderJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_OrderJoker:InitializeByType()
  self.TargetHandType = self.Params[1] or 0
  self.MultValue = self.Params[2] or 3.0
end

function lc_B_OrderJoker:OnJokerMultMul(ctx)
  if self:ContainsHandType(ctx.allHandTypes, self.TargetHandType) then
    return self.MultValue
  end
  return 1.0
end

function lc_B_OrderJoker:_GetJokerDescParams(gameManager)
  return {
    self.MultValue
  }
end

return lc_B_OrderJoker
