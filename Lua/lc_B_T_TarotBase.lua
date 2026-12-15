local lc_B_T_TarotBase = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ConsumeBase")

function lc_B_T_TarotBase:OnConstruct(tarotData)
  self.ID = tarotData.ID
  self.Config = tarotData.Cfg
  self.TarotType = tarotData.TarotType
  self.Quality = tarotData.Quality or 1
  self.Price = tarotData.Price or 0
  self.Sale = tarotData.Sale or 0
end

function lc_B_T_TarotBase:MinumSelectedCardIndices()
  return 1
end

function lc_B_T_TarotBase:MaximumSelectedCardIndices()
  return self.Config.UseCount or 0
end

function lc_B_T_TarotBase:Use(selectedCards, gameManager)
  return false
end

function lc_B_T_TarotBase:GetSalePrice()
  return self.Sale or 0
end

return lc_B_T_TarotBase
