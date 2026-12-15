local lc_B_SatelliteJoker = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")

function lc_B_SatelliteJoker:InitializeByType()
  self.MoneyPerType = self.Params[1] or 1
  self.InitMoney = self.Params[2] or 0
end

function lc_B_SatelliteJoker:OnBlindSettle(gameManager, opts)
  if not gameManager then
    return 0
  end
  local typeCount = 0
  if gameManager.UsedPlanetTypes then
    for k, count in pairs(gameManager.UsedPlanetTypes) do
      typeCount = typeCount + count
    end
  end
  return self.InitMoney + typeCount * self.MoneyPerType
end

function lc_B_SatelliteJoker:_BuildTipDescEntries(gameManager, TipKey)
  local typeCount = 0
  if gameManager and gameManager.UsedPlanetTypes then
    for k, count in pairs(gameManager.UsedPlanetTypes) do
      typeCount = typeCount + count
    end
  end
  local total = (self.InitMoney or 0) + typeCount * (self.MoneyPerType or 0)
  return {
    {
      key = TipKey.Money,
      attr = "MoneyStatic",
      value = total
    }
  }
end

function lc_B_SatelliteJoker:_GetJokerDescParams(gameManager)
  local Current = self:OnBlindSettle(gameManager)
  return {
    self.MoneyPerType,
    Current
  }
end

return lc_B_SatelliteJoker
