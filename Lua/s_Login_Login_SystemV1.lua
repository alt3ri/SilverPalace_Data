local s_Login_SystemV1 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SelectFailure = {
  TargetLookupFailed = {
    textId = 1010310037,
    message = "target_lookup_failed"
  },
  TargetMissingAfterRefresh = {
    textId = 1010310038,
    message = "target_missing_after_refresh"
  },
  PlayerChoiceUnavailable = {
    textId = 1010310039,
    message = "player_choice_unavailable"
  },
  NoEntry = {
    textId = 1010310040,
    message = "server_no_entry"
  }
}
s_Login_SystemV1.SelectFailure = SelectFailure
local BAN_RESULT = 209
local json = require("Util/Json/dkjson")
local NormalizeId = require("Global/GlobalSystem/VersionSystem/ServerSelectionData").NormalizeId
local DirState = require("Global/GlobalSystem/VersionSystem/ServerSelectionData").DirState
local DirResult = require("Global/GlobalSystem/VersionSystem/ServerSelectionData").DirResult
local ServerSelectionState = require("Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/ServerSelect/ServerSelectionState")
local ServerDirScheduler = require("Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/ServerSelect/ServerDirScheduler")
local ServerSelectionFlow = require("Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/ServerSelect/ServerSelectionFlow")
local IsConnectable = require("Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/ServerSelect/ServerListBuilder").IsConnectable

local function IsWhitelistBypassed()
  return _SP.CPPUtil.IsInternalPackage()
end

local function GetConfiguredServerName()
  if not _SP.GEnv.AuthRequired or _SP.IsShipping then
    return nil
  end
  local name = _SP.CPPUtil.GetIniInfo("BaseVersion.ini", "ClientVersion", "ServerName")
  return nil ~= name and "" ~= name and name or nil
end

local function FindConfiguredServer(records, name, region)
  local found
  for _, record in ipairs(records or {}) do
    if record.name == name then
      if nil ~= found or nil == NormalizeId(record.world_id) then
        return nil
      end
      found = {}
      for key, value in pairs(record) do
        found[key] = value
      end
      found.world_id, found.region = NormalizeId(record.world_id), region
      found.bRecommend = false
      found.bNoEntry = _SP.CPPUtil.IsEarlyAccess() and not IsWhitelistBypassed() and not _SP.VersionUpdateManager:GetServerSelectionData():IsServerWhitelisted(found.world_id, record.name)
    end
  end
  return found
end

function s_Login_SystemV1:OnConstruct()
  self.OnConnectSuccess = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.bindId1 = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Connected, self, self.onConnected)
  self.bindId2 = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.onEstablished)
  self.bindId3 = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.onDisConnected)
  self.LoginTimeOutTime = 10
  self.CheckLoginTimeOut_Timer = nil
  self.LoginTimeOutDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.timeOutBind = self:RegisterLoginTimeOutDelegate(self, self.onConnectTimeOut)
  self.contectsuccess = false
  self.bEstablished = false
  self.bConnectSuccessToastShown = false
  self.selectedIndex = nil
  self.connectCache = 1
  self.bAuthentication = false
  self.CanNotice = true
  self.DisableLoginProtoMD5 = false
  self.maxRetryIdx = 3
  self.curConnectIdx = -1
  self.listServerInfo = {
    server_info = {}
  }
  self.Selection = ServerSelectionState.New()
  self.SelectedWorldId = nil
  self.bSelectedByDefault = false
  self.DirScheduler = ServerDirScheduler.New(self)
  self.LastDirProbePing = nil
  self.ServerSelectionFlow = ServerSelectionFlow.New(self)
  self.OnCoreTickMultiDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DelServerInfoReceived = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DelServerSelect = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DelAbortLogin = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.loginBindId = _SP.NetWork:RegisterLoginDoneDelegate(self, self.OnLoginDone)
  self.loginBindId_LoginRole = _SP.NetWork:RegisterNetHandler(_SP.NetWork.LoginType.RoleLoginDone, self, self.OnLoginRoleRet)
  self.loginRetID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_ACC_LOGIN.cmd, self, self.LoginRet)
  self.mapReadyBindId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MAP_READY_NTF.cmd, self, self.OnMapReady)
  self.PendingRoleMapID = nil
  self.PendingRoleMapPatchBindID = nil
end

function s_Login_SystemV1:OnInitialize()
  self.ServerSelectionFlow:Init()
end

function s_Login_SystemV1:OnSdkLoginSucceeded()
  return self.ServerSelectionFlow:OnSdkLoginSucceeded()
end

function s_Login_SystemV1:OnSdkLogout()
  return self.ServerSelectionFlow:OnSdkLogout()
end

function s_Login_SystemV1:OnActive(WaitingList)
end

function s_Login_SystemV1:OnUnInitialize()
  self.ServerSelectionFlow:UnInit()
  if self.bindId1 then
    _SP.NetWork:UnRegisterNetHandler(self.bindId1)
    self.bindId1 = nil
  end
  if self.bindId2 then
    _SP.NetWork:UnRegisterNetHandler(self.bindId2)
    self.bindId2 = nil
  end
  if self.bindId3 then
    _SP.NetWork:UnRegisterNetHandler(self.bindId3)
    self.bindId3 = nil
  end
  if self.timeOutBind then
    self:UnRegisterLoginTimeOutDelegate(self.timeOutBind)
    self.timeOutBind = nil
  end
  if nil ~= self.LoginTimeOutDelegate then
    self.LoginTimeOutDelegate:RemoveAll()
    self.LoginTimeOutDelegate = nil
  end
  self:UnBindCheckLoginTimeOut_Timer()
  if self.loginBindId then
    _SP.NetWork:UnRegisterLoginDoneDelegate(self.loginBindId)
    self.loginBindId = nil
  end
  if self.loginBindId_LoginRole then
    _SP.NetWork:UnRegisterNetHandler(self.loginBindId_LoginRole)
    self.loginBindId_LoginRole = nil
  end
  if self.loginRetID then
    _SP.NetWork:UnRegisterNetHandler(self.loginRetID)
    self.loginRetID = nil
  end
  if self.mapReadyBindId then
    _SP.NetWork:UnRegisterNetHandler(self.mapReadyBindId)
    self.mapReadyBindId = nil
  end
  self:ClearPendingRoleMapTravel()
  self.ServerSelectionFlow:UnregisterAccountCallbacks()
end

function s_Login_SystemV1:OnCoreTick(delta)
  self:TickLoginTimeout(delta)
  self.DirScheduler:Tick(delta)
  self.ServerSelectionFlow:Tick(delta)
  if self.connecting then
    self.connectPassTime = self.connectPassTime + delta
    if self.connectPassTime > 10 then
      self.connecting = false
      if self:GetOtherSubModule("Popup") then
        local message = _SP.MultiLanguageManager:GetLanguageTransData(1045)
        self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidget(message)
      end
    end
    return
  end
  self.OnCoreTickMultiDelegate:Broadcast(delta)
end

function s_Login_SystemV1:OnMapReady(msg)
  _SP.Logger.Log("[LoginProcedure] s_Login_SystemV1:OnMapReady map_id: " .. tostring(msg.map_id))
  if self.bMapReadyTrackEnabled then
    self.bMapReadyTrackEnabled = false
    local login_type = self.bRoleIsInitedName and 0 or 1
    _SP.TrackSystem:ActiveAppLifecycleTrack({login_type = login_type}, 200)
    _SP.TrackSystem:ActiveLoginInputDeviceTrack()
  end
end

function s_Login_SystemV1:IsServerListReady()
  for _, serverInfo in ipairs(self:GetServerInfoList()) do
    if IsConnectable(serverInfo) then
      return true
    end
  end
  return false
end

function s_Login_SystemV1:TryConnectSelectedServer()
  if self:IsServerListReady() then
    self:ConnectToSelectedServer(true)
    return true
  end
  return false
