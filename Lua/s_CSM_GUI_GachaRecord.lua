local s_CSM_GUI_GachaRecord = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local GACHA_RECORD_INAPP_VALUE = 1
local TICKET_REQUEST_TIMEOUT_SECONDS = 10

function s_CSM_GUI_GachaRecord:OnConstruct()
  self.URLParams = {}
  self._URLMap = {}
  self._LanguageMap = {}
  self.__ServiceSecert = ""
  self.bNewURLMode = true
  self.NewURLHeader = ""
  self.bTicketEnabled = false
  self._bTicketRequestInFlight = false
  self._TicketRequestGeneration = 0
  self._TicketRequestStartTime = 0
  self._bAuthSkipTicketLogged = false
  self._GMTestTickHandle = nil
  self._GMTestPoolIDs = {}
  self._GMTestPoolIndex = 0
  self._GMTestTotalCount = 0
  self._GMTestRemainCount = 0
  self._GMTestFrameInterval = 20
  self._GMTestLastFrame = 0
  self._GMTestRequested = 0
  self._GMTestAdopted = 0
end

function s_CSM_GUI_GachaRecord:OnInitialize()
  self:InitConfigs()
end

function s_CSM_GUI_GachaRecord:OnUnInitialize()
  self._bTicketRequestInFlight = false
  self._TicketRequestGeneration = self._TicketRequestGeneration + 1
  self._TicketRequestStartTime = 0
  self:_GMStopSwitchTest()
end

function s_CSM_GUI_GachaRecord:_ClearData()
  self.URLParams = {}
end

function s_CSM_GUI_GachaRecord:_IsNewURLModeEnabled()
  return self.bNewURLMode == true
end

function s_CSM_GUI_GachaRecord:_IsAuthRequired()
  return _SP.GEnv ~= nil and _SP.GEnv.AuthRequired == true
end

function s_CSM_GUI_GachaRecord:InitConfigs()
  local C_GachaConstConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GachaConstConfig)
  if not C_GachaConstConfig then
    _SP.Logger.LogCfgError("C_GachaConstConfig", nil, nil, "[GachaRecord] s_CSM_GUI_GachaRecord:InitConfigs C_GachaConstConfig is nil")
    return
  end
  self.__ServiceSecert = C_GachaConstConfig.ServiceSecert or ""
  local C_GachaRecordURL = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GachaRecordURL)
  if not C_GachaRecordURL then
    _SP.Logger.LogCfgError("C_GachaRecordURL", nil, nil, "[GachaRecord] s_CSM_GUI_GachaRecord:InitConfigs C_GachaRecordURL is nil")
    return
  end
  self._URLMap = {}
  for _, row in pairs(C_GachaRecordURL) do
    if row.Key and row.URL then
      self._URLMap[row.Key] = row.URL
    end
  end
  local C_GachaLanguage = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GachaLanguage)
  if not C_GachaLanguage then
    _SP.Logger.LogCfgError("C_GachaLanguage", nil, nil, "[GachaRecord] s_CSM_GUI_GachaRecord:InitConfigs C_GachaLanguage is nil")
    return
  end
  self._LanguageMap = {}
  for _, row in pairs(C_GachaLanguage) do
    if row.LanguageType and row.URLLanguage then
      self._LanguageMap[row.LanguageType] = row.URLLanguage
    end
  end
end

function s_CSM_GUI_GachaRecord:_GetRoleID()
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  if PlayerInfo then
    return PlayerInfo.role_id
  else
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_GetRoleID PlayerInfo is nil")
  end
  return 0
end

function s_CSM_GUI_GachaRecord:_GetEffectiveRegion()
  local UserRegion = _SP.VersionUpdateManager.RegionUtil:GetUserRegion()
  if _SP.SPUtil.IsNullOrEmpty(UserRegion) then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_GetEffectiveRegion UserRegion is empty or nil")
    return ""
  end
  return UserRegion
end

