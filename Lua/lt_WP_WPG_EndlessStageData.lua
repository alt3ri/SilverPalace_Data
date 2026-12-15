local WantedPosterGameplayConfig = require("Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/SMC_WP_WantedPosterGameplay")
local EEndlessStageDataType = WantedPosterGameplayConfig.EEndlessStageDataType
local lt_WP_WPG_EndlessStageData = {}

function lt_WP_WPG_EndlessStageData:OnConstruct(RowData)
  self.Bound = RowData.EndlessCountLowerBound
  self.Range = {
    Left = self.Bound,
    Right = self.Bound
  }
  self.HPRatioAdd = RowData.HPRatioAdd
  self.AtkRatioAdd = RowData.AtkRatioAdd
  self.CoinRatioAdd = RowData.CoinRatioAdd
end

function lt_WP_WPG_EndlessStageData:SetRangeRight(InRight)
  self.Range.Right = InRight
end

function lt_WP_WPG_EndlessStageData:IsInRange(X)
  return X >= self.Range.Left and X < self.Range.Right
end

function lt_WP_WPG_EndlessStageData:Func(X, InType)
  return (X - (self.Range.Left - 1)) * self:GetValueByType(InType)
end

function lt_WP_WPG_EndlessStageData:Max(InType)
  return (self.Range.Right - self.Range.Left) * self:GetValueByType(InType)
end

function lt_WP_WPG_EndlessStageData:GetValueByType(InType)
  if InType == EEndlessStageDataType.HP then
    return self.HPRatioAdd
  end
  if InType == EEndlessStageDataType.ATK then
    return self.AtkRatioAdd
  end
  if InType == EEndlessStageDataType.Coin then
    return self.CoinRatioAdd
  end
  _SP.Logger.LogError("lt_WP_WPG_EndlessStageData:GetValueByType,data type is invaild. type:", InType)
  return 1
end

return lt_WP_WPG_EndlessStageData
