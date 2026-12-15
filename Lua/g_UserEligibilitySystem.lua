local UserEligibilitySystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")

function UserEligibilitySystem:OnInitialize()
  self.PendingRealNameDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.PendingSocialEligibilityDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.bRealNameQueryPending = false
  self.bSocialEligibilityQueryPending = false
  self.bSocialEligibilityResultReceived = false
  self.bSocialRestricted = false
  self.LastSocialEligibilityReason = nil
  self.OnSocialEligibilityChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSocialEligibilityResultReceived = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bPSCommunicationRestrictionStatusKnown = false
  self._LastReportedPSCommunicationRestricted = nil
  self._LastReportedSDKSocialRestricted = nil
  self.bRealNameVerified = false
  self.AdultType = 1
  self._AgeTag = "UNKNOWN"
  self.HeLoginSuccessDelegateBindID = nil
  self.AuthenticDoneDelegateBindID = nil
  self.NetDisconnectedHandlerID = nil
  self.RoleLoginDoneHandlerID = nil
  self.SocialRestrictionReportResponseHandlerID = nil
  self.OnQueryVerifiedInfoEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnQueryVerifiedInfo, self, self.OnQueryRealNameStatusResult)
  self.OnEvaluateComplianceSocialEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnEvaluateComplianceSocial, self, self.OnQuerySocialEligibilityResult)
  _SP.Logger.Log("[UserEligibilitySystem][OnInitialize]")
end

function UserEligibilitySystem:OnPostInitialize()
  local NetWork = _SP.NetWork
  if nil == NetWork or type(NetWork.RegisterNetHandler) ~= "function" then
    _SP.Logger.LogError("[UserEligibilitySystem][OnPostInitialize] NetWork is unavailable")
  else
    local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
    self.NetEstablishHandlerID = NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnNetEstablish)
    self.NetDisconnectedHandlerID = NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self._OnNetDisconnected)
    if nil ~= NetWork.LoginType and nil ~= NetWork.LoginType.RoleLoginDone then
      self.RoleLoginDoneHandlerID = NetWork:RegisterNetHandler(NetWork.LoginType.RoleLoginDone, self, self._OnRoleLoginDone)
    else
      _SP.Logger.LogError("[UserEligibilitySystem][OnPostInitialize] RoleLoginDone event is unavailable")
    end
    local MsgInfo = _SP.MsgInfo
    local ReportResponseMsgType = MsgInfo and MsgInfo.MsgType and MsgInfo.MsgType.SC_FRIEND_REPORT_SOCIAL_RESTRICT_RSP
    if nil ~= ReportResponseMsgType then
      self.SocialRestrictionReportResponseHandlerID = NetWork:RegisterNetHandler(ReportResponseMsgType.cmd, self, self._OnSocialRestrictionReportResponse)
    else
      _SP.Logger.LogError("[UserEligibilitySystem][OnPostInitialize] social restriction report response is unavailable")
    end
  end
  local Authentic = _SP.VersionUpdateManager.Authentic
  self.HeLoginSuccessDelegateBindID = Authentic:RegisterHeLoginDelegate(self, self._OnHeLoginSucceeded)
  self.AuthenticDoneDelegateBindID = Authentic:RegisterAuthenticDoneDelegate(self, self._OnAuthenticDone)
  if Authentic.IsLoggedIn == true then
    self:_OnHeLoginSucceeded()
    self:_OnAuthenticDone()
  end
  if self:_IsGameServerLoginReady() then
    self:_FlushSocialRestrictionReports("AlreadyRoleLoggedIn")
  end
  _SP.Logger.LogFormat("[UserEligibilitySystem][OnPostInitialize] handlers registered establish=%s disconnected=%s roleLoginDone=%s reportResponse=%s heLoginSuccess=%s authenticDone=%s", tostring(self.NetEstablishHandlerID), tostring(self.NetDisconnectedHandlerID), tostring(self.RoleLoginDoneHandlerID), tostring(self.SocialRestrictionReportResponseHandlerID), tostring(self.HeLoginSuccessDelegateBindID), tostring(self.AuthenticDoneDelegateBindID))
