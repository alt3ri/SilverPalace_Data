local lc_B_S_ImmolateSpectral = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Spectrals/lc_B_S_SpectralBase")

function lc_B_S_ImmolateSpectral:Use(selectedCards, gameManager)
  local constants = gameManager.Config.GameConstants
  if #gameManager.HandCards < constants.ImmolateDestroyCount then
    _SP.Logger.LogFormat("[Balatro_Info] \231\132\154\229\140\150\233\151\170\231\129\181\231\137\140\239\188\154\230\137\139\231\137\140\228\184\141\232\182\179 %d \229\188\160\239\188\140\230\151\160\230\179\149\228\189\191\231\148\168", constants.ImmolateDestroyCount)
    return false
  end
  local destroyed = gameManager:DestroyHandCards(constants.ImmolateDestroyCount)
  local names = {}
  for _, card in ipairs(destroyed) do
    table.insert(names, card:GetFullName())
  end
  _SP.Logger.LogFormat("[Balatro_Info] \231\132\154\229\140\150\233\151\170\231\129\181\231\137\140\239\188\154\230\145\167\230\175\129\228\186\134 %s", table.concat(names, ", "))
  gameManager.CurrentMoney = gameManager.CurrentMoney + constants.ImmolateMoney
  _SP.Logger.LogFormat("[Balatro_Info] \231\132\154\229\140\150\233\151\170\231\129\181\231\137\140\239\188\154\232\142\183\229\190\151 $%d\239\188\140\229\189\147\229\137\141\233\135\145\233\146\177 $%d", constants.ImmolateMoney, gameManager.CurrentMoney)
  return true
end

return lc_B_S_ImmolateSpectral
