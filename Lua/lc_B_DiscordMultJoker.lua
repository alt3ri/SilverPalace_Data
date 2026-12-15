local lc_B_DiscordMultJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_DiscordMultJoker:InitializeByType()
  self.MinDiscards = self.Params[1] or 0
  self.MultValue = self.Params[2] or 0
end

function lc_B_DiscordMultJoker:OnJokerMult(ctx)
  local gm = ctx.gameManager
  if gm and gm.DiscardsRemaining >= self.MinDiscards then
    return self.MultValue
  end
  return 0
end

function lc_B_DiscordMultJoker:_GetJokerDescParams(gameManager)
  return {
    self.MinDiscards or 0,
    self.MultValue or 0
  }
end

return lc_B_DiscordMultJoker
