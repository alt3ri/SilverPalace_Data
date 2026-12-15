local lc_B_S_WraithSpectral = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Spectrals/lc_B_S_SpectralBase")

function lc_B_S_WraithSpectral:Use(selectedCards, gameManager)
  if #gameManager.JokerSlots >= gameManager.MaxJokerSlots then
    _SP.Logger.LogFormat("[Balatro_Info] \229\185\189\231\129\181\233\151\170\231\129\181\231\137\140\239\188\154\229\176\143\228\184\145\230\167\189\228\189\141\229\183\178\230\187\161\239\188\140\230\151\160\230\179\149\228\189\191\231\148\168")
    return false
  end
  local oldMoney = gameManager.CurrentMoney
  gameManager.CurrentMoney = 0
  _SP.Logger.LogFormat("[Balatro_Info] \229\185\189\231\129\181\233\151\170\231\129\181\231\137\140\239\188\154\233\135\145\233\146\177 $%d \226\134\146 $0", oldMoney)
  local rareJokers = {}
  local jorkersTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroJokersTable)
  if not jorkersTable then
    _SP.Logger.LogCfgError("P_BalatroJokersTable", nil, nil, "[Balatro_Info] \229\185\189\231\129\181\233\151\170\231\129\181\231\137\140\239\188\154\230\156\170\230\137\190\229\136\176\229\176\143\228\184\145\231\137\140\233\133\141\231\189\174\232\161\168")
    return true
  end
  for _, config in pairs(jorkersTable) do
    if config.Quality >= 2 then
      table.insert(rareJokers, config)
    end
  end
  if 0 == #rareJokers then
    _SP.Logger.LogError("[Balatro_Info] \229\185\189\231\129\181\233\151\170\231\129\181\231\137\140\239\188\154\230\156\170\230\137\190\229\136\176\231\168\128\230\156\137\229\176\143\228\184\145\231\137\140\233\133\141\231\189\174")
    return true
  end
  local selectedConfig = rareJokers[gameManager.LCGRandom:randomInt(#rareJokers)]
  gameManager:AddJoker(selectedConfig.Type)
  _SP.Logger.LogFormat("[Balatro_Info] \229\185\189\231\129\181\233\151\170\231\129\181\231\137\140\239\188\154\231\148\159\230\136\144\228\186\134\231\168\128\230\156\137\229\176\143\228\184\145\231\137\140 %s", tostring(selectedConfig.Type))
  return true
end

return lc_B_S_WraithSpectral
