local Authentic = {}
local isLogining = false

function Authentic:OnInitialize()
  self.OnHeLoginEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnHeLogin, self, self.OnHeLogin)
  self.OnHeLogoutEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnHeLogout, self, self.OnHeLogout)
  self.OnAntiAddictionID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnAntiAddiction, self, self.OnAntiAddiction)
  self.OnAntiAddictionPopUpResultID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnAntiAddictionPopUpResult, self, self.OnAntiAddictionPopUpResult)
  self.OnAuthPopUpResultEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnAuthPopUpResult, self, self.OnAuthPopUpResult)
  self.OnHeLoginDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHeLogoutDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnOpenDialogDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAuthenticDone = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ChannelName = ""
  self.IsLoggedIn = false
  self.CachedUserName = ""
  self.RealNameResult = nil
  self.IsAntiAddictionBlocked = false
end

function Authentic:OnUnInitialize()
  if self.OnAuthPopUpResultEventID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnAuthPopUpResultEventID)
    self.OnAuthPopUpResultEventID = nil
  end
  _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnHeLoginEventID)
  self.OnHeLoginEventID = nil
  _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnHeLogoutEventID)
  self.OnHeLogoutEventID = nil
  if self.OnVerifiedID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnVerifiedID)
    self.OnVerifiedID = nil
  end
  _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnAntiAddictionID)
  self.OnAntiAddictionID = nil
  if self.OnAntiAddictionPopUpResultID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnAntiAddictionPopUpResultID)
    self.OnAntiAddictionPopUpResultID = nil
  end
end

function Authentic:IsInAudit()
  return _SP.VersionUpdateManager.IsAuditVersion
end

function Authentic:IsGuestLogin()
  local manager = _SP.VersionUpdateManager
  if not manager:IsOnHeLogin() then
    return nil
  end
  local channelName = manager.AuthenticInfo.ChannelName
  if type(channelName) ~= "string" or "" == channelName then
    return nil
  end
  return string.lower(channelName) == "guest"
end

function Authentic:InitChannelName()
  local channelName, buildChannel = _SP.CPPUtil.GetLoginChannelName()
  self.ChannelName = channelName
  _SP.Logger.Log(string.format("Authentic:InitChannelName, BuildChannel = %s, ChannelName = %s", tostring(buildChannel), tostring(self.ChannelName)))
end

function Authentic:SetChannelName(inChannelName)
  if nil == inChannelName or "" == inChannelName then
    return
  end
  self.ChannelName = inChannelName
  if _SP.LocalCacheManager then
    _SP.LocalCacheManager:SaveCommonSetting(1, _SP.LocalCacheManager.SystemType.Login, "ChannelName", self.ChannelName)
    _SP.Logger.Log("Authentic:SetChannelName, ChannelName = " .. self.ChannelName)
  end
end

local function LogPS5OnlyCall(funcName)
  _SP.Logger.LogWarn(string.format("[Authentic] %s is PS5 only, ignored on current platform", tostring(funcName)))
end

function Authentic:OpenPSNBindLogin(info, reason)
  LogPS5OnlyCall("OpenPSNBindLogin")
  return false
end

function Authentic:HeLogin(inChannelName)
  _SP.Logger.Log("Authentic:HeLogin")
  if isLogining then
    _SP.Logger.Log("Authentic:HeLogin is logining")
    return false
  end
  self.IsAntiAddictionBlocked = false
  self.RealNameResult = nil
  local channelName = type(inChannelName) == "string" and inChannelName or nil
  if nil == channelName or "" == channelName then
    if nil == self.ChannelName or "" == self.ChannelName then
      self:InitChannelName()
    end
    channelName = self.ChannelName
  end
  _SP.Logger.Log("Authentic:HeLogin, ChannelName = " .. channelName)
  _SP.Logger.Log("[Authentic] PC macro branch on non-Win64 runtime, use SDK HeLogin")
  _SP.TrackSystem:ActiveAppLifecycleTrack({}, 8)
  local isOverseaPkg = not _SP.CPPUtil.IsCNRegion()
  local isInAudit = self:IsInAudit()
  local disabledChannels = isOverseaPkg and true == isInAudit and "" or "guest"
  if nil == isInAudit then
    _SP.Logger.LogWarn("[Authentic] HeLogin audit state unknown, request disabling guest entry")
  end
  _SP.Logger.Log(string.format("[Authentic] HeLogin guest entry policy: oversea=%s, audit=%s, disabledChannels=%s", tostring(isOverseaPkg), tostring(isInAudit), disabledChannels))
  local ForensicWatermark = UE.USPForensicWatermarkSubsystem
  if true == isInAudit and ForensicWatermark and ForensicWatermark.SetInvisibleWatermarkEnabled then
    ForensicWatermark.SetInvisibleWatermarkEnabled(true)
  end
  UE.ULoginExtension.SetDisabledChannels(disabledChannels)
  UE.ULoginExtension.Login(channelName)
  isLogining = true
  _SP.Logger.Log("Authentic:HeLogin disable input")
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if RoleManager then
    RoleManager:DisableAllInputAction(true)
  end
  return true
