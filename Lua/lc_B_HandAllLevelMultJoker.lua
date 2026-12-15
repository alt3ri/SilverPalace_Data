local lc_B_HandAllLevelMultJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_HandAllLevelMultJoker:InitializeByType()
  self.Coefficient = self.Params[1] or 0
end

function lc_B_HandAllLevelMultJoker:OnJokerMult(ctx)
  local gm = ctx.gameManager
  if not gm or not gm.HandLevels then
    return 0
  end
  local total = 0
  for _, level in pairs(gm.HandLevels) do
    total = total + (level or 1)
  end
  return total * self.Coefficient
end

function lc_B_HandAllLevelMultJoker:_BuildTipDescEntries(gameManager, TipKey)
  local total = 0
  if gameManager and gameManager.HandLevels then
    for _, lv in pairs(gameManager.HandLevels) do
      total = total + (lv or 1)
    end
  end
  return {
    {
      key = TipKey.Mult,
      attr = "Mult",
      value = total * (self.Coefficient or 0)
    }
  }
end

return lc_B_HandAllLevelMultJoker