function s_CSM_GUI_GachaRecord:_GetEnvString()
  local UserRegion = self:_GetEffectiveRegion()
  if _SP.SPUtil.IsNullOrEmpty(UserRegion) then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_GetEnvString UserRegion is empty")
    return ""
  end
  local RegionString = string.lower(UserRegion)
  local PackageType = tostring(_SP.CPPUtil.GetPackageType())
  local BuildTypeString = ""
  if "Release" == PackageType then
    BuildTypeString = "release"
  elseif "Beta" == PackageType then
    BuildTypeString = "test"
  else
    BuildTypeString = "dev"
  end
  return RegionString .. "_" .. BuildTypeString
end

function s_CSM_GUI_GachaRecord:_GetPackTypeString()
  local PackageType = tostring(_SP.CPPUtil.GetPackageType())
  if "Beta" == PackageType then
    return "beta"
  elseif "Release" == PackageType then
    return "release"
  elseif "Stable" == PackageType then
    return "stable"
  end
  return "test"
end

function s_CSM_GUI_GachaRecord:_GetTimezoneOffsetSeconds()
  return _SP.GameTimeClockSystem:GetTimeZoneOffset()
end

function s_CSM_GUI_GachaRecord:_GetTimestampString()
  local bServerTimeValid = _SP.GameTimeClockSystem:IsServerTimeValid()
  if not bServerTimeValid then
    return 0
  end
  return _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() or 0
end

function s_CSM_GUI_GachaRecord:_GetUdid()
  return _SP.TrackSystem:GetDeviceUdid() or ""
end

function s_CSM_GUI_GachaRecord:_GetLanguageString()
  local LanguageType = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  if self:_IsNewURLModeEnabled() then
    local LanguageTypeEnum = _SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum
    for LanguageKey, LanguageValue in pairs(LanguageTypeEnum) do
      if LanguageValue == LanguageType then
        return tostring(LanguageKey)
      end
    end
    return ""
  end
  return self._LanguageMap[LanguageType] or ""
end

function s_CSM_GUI_GachaRecord:_GetURLHeader()
  if self:_IsNewURLModeEnabled() then
    local header = _SP.CPPUtil.GetGachaRecordUrl()
    if _SP.SPUtil.IsNullOrEmpty(header) then
      _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_GetURLHeader CPPUtil.GetGachaRecordUrl returned empty")
      return ""
    end
    return header
  end
  local sdkRegion = self:_GetEffectiveRegion()
  if _SP.SPUtil.IsNullOrEmpty(sdkRegion) then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_GetURLHeader sdkRegion is empty")
    return ""
  end
  local PackageType = tostring(_SP.CPPUtil.GetPackageType())
  local BuildTypeKey = ""
  if "Release" == PackageType then
    BuildTypeKey = "Release"
  elseif "Beta" == PackageType then
    BuildTypeKey = "Test"
  else
    BuildTypeKey = "Dev"
  end
  local urlKey = sdkRegion .. "_" .. BuildTypeKey
  local header = self._URLMap[urlKey] or ""
  if _SP.SPUtil.IsNullOrEmpty(header) then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_GetURLHeader URL not found for key:%s", urlKey)
    return ""
  end
  return header
end