end

function Authentic:HeLogout(bClearHistory)
  if nil == bClearHistory then
    bClearHistory = false
  end
  _SP.Logger.Log(string.format("Authentic:HeLogout, bClearHistory = %s", tostring(bClearHistory)))
  UE.ULoginExtension.Logout(self.ChannelName, bClearHistory)
end

function Authentic:OnHeLogin(State, HeLoginInfo)
  _SP.Logger.Log("Authentic:OnHeLogin enable input")
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if RoleManager then
    RoleManager:DisableAllInputAction(false)
  end
  isLogining = false
  if 1 == State then
    _SP.TrackSystem:ActiveAppLifecycleTrack({
      result = 0,
      message = tostring(State)
    }, 45)
  else
    _SP.TrackSystem:ActiveAppLifecycleTrack({
      result = 1,
      message = tostring(State)
    }, 45)
  end
  if 0 == State then
    _SP.Logger.Log("Authentic:OnHeLogin Failed")
    self:OnHeLogin_Failed()
  elseif 1 == State then
    _SP.Logger.Log("Authentic:OnHeLogin Successed")
    self:OnHeLogin_Successed(HeLoginInfo)
  elseif 2 == State then
    _SP.Logger.Log("Authentic:OnHeLogin Canceled")
    self:OnHeLogin_Canceled()
  elseif 3 == State then
    _SP.Logger.Log("Authentic:OnHeLogin WhiteBlocked")
    self:OnHeLogin_WhiteBlocked()
  elseif 4 == State then
    _SP.Logger.Log("Authentic:OnHeLogin DeviceBlocked")
    self:OnHeLogin_DeviceBlocked()
  elseif 6 == State then
    self:OnHeLogin_NetworkError()
  elseif 10 == State then
    self:OnHeLogin_NeedPrivacyAuth()
  else
    _SP.Logger.LogError("Authentic:OnHeLogin invalid State " .. State)
  end
end

function Authentic:OnHeLogin_Failed()
  local args = {}
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = 1,
    message = "login_failed"
  }, 10)
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1040)
  args.isNotShowClose = true
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1038)
  args.luaObject = self
  args.confirmCallBack = self.HeLogin
  args.ConfirmDescId = 1041
  self.OnOpenDialogDelegate:Broadcast(args)
end

function Authentic:OnHeLogin_Successed(HeLoginInfo)
  local UserId = HeLoginInfo.UserInfo.SdkUid
  _SP.Logger.Log(string.format("Authentic:OnHeLogin_Successed ChannelUid=%s SdkUid=%s", tostring(HeLoginInfo.ChannelUid), tostring(HeLoginInfo.UserInfo.SdkUid)))
  local regionUtil = _SP.VersionUpdateManager.RegionUtil
  regionUtil:SetUserRegion(regionUtil:GetRawUserInfoRegion(), UserId)
  self.CachedUserName = HeLoginInfo.UserInfo.ChannelUserName
  _SP.VersionUpdateManager:UpdateAuthenticInfo(HeLoginInfo.ChannelName, HeLoginInfo.UserInfo.ChannelToken, HeLoginInfo.UserInfo.HeiToken, HeLoginInfo.ChannelUid, HeLoginInfo.UserInfo.Version)
  _SP.VersionUpdateManager:SetUserId(UserId)
  local selectionData = _SP.VersionUpdateManager:GetServerSelectionData()
  selectionData:SetAccount(UserId, HeLoginInfo.UserInfo.ServerId, HeLoginInfo.UserInfo.WhiteServerList)
  _SP.Logger.Log(string.format("[ServerSelection] SdkLoginInfo serverId=%s whiteServerList=%s", tostring(HeLoginInfo.UserInfo.ServerId), tostring(HeLoginInfo.UserInfo.WhiteServerList)))
  selectionData:SetSdkRoles(HeLoginInfo.UserInfo.RoleInfoList)
  _SP.VersionUpdateManager:SetOnHeLogin(true)
  _SP.LocalCacheManager:SetUser(UserId)
  _SP.NetWork:SetUserID(UserId)
  _SP.TrackSystem:UpdateUserInfo()
  _SP.TrackSystem:ActiveAppLifecycleTrack({result = 0, message = ""}, 10)
  self.OnVerifiedID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnVerified, self, self.OnVerified)
  isLogining = true
  _SP.TrackSystem:ActiveAppLifecycleTrack({}, 15)
  UE.ULoginExtension.RegistAntiAddictCallback()
  _SP.Logger.Log("ULoginExtension.GetVerifiedInfo")
  UE.ULoginExtension.GetVerifiedInfo()
  if self.OnHeLoginDelegate then
    self.OnHeLoginDelegate:Broadcast()
  end
