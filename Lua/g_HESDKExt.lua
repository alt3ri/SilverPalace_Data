local HESDKExt = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local ReportApi = require("Global/GlobalSystem/HESDKExtSystem/ReportApi")
local PlayerGameEventApi = require("Global/GlobalSystem/HESDKExtSystem/PlayerGameEventApi")
local MaxPlatformEventRequestId = 2147483647
local NextPlatformEventRequestId = 0

local function AllocatePlatformEventRequestId(Callbacks)
  repeat
    NextPlatformEventRequestId = NextPlatformEventRequestId + 1
    if NextPlatformEventRequestId > MaxPlatformEventRequestId then
      NextPlatformEventRequestId = 1
    end
  until nil == Callbacks[NextPlatformEventRequestId]
  return NextPlatformEventRequestId
end

local MaxProfileAuthorizeRequestId = 2147483647
local NextProfileAuthorizeRequestId = 0

local function AllocateProfileAuthorizeRequestId(Callbacks)
  repeat
    NextProfileAuthorizeRequestId = NextProfileAuthorizeRequestId + 1
    if NextProfileAuthorizeRequestId > MaxProfileAuthorizeRequestId then
      NextProfileAuthorizeRequestId = 1
    end
  until nil == Callbacks[NextProfileAuthorizeRequestId]
  return NextProfileAuthorizeRequestId
end

function HESDKExt:OnInitialize()
  _SP.Logger.Log("[HESDKExt] OnInitialize")
  self.OnPlatformEventResultEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnPlatformEventResult, self, self.OnPlatformEventResult)
  self.PlatformEventCallbacks = {}
  self.OnProfileCenterResultEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnProfileCenterResult, self, self.OnProfileCenterResult)
  self.ProfileCenterCallback = nil
  self.IpInfoPending = false
  self.OnFetchProfileAuthorizeTicketEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnFetchProfileAuthorizeTicket, self, self.OnFetchProfileAuthorizeTicketResult)
  self.ProfileAuthorizeCallbacks = {}
  self.OnCommunityClosedEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnCommunityClosed, self, self.OnCommunityClosed)
  self.CommunityClosedCallback = nil
end

function HESDKExt:OnUnInitialize()
  _SP.Logger.Log("[HESDKExt] OnUnInitialize")
  if self.OnPlatformEventResultEventID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnPlatformEventResultEventID)
    self.OnPlatformEventResultEventID = nil
  end
  if self.OnProfileCenterResultEventID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnProfileCenterResultEventID)
    self.OnProfileCenterResultEventID = nil
  end
  if self.OnFetchProfileAuthorizeTicketEventID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnFetchProfileAuthorizeTicketEventID)
    self.OnFetchProfileAuthorizeTicketEventID = nil
  end
  if self.OnCommunityClosedEventID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnCommunityClosedEventID)
    self.OnCommunityClosedEventID = nil
  end
  self.PlatformEventCallbacks = nil
  self.ProfileCenterCallback = nil
  self.IpInfoPending = nil
  self.ProfileAuthorizeCallbacks = nil
  self.CommunityClosedCallback = nil
end

function HESDKExt:ShowCommunity(PoorNetworkTips, SureTips, LoadFailedTips, Callback)
  if nil ~= Callback and type(Callback) ~= "function" then
    _SP.Logger.LogWarn("[HESDKExt] ShowCommunity callback must be a function or nil")
    return false
  end
  local info = UE.FHeCommunityInfo()
  info.Uver = _SP.VersionUpdateManager.Version or ""
  if nil ~= _SP.NetWork and nil ~= _SP.NetWork.PlayerInfo then
    info.Roleid = tostring(_SP.NetWork.PlayerInfo.role_id)
  else
    _SP.Logger.LogWarn("[HESDKExt] ShowCommunity: PlayerInfo is nil, Roleid will be empty")
    info.Roleid = ""
  end
  if nil ~= _SP.NetWork then
    info.UserId = _SP.NetWork:GetUserID() or ""
    info.Rolesid = tostring(_SP.NetWork:GetServerID()) or ""
    info.UserName = ReportApi.UrlEncode(_SP.NetWork:GetMainRoleName() or "")
  else
    info.UserId = ""
    info.Rolesid = ""
    info.UserName = ""
  end
  info.Vip = "1"
  info.Roleavatar = ""
  info.Gold = "1"
  info.PoorNetworkTips = PoorNetworkTips or ""
  info.SureTips = SureTips or ""
  info.LoadFailedTips = LoadFailedTips or ""
  info.useCustomerService = true
  info.useCommunity = false
  info.useRaiders = false
  info.Url = ""
  info.First = ""
  self.CommunityClosedCallback = Callback
  UE.UCommunityExtension.ShowCommunityWithCallback(info)
  _SP.Logger.Log("[HESDKExt] ShowCommunity called")
  return true
end

