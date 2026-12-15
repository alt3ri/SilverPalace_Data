local lc_B_ConsumableFactory = {}
local PlanetBaseCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Planets/lc_B_PlanetBase")

function lc_B_ConsumableFactory:OnConstruct(SMC_Config)
  self.SubModuleConfig = SMC_Config
end

function lc_B_ConsumableFactory:CreateConsumable(consumableType, data)
  if consumableType == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Tarot then
    return self:_CreateTarot(data)
  elseif consumableType == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Planet then
    return self:_CreatePlanet(data)
  elseif consumableType == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Spectral then
    return self:_CreateSpectral(data)
  else
    _SP.Logger.LogError(string.format("\230\156\170\231\159\165\231\154\132\230\182\136\232\128\151\229\147\129\231\177\187\229\158\139: %s", tostring(consumableType)))
    return nil
  end
end

function lc_B_ConsumableFactory:_CreateTarot(data)
  local classPath = self.SubModuleConfig.TarotTypeToClassMap[data.TarotType]
  if not classPath then
    _SP.Logger.LogError(string.format("\230\156\170\230\137\190\229\136\176\229\161\148\231\189\151\231\177\187\229\158\139 %s \231\154\132\229\174\158\231\142\176", tostring(data.TarotType)))
    return nil
  end
  local tarotClass = require(classPath)
  return tarotClass.New(data)
end

function lc_B_ConsumableFactory:_CreatePlanet(data)
  return PlanetBaseCls.New(data)
end

function lc_B_ConsumableFactory:_CreateSpectral(data)
  local classPath = self.SubModuleConfig.SpectralTypeToClassMap[data.SpectralType]
  if not classPath then
    _SP.Logger.LogError(string.format("\230\156\170\230\137\190\229\136\176\233\151\170\231\129\181\231\177\187\229\158\139 %s \231\154\132\229\174\158\231\142\176", tostring(data.SpectralType)))
    return nil
  end
  local spectralClass = require(classPath)
  return spectralClass.New(data)
end

return lc_B_ConsumableFactory
