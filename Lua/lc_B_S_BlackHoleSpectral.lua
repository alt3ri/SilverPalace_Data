local lc_B_S_BlackHoleSpectral = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Spectrals/lc_B_S_SpectralBase")

function lc_B_S_BlackHoleSpectral:Use(selectedCards, gameManager)
  for i = 1, #gameManager.HandLevels do
    gameManager.HandLevels[i] = gameManager.HandLevels[i] + 1
  end
  _SP.Logger.LogFormat("[Balatro_Info] \233\187\145\230\180\158\233\151\170\231\129\181\231\137\140\239\188\154\230\137\128\230\156\137\231\137\140\229\158\139\231\173\137\231\186\167 +1")
  for _, joker in ipairs(gameManager.JokerSlots) do
    if joker.JokerType == _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Constellation then
      joker:EmitOnPlanetUsedEvents(gameManager.LiveEventBus)
    end
  end
  return true
end

return lc_B_S_BlackHoleSpectral