end

function s_Login_SystemV1:ClearPendingRoleMapTravel()
  self.PendingRoleMapID = nil
  if nil ~= self.PendingRoleMapPatchBindID and nil ~= _SP.DataManager and nil ~= _SP.DataManager.OnInitPatchFinished then
    _SP.DataManager.OnInitPatchFinished:UnRegister(self.PendingRoleMapPatchBindID)
    self.PendingRoleMapPatchBindID = nil
  end
end

function s_Login_SystemV1:OnInitPatchFinished_TravelToRoleMap()
  local PendingMapID = self.PendingRoleMapID
  self.PendingRoleMapID = nil
  self.PendingRoleMapPatchBindID = nil
  if nil == PendingMapID then
    return
  end
  _SP.Logger.Log(string.format("[LoginProcedure] s_Login_SystemV1:OnInitPatchFinished_TravelToRoleMap retry travel, map_id=%s", tostring(PendingMapID)))
  self:TravelToRoleMapWhenReady(PendingMapID)
end

function s_Login_SystemV1:TravelToRoleMapWhenReady(MapID)
  if self.bEstablished ~= true or true ~= self.bWithConnect then
    return
  end
  if _SP.DataManager == nil then
    _SP.Logger.LogWarn(string.format("[LoginProcedure] s_Login_SystemV1:TravelToRoleMapWhenReady DataManager is nil, map_id=%s", tostring(MapID)))
    return
  end
  if true ~= _SP.DataManager:CanLoadTable() then
    self.PendingRoleMapID = MapID
    if nil == self.PendingRoleMapPatchBindID and nil ~= _SP.DataManager.OnInitPatchFinished then
      self.PendingRoleMapPatchBindID = _SP.DataManager.OnInitPatchFinished:Register(self, self.OnInitPatchFinished_TravelToRoleMap)
    end
    _SP.Logger.Log(string.format("[LoginProcedure] s_Login_SystemV1:TravelToRoleMapWhenReady defer travel until patch tables ready, map_id=%s", tostring(MapID)))
    return
  end
  local MapDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  local TargetMapData = MapDataTable and MapDataTable[MapID] or nil
  if nil == TargetMapData then
    self:ClearPendingRoleMapTravel()
    _SP.Logger.LogCfgError("P_MapDataTable", MapID, nil, "[LoginProcedure] s_Login_SystemV1:TravelToRoleMapWhenReady map data invalid after patch ready, map_id=%s", tostring(MapID))
    return
  end
  self:ClearPendingRoleMapTravel()
  self.ParentSubModule.MainModule:BeginLeaveLoginForWorld()
  self.ParentSubModule.MainModule.SubModules.WorldRegionModule:TravelToMap(MapID)
end

function s_Login_SystemV1:OnMapIDCallback(roleLoginInfo)
  local mapID = 101001001001
  if roleLoginInfo and roleLoginInfo.map_id then
    mapID = roleLoginInfo.map_id
  end
  self.bRoleIsInitedName = nil ~= roleLoginInfo and roleLoginInfo.is_inited_name == true
  if self.bRoleIsInitedName then
    self.bMapReadyTrackEnabled = true
  end
  if true == self.bEstablished and true == self.bWithConnect then
    self:TravelToRoleMapWhenReady(mapID)
  end
  if 0 ~= self.ParentSubModule.LoginPlayingID then
    _SP.AudioUtil.ExecuteActionByPlayingID(self.ParentSubModule.LoginPlayingID, 0)
  end
  if not _SP.AudioUtil.IsPlayingIDActive(self.GlobalMusicPlayingID) then
    self.GlobalMusicPlayingID = _SP.AudioUtil.PlayAudioAt2DSync(13003)
  end
end

function s_Login_SystemV1:onEstablished(info)
  _SP.Logger.Log("[LoginProcedure] s_Login_SystemV1:onEstablished")
  self.bEstablished = true
  if not self.contectsuccess then
    if self:GetOtherSubModule("Popup") then
      local message = _SP.MultiLanguageManager:GetLanguageTransData(1047)
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidget(message)
    end
    return
  end
  self:onLogin()
end

function s_Login_SystemV1:ShowConnectSuccessToast()
  if self.bConnectSuccessToastShown then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if nil == Popup then
    return
  end
  self.bConnectSuccessToastShown = true
  local message = _SP.MultiLanguageManager:GetLanguageTransData(1044)
  Popup:GetSubModuleSystem("PopupSystem"):ShowToastWidget(message)
end

function s_Login_SystemV1:onLogin()
  if _SP.GEnv.AuthRequired then
    local AuthenticInfo = _SP.VersionUpdateManager.AuthenticInfo
    self:Login(false, "", "", self.bWithConnect, AuthenticInfo.AppID, AuthenticInfo.ChannelName, AuthenticInfo.ChannelToken, AuthenticInfo.HeiToken, AuthenticInfo.ChannelUid)
  else
    local id = self.UnauthUid
    local passWord = self.UnauthPwd
    if _SP.UIManager ~= nil and _SP.UIManager.bIsNoUI == true then
      self:Login(false, id, passWord, self.bWithConnect)
      return
    end
    local ViewModel = self.ParentSubModule:GetViewModel()
    if nil == ViewModel then
      _SP.Logger.LogWarn("[LoginProcedure] s_Login_SystemV1:onEstablished ViewModel is nil")
      return
    end
    ViewModel:SetWidgetLuaBindingValueNoControllerID("InputID", id)
    ViewModel:SetWidgetLuaBindingValueNoControllerID("InputPassword", passWord)
    self:Login(false, id, passWord, self.bWithConnect)
  end
end

function s_Login_SystemV1:onDisConnected(info)
  _SP.Logger.Log("[LoginProcedure] s_Login_SystemV1:onDisConnected")
  self.contectsuccess = false
  self.connecting = false
  self.connectPassTime = 0
  local ErrorText = ""
  if self.curConnectIdx <= 0 then
    ErrorText = "s_Login_SystemV1:onDisConnected curConnectIdx <= 0,  return"
    _SP.Logger.Log("[LoginProcedure] " .. ErrorText)
    self.DirScheduler:OnConnectionDown()
    return
  end
  if self.bEstablished then
    _SP.Logger.Log("[LoginProcedure] s_Login_SystemV1:onDisConnected connection established do nothing")
    return
  end
  if self.curConnectIdx < self.maxRetryIdx then
    ErrorText = "s_Login_SystemV1:onDisConnected curConnectIdx " .. tostring(self.curConnectIdx)
    _SP.Logger.Log("[LoginProcedure] " .. ErrorText)
    self.curConnectIdx = self.curConnectIdx + 1
    _SP.TrackSystem:ActiveAppLifecycleTrack({
      result = "1",
      message = _SP.NetWork:AppendNetworkErrorDetails(ErrorText, info)
    }, 172)
    self:ConnectToServer(self:FindServerIndexByWorldId(self.ConnectWorldId), true, self.ConnectionServerInfo)
  else
    _SP.TrackSystem:ActiveAppLifecycleTrack({
      result = "1",
      message = _SP.NetWork:AppendNetworkErrorDetails("s_Login_SystemV1:onDisConnected curConnectIdx > MaxRetryIdx", info)
    }, 172)
    self.curConnectIdx = -1
    _SP.Logger.LogError("[LoginProcedure] s_Login_SystemV1:onDisConnected retry exhausted, disconnect")
    _SP.NetWork:DisConnect()
    self.DirScheduler:OnConnectionDown()
    self:AbortLogin(-1)
    if self:GetOtherSubModule("Popup") then
      local message = _SP.NetWork:AppendNetworkError(_SP.MultiLanguageManager:GetLanguageTransData(1046), info)
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidget(message)
    end
  end
end