end

function UserEligibilitySystem:_IsNetworkEstablished()
  local NetWork = _SP.NetWork
  if nil == NetWork then
    _SP.Logger.LogWarn("[UserEligibilitySystem][_IsNetworkEstablished] NetWork is unavailable")
    return false
  end
  if type(NetWork.GetConnectionState) ~= "function" then
    _SP.Logger.LogWarn("[UserEligibilitySystem][_IsNetworkEstablished] GetConnectionState is unavailable")
    return false
  end
  if nil == NetWork.ConnectionState then
    _SP.Logger.LogWarn("[UserEligibilitySystem][_IsNetworkEstablished] ConnectionState is unavailable")
    return false
  end
  local CurrentState = NetWork:GetConnectionState()
  local bEstablished = CurrentState == NetWork.ConnectionState.Established
  if not bEstablished then
    _SP.Logger.LogWarn("[UserEligibilitySystem][_IsNetworkEstablished] connection is not established, state=" .. tostring(CurrentState))
  end
  return bEstablished
end

function UserEligibilitySystem:_OnNetDisconnected()
  self._LastReportedPSCommunicationRestricted = nil
  self._LastReportedSDKSocialRestricted = nil
end

function UserEligibilitySystem:_IsGameServerLoginReady()
  local NetWork = _SP.NetWork
  return nil ~= NetWork and nil ~= NetWork.LoginType and NetWork.loginState == NetWork.LoginType.RoleLoginDone
end

function UserEligibilitySystem:_SendSocialRestrictionReport(Item, bRestricted, Reason)
  if not self:_IsGameServerLoginReady() then
    _SP.Logger.LogFormat("[UserEligibilitySystem][_SendSocialRestrictionReport] deferred until role login, item=%s reason=%s", tostring(Item), tostring(Reason))
    return false
  end
  if not self:_IsNetworkEstablished() then
    return false
  end
  if type(bRestricted) ~= "boolean" then
    _SP.Logger.LogWarn("[UserEligibilitySystem][_SendSocialRestrictionReport] rejected: invalid state item=%s", tostring(Item))
    return false
  end
  local MsgEnum = _SP.MsgEnum and _SP.MsgEnum.EnmSocialRestrictReport
  local RequestMsgType = _SP.MsgInfo and _SP.MsgInfo.MsgType and _SP.MsgInfo.MsgType.CS_FRIEND_REPORT_SOCIAL_RESTRICT_REQ
  if nil == MsgEnum or nil == RequestMsgType then
    _SP.Logger.LogError("[UserEligibilitySystem][_SendSocialRestrictionReport] protocol is unavailable")
    return false
  end
  local bReported
  local body = {
    ps_communication_restricted = MsgEnum.SOCIAL_RESTRICT_REPORT_UNCHANGED,
    sdk_social_restricted = MsgEnum.SOCIAL_RESTRICT_REPORT_UNCHANGED
  }
  local ReportValue = bRestricted and MsgEnum.SOCIAL_RESTRICT_REPORT_ON or MsgEnum.SOCIAL_RESTRICT_REPORT_OFF
  if "PS" == Item then
    if self._LastReportedPSCommunicationRestricted == bRestricted then
      return true
    end
    body.ps_communication_restricted = ReportValue
    self._LastReportedPSCommunicationRestricted = bRestricted
    bReported = true
  elseif "SDK" == Item then
    if self._LastReportedSDKSocialRestricted == bRestricted then
      return true
    end
    body.sdk_social_restricted = ReportValue
    self._LastReportedSDKSocialRestricted = bRestricted
    bReported = true
  else
    _SP.Logger.LogWarn("[UserEligibilitySystem][_SendSocialRestrictionReport] rejected: unknown item=%s", tostring(Item))
    return false
  end
  if bReported then
    _SP.Logger.LogFormat("[UserEligibilitySystem][_SendSocialRestrictionReport] request item=%s value=%s reason=%s", tostring(Item), tostring(ReportValue), tostring(Reason))
    _SP.NetWork:SendPak(RequestMsgType, body, false)
  end
  return true
