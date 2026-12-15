local lc_B_TribeJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_TribeJoker:InitializeByType()
  self.TargetHandType = self.Params[1] or 0
  self.MultValue = self.Params[2] or 2.0
end

function lc_B_TribeJoker:OnJokerMultMul(ctx)
  if self:ContainsHandType(ctx.allHandTypes, self.TargetHandType) then
    return self.MultValue
  end
  return 1.0
end

function lc_B_TribeJoker:_GetJokerDescParams(gameManager)
  return {
    self.MultValue or 0
  }
end

return lc_B_TribeJoker