function s_Login_SystemV1:onConnected(info)
  self.contectsuccess = true
  self.connecting = false
  self.connectPassTime = 0
  if _SP.GEnv.AuthRequired and not _SP.VersionUpdateManager:GetServerSelectionData():IsAccountTokenCurrent(self.ConnectionAccountToken) then
    self:ResetConnectionForRelogin()
    _SP.NetWork:DisConnect()
    self:AbortLogin(1048)
    return
  end
  self.SelectedWorldId = self.ConnectWorldId
  self.selectedIndex = self:FindServerIndexByWorldId(self.ConnectWorldId)
  self.DelServerSelect:Broadcast(self.selectedIndex, self.ConnectionServerInfo.name)
  local serverInfo = self:GetSelectServerInfo()
  if not serverInfo then
    if self:GetOtherSubModule("Popup") then
      local message = _SP.MultiLanguageManager:GetLanguageTransData(1048)
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidget(message)
    end
    return
  end
  if not _SP.GEnv.AuthRequired then
    self.ServerSelectionFlow:SaveLastLoginServerInfo(serverInfo)
  end
  if true ~= self.bWithConnect then
    self.OnConnectSuccess:Broadcast()
  end
end

function s_Login_SystemV1:ResetConnectionForRelogin()
  self.bEstablished = false
  self.curConnectIdx = -1
  self.contectsuccess = false
  self.connecting = false
  self.DirScheduler:OnConnectionDown()
end

function s_Login_SystemV1:LoginRet(msgInfo)
  _SP.Logger.Log("[LoginProcedure] s_Login_SystemV1:LoginRet")
  local ErrorText = ""
  if 0 == msgInfo.result then
    ErrorText = "s_Login_SystemV1:Login successed"
    _SP.Logger.Log("[LoginProcedure] " .. ErrorText)
    _SP.Logger.LogFormat("[LoginProcedure] s_Login_SystemV1:LoginRet SC_Account_Login notify_id='%s' env='%s'", tostring(msgInfo.notify_id), tostring(msgInfo.env))
    _SP.NetWork.PlayerInfo = msgInfo.brief_role
    _SP.NetWork:SetUserID(msgInfo.userid)
    _SP.NetWork:SetRoleNotifyId(msgInfo.notify_id)
    _SP.NetWork:SetServerEnv(msgInfo.env)
    _SP.LocalCacheManager:SetUser(msgInfo.userid)
    _SP.NetWork:SetLoginTimeStamp(msgInfo.timestamp)
    if _SP.GEnv.AuthRequired then
      _SP.TrackSystem:UpdateUserInfo(UE.ESubmitType.enterServer)
    end
  else
    ErrorText = string.format("Login Failed, result = %d, errormsg = %s, type(msgInfo.result): %s", msgInfo.result, msgInfo.errormsg, type(msgInfo.result))
    _SP.Logger.LogWarn("[LoginProcedure] " .. ErrorText)
    if msgInfo.result == BAN_RESULT then
      local blackInfo = msgInfo.black_info
      _SP.Logger.LogWarn("[LoginProcedure] s_Login_SystemV1:LoginRet ban, timestamp = " .. tostring(msgInfo.timestamp) .. ", black_info = " .. (blackInfo and json.encode(blackInfo) or "nil"))
      if blackInfo then
        self.bBanHandled = true
        _SP.NetWork:UserBan(blackInfo)
      end
    end
  end
  local protoCheckFailed = 101 == msgInfo.result
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = protoCheckFailed and 1 or 0,
    message = protoCheckFailed and ErrorText or ""
  }, 174)
  local hasRole = msgInfo.brief_role ~= nil and nil ~= msgInfo.brief_role.role_id
  local needCreateRole = not (0 ~= msgInfo.result or hasRole) and 1 or 0
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = 0 == msgInfo.result and 0 or 1,
    message = 0 == msgInfo.result and "" or ErrorText,
    need_create_role = needCreateRole
  }, 176)
  if _SP.NetWork.LoginDoneCallBack then
    _SP.NetWork.LoginDoneCallBack:Broadcast(msgInfo.result, _SP.NetWork.PlayerInfo)
  end
end

function s_Login_SystemV1:OnLoginDone(errorcode, playerInfo)
  self:UnBindCheckLoginTimeOut_Timer()
  if 0 ~= errorcode then
    self:ResetConnectionForRelogin()
    _SP.NetWork:DisConnect()
    self:AbortLogin(errorcode)
  end
end

function s_Login_SystemV1:OnLoginRoleRet(msg)
  if 0 ~= msg.result then
    self:ResetConnectionForRelogin()
    _SP.NetWork:DisConnect()
    self:AbortLogin(msg.result)
  end
end

function s_Login_SystemV1:onConnectTimeOut()
  _SP.Logger.LogWarn("[LoginProcedure] s_Login_SystemV1:onConnectTimeOut - no response after CS_ACC_LOGIN")
  self.contectsuccess = false
  self.bEstablished = false
  self.curConnectIdx = -1
  self.DirScheduler:OnConnectionDown()
  _SP.NetWork:DisConnect()
  self:AbortLogin(-1)
  _SP.UIManager:ShowCommonDialogWidget_Hover({
    title = _SP.MultiLanguageManager:GetLanguageTransData(1040),
    content = _SP.MultiLanguageManager:GetLanguageTransData(1010000120),
    isNotShowClose = true
  })
end

function s_Login_SystemV1:Login(IsReconnect, Account, Password, ConnectNet, Appid, Channel_name, Channel_token, Hei_token, Channel_uid)
  _SP.Logger.Log(string.format([[
[LoginProcedure] s_Login_SystemV1:Login
Account = %s
Password = %s
Appid = %s
Channel_name = %s
Channel_token = %s
Hei_token = %s
channel_uid = %s]], Account, Password, Appid, Channel_name, self:MaskToken(Channel_token), self:MaskToken(Hei_token), Channel_uid))
  if not _SP.GEnv.AuthRequired and (nil == Account or "" == Account) then
    _SP.Logger.LogError("[LoginProcedure] Account is empty!")
    _SP.TrackSystem:ActiveAppLifecycleTrack({
      result = 1,
      message = "account_empty"
    }, 173)
    return
  end
  _SP.TrackSystem.LoginType = Channel_name
  _SP.TrackSystem:ActiveAppLifecycleTrack({result = 0, message = ""}, 173)
  _SP.NetWork:SetNetMode(ConnectNet)
  local bShouldSendProtoMD5 = self:IsEnableLoginProtoMD5()
  local protoMD5 = ""
  if bShouldSendProtoMD5 then
    protoMD5 = self:GetProtoMD5FromIni()
    _SP.Logger.LogFormat("[LoginProcedure] s_Login_SystemV1:Login WILL send proto_md5, md5=%s", protoMD5)
  else
    _SP.Logger.LogWarn("[LoginProcedure] s_Login_SystemV1:Login NOT send proto_md5")
  end
  local common_info = _SP.TrackSystem:GetDecodedCommonInfo()
  local channelUsername = ""
  local platID = _SP.MsgEnum.EnmPlatID.ENM_PID_PC
  local ipv4, ipv6, deviceInfo = _SP.TrackSystem:BuildAccountLoginTrackInfo(common_info, platID)
  local languageKey = _SP.MultiLanguageManager:GetLanguageKey(_SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)) or ""
  local body = {
    userid = Account,
    passwd = Password,
    standalone = not ConnectNet,
    version = _SP.CPPUtil.GetLastestVersion(),
    iseditor = _SP.IsEditor,
    appid = common_info and common_info.appid or "",
    channel_name = Channel_name or "",
    channel_token = Channel_token or "",
    hei_token = Hei_token or "",
    channel_uid = Channel_uid or "",
    udid = common_info and common_info.udid or "",
    game_version_code = common_info and common_info.game_versioncode or "",
    user_platform = common_info and common_info.user_platform or "",
    sub_platform = common_info and common_info.sub_platform or "",
    channel_username = channelUsername,
    plat_id = platID,
    dcsession_id = common_info and common_info.dcsession_id or "",
    ipv4 = ipv4,
    ipv6 = ipv6,
    device_info = deviceInfo,
    language = languageKey
  }
  if bShouldSendProtoMD5 then
    body.proto_md5 = protoMD5
  end
  local authenticVersion = _SP.VersionUpdateManager.AuthenticInfo.Version
  if nil ~= authenticVersion and "" ~= authenticVersion then
    body.auth_ver = authenticVersion
    _SP.Logger.LogFormat("[LoginProcedure] s_Login_SystemV1:Login CS_Account_Login auth_ver=%s", authenticVersion)
  end
  _SP.Logger.LogFormat("[LoginProcedure] s_Login_SystemV1:Login CS_Account_Login sub_platform='%s'", body.sub_platform)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_ACC_LOGIN, body, false)
  _SP.NetWork.IsStandAlone = body.standalone
  self:UnBindCheckLoginTimeOut_Timer()
  self.CheckLoginTimeOut_Timer = _SP.DeclarationUtil.LuaTimerEvent()
  self.CheckLoginTimeOut_Timer:Bind(self, self.OnLoginTimeOut)
  self.CheckLoginTimeOut_Timer:Start(false, self.LoginTimeOutTime)