function s_CSM_GUI_GachaRecord:_UpdateURLParams(PoolID, Ticket)
  self.URLParams = {}
  local URLParams = self.URLParams
  local bNewURLMode = self:_IsNewURLModeEnabled()
  URLParams.user_id = _SP.NetWork:GetUserID() or ""
  URLParams.role_id = self:_GetRoleID() or 0
  URLParams.pool_id = PoolID or 0
  URLParams.world_id = _SP.NetWork:GetServerID() or ""
  if bNewURLMode then
    local Region = self:_GetEffectiveRegion()
    URLParams.region = Region and string.lower(Region) or ""
    URLParams.packtype = self:_GetPackTypeString() or ""
    URLParams.inapp = GACHA_RECORD_INAPP_VALUE
    URLParams.udid = self:_GetUdid() or ""
    URLParams.ticket = Ticket or ""
  else
    URLParams.env = self:_GetEnvString() or ""
  end
  URLParams.lang = self:_GetLanguageString() or ""
  URLParams.timestamp = self:_GetTimestampString() or 0
  URLParams.timeoffset = self:_GetTimezoneOffsetSeconds() or 0
  if _SP.SPUtil.IsNullOrEmpty(URLParams.user_id) then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_UpdateURLParams UserID is empty")
  end
  if _SP.SPUtil.IsNullOrEmpty(URLParams.world_id) then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_UpdateURLParams WorldID is empty")
  end
  if URLParams.role_id <= 0 then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_UpdateURLParams RoleID is invalid RoleID:%d", URLParams.role_id)
  end
  if bNewURLMode then
    if _SP.SPUtil.IsNullOrEmpty(URLParams.region) then
      _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_UpdateURLParams Region is empty")
    end
    if _SP.SPUtil.IsNullOrEmpty(URLParams.packtype) then
      _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_UpdateURLParams PackType is empty")
    end
    if _SP.SPUtil.IsNullOrEmpty(URLParams.udid) then
      _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_UpdateURLParams Udid is empty")
    end
  elseif _SP.SPUtil.IsNullOrEmpty(URLParams.env) then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_UpdateURLParams Env is empty")
  end
  if _SP.SPUtil.IsNullOrEmpty(URLParams.lang) then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_UpdateURLParams Language is empty")
  end
  if URLParams.timestamp <= 0 then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_UpdateURLParams Timestamp is invalid self.URLParams.timestamp:%d", URLParams.timestamp)
  end
  if URLParams.pool_id <= 0 then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_UpdateURLParams PoolID is invalid PoolID:%d", URLParams.pool_id)
  end
end

function s_CSM_GUI_GachaRecord:_GetGamepadTypeString()
  return "XBOX"
end

function s_CSM_GUI_GachaRecord:_IsGamepadInputActive()
  local CurrentInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  return CurrentInputDevice == UE.EHardwareDevicePrimaryType.Gamepad or 2 == CurrentInputDevice
end

function s_CSM_GUI_GachaRecord:GetGamepadInjectInfo()
  return {
    GamepadType = self:_GetGamepadTypeString(),
    bGamepadEnabled = self:_IsGamepadInputActive()
  }
end

function s_CSM_GUI_GachaRecord:_URLEncodeURLParams(InString)
  InString = tostring(InString) or ""
  if _SP.SPUtil.IsNullOrEmpty(InString) then
    return ""
  end
  return (string.gsub(InString, "([^%w%-_%.~])", function(c)
    return string.format("%%%02X", string.byte(c))
  end))
end

function s_CSM_GUI_GachaRecord:_FormatURLParamsByKey()
  local keys = {}
  for k in pairs(self.URLParams) do
    table.insert(keys, k)
  end
  table.sort(keys)
  local OutStringTab = {}
  for _, k in ipairs(keys) do
    local v = self.URLParams[k]
    table.insert(OutStringTab, self:_URLEncodeURLParams(tostring(k)) .. "=" .. self:_URLEncodeURLParams(tostring(v)))
  end
  return table.concat(OutStringTab, "&")
end

function s_CSM_GUI_GachaRecord:_GetMD5SignString(InString)
  InString = tostring(InString) or ""
  if _SP.SPUtil.IsNullOrEmpty(InString) then
    return ""
  end
  return UE.USPGameLuaFunctionLibrary.GetMD5String(InString)
end

