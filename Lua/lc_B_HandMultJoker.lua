local lc_B_HandMultJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_HandMultJoker:InitializeByType()
  local EBalatroPorkerHand = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerHand
  local EBalatroJokerType = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType
  if self.JokerType == EBalatroJokerType.JoyousJoker then
    self.TargetHandType = EBalatroPorkerHand.Pair
  elseif self.JokerType == EBalatroJokerType.EccentricJoker then
    self.TargetHandType = EBalatroPorkerHand.ThreeOfAKind
  elseif self.JokerType == EBalatroJokerType.LunaticJoker then
    self.TargetHandType = EBalatroPorkerHand.TwoPair
  elseif self.JokerType == EBalatroJokerType.WildJoker then
    self.TargetHandType = EBalatroPorkerHand.Straight
  elseif self.JokerType == EBalatroJokerType.ZanyJoker then
    self.TargetHandType = EBalatroPorkerHand.Flush
  end
  self.MultBonus = self.Params[1] or 0
end

function lc_B_HandMultJoker:OnJokerMult(ctx)
  if self:ContainsHandType(ctx.allHandTypes, self.TargetHandType) then
    return self.MultBonus
  end
  return 0
end

return lc_B_HandMultJoker
