local s_UINT_FNW_SignInActivity = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_SignInActivity:OnConstruct()
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_SIGNIN_ACTIVITY_DATA.cmd, self, self.OnRecvActivityInfo)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_SIGNIN_ACTIVITY_REWARD.cmd, self, self.OnRecvActivityReward)
  self.TestSignActivityID = 1
  self.TestSignActivityDay = 1
end

function s_UINT_FNW_SignInActivity:OnInitialize()
  self.SignInActivityModule = self:GetOtherSubModule("SignInActivity")
  if not self.SignInActivityModule then
    _SP.Logger.LogError("s_UINT_FNW_SignInActivity:OnInitialize SignInActivityModule is nil")
    return
  end
  self.SignInActivitySystem = self.SignInActivityModule:GetSignInActivitySystem()
  self.SignInActivityModule:SetActivityID(self.TestSignActivityID)
  self.SignInActivityModule:RequestSignInActivityData(self.TestSignActivityID)
end

function s_UINT_FNW_SignInActivity:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_SIGNIN_ACTIVITY_DATA.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_SIGNIN_ACTIVITY_REWARD.cmd)
end

function s_UINT_FNW_SignInActivity:ModifySignInActivityData(p_day, is_signed_in)
  p_day = p_day or 0
  local SignInActivityData = self.SignInActivityModule:GetCurrentSignInActivityData()
  if not SignInActivityData.bValid then
    _SP.Logger.LogError("s_UINT_FNW_SignInActivity:ModifySignInActivityData CurrentSignInActivityData is not valid ActivityID:%d", SignInActivityData.ActivityID)
    return
  end
  if not SignInActivityData.RewardInfoList then
    _SP.Logger.LogError("SignInActivityData.RewardInfoList is nil ActivityID:%d ", SignInActivityData.ActivityID)
    return
  end
  local RewardInfo = SignInActivityData.RewardInfoList[p_day]
  if not RewardInfo then
    _SP.Logger.LogError("SignInActivityData.RewardInfoList does not contains this Day:%d RewardInfoList Length:%d ActivityID:%d ", p_day, _SP.SPUtil.CountTableNum(SignInActivityData.RewardInfoList), SignInActivityData.ActivityID)
    return
  end
  RewardInfo.HasLogin = is_signed_in
  RewardInfo.HasClaimed = false
  RewardInfo.CanClaim = RewardInfo.HasLogin and not RewardInfo.HasClaimed
  self.SignInActivitySystem:BroadcastSignInActivityDataUpdateDelegate()
end

function s_UINT_FNW_SignInActivity:OnRecvActivityInfo(lua_obj, callback, body)
  local msg = self.SignInActivitySystem:GetDebugMsgActivityData(self.TestSignActivityID)
  
  local function errorFunc(errorinfo)
    _SP.Logger.LogWarn("s_UINT_FNW_SignInActivity:OnRecv_ActivityInfo ", tostring(errorinfo))
  end
  
  xpcall(callback, errorFunc, lua_obj, msg)
end

function s_UINT_FNW_SignInActivity:OnRecvActivityReward(lua_obj, callback, body)
  local msg = self.SignInActivitySystem:GetDebugMsgActivityReward(self.TestSignActivityID, self.TestSignActivityDay)
  
  local function errorFunc(errorinfo)
    _SP.Logger.LogWarn("s_UINT_FNW_SignInActivity:OnRecv_ActivityReward ", tostring(errorinfo))
  end
  
  xpcall(callback, errorFunc, lua_obj, msg)
end

return s_UINT_FNW_SignInActivity
