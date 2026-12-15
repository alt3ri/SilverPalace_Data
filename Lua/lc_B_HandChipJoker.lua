local lc_B_HandChipJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_HandChipJoker:InitializeByType()
  local EBalatroPorkerHand = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerHand
  local EBalatroJokerType = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType
  if self.JokerType == EBalatroJokerType.TreacherousJoker then
    self.TargetHandType = EBalatroPorkerHand.Pair
  elseif self.JokerType == EBalatroJokerType.CunningJoker then
    self.TargetHandType = EBalatroPorkerHand.ThreeOfAKind
  elseif self.JokerType == EBalatroJokerType.CleverJoker then
    self.TargetHandType = EBalatroPorkerHand.TwoPair
  elseif self.JokerType == EBalatroJokerType.InsidiousJoker then
    self.TargetHandType = EBalatroPorkerHand.Straight
  elseif self.JokerType == EBalatroJokerType.ShrewdJoker then
    self.TargetHandType = EBalatroPorkerHand.Flush
  end
  self.ChipsBonus = self.Params[1] or 0
end

function lc_B_HandChipJoker:OnJokerChips(ctx)
  if self:ContainsHandType(ctx.allHandTypes, self.TargetHandType) then
    return self.ChipsBonus
  end
  return 0
end

return lc_B_HandChipJoker