end

function s_Login_SystemV1:OnLoginTimeOut()
  _SP.Logger.LogWarn("[LoginProcedure] s_Login_SystemV1:OnLoginTimeOut login to server time out")
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = "1",
    message = "s_Login_SystemV1:OnLoginTimeOut, timeout_s=" .. tostring(self.LoginTimeOutTime)
  }, 172)
  self:UnBindCheckLoginTimeOut_Timer()
  if self.LoginTimeOutDelegate ~= nil then
    self.LoginTimeOutDelegate:Broadcast()
  end
end

function s_Login_SystemV1:TickLoginTimeout(delta)
  if self.CheckLoginTimeOut_Timer ~= nil then
    self.CheckLoginTimeOut_Timer:TickEvent(delta)
  end
end

function s_Login_SystemV1:UnBindCheckLoginTimeOut_Timer()
  if self.CheckLoginTimeOut_Timer ~= nil then
    self.CheckLoginTimeOut_Timer:UnBind()
    self.CheckLoginTimeOut_Timer = nil
  end
end

function s_Login_SystemV1:RegisterLoginTimeOutDelegate(obj, func, ...)
  if self.LoginTimeOutDelegate then
    return self.LoginTimeOutDelegate:Register(obj, func, ...)
  end
  return -1
end

function s_Login_SystemV1:UnRegisterLoginTimeOutDelegate(bindID)
  if self.LoginTimeOutDelegate then
    self.LoginTimeOutDelegate:UnRegister(bindID)
  end
end

function s_Login_SystemV1:ConnectFromLogin(index, bWithConnect, serverInfo)
  self.curConnectIdx = 1
  self:ConnectToServer(index, bWithConnect, serverInfo)
end

function s_Login_SystemV1:ConnectToServer(index, bWithConnect, serverInfo)
  if nil == serverInfo and nil ~= GetConfiguredServerName() then
    return self:ConnectToSelectedServer(bWithConnect)
  end
  serverInfo = serverInfo or self:GetServerInfo(index)
  if _SP.GEnv.AuthRequired and self.curConnectIdx > 1 and not _SP.VersionUpdateManager:GetServerSelectionData():IsAccountTokenCurrent(self.ConnectionAccountToken) then
    self:AbortLogin(1048)
    return
  end
  local trackServer = serverInfo
  self.DirScheduler:ReportCachedRequests()
  local trackJson = "{}"
  if nil ~= trackServer then
    local entry = _SP.VersionUpdateManager:GetServerSelectionData():GetEntry(trackServer.world_id)
    local regionRequest = self.DirScheduler.cachedTrackRequests[(entry or trackServer).region]
    trackJson = json.encode({
      server = tostring(trackServer.world_id),
      is_rec = trackServer.bRecommend and "1" or "0",
      ping = regionRequest and regionRequest.ping or ""
    }, {indent = false})
  end
  _SP.TrackSystem:ActiveAppLifecycleTrack({message = trackJson}, 170)
  if _SP.GEnv.AuthRequired then
    self.Selection:ClearIfAccountChanged()
  end
  if nil == GetConfiguredServerName() and nil ~= self.Selection.failure then
    self:AbortSelectFailure(self.Selection.failure)
    return
  end
  if nil ~= serverInfo and not IsConnectable(serverInfo) then
    serverInfo = nil
  end
  _SP.Logger.Log("[LoginProcedure] s_Login_SystemV1:ConnectToServer index:" .. tostring(index) .. ", bWithConnect:" .. tostring(bWithConnect) .. ", serverName:" .. tostring(serverInfo and serverInfo.name))
  if not serverInfo then
    self:AbortNoConnectableServer()
    return
  end
  if self:IsNoEntry(serverInfo) then
    self:AbortSelectFailure(SelectFailure.NoEntry)
    return
  end
  local targetId = nil == GetConfiguredServerName() and self.Selection.targetId or nil
  if nil ~= targetId and NormalizeId(serverInfo.world_id) ~= targetId then
    self.Selection:SetFailure(SelectFailure.TargetLookupFailed)
    self:AbortSelectFailure(SelectFailure.TargetLookupFailed)
    return
  end
  _SP.Logger.Log(string.format([[
[LoginProcedure] s_Login_SystemV1:ConnectToServer:
ServerIndex = %s
branch = %s
name = %s
tag = %s
status=%d]], tostring(index), serverInfo.branch, serverInfo.name, serverInfo.tag, serverInfo.status))
  if not self:IsServerAlive(serverInfo) then
    self:ShowDialogWithServerStatus(serverInfo.status, serverInfo.maintain_tips)
    _SP.TrackSystem:ActiveAppLifecycleTrack({
      result = "1",
      message = "server is not alive"
    }, 172)
    self:AbortLogin(serverInfo.status)
    return
  end
  if nil ~= serverInfo.addrs and nil ~= next(serverInfo.addrs) then
    self.maxRetryIdx = _SP.CountOfTableValue(serverInfo.addrs)
    if self.curConnectIdx > 0 and self.curConnectIdx <= self.maxRetryIdx then
      serverInfo.addr = {
        ip = serverInfo.addrs[self.curConnectIdx].ip,
        port = serverInfo.addrs[self.curConnectIdx].port
      }
    end
  end
  local connectWorldId = NormalizeId(serverInfo.world_id)
  local connectEntry = _SP.VersionUpdateManager:GetServerSelectionData():GetEntry(connectWorldId)
  self:SyncUserRegion(serverInfo.region or connectEntry and connectEntry.region, connectWorldId, "connect")
  self.DirScheduler:OnConnectionStarted()
  self.bWithConnect = bWithConnect
  self.bConnectSuccessToastShown = false
  _SP.NetWork:ConnectServer(serverInfo)
  _SP.NetWork:SetServerInfo(serverInfo)
  self.connecting = true
  self.connectPassTime = 0
  self.connectCache = index
  self.ConnectWorldId = connectWorldId
  self.ConnectionServerInfo = serverInfo
  self.ConnectionAccountToken = _SP.GEnv.AuthRequired and _SP.VersionUpdateManager:GetServerSelectionData():GetAccountToken() or nil
  if 1 == self.curConnectIdx and self:GetOtherSubModule("Popup") then
    local message = _SP.MultiLanguageManager:GetLanguageTransData(1043)
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidget(message)
  end
end

function s_Login_SystemV1:AbortNoConnectableServer()
  if self:GetOtherSubModule("Popup") then
    local message = _SP.MultiLanguageManager:GetLanguageTransData(1048)
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidget(message)
  end
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = "1",
    message = "not find can use server"
  }, 172)
  self:AbortLogin(1048)
end