function s_CSM_GUI_GachaRecord:_BuildGachaRecordURL(PoolID, Ticket)
  self:_UpdateURLParams(PoolID, Ticket)
  local FormattedParamsString = self:_FormatURLParamsByKey()
  local MD5SignString = self:_GetMD5SignString(FormattedParamsString .. self.__ServiceSecert)
  if _SP.SPUtil.IsNullOrEmpty(MD5SignString) then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_BuildGachaRecordURL SignString is nil")
    return ""
  end
  local URLHeader = self:_GetURLHeader()
  if self.NewURLHeader and not _SP.SPUtil.IsNullOrEmpty(self.NewURLHeader) then
    _SP.Logger.LogFormat("[GachaRecord] s_CSM_GUI_GachaRecord:_BuildGachaRecordURL Using NewURLHeader: %s", self.NewURLHeader)
    URLHeader = self.NewURLHeader
  end
  if _SP.SPUtil.IsNullOrEmpty(URLHeader) then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_BuildGachaRecordURL URLHeader is nil")
    return ""
  end
  local URL = URLHeader .. "?" .. FormattedParamsString .. "&sign=" .. MD5SignString
  _SP.Logger.LogFormat("[GachaRecord] s_CSM_GUI_GachaRecord:_BuildGachaRecordURL URL:%s", URL)
  return URL
end

function s_CSM_GUI_GachaRecord:_GMStopSwitchTest()
  if self._GMTestTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._GMTestTickHandle)
    self._GMTestTickHandle = nil
  end
  self._GMTestRemainCount = 0
end

function s_CSM_GUI_GachaRecord:_GMTestFireSwitchOnce()
  if #self._GMTestPoolIDs < 2 then
    self:_GMStopSwitchTest()
    return
  end
  self._GMTestPoolIndex = self._GMTestPoolIndex % #self._GMTestPoolIDs + 1
  local PoolID = self._GMTestPoolIDs[self._GMTestPoolIndex]
  self._GMTestRemainCount = self._GMTestRemainCount - 1
  self._GMTestRequested = self._GMTestRequested + 1
  self:CancelGachaRecordRequest()
  _SP.Logger.LogFormat("[GMGachaTicket] fire #%d/%d PoolID=%d (cancel previous)", self._GMTestRequested, self._GMTestTotalCount, PoolID)
  self:RequestGachaRecordURL(PoolID, self, self.OnGMSwitchTestURLResult)
  if self._GMTestRemainCount <= 0 then
    self:_GMStopSwitchTest()
    _SP.Logger.LogFormat("[GMGachaTicket] all %d requests fired, waiting for callbacks", self._GMTestRequested)
  end
end

function s_CSM_GUI_GachaRecord:_ShowTicketErrorToast(ErrorCode)
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule and PopupModule.ShowErrorCodeToast then
    PopupModule:ShowErrorCodeToast(ErrorCode)
  else
    _SP.Logger.LogWarn("[GachaRecord] s_CSM_GUI_GachaRecord:_ShowTicketErrorToast Popup module is unavailable ErrorCode:%s", tostring(ErrorCode))
  end
end

function s_CSM_GUI_GachaRecord:_InvokeURLCallback(LuaObject, Callback, URL)
  local bSuccess, ErrorMessage = pcall(Callback, LuaObject, URL)
  if not bSuccess then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_InvokeURLCallback callback failed URL:%s error:%s", tostring(URL), tostring(ErrorMessage))
  end
end