end

function UserEligibilitySystem:_FlushSocialRestrictionReports(Reason)
  if self.bSocialEligibilityResultReceived then
    self:_SendSocialRestrictionReport("SDK", self.bSocialRestricted, Reason)
  end
end

function UserEligibilitySystem:_OnRoleLoginDone()
  _SP.Logger.Log("[UserEligibilitySystem][_OnRoleLoginDone] flush social restriction reports")
  self:_FlushSocialRestrictionReports("RoleLoginDone")
end

function UserEligibilitySystem:_OnSocialRestrictionReportResponse(Response)
  if nil == Response then
    _SP.Logger.LogWarn("[UserEligibilitySystem][_OnSocialRestrictionReportResponse] response is nil")
    return
  end
  _SP.Logger.LogFormat("[UserEligibilitySystem][_OnSocialRestrictionReportResponse] result=%s ps=%s sdk=%s", tostring(Response.result), tostring(Response.ps_communication_restricted), tostring(Response.sdk_social_restricted))
  if 0 ~= Response.result then
    self._LastReportedPSCommunicationRestricted = nil
    self._LastReportedSDKSocialRestricted = nil
    _SP.Logger.LogWarn("[UserEligibilitySystem][_OnSocialRestrictionReportResponse] failed result=%s", tostring(Response.result))
  end
end

function UserEligibilitySystem:_OnHeLoginSucceeded()
  local IsCNRegion = _SP.CPPUtil.IsCNRegion()
  _SP.Logger.LogFormat("[UserEligibilitySystem][_OnHeLoginSucceeded] trigger eligibility queries IsCNRegion=%s", tostring(IsCNRegion))
end

function UserEligibilitySystem:_OnAuthenticDone()
  local Result = _SP.VersionUpdateManager.Authentic.RealNameResult
  if nil == Result then
    _SP.Logger.LogWarn("[UserEligibilitySystem][_OnAuthenticDone] login real-name result is not ready")
    return
  end
  self:OnRealNameStatusResult(Result.bVerified, Result.Adult, Result.Age, Result.Code, Result.AgeTag, "AuthenticDone")
  if self:_ShouldQuerySocialEligibility() then
    self:_RequestSocialEligibility("AuthenticDone")
  end
end

function UserEligibilitySystem:_RequestPSCommunicationRestrictionStatus()
  local PSApiSystem = _SP.PSApiSystem
  if nil == PSApiSystem or type(PSApiSystem.QueryCommunicationRestrictionStatus) ~= "function" then
    _SP.Logger.LogWarn("[UserEligibilitySystem][_RequestPSCommunicationRestrictionStatus][PS][SocialRestriction][PLATFORM_REQUEST] PSApiSystem is unavailable")
    return false
  end
  self.PSCommunicationRestrictionGeneration = self.PSCommunicationRestrictionGeneration + 1
  local Generation = self.PSCommunicationRestrictionGeneration
  self.PSCommunicationRestrictionRequestId = nil
  self.bPSCommunicationRestrictionResponseReceived = false
  local RequestId = PSApiSystem:QueryCommunicationRestrictionStatus(function(Status, bRestricted, ErrorCode, CallbackRequestId)
    self:_OnPSCommunicationRestrictionStatusResponse(Status, bRestricted, ErrorCode, CallbackRequestId, Generation)
  end, true)
  if nil == RequestId then
    if self.PSCommunicationRestrictionGeneration == Generation then
      self.PSCommunicationRestrictionGeneration = self.PSCommunicationRestrictionGeneration + 1
      self.bPSCommunicationRestrictionResponseReceived = true
    end
    _SP.Logger.LogWarn("[UserEligibilitySystem][_RequestPSCommunicationRestrictionStatus][PS][SocialRestriction][PLATFORM_REQUEST] rejected: request=nil generation=%s", tostring(Generation))
    return false
  end
  if self.PSCommunicationRestrictionGeneration == Generation and not self.bPSCommunicationRestrictionResponseReceived then
    self.PSCommunicationRestrictionRequestId = RequestId
  end
  _SP.Logger.LogFormat("[UserEligibilitySystem][_RequestPSCommunicationRestrictionStatus][PS][SocialRestriction][PLATFORM_REQUEST] request=%s generation=%s showDialog=true", tostring(RequestId), tostring(Generation))
  return true