function s_Login_SystemV1:OnServerListEmpty(errorCode)
  _SP.Logger.LogWarn("[LoginProcedure] s_Login_SystemV1:OnServerListEmpty, server list is empty!")
  local networkType = UE.UVersionUpdateExt.Get():Dolphin_GetNetworkType()
  local bConnected = "WIFI" == networkType or "ETHERNET" == networkType
  _SP.Logger.LogWarn("[LoginProcedure] OnServerListEmpty, networkType=" .. tostring(networkType))
  local titleId = bConnected and 1040 or 1010000083
  local messageId = bConnected and 1048 or 1010000084
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(titleId)
  args.content = _SP.UIUtil.AppendErrorCode(_SP.MultiLanguageManager:GetLanguageTransData(messageId), errorCode)
  args.ConfirmDescId = 1010300233
  if _SP.GEnv.AuthRequired then
    args.luaObject = _SP.VersionUpdateManager.Authentic
    args.confirmCallBack = _SP.VersionUpdateManager.Authentic.HeLogin
  end
  _SP.UIManager:ShowCommonDialogWidget_Hover(args)
  self:AbortLogin(1040)
  self.DelServerInfoReceived:Broadcast(self:GetServerInfoList(), false)
end

function s_Login_SystemV1:GetServerInfoList()
  if not self.listServerInfo or not self.listServerInfo.server_info then
    return {}
  end
  return self.listServerInfo.server_info
end

function s_Login_SystemV1:GetServerInfo(Idx)
  if not self.listServerInfo or not self.listServerInfo.server_info then
    return
  end
  return self.listServerInfo.server_info[Idx or -1]
end

function s_Login_SystemV1:GetServerInfoByName(name)
  if self:IsConnectionActive() and self.ConnectionServerInfo ~= nil and self.ConnectionServerInfo.name == name then
    return self.ConnectionServerInfo
  end
  for _, v in ipairs(self:GetServerInfoList()) do
    if v.name == name and IsConnectable(v) then
      return v
    end
  end
end

function s_Login_SystemV1:IsFirstLogin()
  return _SP.VersionUpdateManager:GetServerSelectionData():IsFirstLogin()
end

function s_Login_SystemV1:GetLastLoginServerInfo()
  return self.ServerSelectionFlow:GetLastLoginServerInfo()
end

function s_Login_SystemV1:RequestLastLoginServerInfo(luaobj, callback)
  return self.ServerSelectionFlow:RequestLastLoginServerInfo(luaobj, callback)
end

function s_Login_SystemV1:GetSelectServerInfo()
  if self:IsConnectionActive() and self.ConnectionServerInfo ~= nil and NormalizeId(self.ConnectionServerInfo.world_id) == self.SelectedWorldId then
    return self.ConnectionServerInfo
  end
  if nil == self.SelectedWorldId then
    return
  end
  local index = self:FindServerIndexByWorldId(self.SelectedWorldId)
  if nil ~= index then
    return self:GetServerInfo(index)
  end
  if self.ConnectionServerInfo ~= nil and NormalizeId(self.ConnectionServerInfo.world_id) == self.SelectedWorldId then
    return self.ConnectionServerInfo
  end
end

function s_Login_SystemV1:IsConectSuccess()
  return self.contectsuccess, self.connectPassTime, self.connecting
end

function s_Login_SystemV1:IsEstablished()
  return self.bEstablished == true
end

function s_Login_SystemV1:SetSelectIndex(index)
  local serverInfo = self:GetServerInfo(index)
  if nil == serverInfo then
    return false
  end
  if self:IsNoEntry(serverInfo) then
    _SP.Logger.LogWarn("[LoginProcedure] s_Login_SystemV1:SetSelectIndex rejected, no entry world_id=" .. tostring(serverInfo.world_id))
    return false
  end
  self.Selection:SetPlayerChoice(NormalizeId(serverInfo.world_id))
  self:SelectBySource(index)
  return true
end

function s_Login_SystemV1:SelectBySource(index)
  self.bSelectedByDefault = false
  self:ApplySelectIndex(index)
  local entry = _SP.VersionUpdateManager:GetServerSelectionData():GetEntry(self.SelectedWorldId)
  if nil ~= entry then
    self:SyncUserRegion(entry.region, entry.serverId, "select")
  end
end

function s_Login_SystemV1:ApplySelectIndex(index)
  local serverInfo = self:GetServerInfo(index)
  self.selectedIndex = nil ~= serverInfo and index or nil
  self.SelectedWorldId = serverInfo and NormalizeId(serverInfo.world_id) or nil
  if nil ~= serverInfo then
    self.DelServerSelect:Broadcast(self.selectedIndex, serverInfo.name)
  end
end

function s_Login_SystemV1:SetSelectIdxByServerName(targetName)
  if nil == targetName or "" == targetName then
    return false
  end
  _SP.Logger.Log("[LoginProcedure] s_Login_SystemV1:SetSelectIdxByServerName target: " .. tostring(targetName))
  for i, v in ipairs(self:GetServerInfoList()) do
    if v.name == targetName then
      return self:SelectExactTarget(i)
    end
  end
  _SP.Logger.LogError("[LoginProcedure] s_Login_SystemV1:SetSelectIdxByServerName failed to find server: " .. tostring(targetName))
  self.Selection:SetFailure(SelectFailure.TargetLookupFailed)
  return false
end

function s_Login_SystemV1:SetSelectIdxByWorldID(targetID)
  if nil == targetID or "" == targetID then
    return false
  end
  _SP.Logger.Log(string.format("[LoginProcedure] s_Login_SystemV1:SetSelectIdxByWorldID target: %s", tostring(targetID)))
  local index = self:FindServerIndexByWorldId(NormalizeId(targetID))
  if nil ~= index then
    return self:SelectExactTarget(index)
  end
  _SP.Logger.LogError("[LoginProcedure] s_Login_SystemV1:SetSelectIdxByWorldID failed to find server: " .. tostring(targetID))
  self.Selection:SetFailure(SelectFailure.TargetLookupFailed)
  return false
end

function s_Login_SystemV1:SelectExactTarget(index)
  self.Selection:SetTarget(NormalizeId(self:GetServerInfo(index).world_id))
  self:SelectBySource(index)
  return true
end

function s_Login_SystemV1:GetSelectIndex()
  return self.selectedIndex
end

function s_Login_SystemV1:GetSelectIndexAndSvrName()
  local svrInfo = self:GetSelectServerInfo()
  local svrName = ""
  if nil ~= svrInfo then
    svrName = svrInfo.name
  end
  return self.selectedIndex, svrName
end

function s_Login_SystemV1:ShowDebugNotice(MessageBody, bSucceeded, Cookie)
  local json = require("Util/Json/dkjson")
  local data = json.decode(MessageBody)
  local args = {}
  args.title = data.ret.data[1].contentList[1].longTitle
  args.content = data.ret.data[1].contentList[1].noticeContent
  args.luaObject = self
  args.AutoClose = true
  _SP.ModuleManager.CurrentModule.SubModules.Popup.SubSystems.PopupSystem:OnOpenDialog(args)
end

