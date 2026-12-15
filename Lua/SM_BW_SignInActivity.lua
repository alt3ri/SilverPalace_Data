local SM_BW_SignInActivity = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_SignInActivity.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_SignInActivity/SMC_BW_SignInActivity"):New()
SM_BW_SignInActivity.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_SignInActivity/SL_BW_SignInActivity"):New()

function SM_BW_SignInActivity:OnConstruct(MainModuleConfig)
end

function SM_BW_SignInActivity:OnInitialize(MainModuleConfig)
end

function SM_BW_SignInActivity:OnUnInitialize()
end

function SM_BW_SignInActivity:RegisterSignInActivityPopDelegate(LuaObject, Callback, ...)
  return self:GetSignInActivitySystem():RegisterSignInActivityPopDelegate(LuaObject, Callback, ...)
end

function SM_BW_SignInActivity:UnRegisterSignInActivityPopDelegate(BindID)
  self:GetSignInActivitySystem():UnRegisterSignInActivityPopDelegate(BindID)
end

function SM_BW_SignInActivity:RegisterSignInActivityDataUpdateDelegate(LuaObject, Callback, ...)
  return self:GetSignInActivitySystem():RegisterSignInActivityDataUpdateDelegate(LuaObject, Callback, ...)
end

function SM_BW_SignInActivity:UnRegisterSignInActivityDataUpdateDelegate(BindID)
  self:GetSignInActivitySystem():UnRegisterSignInActivityDataUpdateDelegate(BindID)
end

function SM_BW_SignInActivity:RegisterClaimSignInActivityRewardDelegate(LuaObject, Callback, ...)
  return self:GetSignInActivitySystem():RegisterClaimSignInActivityRewardDelegate(LuaObject, Callback, ...)
end

function SM_BW_SignInActivity:UnRegisterClaimSignInActivityRewardDelegate(BindID)
  self:GetSignInActivitySystem():UnRegisterClaimSignInActivityRewardDelegate(BindID)
end

function SM_BW_SignInActivity:HasFirstPageTurnRedDot(ActivityID)
  return self:GetSignInActivitySystem():HasFirstPageTurnRedDot(ActivityID)
end

function SM_BW_SignInActivity:MarkFirstPageTurnRead(ActivityID)
  self:GetSignInActivitySystem():MarkFirstPageTurnRead(ActivityID)
end

function SM_BW_SignInActivity:GetSignInActivitySystem()
  return self:GetSubModuleSystem("SignInActivity")
end

function SM_BW_SignInActivity:GetCurrentSignInActivityData()
  return self:GetSignInActivitySystem():GetCurrentSignInActivityData()
end

function SM_BW_SignInActivity:GetPopSignInActivityData()
  return self:GetSignInActivitySystem():GetPopSignInActivityData()
end

function SM_BW_SignInActivity:SetActivityID(ActivityID, PreparedData)
  return self:GetSignInActivitySystem():SetActivityID(ActivityID, PreparedData)
end

function SM_BW_SignInActivity:RequestSignInActivityData(ActivityID, bLockSend)
  self:GetSignInActivitySystem():RequestSignInActivityData(ActivityID, bLockSend)
end

function SM_BW_SignInActivity:RequestClaimSignInActivityReward(ActivityID, Day)
  self:GetSignInActivitySystem():RequestClaimSignInActivityReward(ActivityID, Day)
end

function SM_BW_SignInActivity:GetSignInRewardConfig(ActivityID)
  return self:GetSignInActivitySystem():GetSignInRewardConfig(ActivityID)
end

return SM_BW_SignInActivity
