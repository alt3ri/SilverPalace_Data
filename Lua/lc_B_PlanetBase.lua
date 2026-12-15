local lc_B_PlanetBase = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ConsumeBase")

function lc_B_PlanetBase:OnConstruct(config)
  self.Config = config
  self.PlanetType = config.Type
  self.Quality = config.Quality
  self.Price = config.BuyPrice
  self.Sale = config.SellPrice or 0
  self.TargetHandType = config.TargetHandType
  self:InitializeByType()
end

function lc_B_PlanetBase:InitializeByType()
end

function lc_B_PlanetBase:GetSalePrice()
  return self.Sale or 0
end

function lc_B_PlanetBase:Use(selectedCards, gameManager)
  local bUpgrade = false
  for i, handType in ipairs(self.TargetHandType) do
    if gameManager:UpgradeHand(handType, self.PlanetType, self.Config.ID) then
      bUpgrade = true
    end
  end
  if bUpgrade then
    if gameManager.UsedPlanetTypes then
      if gameManager.UsedPlanetTypes[self.PlanetType] then
        gameManager.UsedPlanetTypes[self.PlanetType] = gameManager.UsedPlanetTypes[self.PlanetType] + 1
      else
        gameManager.UsedPlanetTypes[self.PlanetType] = 1
      end
    end
    for _, joker in ipairs(gameManager.JokerSlots) do
      if joker.JokerType == _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType.Constellation then
        joker:EmitOnPlanetUsedEvents(gameManager.LiveEventBus)
      end
    end
    return true
  end
  return false
end

return lc_B_PlanetBase