function s_Login_SystemV1:InitSettingInfo()
  self.SettingKeyInfo = {}
  local TempSettingKeyInfo = {
    "\230\150\135\230\156\172\232\175\173\232\168\128",
    "\232\175\173\233\159\179\232\175\173\232\168\128"
  }
  local TempFallViewListInfo = {
    "\231\174\128\228\189\147\228\184\173\230\150\135",
    "\231\185\129\228\189\147\228\184\173\230\150\135",
    "\232\139\177\232\175\173",
    "\230\151\165\232\175\173",
    "\233\159\169\232\175\173"
  }
  local TempChildValListInfo = {
    "\231\174\128\228\189\147\228\184\173\230\150\135",
    "\231\185\129\228\189\147\228\184\173\230\150\135",
    "\232\139\177\232\175\173",
    "\230\151\165\232\175\173",
    "\233\159\169\232\175\173"
  }
  local TempSettingKeyInfoLen = #TempSettingKeyInfo
  for i = 1, TempSettingKeyInfoLen do
    local OneSettingInfo = {}
    OneSettingInfo.KeyName = TempSettingKeyInfo[i]
    OneSettingInfo.CurValIndex = 1
    OneSettingInfo.FallViewList = {}
    OneSettingInfo.ChildValList = {}
    local TempFallViewListInfoLen = #TempFallViewListInfo
    for ii = 1, TempFallViewListInfoLen do
      local ListSingleVal = TempFallViewListInfo[ii]
      table.insert(OneSettingInfo.FallViewList, ListSingleVal)
    end
    local TempChildValListInfoLen = #TempChildValListInfo
    for ii = 1, TempChildValListInfoLen do
      local ListSingleVal = TempChildValListInfo[ii]
      table.insert(OneSettingInfo.ChildValList, ListSingleVal)
    end
    table.insert(self.SettingKeyInfo, OneSettingInfo)
  end
  self:UpdateLanguage()
end

function s_Login_SystemV1:SetSettingChildValByIndex(ChildIndex, SelectedIndex)
  local ChildVal = ""
  if self.SettingKeyInfo and self.SettingKeyInfo[ChildIndex] then
    local ChildValList = self.SettingKeyInfo[ChildIndex].ChildValList
    if ChildValList then
      self.SettingKeyInfo[ChildIndex].CurValIndex = SelectedIndex
      ChildVal = ChildValList[SelectedIndex] or ""
      _SP.GameSettingSystem:SetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage, SelectedIndex)
    end
  end
  return ChildVal
end

function s_Login_SystemV1:GetSettingChildCurValByIndex(ChildIndex)
  local ChildVal = ""
  if self.SettingKeyInfo and self.SettingKeyInfo[ChildIndex] then
    local ChildValList = self.SettingKeyInfo[ChildIndex].ChildValList
    if ChildValList then
      local SelectedIndex = self.SettingKeyInfo[ChildIndex].CurValIndex
      ChildVal = ChildValList[SelectedIndex] or ""
    end
  end
  return ChildVal
end

function s_Login_SystemV1:GetSettingInfo()
  return self.SettingKeyInfo
end

function s_Login_SystemV1:UpdateLanguage()
  local Language = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  if nil ~= Language then
    self:SetSettingChildValByIndex(1, Language)
  end
end

function s_Login_SystemV1:MaskToken(t)
  return t and #t > 4 and string.sub(t, 1, 4) .. "***" or "***"
end

function s_Login_SystemV1:AbortLogin(errorCode)
  self.DirScheduler:InvalidateLoginDirRequest()
  self.DelAbortLogin:Broadcast(errorCode)
end

function s_Login_SystemV1:SetDisableLoginProtoMD5(bDisable)
  _SP.Logger.Log("[LoginProcedure] s_Login_SystemV1:SetDisableLoginProtoMD5, bDisable = " .. tostring(bDisable))
  self.DisableLoginProtoMD5 = true == bDisable
end

function s_Login_SystemV1:IsEnableLoginProtoMD5()
  return self.DisableLoginProtoMD5 ~= true
end

function s_Login_SystemV1:GetProtoMD5FromIni()
  local md5 = _SP.CPPUtil.GetIniInfo("ProtoVersion.ini", "Proto", "MD5") or ""
  _SP.Logger.Log("[LoginProcedure] s_Login_SystemV1:GetProtoMD5FromIni md5 = " .. md5)
  return md5
end

function s_Login_SystemV1:IsServerAlive(serverInfo)
  if nil == serverInfo or nil == serverInfo.status then
    _SP.Logger.LogError("[LoginProcedure] s_Login_SystemV1:IsServerAlive serverInfo is nil or status is nil")
    return false
  end
  if 1 == serverInfo.status then
    return true
  end
  return false
end

function s_Login_SystemV1:ShowDialogWithServerStatus(statusCode, maintainTips)
  if 1 == statusCode then
    _SP.Logger.Log("[LoginProcedure] s_Login_SystemV1:ShowDialogWithServerStatus status code is 1, server active, return")
  end
  _SP.Logger.LogWarn("[LoginProcedure] s_Login_SystemV1:ShowDialogWithServerStatus server is under maintenance, maintainTips=" .. tostring(maintainTips))
  local Popup = _SP.ModuleManager.CurrentModule.SubModules.Popup
  if not Popup then
    _SP.Logger.LogWarn("[LoginProcedure] s_Login_SystemV1:ShowDialogWithServerStatus Popup is nil")
    return false
  end
  local tips
  if maintainTips then
    local maintainTipsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ServerMaintainTips)
    local row = maintainTipsTable and maintainTipsTable[maintainTips]
    if row and row.tips_template then
      local rawText = _SP.MultiLanguageManager:GetLanguageTransData(row.tips_template)
      if rawText and "" ~= rawText then
        tips = _SP.RichTextUtil.TryRichTextConversation(rawText)
        _SP.Logger.Log(string.format("[LoginProcedure] ShowDialogWithServerStatus tips_template=%s rawText=%s finalTips=%s", tostring(row.tips_template), tostring(rawText), tostring(tips)))
      end
    else
      _SP.Logger.LogWarn(string.format("[LoginProcedure] s_Login_SystemV1:ShowDialogWithServerStatus C_ServerMaintainTips row not found, id=%s", tostring(maintainTips)))
    end
  end
  if not tips or "" == tips then
    _SP.Logger.LogWarn(string.format("[LoginProcedure] s_Login_SystemV1:ShowDialogWithServerStatus tips not resolved, id=%s, fallback to default", tostring(maintainTips)))
    tips = _SP.MultiLanguageManager:GetLanguageTransData(1010000093)
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010000083)
  args.luaObject = self
  args.isNotShowClose = true
  args.content = tips
  _SP.UIManager:ShowCommonDialogWidget_Hover(args)
end

function s_Login_SystemV1:IsServerSelectable()
  return _SP.IsEditor or _SP.CPPUtil.IsEarlyAccess() or _SP.VersionUpdateManager.RegionUtil:IsOverseaPkg() or _SP.CPPUtil.IsServerSelectEnabled()
end

function s_Login_SystemV1:IsWhitelistRequired()
  return _SP.GEnv.AuthRequired and _SP.CPPUtil.IsEarlyAccess()
end

function s_Login_SystemV1:IsWhitelistBypassed()
  return IsWhitelistBypassed()
end

function s_Login_SystemV1:IsNoEntry(serverInfo)
  return nil ~= serverInfo and serverInfo.bNoEntry == true
end

function s_Login_SystemV1:ShowNoEntryToast()
  self:ShowSelectFailureToast(SelectFailure.NoEntry)
end

function s_Login_SystemV1:TrackServerSelect(subCategory, worldId, source)
  local config = _SP.TrackSystem.Config
  worldId = worldId or self.SelectedWorldId
  local entry = nil ~= worldId and _SP.VersionUpdateManager:GetServerSelectionData():GetEntry(worldId) or nil
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.select_server = nil ~= worldId and tostring(worldId) or ""
  event_data.region = entry and entry.region or ""
  event_data.is_rec = nil ~= worldId and worldId == self.RecommendWorldId and "1" or "0"
  event_data.source = source
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Server_Select, subCategory, event_data)
end

function s_Login_SystemV1:FindServerIndexByWorldId(worldId)
  if nil == worldId then
    return nil
  end
  for i, v in ipairs(self:GetServerInfoList()) do
    if NormalizeId(v.world_id) == worldId then
      return i
    end
  end
  return nil
end