end

function Authentic:OnHeLogin_Canceled()
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = 1,
    message = "login_canceled"
  }, 10)
end

function Authentic:OnHeLogin_WhiteBlocked()
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = 1,
    message = "white_blocked"
  }, 10)
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1040)
  args.isNotShowClose = true
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010000125)
  args.luaObject = self
  args.confirmCallBack = self.HeLogin
  args.ConfirmDescId = 1041
  self.OnOpenDialogDelegate:Broadcast(args)
end

function Authentic:OnHeLogin_DeviceBlocked()
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = 1,
    message = "device_blocked"
  }, 10)
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1040)
  args.isNotShowClose = true
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010000126)
  args.luaObject = self
  args.confirmCallBack = self.HeLogin
  args.ConfirmDescId = 1041
  self.OnOpenDialogDelegate:Broadcast(args)
end

function Authentic:OnHeLogin_AreaInvalid()
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = 1,
    message = "area_invalid"
  }, 10)
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1040)
  args.isNotShowClose = true
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1038)
  args.luaObject = self
  args.ConfirmDescId = 1041
  self.OnOpenDialogDelegate:Broadcast(args)
end

function Authentic:OnHeLogout(State)
  if 0 == State then
    _SP.Logger.LogWarn("HeLogout failed")
  else
    _SP.Logger.Log("HeLogout successed")
    _SP.VersionUpdateManager:ClearAuthenticInfo()
    self.IsLoggedIn = false
    self.CachedUserName = ""
    self.RealNameResult = nil
    if self.OnHeLogoutDelegate then
      return self.OnHeLogoutDelegate:Broadcast()
    end
  end
end

function Authentic:OnVerified(State, Adult, Age, Code, AgeTag)
  _SP.Logger.Log("Authentic:OnVerified, State = " .. State)
  isLogining = false
  if UE.ULoginExtension.IsAntiAddictionBlocked() then
    self.IsAntiAddictionBlocked = true
  end
  self.RealNameResult = {
    bVerified = 1 == State,
    Adult = Adult,
    Age = Age,
    Code = Code,
    AgeTag = AgeTag
  }
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = tostring(State),
    message = ""
  }, 20)
  if 1 == State then
    _SP.Logger.Log("Authentic:OnVerified, successed to verified!")
    if self.IsAntiAddictionBlocked then
      _SP.Logger.Log("Authentic:OnVerified blocked by anti-addiction")
      self.IsLoggedIn = false
    else
      self.IsLoggedIn = true
      self.OnAuthenticDone:Broadcast(self.CachedUserName)
      _SP.TrackSystem:ActiveAppLifecycleTrack({}, 25)
      if 0 ~= Adult then
        _SP.TrackSystem:ActiveAppLifecycleTrack({result = 0, message = "-1"}, 30)
      end
    end
  elseif 0 == State then
    self:HeLogout(false)
    self:HeLogin()
  end
  if self.OnVerifiedID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnVerifiedID)
    self.OnVerifiedID = nil
  end
end

function Authentic:CanEnterGame()
  return not self.IsAntiAddictionBlocked
end

function Authentic:OnAntiAddiction(AntiType)
  local result = 1
  if 2 ~= AntiType then
    result = 0
  else
    _SP.Logger.Log("Authentic:OnAntiAddiction AntiType=2, block login flow")
    self.IsAntiAddictionBlocked = true
  end
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = result,
    message = tostring(AntiType)
  }, 30)
end