end

function UserEligibilitySystem:_OnPSCommunicationRestrictionStatusResponse(Status, bRestricted, ErrorCode, RequestId, Generation)
  if Generation ~= self.PSCommunicationRestrictionGeneration or self.PSCommunicationRestrictionRequestId ~= nil and RequestId ~= self.PSCommunicationRestrictionRequestId then
    _SP.Logger.LogWarn("[UserEligibilitySystem][_OnPSCommunicationRestrictionStatusResponse][PS][SocialRestriction][PLATFORM_RESPONSE] ignore stale request=%s generation=%s current=%s", tostring(RequestId), tostring(Generation), tostring(self.PSCommunicationRestrictionGeneration))
    return
  end
  self.PSCommunicationRestrictionRequestId = nil
  self.bPSCommunicationRestrictionResponseReceived = true
  _SP.Logger.LogFormat("[UserEligibilitySystem][_OnPSCommunicationRestrictionStatusResponse][PS][SocialRestriction][PLATFORM_RESPONSE] request=%s status=%s error=%s restricted=%s", tostring(RequestId), tostring(Status), tostring(ErrorCode), tostring(bRestricted))
  if 0 == Status and 0 == ErrorCode and type(bRestricted) == "boolean" then
    self.bPSCommunicationRestricted = bRestricted
    self.bPSCommunicationRestrictionStatusKnown = true
    self:_SendSocialRestrictionReport("PS", bRestricted, "HeLoginSucceeded")
  else
    _SP.Logger.LogWarn("[UserEligibilitySystem][_OnPSCommunicationRestrictionStatusResponse][PS][SocialRestriction][PLATFORM_RESPONSE] query failed request=%s status=%s error=%s", tostring(RequestId), tostring(Status), tostring(ErrorCode))
  end
end

function UserEligibilitySystem:_OnNetEstablish(info)
  _SP.Logger.LogFormat("[UserEligibilitySystem][_OnNetEstablish] NetEventType=%s", tostring(type(info) == "table" and info.NetEventType or nil))
  if self:_IsGameServerLoginReady() then
    self:_FlushSocialRestrictionReports("NetEstablished")
  end
end

