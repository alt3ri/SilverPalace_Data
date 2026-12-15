local lc_B_GratiaPlayerEffect = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/PlayerEffects/lc_B_PlayerEffectBase")
local PokerCls = require("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_Poker")

function lc_B_GratiaPlayerEffect:InitializePlayerEffect()
end

function lc_B_GratiaPlayerEffect:InitializeDeckModifier(gameManager)
  local deckCards = {}
  local constants = gameManager.Config.GameConstants
  local EBalatroPorkerSuit = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit
  local suitTable = {
    EBalatroPorkerSuit.Spades,
    EBalatroPorkerSuit.Spades,
    EBalatroPorkerSuit.Clubs,
    EBalatroPorkerSuit.Clubs
  }
  for i, suit in ipairs(suitTable) do
    for number = 1, constants.PokerNumberCount do
      local card = PokerCls.New(number, suit)
      table.insert(deckCards, card)
    end
  end
  return true, deckCards
end

return lc_B_GratiaPlayerEffect
