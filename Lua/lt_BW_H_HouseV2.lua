local lt_BW_H_HouseV2 = {}
local SMC_BW_House = require("Module/MainModule_BigWorld/SM_BW_House/SMC_BW_House")

function lt_BW_H_HouseV2:OnConstruct(HouseBaseInfo)
  self.HouseID = HouseBaseInfo.ID
  self.State = 0
  self.MaxLevel = 0
  self.Properties = {}
  self.PropertiesCoef = {}
  self.LevelUpCost = 0
  self.LevelBaseIncome = 0
  self.NextProperties = {}
  self.NextLevelBaseIncome = 0
  self.LevelUpRequiredGrade = 0
  self.CentralHouseID = 0
  self.IncomePerMinute = 0
  self.IncomePerSecond = 0
  self.IntelIncomePerMinute = 0
  self.IntelPendingIncome = 0
  self.IntelLastRefreshTime = 0
  local houseTblInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, self.HouseID)
  if houseTblInfo then
    self.HouseType = houseTblInfo.HouseType
    self.LevelGroup = houseTblInfo.LevelGroup
    self.BaseIncome = houseTblInfo.BaseIncome
    self.Price = houseTblInfo.Price
    self.SurroundList = houseTblInfo.SurroundID
    self.AttrRequired = houseTblInfo.AttrRequired
    self.IntelBasicOutput = houseTblInfo.BasicOutput
    self.UnlockCondition = houseTblInfo.UnlockCondition
  end
  self.PriceMoneyType = SMC_BW_House.GetHousePriceMoneyType(houseTblInfo and houseTblInfo.PriceMoneyType)
  self:OnLevelUp(HouseBaseInfo.Level)
  self:OnStateChange(HouseBaseInfo.State)
  self:OnIncome(HouseBaseInfo)
  self:OnIntelIncome(HouseBaseInfo)
end

function lt_BW_H_HouseV2:UpdateHouseInfo(HouseBaseInfo)
  if self.HouseID == HouseBaseInfo.ID then
    self:OnStateChange(HouseBaseInfo.State)
    self:OnIncome(HouseBaseInfo)
    self:OnLevelUp(HouseBaseInfo.Level)
    self:OnIntelIncome(HouseBaseInfo)
  end
end

function lt_BW_H_HouseV2:IsLandMarkHouse()
  return SMC_BW_House.LandMarkHouseTypeSet[self.HouseType] == true
end

function lt_BW_H_HouseV2:IsCentralHouse()
  return self.HouseType == _SP.CommonEnumType.EnmHouseType.Central
end

function lt_BW_H_HouseV2:IsPrimaryHouse()
  return SMC_BW_House.PrimaryHouseTypeSet[self.HouseType] == true
end

function lt_BW_H_HouseV2:IsIntelHouse()
  return SMC_BW_House.IntelHouseTypeSet[self.HouseType] == true
end

function lt_BW_H_HouseV2:IsInteriorHouse()
  return SMC_BW_House.InteriorHouseTypeSet[self.HouseType] == true
end

function lt_BW_H_HouseV2:SetCentralHouseID(centralHouseID)
  self.CentralHouseID = centralHouseID
end

function lt_BW_H_HouseV2:OnStateChange(state)
  if state > self.State then
    self.State = state
  end
end

function lt_BW_H_HouseV2:ForceSetState(state)
  self.State = state
end

function lt_BW_H_HouseV2:GetLevel()
  return self.Level
end

function lt_BW_H_HouseV2:OnIncome(HouseBaseInfo)
  if not HouseBaseInfo then
    return
  end
  self.IncomePerMinute = HouseBaseInfo.IncomePerMinute or 0
  self.IncomePerSecond = HouseBaseInfo.IncomePerSecond or 0
  self.LastSettleTime = HouseBaseInfo.LastSettleTime or 0
  self.InCome = HouseBaseInfo.InCome or 0
end

function lt_BW_H_HouseV2:OnIntelIncome(HouseBaseInfo)
  if not HouseBaseInfo then
    return
  end
  self.IntelIncomePerMinute = HouseBaseInfo.IntelIncomePerMinute or 0
  self.IntelPendingIncome = HouseBaseInfo.IntelPendingIncome or 0
  self.IntelLastRefreshTime = HouseBaseInfo.IntelLastSettleTime or 0
