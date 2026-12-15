local lc_B_S_FamiliarSpectral = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Spectrals/lc_B_S_SpectralBase")

function lc_B_S_FamiliarSpectral:Use(selectedCards, gameManager)
  if 0 == #gameManager.HandCards then
    _SP.Logger.LogFormat("[Balatro_Info] \228\187\134\228\187\142\233\151\170\231\129\181\231\137\140\239\188\154\230\137\139\231\137\140\228\184\186\231\169\186\239\188\140\230\151\160\230\179\149\228\189\191\231\148\168")
    return false
  end
  local destroyed = gameManager:DestroyHandCards(1)
  _SP.Logger.LogFormat("[Balatro_Info] \228\187\134\228\187\142\233\151\170\231\129\181\231\137\140\239\188\154\230\145\167\230\175\129\228\186\134 %s", destroyed[1]:GetFullName())
  local constants = gameManager.Config.GameConstants
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  local buffTypes = {
    EBalatroPorkerBuff.MultCard,
    EBalatroPorkerBuff.BonusCard,
    EBalatroPorkerBuff.GlassCard,
    EBalatroPorkerBuff.SteelCard
  }
  local faceNumbers = {
    11,
    12,
    13
  }
  for _ = 1, constants.FamiliarAddCount do
    local number = faceNumbers[gameManager.LCGRandom:randomInt(#faceNumbers)]
    local suit = gameManager.LCGRandom:randomInt(constants.PokerSuitCount)
    local buffType = buffTypes[gameManager.LCGRandom:randomInt(#buffTypes)]
    gameManager:AddPokerToDeck(number, suit, buffType)
  end
  _SP.Logger.LogFormat("[Balatro_Info] \228\187\134\228\187\142\233\151\170\231\129\181\231\137\140\239\188\154\230\183\187\229\138\160\228\186\134 %d \229\188\160\229\162\158\229\188\186\229\158\139\228\186\186\229\164\180\231\137\140\229\136\176\231\137\140\229\186\147", constants.FamiliarAddCount)
  return true
end

return lc_B_S_FamiliarSpectral
