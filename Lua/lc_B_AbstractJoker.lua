local lc_B_AbstractJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_AbstractJoker:InitializeByType()
  self.MultPerJoker = self.Params[1] or 3
  self.InitMult = self.Params[2] or 0
end

function lc_B_AbstractJoker:OnJokerMult(ctx)
  local jokerCount = #ctx.gameManager.JokerSlots
  return self.InitMult + jokerCount * self.MultPerJoker
end

function lc_B_AbstractJoker:_BuildTipDescEntries(gameManager, TipKey)
  local jokerCount = 0
  if gameManager and gameManager.JokerSlots then
    jokerCount = #gameManager.JokerSlots
  end
  return {
    {
      key = TipKey.Mult,
      attr = "Mult",
      value = (self.InitMult or 0) + jokerCount * (self.MultPerJoker or 0)
    }
  }
end

return lc_B_AbstractJoker
