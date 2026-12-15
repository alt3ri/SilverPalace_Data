local lc_B_LorinPlayerEffect = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/PlayerEffects/lc_B_PlayerEffectBase")
local PokerCls = require("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_Poker")

function lc_B_LorinPlayerEffect:InitializePlayerEffect()
end

function lc_B_LorinPlayerEffect:InitializeDeckModifier(gameManager)
  local deckCards = {}
  local constants = gameManager.Config.GameConstants
  for suit = 1, constants.PokerSuitCount do
    local numberCount = constants.PokerNumberCount - 3
    for number = 1, numberCount do
      local card = PokerCls.New(number, suit)
      table.insert(deckCards, card)
    end
  end
  return true, deckCards
end

return lc_B_LorinPlayerEffect