end

function lt_BW_H_HouseV2:GetCurrentTotalIncome(CurrentTime, limitTime)
  if 0 == self.LastSettleTime then
    return 0
  end
  if not CurrentTime or CurrentTime < self.LastSettleTime then
    return self.InCome
  end
  local DeltaTime = CurrentTime - self.LastSettleTime
  local LimitDeltaTime = limitTime and limitTime - self.LastSettleTime or nil
  if LimitDeltaTime then
    LimitDeltaTime = math.max(0, LimitDeltaTime)
    DeltaTime = _SP.BaseTypeUtil.FloatClamp(DeltaTime, 0, LimitDeltaTime)
  end
  local additionalIncome = math.floor(DeltaTime * self.IncomePerSecond)
  return self.InCome + additionalIncome
end

function lt_BW_H_HouseV2:GetCurrentIntelIncome(currentTime)
  if 0 == self.IntelLastRefreshTime then
    return 0
  end
  local intervalMin = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_IntelCenterConfig, _SP.DataManager.DataEnumTypeConfig.IntelCommType.IntelIncomeInterval)) or 1
  if intervalMin <= 0 then
    intervalMin = 1
  end
  local windowSec = intervalMin * 60
  local windowsPassed = math.max(0, math.floor(currentTime / windowSec) - math.floor(self.IntelLastRefreshTime / windowSec))
  return self.IntelPendingIncome + windowsPassed * self.IntelIncomePerMinute * intervalMin
end

function lt_BW_H_HouseV2:OnEstimateIncome()
  self.EstimateIncome = 0
end

function lt_BW_H_HouseV2:OnLevelUp(level)
  if level and level ~= self.Level then
    self.Level = level
    self:UpdateLevelData()
    self:OnEstimateIncome()
  end
end

function lt_BW_H_HouseV2:CheckLevelUpCost(sumMoney)
  return sumMoney >= self.LevelUpCost
end

function lt_BW_H_HouseV2:IsAtMaxLevel()
  return self.Level and self.Level >= self.MaxLevel
end

function lt_BW_H_HouseV2:IsToBePurchased()
  return self.State == UE.ESPHouseItemState.ToBePurchased
end

function lt_BW_H_HouseV2:IsOpening()
  return self.State == UE.ESPHouseItemState.Opening
end

function lt_BW_H_HouseV2:IsToBeOpened()
  return self.State == UE.ESPHouseItemState.ToBeOpened
end

function lt_BW_H_HouseV2:UpdateLevelData()
  local levelTblInfo = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseLevelTable)
  local currentRow, nextRow
  for _, levelInfo in pairs(levelTblInfo) do
    if levelInfo.GroupID == self.LevelGroup then
      self.MaxLevel = levelInfo.Level > self.MaxLevel and levelInfo.Level or self.MaxLevel
      if levelInfo.Level == self.Level then
        currentRow = levelInfo
      elseif levelInfo.Level == self.Level + 1 then
        nextRow = levelInfo
      end
    end
  end
  if currentRow then
    self.LevelBaseIncome = currentRow.BaseIncome or 0
    self.Properties = currentRow.Attribute
  end
  if nextRow and currentRow then
    self.LevelUpCost = currentRow.UpgradeCost or 0
    self.LevelUpRequiredGrade = nextRow.RequiredLevel or 0
    self.NextProperties = nextRow.Attribute
    self.NextLevelBaseIncome = nextRow.BaseIncome or 0
  elseif self.Level >= self.MaxLevel then
    self.LevelUpCost = 0
    self.LevelUpRequiredGrade = 0
    self.NextProperties = {}
    self.NextLevelBaseIncome = 0
  else
    _SP.Logger.LogWarn("[lt_BW_H_HouseV2:UpdateLevelData] \230\156\170\230\137\190\229\136\176\228\184\139\228\184\128\231\186\167\233\133\141\232\161\168\232\161\140 HouseID=%s LevelGroup=%s Level=%s MaxLevel=%s", tostring(self.HouseID), tostring(self.LevelGroup), tostring(self.Level), tostring(self.MaxLevel))
  end
end

return lt_BW_H_HouseV2