function UserEligibilitySystem:OnUnInitialize()
  if self.OnQueryVerifiedInfoEventID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnQueryVerifiedInfoEventID)
    self.OnQueryVerifiedInfoEventID = nil
  end
  if self.OnEvaluateComplianceSocialEventID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnEvaluateComplianceSocialEventID)
    self.OnEvaluateComplianceSocialEventID = nil
  end
  if self.PendingRealNameDelegate then
    self.PendingRealNameDelegate:UnBind()
    self.PendingRealNameDelegate = nil
  end
  if self.PendingSocialEligibilityDelegate then
    self.PendingSocialEligibilityDelegate:UnBind()
    self.PendingSocialEligibilityDelegate = nil
  end
  self.bRealNameQueryPending = false
  self.bSocialEligibilityQueryPending = false
  self.bSocialEligibilityResultReceived = false
  if self.OnSocialEligibilityChanged then
    self.OnSocialEligibilityChanged:RemoveAll()
    self.OnSocialEligibilityChanged = nil
  end
  if self.OnSocialEligibilityResultReceived then
    self.OnSocialEligibilityResultReceived:RemoveAll()
    self.OnSocialEligibilityResultReceived = nil
  end
  self.bSocialRestricted = false
  self._LastReportedPSCommunicationRestricted = nil
  self._LastReportedSDKSocialRestricted = nil
  self.LastSocialEligibilityReason = nil
  self.bRealNameVerified = false
  self.AdultType = 1
  self._AgeTag = "UNKNOWN"
  local NetWork = _SP.NetWork
  if nil ~= self.NetEstablishHandlerID then
    if nil ~= NetWork then
      NetWork:UnRegisterNetHandler(self.NetEstablishHandlerID)
    end
    self.NetEstablishHandlerID = nil
  end
  if nil ~= self.NetDisconnectedHandlerID then
    if nil ~= NetWork then
      NetWork:UnRegisterNetHandler(self.NetDisconnectedHandlerID)
    end
    self.NetDisconnectedHandlerID = nil
  end
  if nil ~= self.RoleLoginDoneHandlerID then
    if nil ~= NetWork then
      NetWork:UnRegisterNetHandler(self.RoleLoginDoneHandlerID)
    end
    self.RoleLoginDoneHandlerID = nil
  end
  if nil ~= self.SocialRestrictionReportResponseHandlerID then
    if nil ~= NetWork then
      NetWork:UnRegisterNetHandler(self.SocialRestrictionReportResponseHandlerID)
    end
    self.SocialRestrictionReportResponseHandlerID = nil
  end
  local Authentic = _SP.VersionUpdateManager.Authentic
  Authentic:UnRegisterHeLoginDelegate(self.HeLoginSuccessDelegateBindID)
  self.HeLoginSuccessDelegateBindID = nil
  Authentic:UnRegisterAuthenticDoneDelegate(self.AuthenticDoneDelegateBindID)
  self.AuthenticDoneDelegateBindID = nil
  self.bPSCommunicationRestrictionStatusKnown = false
  _SP.Logger.Log("[UserEligibilitySystem][OnUnInitialize]")
end

function UserEligibilitySystem:QueryRealNameStatus(LuaObject, Callback, ...)
  if self.PendingRealNameDelegate == nil then
    _SP.Logger.LogWarn("[UserEligibilitySystem][QueryRealNameStatus] delegate is not initialized")
    return false
  end
  if self.bRealNameQueryPending then
    _SP.Logger.LogWarn("[UserEligibilitySystem][QueryRealNameStatus] request is already pending")
    return false
  end
  if nil == UE or nil == UE.ULoginExtension or nil == UE.ULoginExtension.QueryVerifiedInfo then
    _SP.Logger.LogWarn("[UserEligibilitySystem][QueryRealNameStatus] API is unavailable")
    return false
  end
  if not self:_IsAuthReady() then
    _SP.Logger.LogWarn("[UserEligibilitySystem][QueryRealNameStatus] skipped: auth not ready")
    return false
  end
  self.PendingRealNameDelegate:Bind(LuaObject, Callback, ...)
  if not self.PendingRealNameDelegate:IsBinded() then
    return false
  end
  self.bRealNameQueryPending = true
  UE.ULoginExtension.QueryVerifiedInfo()
  return true
end

function UserEligibilitySystem:OnQueryRealNameStatusResult(bVerified, Adult, Age, Code, AgeTag)
  self.bRealNameQueryPending = false
  local CompletedDelegate = self.PendingRealNameDelegate
  self.PendingRealNameDelegate = _SP.DeclarationUtil.LuaDelegate()
  if CompletedDelegate then
    CompletedDelegate:ExecuteIfBind(bVerified, Adult, Age, Code, AgeTag)
    CompletedDelegate:UnBind()
  end
end

