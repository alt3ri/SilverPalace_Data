local SM_Common_FollowReward = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_FollowReward.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FollowReward/SMC_Common_FollowReward"):New()
SM_Common_FollowReward.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FollowReward/SL_Common_FollowReward"):New()

function SM_Common_FollowReward:OnConstruct(MainModuleConfig)
  self.FollowRewardSystem = self:GetSubModuleSystem("FollowReward")
end

function SM_Common_FollowReward:OnInitialize(MainModuleConfig)
  if _SP.CPPUtil.IsCNRegion() and not _SP.CPPUtil.IsOfficialPackage() then
    local controller = _SP.SystemFunctionController
    controller:SetSystemFunctionUnlockState(controller.Config.SystemFunctionType.FollowRewardUI, 0, "FollowReward")
  end
end

function SM_Common_FollowReward:OnUnInitialize()
  self.FollowRewardSystem = nil
end

function SM_Common_FollowReward:GetFollowChannelList()
  return self.FollowRewardSystem:GetFollowChannelList()
end

function SM_Common_FollowReward:GetFollowChannelByID(ChannelID)
  return self.FollowRewardSystem:GetFollowChannelByID(ChannelID)
end

function SM_Common_FollowReward:GetRewardTierList()
  return self.FollowRewardSystem:GetRewardTierList()
end

function SM_Common_FollowReward:RequestFollowRewardState()
  return self.FollowRewardSystem:RequestFollowRewardState()
end

function SM_Common_FollowReward:ReportFollow(ChannelID, bForce)
  return self.FollowRewardSystem:ReportFollow(ChannelID, bForce)
end

function SM_Common_FollowReward:RequestClaimRewards(TierIDList)
  return self.FollowRewardSystem:RequestClaimRewards(TierIDList)
end

function SM_Common_FollowReward:GetProgress()
  return self.FollowRewardSystem:GetProgress()
end

function SM_Common_FollowReward:IsFollowed(ChannelID)
  return self.FollowRewardSystem:IsFollowed(ChannelID)
end

function SM_Common_FollowReward:IsRewardClaimed(TierID)
  return self.FollowRewardSystem:IsRewardClaimed(TierID)
end

function SM_Common_FollowReward:IsRewardClaimable(TierID)
  return self.FollowRewardSystem:IsRewardClaimable(TierID)
end

function SM_Common_FollowReward:RegisterOnFollowRewardStateChanged(LuaObject, Callback, ...)
  return self.FollowRewardSystem:RegisterOnFollowRewardStateChanged(LuaObject, Callback, ...)
end

function SM_Common_FollowReward:UnRegisterOnFollowRewardStateChanged(BindID)
  self.FollowRewardSystem:UnRegisterOnFollowRewardStateChanged(BindID)
end

return SM_Common_FollowReward
