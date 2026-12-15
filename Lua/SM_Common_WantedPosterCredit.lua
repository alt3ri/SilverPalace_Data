local SM_Common_WantedPosterCredit = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_WantedPosterCredit.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_Common_WantedPosterCredit/SMC_Common_WantedPosterCredit"):New()
SM_Common_WantedPosterCredit.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_Common_WantedPosterCredit/SL_Common_WantedPosterCredit"):New()

function SM_Common_WantedPosterCredit:OnConstruct(MainModuleConfig)
  self.CreditSystem = self:GetSubModuleSystem("Credit")
end

function SM_Common_WantedPosterCredit:OnInitialize(MainModuleConfig)
end

function SM_Common_WantedPosterCredit:RequestWantedCreditInfo(WaitingList)
  self.CreditSystem:RequestWantedCreditInfo(WaitingList)
end

function SM_Common_WantedPosterCredit:ShowClearRewardCredit(WantedPosterLevelId)
  return self.CreditSystem:ShowClearRewardCredit(WantedPosterLevelId)
end

function SM_Common_WantedPosterCredit:OnReceiveAwardRedDotChange()
  self.CreditSystem:OnReceiveAwardRedDotChange()
end

function SM_Common_WantedPosterCredit:OnCreditRefreshRedDotChange()
  self.CreditSystem:OnCreditRefreshRedDotChange()
end

function SM_Common_WantedPosterCredit:RequestAllWantedCreditReward()
  self.CreditSystem:RequestAllWantedCreditReward()
end

function SM_Common_WantedPosterCredit:GetWeeklyCreditRewards()
  return self.CreditSystem:GetWeeklyCreditRewards()
end

function SM_Common_WantedPosterCredit:GetCurrentWeeklyObtainableCredit()
  return self.CreditSystem:GetCurrentWeeklyObtainableCredit()
end

function SM_Common_WantedPosterCredit:IsWeeklyCreditReachMax()
  return self.CreditSystem:IsWeeklyCreditReachMax()
end

function SM_Common_WantedPosterCredit:GetWeeklyCreditItemId()
  return self.CreditSystem:GetWeeklyCreditItemId()
end

function SM_Common_WantedPosterCredit:RegisterOnWeeklyCreditDataChanged(luaobject, callback)
  return self.CreditSystem:RegisterOnWeeklyCreditDataChanged(luaobject, callback)
end

function SM_Common_WantedPosterCredit:UnRegisterOnWeeklyCreditDataChanged(BindID)
  self.CreditSystem:UnRegisterOnWeeklyCreditDataChanged(BindID)
end

function SM_Common_WantedPosterCredit:ResetWeeklyCreditData()
  self.CreditSystem:ResetWeeklyCreditData()
end

function SM_Common_WantedPosterCredit:GetWeeeklyCriditAwardIds()
  return self.CreditSystem:GetWeeeklyCriditAwardIds()
end

function SM_Common_WantedPosterCredit:GetWeeklyRefreshCountdownText()
  return self.CreditSystem:GetWeeklyRefreshCountdownText()
end

function SM_Common_WantedPosterCredit:IsWeeklyCreditUnLock()
  return self.CreditSystem:IsWeeklyCreditUnLock()
end

function SM_Common_WantedPosterCredit:GetPlayerWeeklyCreditMax()
  return self.CreditSystem:GetPlayerWeeklyCreditMax()
end

function SM_Common_WantedPosterCredit:GetPlayerWeeklyCredit()
  return self.CreditSystem:GetPlayerWeeklyCredit()
end

function SM_Common_WantedPosterCredit:GetCurWPWeeklyCredit()
  return self.CreditSystem.WeeklyCreditDelta
end

function SM_Common_WantedPosterCredit:OnUnInitialize()
end

return SM_Common_WantedPosterCredit