function s_CSM_GUI_GachaRecord:_RequestAuthorizeTicket(PoolID, LuaObject, Callback)
  if self._bTicketRequestInFlight then
    local ElapsedSeconds = os.time() - self._TicketRequestStartTime
    if ElapsedSeconds < TICKET_REQUEST_TIMEOUT_SECONDS then
      _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_RequestAuthorizeTicket previous ticket is in flight, drop this request PoolID:%d elapsed:%d", PoolID, ElapsedSeconds)
      self:_InvokeURLCallback(LuaObject, Callback, "")
      return
    end
    _SP.Logger.LogWarn("[GachaRecord] s_CSM_GUI_GachaRecord:_RequestAuthorizeTicket previous ticket request timeout, allow new request elapsed:%d", ElapsedSeconds)
  end
  if _SP.HESDKExt == nil or type(_SP.HESDKExt.FetchProfileAuthorizeTicket) ~= "function" then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_RequestAuthorizeTicket HESDKExt is unavailable")
    self:_InvokeURLCallback(LuaObject, Callback, "")
    return
  end
  self._bTicketRequestInFlight = true
  self._TicketRequestGeneration = self._TicketRequestGeneration + 1
  self._TicketRequestStartTime = os.time()
  local RequestGeneration = self._TicketRequestGeneration
  
  local function OnFetchTicketResult(States, Ticket)
    if RequestGeneration ~= self._TicketRequestGeneration then
      _SP.Logger.LogWarn("[GachaRecord] s_CSM_GUI_GachaRecord:_RequestAuthorizeTicket stale callback dropped States:%s", tostring(States))
      return
    end
    self._bTicketRequestInFlight = false
    self._TicketRequestStartTime = 0
    local TicketString = ""
    if 1 == States then
      TicketString = tostring(Ticket) or ""
    else
      _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:_RequestAuthorizeTicket fetch ticket failed States:%s Message:%s", tostring(States), tostring(Ticket))
      self:_ShowTicketErrorToast(States)
    end
    self:_InvokeURLCallback(LuaObject, Callback, self:_BuildGachaRecordURL(PoolID, TicketString))
  end
  
  local RequestId = _SP.HESDKExt:FetchProfileAuthorizeTicket(OnFetchTicketResult)
  _SP.Logger.LogFormat("[GachaRecord] s_CSM_GUI_GachaRecord:_RequestAuthorizeTicket ticket requested PoolID:%d RequestId:%s", PoolID, tostring(RequestId))
end

function s_CSM_GUI_GachaRecord:SetNewURLModeEnabled(bEnable)
  self.bNewURLMode = bEnable or false
end

function s_CSM_GUI_GachaRecord:SetTicketEnabled(bEnable)
  self.bTicketEnabled = true == bEnable
end

function s_CSM_GUI_GachaRecord:SetURLHeader(URLHeader)
  _SP.Logger.LogFormat("[GachaRecord] s_CSM_GUI_GachaRecord:SetURLHeader URLHeader: %s", URLHeader)
  self.NewURLHeader = URLHeader or ""
end

function s_CSM_GUI_GachaRecord:GetGachaRecordURL(PoolID)
  PoolID = tonumber(PoolID) or 0
  if PoolID <= 0 then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:GetGachaRecordURL PoolID is invalid PoolID:%d", PoolID)
    return ""
  end
  self.PoolID = PoolID
  return self:_BuildGachaRecordURL(PoolID, "")
end

function s_CSM_GUI_GachaRecord:RequestGachaRecordURL(PoolID, LuaObject, Callback)
  PoolID = tonumber(PoolID) or 0
  if PoolID <= 0 then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:RequestGachaRecordURL PoolID is invalid PoolID:%d", PoolID)
    return
  end
  if nil == LuaObject or type(Callback) ~= "function" then
    _SP.Logger.LogError("[GachaRecord] s_CSM_GUI_GachaRecord:RequestGachaRecordURL callback is invalid LuaObjectType:%s CallbackType:%s", type(LuaObject), type(Callback))
    return
  end
  self.PoolID = PoolID
  local bNeedFetchTicket = self:_IsAuthRequired() or self.bTicketEnabled
  if not bNeedFetchTicket then
    if not self._bAuthSkipTicketLogged then
      self._bAuthSkipTicketLogged = true
      _SP.Logger.Log("[GachaRecord] s_CSM_GUI_GachaRecord:RequestGachaRecordURL non-auth package and ticket switch off, skip ticket fetch, ticket is empty")
    end
    self:_InvokeURLCallback(LuaObject, Callback, self:_BuildGachaRecordURL(PoolID, ""))
    return
  end
  self:_RequestAuthorizeTicket(PoolID, LuaObject, Callback)
