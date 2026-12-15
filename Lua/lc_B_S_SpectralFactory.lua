local lc_B_S_SpectralFactory = {}

function lc_B_S_SpectralFactory:OnConstruct(SMC_Config)
  self.SubModuleConfig = SMC_Config
end

function lc_B_S_SpectralFactory:CreateSpectral(spectralData)
  local spectralClass = self:GetSpectralClass(spectralData.SpectralType)
  if not spectralClass then
    _SP.Logger.LogError(string.format("\230\156\170\230\137\190\229\136\176\233\151\170\231\129\181\231\177\187\229\158\139 %s \231\154\132\229\174\158\231\142\176", tostring(spectralData.SpectralType)))
    return nil
  end
  return spectralClass.New(spectralData)
end

function lc_B_S_SpectralFactory:GetSpectralClass(spectralType)
  if not self.SubModuleConfig.SpectralTypeToClassMap[spectralType] then
    _SP.Logger.LogError(string.format("\233\151\170\231\129\181\231\177\187\229\158\139 %s \230\178\161\230\156\137\229\175\185\229\186\148\231\154\132\231\177\187", tostring(spectralType)))
    return nil
  end
  return require(self.SubModuleConfig.SpectralTypeToClassMap[spectralType])
end

return lc_B_S_SpectralFactory
