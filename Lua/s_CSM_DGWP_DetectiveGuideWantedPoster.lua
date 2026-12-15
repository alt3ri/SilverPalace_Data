local s_CSM_DGWP_DetectiveGuideWantedPoster = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local WantedPosterID = 1001

function s_CSM_DGWP_DetectiveGuideWantedPoster:OnConstruct(waitingList)
end

function s_CSM_DGWP_DetectiveGuideWantedPoster:OnInitialize(waitingList)
end

function s_CSM_DGWP_DetectiveGuideWantedPoster:OnInitializeNetworkData(waitingList)
  self.WPCreditModule = self:GetOtherSubModule("WantedPosterCredit")
  if self.WPCreditModule ~= nil then
    _SP.Logger.Log("s_CSM_DGWP_DetectiveGuideWantedPoster:InitNetworkData Request CreditInfo.")
    self.WPCreditModule:RequestWantedCreditInfo(waitingList)
  end
end

function s_CSM_DGWP_DetectiveGuideWantedPoster:OnActive()
end

function s_CSM_DGWP_DetectiveGuideWantedPoster:OnClear(waitingList)
end

function s_CSM_DGWP_DetectiveGuideWantedPoster:OnUnInitialize()
end

function s_CSM_DGWP_DetectiveGuideWantedPoster:IsCheckRedPoint()
  local BattlePass = self:GetOtherSubModule("BattlePass")
  if not BattlePass then
    return nil
  end
  local UserLevel = BattlePass:GetBattlePassLevel(WantedPosterID)
  local RewardLevel = BattlePass:GetBattlePassClaimedRewardLevel(WantedPosterID)
  return UserLevel ~= RewardLevel
end

function s_CSM_DGWP_DetectiveGuideWantedPoster:IsWeeklyPointsUnlock()
  if self.WPCreditModule then
    return self.WPCreditModule:IsWeeklyCreditUnLock()
  end
  return false
end

function s_CSM_DGWP_DetectiveGuideWantedPoster:GetWeeklyPointsInfo()
  if not self.WPCreditModule then
    return nil, nil
  end
  local CreditSystem = self.WPCreditModule:GetSubModuleSystem("Credit")
  if not CreditSystem then
    return nil, nil
  end
  local CurPoints = CreditSystem:GetPlayerWeeklyCredit() or 0
  local MaxPoints = CreditSystem:GetPlayerWeeklyCreditMax() or 0
  return CurPoints, MaxPoints
end

return s_CSM_DGWP_DetectiveGuideWantedPoster