end

function s_CSM_GUI_GachaRecord:CancelGachaRecordRequest()
  self._TicketRequestGeneration = self._TicketRequestGeneration + 1
  self._bTicketRequestInFlight = false
  self._TicketRequestStartTime = 0
end

function s_CSM_GUI_GachaRecord:OnGMSwitchTestTick()
  if self._GMTestRemainCount <= 0 then
    return
  end
  local NowFrame = UE.USPGameLuaFunctionLibrary.FrameNumber()
  if NowFrame - self._GMTestLastFrame < self._GMTestFrameInterval then
    return
  end
  self._GMTestLastFrame = NowFrame
  self:_GMTestFireSwitchOnce()
end

function s_CSM_GUI_GachaRecord:OnGMSwitchTestURLResult(URL)
  if _SP.SPUtil.IsNullOrEmpty(URL) then
    _SP.Logger.LogWarn("[GMGachaTicket] callback(empty) requested=%d adopted=%d", self._GMTestRequested, self._GMTestAdopted)
    return
  end
  local PoolID = tonumber(string.match(URL, "pool_id=(%d+)")) or 0
  local TicketValue = string.match(URL, "ticket=([^&]*)")
  self._GMTestAdopted = self._GMTestAdopted + 1
  _SP.Logger.LogFormat("[GMGachaTicket] callback(adopted) pool_id=%d ticketEmpty=%s url=%s", PoolID, tostring(nil == TicketValue or "" == TicketValue), URL)
  if self._GMTestAdopted >= self._GMTestTotalCount then
    _SP.Logger.LogFormat("[GMGachaTicket] done: requested=%d adopted=%d droppedByGeneration=%d (check 'stale callback dropped' logs)", self._GMTestRequested, self._GMTestAdopted, self._GMTestRequested - self._GMTestAdopted)
  end
end

function s_CSM_GUI_GachaRecord:GM_TestTicketSwitchRapid(Param1)
  local Count = tonumber(type(Param1) == "table" and Param1[1] or nil) or 6
  local FrameInterval = tonumber(type(Param1) == "table" and Param1[2] or nil) or 2
  if Count < 2 then
    Count = 2
  end
  if FrameInterval < 1 then
    FrameInterval = 1
  end
  local PoolIDs = {}
  local GachaUISystem = self.ParentSubModule ~= nil and self.ParentSubModule:GetGachaUISystem() or nil
  local PoolList = nil ~= GachaUISystem and GachaUISystem:GetValidPoolList() or nil
  if type(PoolList) == "table" then
    for i = 1, #PoolList do
      PoolIDs[#PoolIDs + 1] = PoolList[i].PoolID
    end
  end
  if #PoolIDs < 2 then
    _SP.Logger.LogWarn("[GMGachaTicket] need at least 2 valid pools, got %d", #PoolIDs)
    return
  end
  self:_GMStopSwitchTest()
  self._GMTestPoolIDs = PoolIDs
  self._GMTestPoolIndex = 0
  self._GMTestTotalCount = Count
  self._GMTestRemainCount = Count
  self._GMTestFrameInterval = FrameInterval
  self._GMTestLastFrame = UE.USPGameLuaFunctionLibrary.FrameNumber()
  self._GMTestRequested = 0
  self._GMTestAdopted = 0
  _SP.Logger.LogFormat("[GMGachaTicket] start count=%d frameInterval=%d pools=%d authRequired=%s ticketSwitch=%s", Count, FrameInterval, #PoolIDs, tostring(self:_IsAuthRequired()), tostring(self.bTicketEnabled))
  if not self:_IsAuthRequired() and not self.bTicketEnabled then
    _SP.Logger.LogWarn("[GMGachaTicket] non-auth package and ticket switch off: no async fetch happens, nothing to race")
  end
  self._GMTestTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnGMSwitchTestTick)
end

return s_CSM_GUI_GachaRecord
