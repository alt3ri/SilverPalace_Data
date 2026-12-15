local It_CoffeeMakeScoreCalculatorV2 = {}

function It_CoffeeMakeScoreCalculatorV2:OnConstruct(OwnerProcess)
  self.OwnerProcess = OwnerProcess
  self:_LoadConfig()
end

function It_CoffeeMakeScoreCalculatorV2:_LoadConfig()
  local Config = {
    FeverTriggerCount = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CoffeeConfig, "FeverTriggerCount")) or 3,
    FeverStackMultiplier = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CoffeeConfig, "FeverStackMultiplier")) or 0.2,
    FeverMaxMultiplier = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CoffeeConfig, "FeverMaxMultiplier")) or 2.0,
    TimeTierPairs = self:_ParseTimeTierPairs()
  }
  self.Config = Config
end

function It_CoffeeMakeScoreCalculatorV2:_ParseTimeTierPairs()
  local TierStr = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CoffeeConfig, "OrderTimeScoreTier")
  if not TierStr or "" == TierStr then
    return {}
  end
  local TierPairs = {}
  for Pair in string.gmatch(TierStr, "([^#]+)") do
    local Threshold, Coeff = string.match(Pair, "^(%d+)=([%d%.]+)$")
    if Threshold and Coeff then
      table.insert(TierPairs, {
        Threshold = tonumber(Threshold),
        Coefficient = tonumber(Coeff)
      })
    end
  end
  table.sort(TierPairs, function(a, b)
    return a.Threshold < b.Threshold
  end)
  return TierPairs
end

function It_CoffeeMakeScoreCalculatorV2:_GetTimeCoefficient(RemainingMS, TotalMS)
  if TotalMS <= 0 or RemainingMS <= 0 then
    return 1.0
  end
  local Ratio = RemainingMS / TotalMS * 100
  local TierPairs = self.Config and self.Config.TimeTierPairs
  if not TierPairs or 0 == #TierPairs then
    return 1.0
  end
  local MatchedCoeff = 1.0
  for i = #TierPairs, 1, -1 do
    if Ratio <= TierPairs[i].Threshold then
      MatchedCoeff = TierPairs[i].Coefficient
    else
      break
    end
  end
  return MatchedCoeff
end

function It_CoffeeMakeScoreCalculatorV2:_GetFeverMultiplier()
  if not self.Config then
    return 1.0
  end
  local ConsecutiveMatchCount = self.OwnerProcess.ProcessData.ConsecutiveMatchCount or 0
  if ConsecutiveMatchCount < self.Config.FeverTriggerCount then
    return 1.0
  end
  local Multiplier = 1.0 + self.Config.FeverStackMultiplier * (ConsecutiveMatchCount - self.Config.FeverTriggerCount + 1)
  if Multiplier > self.Config.FeverMaxMultiplier then
    Multiplier = self.Config.FeverMaxMultiplier
  end
  return Multiplier
end

function It_CoffeeMakeScoreCalculatorV2:CalculateOrderScore(Order)
  local OrderData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CoffeeOrder, Order.OrderID)
  if not OrderData then
    _SP.Logger.LogCfgError("C_CoffeeOrder", Order.OrderID, nil, "[CoffeeMake][V2Score] OrderData is nil, OrderID=%s", tostring(Order.OrderID))
    return 0
  end
  local BaseScore = OrderData.Score or 0
  if BaseScore <= 0 then
    _SP.Logger.LogWarn("[CoffeeMake][V2Score] BaseScore is 0, OrderID=" .. tostring(Order.OrderID))
    return 0
  end
  local TotalMS = OrderData.OrderTime or 1000
  local TimeCoeff = self:_GetTimeCoefficient(Order.RemainingMS, TotalMS)
  local FeverCoeff = self:_GetFeverMultiplier()
  local FinalScore = math.floor(BaseScore * TimeCoeff * FeverCoeff)
  _SP.Logger.LogFormat("[CoffeeMake][V2Score] OrderID=%q BaseScore=%s RemainingMS=%s TimeCoeff=%s FeverCoeff=%s FinalScore=%s ConsecutiveMatch=%s", Order.OrderID, BaseScore, Order.RemainingMS, TimeCoeff, FeverCoeff, FinalScore, self.OwnerProcess.ProcessData.ConsecutiveMatchCount)
  return FinalScore
end

function It_CoffeeMakeScoreCalculatorV2:GetTotalScore()
  if not self.OwnerProcess or not self.OwnerProcess.ProcessData then
    return 0
  end
  return self.OwnerProcess.ProcessData.Score or 0
end

function It_CoffeeMakeScoreCalculatorV2:GetScoreReachTime()
  if not self.OwnerProcess or not self.OwnerProcess.ProcessData then
    return
  end
  return self.OwnerProcess.ProcessData.ScoreReachTimeMS
end

function It_CoffeeMakeScoreCalculatorV2:GetMaxComboCount()
  if not self.OwnerProcess or not self.OwnerProcess.ProcessData then
    return 0
  end
  local CompletedOrderList = self.OwnerProcess.ProcessData.CompletedOrderList
  if not CompletedOrderList or 0 == #CompletedOrderList then
    return 0
  end
  local MaxCombo = 0
  local CurrentCombo = 0
  for _, Record in ipairs(CompletedOrderList) do
    if Record.bSuccess then
      CurrentCombo = CurrentCombo + 1
      if MaxCombo < CurrentCombo then
        MaxCombo = CurrentCombo
      end
    else
      CurrentCombo = 0
    end
  end
  return MaxCombo
end

return It_CoffeeMakeScoreCalculatorV2