function s_Login_SystemV1:GetSelectedEntry()
  if not _SP.GEnv.AuthRequired then
    local info = self:GetServerInfo(self:FindServerIndexByWorldId(self.SelectedWorldId))
    if nil ~= info then
      return {
        serverId = NormalizeId(info.world_id),
        region = info.region,
        dirState = info.dirState,
        dir = IsConnectable(info) and info or nil
      }
    end
    return nil
  end
  return _SP.VersionUpdateManager:GetServerSelectionData():GetEntry(self.SelectedWorldId)
end

function s_Login_SystemV1:RebuildServerList()
  return self.ServerSelectionFlow:RebuildServerList()
end

function s_Login_SystemV1:ApplyDefaultSelection(onlyRegion)
  return self.ServerSelectionFlow:ApplyDefaultSelection(onlyRegion)
end

function s_Login_SystemV1:ApplyDefaultCandidates(candidates, onlyRegion)
  return self.ServerSelectionFlow:ApplyDefaultCandidates(candidates, onlyRegion)
end

function s_Login_SystemV1:SyncUserRegion(region, worldId, reason)
  local regionUtil = _SP.VersionUpdateManager.RegionUtil
  local current = regionUtil:GetUserRegion()
  if nil == region or region == current then
    _SP.Logger.Log(string.format("[LoginProcedure] SyncUserRegion keep region=%s world_id=%s reason=%s", tostring(current), tostring(worldId), reason))
    return
  end
  local ok = regionUtil:SelectUserRegion(region)
  _SP.Logger.Log(string.format("[LoginProcedure] SyncUserRegion %s -> %s world_id=%s reason=%s ok=%s now=%s", tostring(current), tostring(region), tostring(worldId), reason, tostring(ok), tostring(regionUtil:GetUserRegion())))
end

function s_Login_SystemV1:AbortSelectFailure(failure)
  _SP.Logger.LogWarn("[LoginProcedure] s_Login_SystemV1:AbortSelectFailure " .. failure.message)
  self:ShowSelectFailureToast(failure)
  _SP.TrackSystem:ActiveAppLifecycleTrack({
    result = "1",
    message = failure.message
  }, 172)
  self:AbortLogin(failure.textId)
end

function s_Login_SystemV1:ShowSelectFailureToast(failure)
  if self:GetOtherSubModule("Popup") then
    local message = _SP.MultiLanguageManager:GetLanguageTransData(failure.textId)
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidget(message)
  end
end

function s_Login_SystemV1:ClearSelectionIfAccountChanged()
  if not _SP.GEnv.AuthRequired then
    return false
  end
  if not self.Selection:ClearIfAccountChanged() then
    return false
  end
  _SP.Logger.Log("[LoginProcedure] s_Login_SystemV1:ClearSelectionIfAccountChanged account token changed, reset selection")
  self.bSelectedByDefault = true
  self.SelectedWorldId = nil
  self.selectedIndex = nil
  return true
end

function s_Login_SystemV1:DropPlayerChoice()
  self.Selection:ClearPlayerChoice()
  self:ApplyDefaultSelection()
end

function s_Login_SystemV1:RestoreSelection()
  local accountChanged = self:ClearSelectionIfAccountChanged()
  if self.Selection.failure ~= nil then
    return
  end
  local sourceId = self.Selection:GetKeepId()
  local keepId = sourceId
  if nil == keepId and not accountChanged then
    keepId = self.SelectedWorldId
  end
  local index = self:FindServerIndexByWorldId(keepId)
  if nil ~= index then
    self:ApplySelectIndex(index)
    return
  end
  if nil ~= keepId then
    return
  end
  self:ApplyDefaultSelection()
end

function s_Login_SystemV1:HandleDisplaySelection(region, previousEntry)
  if not _SP.GEnv.AuthRequired then
    return
  end
  local entry = self:GetSelectedEntry()
  if nil == entry then
    if nil == previousEntry or previousEntry.region ~= region then
      return
    end
  elseif entry.region ~= region or entry.dirState ~= DirState.Unavailable then
    return
  end
  if _SP.VersionUpdateManager:GetServerSelectionData():GetDirResult(region) ~= DirResult.Success then
    return
  end
  if nil ~= self.Selection.targetId then
    self.Selection:SetFailure(SelectFailure.TargetMissingAfterRefresh)
    return
  end
  if nil ~= self.Selection.playerChoiceId and self.Selection.playerChoiceId == self.SelectedWorldId then
    self:DropPlayerChoice()
    self:ShowSelectFailureToast(SelectFailure.PlayerChoiceUnavailable)
    self:OpenServerSelectWidget()
  end
end

function s_Login_SystemV1:OpenServerSelectWidget()
  if _SP.UIManager ~= nil and _SP.UIManager.bIsNoUI == true then
    return
  end
  local userLogin = self:GetOtherSubModule("UserLogin")
  local viewModel = userLogin and userLogin:GetViewModel() or nil
  if nil ~= viewModel then
    viewModel:OpenWidget("UMG_UserLogin_Select_Server_Popup")
    return
  end
  viewModel = self.ParentSubModule and self.ParentSubModule:GetViewModel() or nil
  if nil ~= viewModel then
    viewModel:OpenWidget("UMG_Login_ServerSelect")
  end
end

function s_Login_SystemV1:SelectRegion(region)
  local regionUtil = _SP.VersionUpdateManager.RegionUtil
  if not regionUtil:SelectUserRegion(region) then
    return false
  end
  self.Selection:ClearTarget()
  self:RebuildServerList()
  if not regionUtil:IsOverseaPkg() then
    self.DirScheduler:StartRound()
  end
  return true
end

function s_Login_SystemV1:EnsureServerRecommendation()
  return self.ServerSelectionFlow:EnsureServerRecommendation()
end

function s_Login_SystemV1:RefreshServerList()
  return self.ServerSelectionFlow:RefreshServerList()
end

function s_Login_SystemV1:OnDisplayRoundFinished(result)
  return self.ServerSelectionFlow:OnDisplayRoundFinished(result)
end

function s_Login_SystemV1:GetDirProgress()
  local data = _SP.VersionUpdateManager:GetServerSelectionData()
  local regions = data:GetRegions()
  local done = 0
  for _, region in ipairs(regions) do
    if data:GetDirResult(region) ~= nil then
      done = done + 1
    end
  end
  return {
    region = self.LastDirRegion,
    done = done,
    total = #regions
  }
end

function s_Login_SystemV1:BroadcastServerList()
  local progress = self:GetDirProgress()
  if next(self.listServerInfo.server_info) ~= nil or not _SP.GEnv.AuthRequired and progress.done > 0 then
    self.DelServerInfoReceived:Broadcast(self.listServerInfo.server_info, true, progress)
  end
  local serverInfo = self:GetSelectServerInfo()
  if nil ~= serverInfo then
    self.DelServerSelect:Broadcast(self.selectedIndex, serverInfo.name)
  end
end

function s_Login_SystemV1:IsConnectionActive()
  return self.connecting == true or true == self.contectsuccess or true == self.bEstablished
end

function s_Login_SystemV1:GetDisplayRegionOrder()
  local manager = _SP.VersionUpdateManager
  local data = manager:GetServerSelectionData()
  local queue, added = {}, {}
  
  local function Push(region)
    if nil ~= region and not added[region] and data:HasRegion(region) then
      added[region] = true
      table.insert(queue, region)
    end
  end
  
  local selected = self:GetSelectedEntry()
  Push(selected and selected.region or nil)
  Push(manager.RegionUtil:GetUserRegion())
  for _, region in ipairs(data:GetRegions()) do
    Push(region)
  end
  return queue
end