function HESDKExt:IsCommunityCloseCallbackSupported()
  if UE == nil or nil == UE.UCommunityExtension then
    return false
  end
  return UE.UCommunityExtension.IsCommunityCloseCallbackSupported()
end

function HESDKExt:OnCommunityClosed()
  local Callback = self.CommunityClosedCallback
  self.CommunityClosedCallback = nil
  if Callback then
    Callback()
  end
end

function HESDKExt:PlayerGameEvent(EventData)
  return PlayerGameEventApi.PlayerGameEvent(EventData)
end

function HESDKExt:PlayerGameEventList(EventList)
  return PlayerGameEventApi.PlayerGameEventList(EventList)
end

function HESDKExt:OnGamepadKeyInput(KeyCode)
  UE.USPGameLuaFunctionLibrary.OnGamepadKeyInput(KeyCode)
end

function HESDKExt:ShowPersonColl()
  if UE == nil or nil == UE.USPGameLuaFunctionLibrary or nil == UE.USPGameLuaFunctionLibrary.ShowPersonColl then
    _SP.Logger.LogWarn("[HESDKExt] ShowPersonColl is unavailable")
    return false
  end
  UE.USPGameLuaFunctionLibrary.ShowPersonColl()
  return true
end

function HESDKExt:GetIpInfo(Callback)
  if type(Callback) ~= "function" then
    _SP.Logger.LogWarn("[HESDKExt] GetIpInfo callback must be a function")
    return false
  end
  if UE == nil or nil == UE.USPGameLuaFunctionLibrary or nil == UE.USPGameLuaFunctionLibrary.GetIpInfo then
    _SP.Logger.LogWarn("[HESDKExt] GetIpInfo is unavailable")
    Callback(0, nil)
    return false
  end
  if self.IpInfoPending then
    _SP.Logger.LogWarn("[HESDKExt] GetIpInfo request is already pending")
    Callback(0, nil)
    return false
  end
  self.IpInfoPending = true
  UE.USPGameLuaFunctionLibrary.GetIpInfo(function(_, Status, IpInfo)
    self.IpInfoPending = false
    Callback(Status, IpInfo)
  end)
  return true
end

function HESDKExt:ReportPlatformEvent(EventName, PropertiesJson, Callback)
  if type(Callback) ~= "function" then
    _SP.Logger.LogWarn("[HESDKExt] ReportPlatformEvent callback must be a function")
    return
  end
  if self.PlatformEventCallbacks == nil then
    _SP.Logger.LogWarn("[HESDKExt] ReportPlatformEvent is not initialized")
    Callback(0, "ReportPlatformEvent is not initialized")
    return
  end
  if nil == UE or nil == UE.UPlatformEventExtension or nil == UE.UPlatformEventExtension.ReportPlatformEvent then
    _SP.Logger.LogWarn("[HESDKExt] ReportPlatformEvent is unavailable")
    Callback(0, "ReportPlatformEvent is unavailable")
    return
  end
  local RequestId = AllocatePlatformEventRequestId(self.PlatformEventCallbacks)
  self.PlatformEventCallbacks[RequestId] = Callback
  UE.UPlatformEventExtension.ReportPlatformEvent(RequestId, EventName, PropertiesJson)
end

function HESDKExt:OnPlatformEventResult(EventName, RequestId, States, Message)
  local Callback = self.PlatformEventCallbacks and self.PlatformEventCallbacks[RequestId]
  if nil == Callback then
    _SP.Logger.LogWarn("[HESDKExt] ReportPlatformEvent callback not found: EventName=%s RequestId=%s", tostring(EventName), tostring(RequestId))
    return
  end
  self.PlatformEventCallbacks[RequestId] = nil
  Callback(States, Message)
end

function HESDKExt:ShowProfileCenter(Callback)
  if type(Callback) ~= "function" then
    _SP.Logger.LogWarn("[HESDKExt] ShowProfileCenter callback must be a function")
    return false
  end
  if UE == nil or nil == UE.UProfileCenterExtension or nil == UE.UProfileCenterExtension.ShowProfileCenter then
    _SP.Logger.LogWarn("[HESDKExt] ShowProfileCenter is unavailable")
    Callback(0, "ShowProfileCenter is unavailable")
    return false
  end
  if nil ~= self.ProfileCenterCallback then
    _SP.Logger.LogWarn("[HESDKExt] ShowProfileCenter request is already pending")
    Callback(0, "ShowProfileCenter request is already pending")
    return false
  end
  self.ProfileCenterCallback = Callback
  UE.UProfileCenterExtension.ShowProfileCenter()
  return true
end

function HESDKExt:OnProfileCenterResult(States, Message)
  local Callback = self.ProfileCenterCallback
  self.ProfileCenterCallback = nil
  if Callback then
    Callback(States, Message)
  end
end