function UserEligibilitySystem:QuerySocialEligibility(LuaObject, Callback, ...)
  if not self:_ShouldQuerySocialEligibility() then
    _SP.Logger.Log("[UserEligibilitySystem][QuerySocialEligibility] skipped: account does not require SDK social eligibility")
    return false
  end
  if self.PendingSocialEligibilityDelegate == nil then
    _SP.Logger.LogWarn("[UserEligibilitySystem][QuerySocialEligibility] delegate is not initialized")
    return false
  end
  if self.bSocialEligibilityQueryPending then
    _SP.Logger.LogWarn("[UserEligibilitySystem][QuerySocialEligibility] request is already pending")
    return false
  end
  if nil == UE or nil == UE.ULoginExtension or nil == UE.ULoginExtension.EvaluateComplianceSocial then
    _SP.Logger.LogWarn("[UserEligibilitySystem][QuerySocialEligibility] API is unavailable")
    return false
  end
  if not self:_IsAuthReady() then
    _SP.Logger.LogWarn("[UserEligibilitySystem][QuerySocialEligibility] skipped: auth not ready")
    return false
  end
  self.PendingSocialEligibilityDelegate:Bind(LuaObject, Callback, ...)
  if not self.PendingSocialEligibilityDelegate:IsBinded() then
    return false
  end
  self.bSocialEligibilityQueryPending = true
  UE.ULoginExtension.EvaluateComplianceSocial()
  return true
end

function UserEligibilitySystem:_ShouldQuerySocialEligibility()
  return not _SP.CPPUtil.IsCNRegion() and (self:IsChild() or self:IsTeenager())
end

function UserEligibilitySystem:OnQuerySocialEligibilityResult(States, Message)
  self.bSocialEligibilityQueryPending = false
  local CompletedDelegate = self.PendingSocialEligibilityDelegate
  self.PendingSocialEligibilityDelegate = _SP.DeclarationUtil.LuaDelegate()
  if CompletedDelegate then
    CompletedDelegate:ExecuteIfBind(States, Message)
    CompletedDelegate:UnBind()
  end
end

function UserEligibilitySystem:_IsAuthReady()
  if _SP.GEnv == nil or _SP.GEnv.AuthRequired ~= true then
    return false
  end
  local VersionUpdateManager = _SP.VersionUpdateManager
  if nil == VersionUpdateManager then
    _SP.Logger.LogWarn("[UserEligibilitySystem][_IsAuthReady] VersionUpdateManager is nil")
    return false
  end
  return true == VersionUpdateManager:IsOnHeLogin()
end

function UserEligibilitySystem:IsSocialRestricted()
  return self.bSocialRestricted == true
end

function UserEligibilitySystem:GetLastSocialEligibilityReason()
  return self.LastSocialEligibilityReason
end

function UserEligibilitySystem:RegisterOnSocialEligibilityChangedDelegate(LuaObject, Callback, ...)
  if self.OnSocialEligibilityChanged == nil then
    _SP.Logger.LogError("[UserEligibilitySystem][RegisterOnSocialEligibilityChangedDelegate] delegate is nil")
    return nil
  end
  return self.OnSocialEligibilityChanged:Register(LuaObject, Callback, ...)
end

function UserEligibilitySystem:UnRegisterOnSocialEligibilityChangedDelegate(BindID)
  if self.OnSocialEligibilityChanged == nil then
    return
  end
  self.OnSocialEligibilityChanged:UnRegister(BindID)
end

function UserEligibilitySystem:RegisterOnSocialEligibilityResultReceivedDelegate(LuaObject, Callback, ...)
  if self.OnSocialEligibilityResultReceived == nil then
    _SP.Logger.LogError("[UserEligibilitySystem][RegisterOnSocialEligibilityResultReceivedDelegate] result delegate is nil")
    return nil
  end
  return self.OnSocialEligibilityResultReceived:Register(LuaObject, Callback, ...)
end

function UserEligibilitySystem:UnRegisterOnSocialEligibilityResultReceivedDelegate(BindID)
  if self.OnSocialEligibilityResultReceived == nil then
    return
  end
  self.OnSocialEligibilityResultReceived:UnRegister(BindID)
end