local function ApplyDirRegion(self, region, records)
  _SP.VersionUpdateManager:GetServerSelectionData():ApplyDirRegion(region, records, not _SP.GEnv.AuthRequired)
  if not _SP.GEnv.AuthRequired then
    self.DirServerLists = self.DirServerLists or {}
    local list = {}
    for _, record in ipairs(records or self.DirServerLists[region] or {}) do
      local info = {}
      for key, value in pairs(record) do
        info[key] = value
      end
      info.region, info.bRecommend, info.bNoEntry, info.roleLevel = region, false, false, nil
      info.dirState = nil == records and DirState.Unavailable or 1 == info.status and DirState.Available or DirState.Maintenance
      if nil == records then
        info.addr, info.addrs = nil, nil
      end
      table.insert(list, info)
    end
    self.DirServerLists[region] = list
  end
  self.LastDirRegion = region
  self:RebuildServerList()
  if not _SP.GEnv.AuthRequired and nil == self:GetSelectedEntry() then
    self.selectedIndex = nil
  end
end

function s_Login_SystemV1:OnDisplayRegionReceived(region, records)
  local previousEntry = self:GetSelectedEntry()
  ApplyDirRegion(self, region, records)
  local entry = self:GetSelectedEntry()
  if nil ~= entry and entry.region == region and entry.dirState == DirState.Unavailable then
    _SP.Logger.Log(string.format("[ServerSelection] display_selected_unavailable id=%s region=%s dirResult=%s default=%s player=%s recommend=%s", tostring(entry.serverId), tostring(region), tostring(_SP.VersionUpdateManager:GetServerSelectionData():GetDirResult(region)), tostring(self.bSelectedByDefault), tostring(self.Selection.playerChoiceId), tostring(self.RecommendWorldId)))
  end
  self:RestoreSelection()
  self:HandleDisplaySelection(region, previousEntry)
  self:BroadcastServerList()
end

function s_Login_SystemV1:ConnectToSelectedServer(bWithConnect)
  self.LastDirProbePing = nil
  if not _SP.GEnv.AuthRequired then
    if nil ~= self.Selection.failure then
      self:AbortSelectFailure(self.Selection.failure)
      return false
    end
    local index = self:FindServerIndexByWorldId(self.SelectedWorldId)
    local serverInfo = self:GetServerInfo(index)
    if not IsConnectable(serverInfo) then
      self:AbortNoConnectableServer()
      return false
    end
    self:ConnectFromLogin(index, bWithConnect, serverInfo)
    return self.connecting == true
  end
  local configuredName = GetConfiguredServerName()
  if self:ClearSelectionIfAccountChanged() then
    self:ApplyDefaultSelection()
  end
  if nil == configuredName and nil ~= self.Selection.failure then
    self:AbortSelectFailure(self.Selection.failure)
    return false
  end
  local scheduler = self.DirScheduler
  if not scheduler:IsLoginPending() and self:IsConnectionActive() then
    _SP.Logger.LogWarn("[LoginProcedure] s_Login_SystemV1:ConnectToSelectedServer connection active, skip Dir")
    self:ConnectFromLogin(self:FindServerIndexByWorldId(self.ConnectWorldId), bWithConnect, self.ConnectionServerInfo)
    return true
  end
  local manager = _SP.VersionUpdateManager
  local data = manager:GetServerSelectionData()
  local entry = self:GetSelectedEntry()
  local region = nil ~= configuredName and manager.RegionUtil:GetUserRegion() or entry and entry.region or nil
  if nil == region or not data:HasRegion(region) then
    region = manager.RegionUtil:GetUserRegion()
  end
  if not scheduler:IsLoginPending() and not data:HasRegion(region) then
    self:OnServerListEmpty()
    return false
  end
  _SP.Logger.Log("[LoginProcedure] s_Login_SystemV1:ConnectToSelectedServer region=" .. tostring(region) .. ", worldId=" .. tostring(self.SelectedWorldId))
  scheduler:BeginLogin(region, bWithConnect, {configuredName = configuredName})
  return true
end

function s_Login_SystemV1:OnLoginDirReceived(region, records, request, rawRecords, errorCode)
  ApplyDirRegion(self, region, records)
  if nil == request then
    self:BroadcastServerList()
    return
  end
  if nil == records then
    self:OnServerListEmpty(errorCode)
    return
  end
  self:BroadcastServerList()
  local configuredName = GetConfiguredServerName()
  if configuredName ~= request.configuredName then
    self:AbortSelectFailure(SelectFailure.TargetLookupFailed)
    return
  end
  if nil ~= configuredName then
    local info = FindConfiguredServer(rawRecords, configuredName, region)
    if nil == info then
      self:AbortSelectFailure(SelectFailure.TargetLookupFailed)
    else
      self:ConnectFromLogin(self:FindServerIndexByWorldId(info.world_id), request.bWithConnect, info)
    end
    return
  end
  if not self:IsServerSelectable() then
    local info = rawRecords and rawRecords[1]
    local index = info and self:FindServerIndexByWorldId(NormalizeId(info.world_id))
    self:ConnectFromLogin(index, request.bWithConnect, info)
    return
  end
  local entry = self:GetSelectedEntry()
  if nil ~= entry and entry.region == region and nil ~= entry.dir then
    self:ConnectFromLogin(self:FindServerIndexByWorldId(self.SelectedWorldId), request.bWithConnect)
    return
  end
  if nil ~= self.Selection.targetId then
    self.Selection:SetFailure(SelectFailure.TargetMissingAfterRefresh)
    self:AbortSelectFailure(SelectFailure.TargetMissingAfterRefresh)
    return
  end
  if nil ~= self.Selection.playerChoiceId and self.Selection.playerChoiceId == self.SelectedWorldId then
    self:DropPlayerChoice()
    self:AbortSelectFailure(SelectFailure.PlayerChoiceUnavailable)
    self:OpenServerSelectWidget()
    return
  end
  if self:ApplyDefaultSelection(region) then
    self:ConnectFromLogin(self.selectedIndex, request.bWithConnect)
    return
  end
  self:AbortNoConnectableServer()
end

function s_Login_SystemV1:UpdateUnauthUserInfo(uid, pwd)
  self:UpdateUnauthUserID(uid)
  if nil ~= pwd and "" ~= pwd then
    self.UnauthPwd = pwd
  end
end

function s_Login_SystemV1:UpdateUnauthUserID(uid)
  if nil ~= uid and "" ~= uid then
    if uid ~= self.UnauthUid then
      self.DirScheduler:ClearTrackCache()
    end
    self.UnauthUid = uid
  end
end

function s_Login_SystemV1:UpdateUnauthUserPwd(pwd)
  if nil ~= pwd and "" ~= pwd then
    self.UnauthPwd = pwd
  end
end

function s_Login_SystemV1:RegisterDelServerInfoReceived(luaobj, callback, ...)
  local cbType = type(callback)
  if nil == callback or "function" ~= cbType then
    _SP.Logger.LogError("[LoginProcedure] s_Login_SystemV1:RegisterDelServerInfoReceived param callback type invalid, type is " .. tostring(cbType))
    return
  end
  local serverInfo = self:GetServerInfoList()
  local bindId = self.DelServerInfoReceived:Register(luaobj, callback, ...)
  if nil ~= next(serverInfo) then
    self.DelServerInfoReceived:Broadcast(serverInfo, true, self:GetDirProgress())
  else
  end
  return bindId
end

function s_Login_SystemV1:UnregisterDelServerInfoReceived(bindId)
  if nil ~= bindId then
    self.DelServerInfoReceived:UnRegister(bindId)
  end
end

function s_Login_SystemV1:RegisterDelServerSelect(luaObj, callback, ...)
  return self.DelServerSelect:Register(luaObj, callback, ...)
end

function s_Login_SystemV1:UnregisterDelServerSelect(bindId)
  if nil ~= bindId then
    self.DelServerSelect:UnRegister(bindId)
  end
end

function s_Login_SystemV1:RegisterDelAbortLogin(luaObj, callback, ...)
  return self.DelAbortLogin:Register(luaObj, callback, ...)
end

function s_Login_SystemV1:UnregisterDelAbortLogin(bindId)
  if nil ~= bindId then
    self.DelAbortLogin:UnRegister(bindId)
  end
end

return s_Login_SystemV1
