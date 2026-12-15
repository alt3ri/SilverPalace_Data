local SM_WP_WantedPosterRewardTip = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterBackground/BackgroundModuleBase/SubModuleBase_WantedPosterTabContentUI")
SM_WP_WantedPosterRewardTip.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterRewardTip/SMC_WP_WantedPosterRewardTip"):New()
SM_WP_WantedPosterRewardTip.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterRewardTip/SL_WP_WantedPosterRewardTip"):New()

function SM_WP_WantedPosterRewardTip:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterRewardTip:OnUnInitialize()
end

function SM_WP_WantedPosterRewardTip:OpenRewardTipUI(RewardType, DataIDList)
  local MainSystem = self:GetSubModuleSystem("Main")
  if MainSystem then
    MainSystem:OpenRewardTipUI(RewardType, DataIDList)
  end
end

function SM_WP_WantedPosterRewardTip:OnSystemOpen(WantedPosterRandomRewardType, DataIDList)
  if WantedPosterRandomRewardType == _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Bless then
    self:OpenRewardTipUI(self.SubModuleConfig.RewardType.Bless, DataIDList)
  elseif WantedPosterRandomRewardType == _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Relic then
    local RelicIDList, RelicIDList_Negative = self:SplitRelic(DataIDList)
    if #RelicIDList > 0 then
      self:OpenRewardTipUI(self.SubModuleConfig.RewardType.Relic, RelicIDList)
    end
    if #RelicIDList_Negative > 0 then
      self:OpenRewardTipUI(self.SubModuleConfig.RewardType.RelicNegative, RelicIDList_Negative)
    end
  elseif WantedPosterRandomRewardType == _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Gem then
    self:OpenRewardTipUI(self.SubModuleConfig.RewardType.Gem, DataIDList)
  end
end

function SM_WP_WantedPosterRewardTip:SplitRelic(DataIDList)
  local RelicIDList = {}
  local RelicIDList_Negative = {}
  for _, DataID in pairs(DataIDList) do
    local RelicConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable, DataID)
    if RelicConfig and RelicConfig.Quality then
      if RelicConfig.Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative then
        RelicIDList_Negative[#RelicIDList_Negative + 1] = DataID
      else
        RelicIDList[#RelicIDList + 1] = DataID
      end
    end
  end
  return RelicIDList, RelicIDList_Negative
end

return SM_WP_WantedPosterRewardTip