function UserEligibilitySystem:_RequestSocialEligibility(Reason)
  local IsCNRegion = _SP.CPPUtil.IsCNRegion()
  local Accepted = self:QuerySocialEligibility(self, self.OnSocialEligibilityResult, Reason)
  _SP.Logger.LogFormat("[UserEligibilitySystem][_RequestSocialEligibility] accepted=%s reason=%s IsCNRegion=%s", tostring(Accepted), tostring(Reason), tostring(IsCNRegion))
  if true == Accepted then
    self.LastSocialEligibilityReason = Reason
  else
    _SP.Logger.LogWarn("[UserEligibilitySystem][_RequestSocialEligibility] rejected, reason=%s", tostring(Reason))
  end
  return Accepted
end

function UserEligibilitySystem:OnSocialEligibilityResult(States, Message, Reason)
  local IsCNRegion = _SP.CPPUtil.IsCNRegion()
  local bRestricted = 1 ~= States
  local LogReason = Reason or self.LastSocialEligibilityReason
  local bValidStates = type(States) == "number"
  if bValidStates then
    self.bSocialEligibilityResultReceived = true
  end
  _SP.Logger.LogFormat("[UserEligibilitySystem][OnSocialEligibilityResult] result states=%s restricted=%s reason=%s message=%s IsCNRegion=%s", tostring(States), tostring(bRestricted), tostring(LogReason), tostring(Message), tostring(IsCNRegion))
  if bRestricted ~= self.bSocialRestricted then
    self.bSocialRestricted = bRestricted
    if self.OnSocialEligibilityChanged then
      self.OnSocialEligibilityChanged:Broadcast(bRestricted)
    end
  end
  if bValidStates then
    if self.OnSocialEligibilityResultReceived then
      self.OnSocialEligibilityResultReceived:Broadcast(bRestricted)
    end
    self:_SendSocialRestrictionReport("SDK", bRestricted, LogReason)
  end
end

function UserEligibilitySystem:_RequestRealNameStatus(Reason)
  local IsCNRegion = _SP.CPPUtil.IsCNRegion()
  local Accepted = self:QueryRealNameStatus(self, self.OnRealNameStatusResult, Reason)
  _SP.Logger.LogFormat("[UserEligibilitySystem][_RequestRealNameStatus] accepted=%s reason=%s IsCNRegion=%s", tostring(Accepted), tostring(Reason), tostring(IsCNRegion))
  if true ~= Accepted then
    _SP.Logger.LogWarn("[UserEligibilitySystem][_RequestRealNameStatus] rejected, reason=%s", tostring(Reason))
  end
  return Accepted
end

function UserEligibilitySystem:OnRealNameStatusResult(bVerified, Adult, Age, Code, AgeTag, Reason)
  local IsCNRegion = _SP.CPPUtil.IsCNRegion()
  self.bRealNameVerified = true == bVerified
  self.AdultType = type(Adult) == "number" and Adult or 1
  self._AgeTag = type(AgeTag) == "string" and AgeTag or "UNKNOWN"
  _SP.Logger.LogFormat("[UserEligibilitySystem][OnRealNameStatusResult] verified=%s adult=%s age=%s ageTag=%s code=%s reason=%s IsCNRegion=%s", tostring(bVerified), tostring(Adult), tostring(Age), tostring(AgeTag), tostring(Code), tostring(Reason), tostring(IsCNRegion))
end

function UserEligibilitySystem:IsRealNameVerified()
  return self.bRealNameVerified == true
end

function UserEligibilitySystem:GetAdultType()
  return self.AdultType
end

function UserEligibilitySystem:IsChild()
  return self._AgeTag == "CHILD"
end

function UserEligibilitySystem:IsTeenager()
  return self._AgeTag == "TEEN"
end

function UserEligibilitySystem:IsAdult()
  local GEnv = _SP.GEnv
  if nil == GEnv or GEnv.AuthRequired ~= true then
    return true
  end
  return self._AgeTag == "ADULT"
end

return UserEligibilitySystem
