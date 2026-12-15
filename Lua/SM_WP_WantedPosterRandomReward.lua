local SM_WP_WantedPosterRandomReward = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterBackground/BackgroundModuleBase/SubModuleBase_WantedPosterTabContentUI")
SM_WP_WantedPosterRandomReward.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterRandomReward/SMC_WP_WantedPosterRandomReward"):New()
SM_WP_WantedPosterRandomReward.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterRandomReward/SL_WP_WantedPosterRandomReward"):New()

function SM_WP_WantedPosterRandomReward:OnInitialize(MainModuleConfig)
  self.WantedPosterRandomRewardSystem = self:GetSubModuleSystem("WantedPosterRandomReward")
end

function SM_WP_WantedPosterRandomReward:OnUnInitialize()
end

function SM_WP_WantedPosterRandomReward:NeedAutoTickSystem()
  return false
end

function SM_WP_WantedPosterRandomReward:OnSystemOpen(WantedPosterRandomRewardType, ...)
  if self.WantedPosterRandomRewardSystem then
    self.WantedPosterRandomRewardSystem:OnSystemOpen(true, WantedPosterRandomRewardType, ...)
  end
end

function SM_WP_WantedPosterRandomReward:CheckIsRefreshReward(...)
  if self.WantedPosterRandomRewardSystem then
    return self.WantedPosterRandomRewardSystem:CheckIsRefreshReward(...)
  end
  return false
end

function SM_WP_WantedPosterRandomReward:GetSystemDeActiveParams()
  if self.WantedPosterRandomRewardSystem then
    return self.WantedPosterRandomRewardSystem:GetSystemDeActiveParams()
  end
end

function SM_WP_WantedPosterRandomReward:OnConfirmButtonClicked()
  if self.WantedPosterRandomRewardSystem then
    return self.WantedPosterRandomRewardSystem:OnConfirmButtonClicked()
  end
end

function SM_WP_WantedPosterRandomReward:OnRefreshButtonClicked()
  if self.WantedPosterRandomRewardSystem then
    return self.WantedPosterRandomRewardSystem:OnRefreshButtonClicked()
  end
end

return SM_WP_WantedPosterRandomReward
