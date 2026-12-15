local lc_B_S_SpectralBase = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ConsumeBase")

function lc_B_S_SpectralBase:OnConstruct(spectralData)
  self.SpectralType = spectralData.SpectralType
  self.Quality = spectralData.Quality or 1
  self.Price = spectralData.Price or 0
  self.Sale = spectralData.Sale or 0
end

function lc_B_S_SpectralBase:Use(selectedCards, gameManager)
  return false
end

function lc_B_S_SpectralBase:GetSalePrice()
  return self.Sale or 0
end

return lc_B_S_SpectralBase
