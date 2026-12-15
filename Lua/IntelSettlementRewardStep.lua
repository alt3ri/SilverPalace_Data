local IntelSettlementRewardStep = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SettlementStep/IntelSettlementCommonStep")

function IntelSettlementRewardStep:GetSettlementRewardList()
  return self:TryProxyCall("GetSettlementRewardList") or {}
end

return IntelSettlementRewardStep