function HESDKExt:ShowWebPageByHeSDK(WebConfig, Callback)
  if nil == WebConfig or type(WebConfig) ~= "table" then
    _SP.Logger.LogWarn("[HESDKExt] ShowWebPageByHeSDK WebConfig is invalid")
    return false
  end
  if nil ~= Callback and type(Callback) ~= "function" then
    _SP.Logger.LogWarn("[HESDKExt] ShowWebPageByHeSDK callback must be a function or nil")
    return false
  end
  local WebPageInfo = UE.FHeWebPageInfo()
  for FieldName, Value in pairs(WebConfig) do
    WebPageInfo[FieldName] = Value
  end
  UE.USPUIFunctionLibrary.ShowWebPageWithCallbackByHeSDK(WebPageInfo, function(_, States, Message)
    if Callback then
      Callback(States, Message)
    end
  end)
  return true
end

function HESDKExt:SubmitPlayerReport(Params, Callback)
  return ReportApi.SubmitReport(Params, Callback)
end

function HESDKExt:FetchProfileAuthorizeTicket(Callback)
  if type(Callback) ~= "function" then
    _SP.Logger.LogWarn("[HESDKExt] FetchProfileAuthorizeTicket callback must be a function")
    return
  end
  if self.ProfileAuthorizeCallbacks == nil then
    _SP.Logger.LogWarn("[HESDKExt] FetchProfileAuthorizeTicket is not initialized")
    Callback(0, "FetchProfileAuthorizeTicket is not initialized")
    return
  end
  local RequestId = AllocateProfileAuthorizeRequestId(self.ProfileAuthorizeCallbacks)
  self.ProfileAuthorizeCallbacks[RequestId] = Callback
  UE.ULoginExtension.FetchProfileAuthorizeTicket(RequestId)
  return RequestId
end

function HESDKExt:OnFetchProfileAuthorizeTicketResult(RequestId, States, Ticket)
  local Callback = self.ProfileAuthorizeCallbacks and self.ProfileAuthorizeCallbacks[RequestId]
  if nil == Callback then
    _SP.Logger.LogWarn("[HESDKExt] FetchProfileAuthorizeTicket callback not found: RequestId=%s", tostring(RequestId))
    return
  end
  self.ProfileAuthorizeCallbacks[RequestId] = nil
  Callback(States, Ticket)
end

HESDKExt.PermissionType = {
  Photo = "Photo",
  Push = "Push",
  IDFA = "IDFA",
  Camera = "Camera",
  Location = "Location",
  Storage = "Storage"
}
local PermissionKeysByPlatform = {
  Android = {
    [HESDKExt.PermissionType.Camera] = {
      "android.permission.CAMERA"
    },
    [HESDKExt.PermissionType.Push] = {
      "android.permission.POST_NOTIFICATIONS"
    },
    [HESDKExt.PermissionType.Location] = {
      "android.permission.ACCESS_FINE_LOCATION",
      "android.permission.ACCESS_COARSE_LOCATION"
    },
    [HESDKExt.PermissionType.Storage] = {
      "android.permission.READ_EXTERNAL_STORAGE",
      "android.permission.WRITE_EXTERNAL_STORAGE"
    },
    [HESDKExt.PermissionType.Photo] = {
      "android.permission.WRITE_EXTERNAL_STORAGE"
    }
  },
  IOS = {
    [HESDKExt.PermissionType.IDFA] = {
      "NSUserTrackingUsageDescription"
    },
    [HESDKExt.PermissionType.Photo] = {
      "NSPhotoLibraryUsageDescription"
    },
    [HESDKExt.PermissionType.Push] = {
      "UNNotificationStatusAuthorized"
    }
  }
}

local function GetPermissionKeys(PermissionType)
  local Platform = string.lower(tostring(_SP.GEnv and _SP.GEnv.Platform or ""))
  local KeyTable = PermissionKeysByPlatform.IOS
  if "android" == Platform then
    KeyTable = PermissionKeysByPlatform.Android
  elseif "ios" ~= Platform then
    return {}
  end
  return KeyTable[PermissionType] or {}
end

function HESDKExt:RequestPermission(PermissionType, Callback)
  if UE == nil or nil == UE.USPUIFunctionLibrary or nil == UE.USPUIFunctionLibrary.RequestPermissions then
    _SP.Logger.LogWarn("[HESDKExt] RequestPermissions is unavailable")
    if Callback then
      Callback(true, 1, "")
    end
    return
  end
  UE.USPUIFunctionLibrary.RequestPermissions(GetPermissionKeys(PermissionType), function(_, States, GrantedKeys)
    local NumberStates = tonumber(States) or 0
    if Callback then
      Callback(1 == NumberStates, NumberStates, GrantedKeys or "")
    end
  end)
end

function HESDKExt:IsGooglePlay()
  local commonInfo = _SP.TrackSystem and _SP.TrackSystem:GetDecodedCommonInfo()
  local userPlatform = commonInfo and commonInfo.user_platform or ""
  return "google_oversea_beta" == userPlatform or "google_oversea_release" == userPlatform or "windows_google" == userPlatform
end

return HESDKExt
