local lc_B_MarbleJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_MarbleJoker:OnRoundStart(gameManager)
  if not gameManager then
    return
  end
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  local number, suit = gameManager:RandomPoker()
  _SP.Logger.LogFormat("[Balatro_Info] MarbleJoker Add Poker: %s-%s", number, ({
    [1] = "\226\153\160",
    [2] = "\226\153\165",
    [3] = "\226\153\166",
    [4] = "\226\153\163"
  })[suit])
  gameManager:AddPokerToDeck(number, suit, EBalatroPorkerBuff.StoneCard)
  self._lastAddedNumber = number
  self._lastAddedSuit = suit
  self._lastAddedBuff = EBalatroPorkerBuff.StoneCard
end

function lc_B_MarbleJoker:EmitOnRoundStartEvents(emitter, gameManager)
  self:OnRoundStart(gameManager)
  if emitter and self._lastAddedNumber then
    local SMC = gameManager.Config
    emitter:Emit({
      Type = SMC.LiveEventType.DeckChanged,
      Source = {
        Kind = SMC.LiveEventSourceKind.Joker,
        Joker = self
      },
      Action = "add",
      Number = self._lastAddedNumber,
      Suit = self._lastAddedSuit,
      BuffType = self._lastAddedBuff
    })
  end
end

return lc_B_MarbleJoker