function Authentic:OnAntiAddictionPopUpResult(States, RemainGameTime, AntiType)
  _SP.Logger.Log(string.format("Authentic:OnAntiAddictionPopUpResult States=%s RemainGameTime=%s AntiType=%s", tostring(States), tostring(RemainGameTime), tostring(AntiType)))
  if RemainGameTime <= 0 then
    self:HeLogout(false)
    self:HeLogin()
  end
end

function Authentic:OnHeLogin_NetworkError()
  _SP.Logger.LogWarn("[Authentic] OnHeLogin State=6 NetworkError")
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = 1,
    message = "network_error"
  }, 10)
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1040)
  args.isNotShowClose = true
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1038)
  args.luaObject = self
  args.confirmCallBack = self.HeLogin
  args.ConfirmDescId = 1041
  self.OnOpenDialogDelegate:Broadcast(args)
end

function Authentic:SetPSNBindOpen(bOpen, reason)
  LogPS5OnlyCall("SetPSNBindOpen")
end

function Authentic:IsPSNBindOpen()
  LogPS5OnlyCall("IsPSNBindOpen")
  return false
end

function Authentic:OnHeLogin_NeedBind(info)
  LogPS5OnlyCall("OnHeLogin_NeedBind")
end

function Authentic:OnHeLogin_NeedPrivacyAuth()
  _SP.Logger.Log("[Authentic] OnHeLogin State=10 NeedPrivacyAuth")
  UE.ULoginExtension.ShowAuthDialog()
end

function Authentic:OnAuthPopUpResult(states)
  _SP.Logger.Log(string.format("[Authentic] OnAuthPopUpResult states=%d", states))
  if 1 == states then
    self:HeLogin()
  else
    _SP.Logger.LogWarn("[Authentic] Privacy auth denied, states=" .. tostring(states))
    local args = {}
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1040)
    args.isNotShowClose = true
    args.content = _SP.MultiLanguageManager:GetLanguageTransData(1038)
    args.luaObject = self
    args.confirmCallBack = self.HeLogin
    args.ConfirmDescId = 1041
    self.OnOpenDialogDelegate:Broadcast(args)
  end
end

function Authentic:RegisterPSNBindDelegate(obj, func, ...)
  LogPS5OnlyCall("RegisterPSNBindDelegate")
end

function Authentic:UnRegisterPSNBindDelegate(bindID)
  LogPS5OnlyCall("UnRegisterPSNBindDelegate")
end

function Authentic:RegisterPSNBindClosedDelegate(obj, func, ...)
  LogPS5OnlyCall("RegisterPSNBindClosedDelegate")
end

function Authentic:UnRegisterPSNBindClosedDelegate(bindID)
  LogPS5OnlyCall("UnRegisterPSNBindClosedDelegate")
end

function Authentic:RegisterPSNQuickLoginResultDelegate(obj, func, ...)
  LogPS5OnlyCall("RegisterPSNQuickLoginResultDelegate")
end

function Authentic:UnRegisterPSNQuickLoginResultDelegate(bindID)
  LogPS5OnlyCall("UnRegisterPSNQuickLoginResultDelegate")
end

function Authentic:RegisterHeLoginDelegate(obj, func, ...)
  if self.OnHeLoginDelegate then
    return self.OnHeLoginDelegate:Register(obj, func, ...)
  end
end

function Authentic:UnRegisterHeLoginDelegate(bindID)
  self.OnHeLoginDelegate:UnRegister(bindID)
end

function Authentic:RegisterHeLogoutDelegate(obj, func, ...)
  if self.OnHeLogoutDelegate then
    return self.OnHeLogoutDelegate:Register(obj, func, ...)
  end
end

function Authentic:UnRegisterHeLogoutDelegate(bindID)
  self.OnHeLogoutDelegate:UnRegister(bindID)
end

function Authentic:RegisterOpenDialogDelegate(obj, func, ...)
  if self.OnOpenDialogDelegate then
    return self.OnOpenDialogDelegate:Register(obj, func, ...)
  end
end

function Authentic:UnRegisterOpenDialogDelegate(bindID)
  self.OnOpenDialogDelegate:UnRegister(bindID)
end

function Authentic:RegisterAuthenticDoneDelegate(obj, func, ...)
  if self.OnAuthenticDone then
    return self.OnAuthenticDone:Register(obj, func, ...)
  end
end

function Authentic:UnRegisterAuthenticDoneDelegate(bindID)
  self.OnAuthenticDone:UnRegister(bindID)
end

return Authentic
