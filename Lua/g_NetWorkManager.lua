local NetWorkManager = _SP.MakeClass("Global/GlobalSystem/NetWorkManager/Mgr/g_NetWorkBaseManager")
NetWorkManager.LoginType = {
  NotLogin = 5,
  AccLoginDone = 6,
  RoleLoginDone = 7,
  Login = 8
}

function NetWorkManager:OnConstruct()
  _SP.Logger.Log("[LoginProcedure] NetWorkManager:OnConstruct")
end

function NetWorkManager:OnInitialize()
  self.profileName = "g_NetWorkManager"
  _SP.MsgInfo = require("Global/GlobalSystem/NetWorkManager/ProtoMsgId")
  _SP.MsgEnum = require("Global/GlobalSystem/NetWorkManager/ProtoCommMacroEnum")
  local rawErrorCodeTable = _SP.DataManager:CreateReverseLookupTable(_SP.MsgEnum.EnmTextCode)
  self.ErrorCodeTable = setmetatable({}, {
    __index = function(_, key)
      local value = rawErrorCodeTable[key]
      if nil ~= value then
        return value
      else
        return string.format("UnknownErrorCode: %s", tostring(key))
      end
    end,
    __newindex = function(_, key, value)
    end,
    __metatable = false
  })
  self.ConConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/ConnectConfig")
  self:OnInitialize_Internal()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnSubCoreTick)
  self.SetDirCfgCallBack = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.StuckEscape = false
  self.CreateRoleRetID = self:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_CREATE_ROLE.cmd, self, self.CreateRoleRet)
  self.RoleLoginRetID = self:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_ROLE_LOGIN.cmd, self, self.RoleLoginRet)
  self.RoleLoginOutReID = self:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ROLE_LOGOUT.cmd, self, self.RoleLoginOutRet)
  self.LoginBanID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BAN_USER_NTF.cmd, self, self.UserBan)
  self.ForbiddenCmdID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_FORBIDDEN_CMD_RESPONSE.cmd, self, self.OnCmdForbidden)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Connected, self, self.onConnected)
  self.NetOnEstablish = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.onEstablished_Override)
  self.NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.onDisConnected)
  self.roleLoginCallBack = _SP.DeclarationUtil.LuaDelegate()
  self.loginState = self.LoginType.NotLogin
  self:PlayerAttr_OnInitialize()
end

function NetWorkManager:OnUnInitialize()
  self:UnRegisterNetHandler(self.CreateRoleRetID)
  self.CreateRoleRetID = nil
  self:UnRegisterNetHandler(self.RoleLoginRetID)
  self.RoleLoginRetID = nil
  self:UnRegisterNetHandler(self.RoleLoginOutReID)
  self.RoleLoginOutReID = nil
  self:UnRegisterNetHandler(self.LoginBanID)
  self.LoginBanID = nil
  _SP.NetWork:UnRegisterNetHandler(self.ForbiddenCmdID)
  self.ForbiddenCmdID = nil
  _SP.NetWork:UnRegisterNetHandler(self.NetConnected)
  self.NetConnected = nil
  _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablish)
  self.NetOnEstablish = nil
  _SP.NetWork:UnRegisterNetHandler(self.NetDisConnected)
  self.NetDisConnected = nil
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
  self:PlayerAttr_OnUnInitialize()
end

function NetWorkManager:OnSubCoreTick(delta)
  self:OnCoreTick(delta)
end

function NetWorkManager:GetErrorMessage(errorCode)
  if type(errorCode) ~= "number" then
    return "InvalidErrorCode"
  end
  if nil == errorCode then
    return "InvalidErrorCode"
  end
  if not self.ErrorCodeTable[errorCode] then
    return "UnknownErrorCode"
  end
  return self.ErrorCodeTable[errorCode]
end

function NetWorkManager:ConnectServer(serverInfo)
  _SP.Logger.Log("[LoginProcedure] NetWorkManager:ConnectServer server: " .. serverInfo.addr.ip .. ":" .. serverInfo.addr.port)
  self:Connect(1, "test", serverInfo.addr.ip, serverInfo.addr.port)
  self.StartConnectTime = math.floor(_SP.socket.gettime() * 1000)
  return true
end

function NetWorkManager:LogOutRole(bLockSend)
  if self.PlayerInfo == nil or nil == self.PlayerInfo.role_id then
    _SP.Logger.LogWarn("[LoginProcedure] LogOutRole skipped: PlayerInfo or role_id is nil")
    return
  end
  local body = {
    role_id = self.PlayerInfo.role_id
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_ROLE_LOGOUT, body, bLockSend)
end

function NetWorkManager:onRoleLoginAndUDPConnect()
  if _SP.VersionUpdateManager:IsWorldPakMountBlocked() then
    _SP.Logger.LogError("[LoginProcedure] NetWorkManager:onRoleLoginAndUDPConnect blocked by world pak mount")
    self.roleLoginDoneMsg = nil
    self.loginState = self.LoginType.NotLogin
    return
  end
  self:BroadCastNetMsg(self.LoginType.RoleLoginDone, self.roleLoginDoneMsg)
  _SP.GameTimeClockSystem:SetTimeZoneOffset(self.roleLoginDoneMsg.time_zone_offset_seconds)
end

function NetWorkManager:onEstablished_Override(info)
  if nil == info then
    return
  end
  self:onEstablished(info)
  if self.loginState == self.LoginType.RoleLoginDone and info.ConnectType ~= "ECONNECT_TYPE_TCP" then
    self:onRoleLoginAndUDPConnect()
  end
  if nil ~= self.StartConnectTime then
    _SP.TrackSystem:ActiveAppLifecycleTrack({result = 0, message = ""}, 172)
    self.StartConnectTime = nil
  end
end

function NetWorkManager:CompleteEstablishPending()
  if self.ConnectObj == nil then
    _SP.Logger.LogWarn("[LoginProcedure] NetWorkManager:CompleteEstablishPending ConnectObj is nil")
    return false
  end
  return self.ConnectObj:CompleteEstablishPending()
end

function NetWorkManager:CreateRole()
  local user_id = _SP.VersionUpdateManager:GetUserId()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_CREATE_ROLE, {role_name = user_id, second_role_name = user_id})
  self.CreateRoleMilliSecond = _SP.TrackSystem.GetMilliSecond()
end

function NetWorkManager:GetMainRoleName()
  if self.PlayerInfo ~= nil then
    return self.PlayerInfo.role_name
  end
end

function NetWorkManager:GetFamilyRoleName()
  if self.PlayerInfo ~= nil and nil ~= self.PlayerInfo.second_role_name then
    return self.PlayerInfo.second_role_name
  end
  return self.roleBaseInfo and self.roleBaseInfo.second_role_name or ""
end

function NetWorkManager:LoginRole(RoleId)
  local body = {role_id = RoleId}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_ROLE_LOGIN, body)
  self.RoleLoginMilliSecond = _SP.TrackSystem.GetMilliSecond()
  UE.USPForensicWatermarkSubsystem.ApplyRoleWatermarkInfo(tostring(RoleId))
end

function NetWorkManager:CreateRoleRet(msgInfo)
  if 0 ~= msgInfo.result then
    _SP.Logger.LogWarn("[LoginProcedure] \229\136\155\229\187\186\232\167\146\232\137\178\229\164\177\232\180\165,\233\148\153\232\175\175\230\158\154\228\184\190: " .. tostring(msgInfo.result))
  else
    self.PlayerInfo = msgInfo.brief_role
    _SP.TrackSystem:UpdateUserInfo(UE.ESubmitType.createRole, tostring(_SP.GameTimeClockSystem:GetGameServerTimeInSeconds()))
  end
  self.CreateRoleDoneCallBack:ExecuteIfBind(msgInfo.result, self.PlayerInfo)
  if self.CreateRoleMilliSecond ~= nil then
    _SP.TrackSystem:ActiveAppLifecycleTrack({
      result = 0 == msgInfo.result and 0 or 1,
      message = 0 == msgInfo.result and "" or "\229\136\155\229\187\186\232\167\146\232\137\178\229\164\177\232\180\165,\233\148\153\232\175\175\230\158\154\228\184\190: " .. tostring(msgInfo.result)
    }, 177)
    _SP.TrackSystem:ActiveAppLifecycleTrack({}, 179)
    self.CreateRoleMilliSecond = nil
  end
end

function NetWorkManager:RoleLoginOutRet(msgInfo)
  if 0 == msgInfo.result then
    return
  end
  _SP.Logger.LogWarn("[LoginProcedure] NetWorkManager:RoleLoginOutRet: " .. tostring(msgInfo.result))
  if 117 == msgInfo.result then
    _SP.TrackSystem:ActiveAppLifecycleTrack({logout_type = 6}, 300)
  end
  _SP.TrackSystem:UpdateUserInfo(UE.ESubmitType.exitServer)
  local errorCode = msgInfo.result
  self:ForceLogOutUIByID(1010000083, errorCode, msgInfo.internal_error_code or 0)
end

function NetWorkManager:UserBan(msgInfo)
  _SP.VersionUpdateManager.Authentic:HeLogout(false)
  if msgInfo then
    _SP.Logger.LogWarn("[LoginProcedure] user ban: " .. tostring(msgInfo.reason_id))
    self:AccountBanReminder(msgInfo.reason_id, msgInfo.end_time)
  else
    _SP.Logger.LogError("[LoginProcedure] NetWorkManager:UserBan: msgInfo is nil")
  end
end

function NetWorkManager:OnCmdForbidden(msgInfo)
  local cmdName = "Unknown"
  for k, v in pairs(_SP.MsgInfo.MsgType) do
    if v.cmd == msgInfo.cmd_id then
      cmdName = k
      break
    end
  end
  _SP.Logger.Log(string.format("[LoginProcedure] NetWorkManager.OnCmdForbidden: function is forbidden by server, cmd_id: %d (%s), result: %d", msgInfo.cmd_id, cmdName, msgInfo.result))
  local toastMessage = _SP.MultiLanguageManager:GetLanguageTransData(_SP.MsgInfo.MsgType.SC_FORBIDDEN_CMD_RESPONSE.cmd)
  _SP.UIManager:ShowToastWidget(toastMessage)
  if self.ConnectObj and self.ConnectObj.LockSend and self.ConnectObj.lockCmdID == msgInfo.cmd_id then
    _SP.Logger.Log("[LoginProcedure] NetWorkManager.OnCmdForbidden: free lock")
    self.ConnectObj:SetLockSend(false, msgInfo.cmd_id + 1)
  end
end

function NetWorkManager:ForceLogOutUIByID(title, tip, ...)
  title = _SP.MultiLanguageManager:GetLanguageTransData(title)
  tip = _SP.MultiLanguageManager:GetLanguageTransData(tip)
  tip = _SP.LocalizeUtil.FormatText(tip, ...)
  local args = {}
  args.title = title
  args.content = tip
  args.luaObject = self
  if self.loginState == self.LoginType.RoleLoginDone then
    self:PauseGameAndDisableAllInput()
  end
  args.confirmCallBack = self.OnForceLogOut
  args.isNotShowClose = true
  _SP.UIManager:ShowCommonDialogWidget_Hover(args)
end

function NetWorkManager:AccountBanReminder(BanTextID, EndTime)
  local Time = 315360000
  if -1 ~= EndTime then
    Time = EndTime / 1000 - (_SP.GameTimeClockSystem:GetGameServerTimeInSeconds() or os.time())
  end
  local args = {}
  args.title = self.GetTextUseID(1010310014)
  args.content = self.GetTextUseID(1010310013, self:MinutesToTime(Time), self.GetTextUseID(BanTextID))
  args.ConfirmDescId = 1010310015
  args.luaObject = self
  args.confirmCallBack = self.OnForceLogOut
  args.isNotShowClose = true
  _SP.UIManager:ShowCommonDialogWidget_Hover(args)
end

function NetWorkManager:OnForceLogOut()
  _SP.Logger.Log("[LoginProcedure] NetWorkManager:OnForceLogOut")
  _SP.UIManager:HideCommonDialogWidget_Hover()
  _SP.SceneManager:BackToStartUp()
end

function NetWorkManager:RoleLoginRet(msgInfo)
  _SP.Logger.Log("[LoginProcedure] NetWorkManager:RoleLoginRet")
  if self.RoleLoginMilliSecond ~= nil then
    _SP.TrackSystem:ActiveAppLifecycleTrack({
      result = 0 == msgInfo.result and 0 or 1,
      character_id = 0 == msgInfo.result and self.PlayerInfo.role_id or -1,
      message = 0 == msgInfo.result and "" or "\232\167\146\232\137\178\231\153\187\229\189\149\229\164\177\232\180\165,\233\148\153\232\175\175\230\158\154\228\184\190: " .. tostring(msgInfo.result)
    }, 180, _SP.TrackSystem.GetMilliSecond() - self.RoleLoginMilliSecond)
    self.RoleLoginMilliSecond = nil
  end
  if 0 ~= msgInfo.result then
    _SP.Logger.LogWarn("[LoginProcedure] \232\167\146\232\137\178\231\153\187\229\189\149\229\164\177\232\180\165,\233\148\153\232\175\175\230\158\154\228\184\190: " .. tostring(msgInfo.result))
    return
  end
  if _SP.VersionUpdateManager:IsWorldPakMountBlocked() then
    _SP.Logger.LogError("[LoginProcedure] NetWorkManager:RoleLoginRet ignored because world pak mount is blocked")
    self.roleLoginDoneMsg = nil
    self.loginState = self.LoginType.NotLogin
    return
  end
  _SP.TrackSystem.LoginID = tostring(msgInfo.login_id)
  self.roleLoginDoneMsg = msgInfo
  self.loginState = self.LoginType.RoleLoginDone
  _SP.TrackSystem:UpdateUserInfo(UE.ESubmitType.enterServer)
  self:onRoleLoginAndUDPConnect()
end

function NetWorkManager:NeedInitRoleGenderAndName()
  return self:IsNetMode() and self.roleBaseInfo ~= nil and not self.roleBaseInfo.role_name_inited
end

function NetWorkManager:UpdateRoleGenderAndName(gender, role_name, second_role_name, name_code, next_rename_time)
  if self.PlayerInfo ~= nil then
    self.PlayerInfo.gender = gender
    self.PlayerInfo.second_role_name = second_role_name
  end
  if nil ~= self.roleBaseInfo then
    self.roleBaseInfo.gender = gender
    self.roleBaseInfo.second_role_name = second_role_name
  end
  self:UpdateRoleNameInfo(role_name, name_code, next_rename_time)
  _SP.AudioSystem:SetPlayerGender(gender)
end

function NetWorkManager:UpdateRoleNameInfo(role_name, name_code, next_rename_time)
  if type(role_name) ~= "string" then
    _SP.Logger.LogError("NetWorkManager:UpdateRoleNameInfo: role_name must be string, got %s", type(role_name))
    role_name = ""
  end
  if math.type(name_code) ~= "integer" then
    _SP.Logger.LogError("NetWorkManager:UpdateRoleNameInfo: name_code must be integer, got %s", tostring(math.type(name_code) or type(name_code)))
    name_code = 0
  end
  if math.type(next_rename_time) ~= "integer" then
    _SP.Logger.LogError("NetWorkManager:UpdateRoleNameInfo: next_rename_time must be integer, got %s", tostring(math.type(next_rename_time) or type(next_rename_time)))
    next_rename_time = 0
  end
  if self.PlayerInfo ~= nil then
    self.PlayerInfo.role_name = role_name
    self.PlayerInfo.name_code = name_code
    self.PlayerInfo.next_rename_time = next_rename_time
  end
  if nil ~= self.roleBaseInfo then
    self.roleBaseInfo.role_name = role_name
    self.roleBaseInfo.name_code = name_code
    self.roleBaseInfo.next_rename_time = next_rename_time
  end
end

function NetWorkManager:UpdateFamilyRoleNameInfo(family_role_name, next_family_rename_time)
  if type(family_role_name) ~= "string" then
    _SP.Logger.LogError("NetWorkManager:UpdateFamilyRoleNameInfo: family_role_name must be string, got %s", type(family_role_name))
    family_role_name = ""
  end
  if math.type(next_family_rename_time) ~= "integer" then
    _SP.Logger.LogError("NetWorkManager:UpdateFamilyRoleNameInfo: next_family_rename_time must be integer, got %s", tostring(math.type(next_family_rename_time) or type(next_family_rename_time)))
    next_family_rename_time = 0
  end
  if self.PlayerInfo ~= nil then
    self.PlayerInfo.second_role_name = family_role_name
    self.PlayerInfo.next_second_rename_time = next_family_rename_time
  end
  if nil ~= self.roleBaseInfo then
    self.roleBaseInfo.second_role_name = family_role_name
    self.roleBaseInfo.next_second_rename_time = next_family_rename_time
  end
end

function NetWorkManager:GetPlayerNameCode()
  if self.PlayerInfo ~= nil and nil ~= self.PlayerInfo.name_code then
    return self.PlayerInfo.name_code
  end
  return self.roleBaseInfo and self.roleBaseInfo.name_code or 0
end

function NetWorkManager:GetPlayerNextRenameTime()
  if self.PlayerInfo ~= nil and nil ~= self.PlayerInfo.next_rename_time then
    return self.PlayerInfo.next_rename_time
  end
  return self.roleBaseInfo and self.roleBaseInfo.next_rename_time or 0
end

function NetWorkManager:GetPlayerNextFamilyRenameTime()
  if self.PlayerInfo ~= nil and nil ~= self.PlayerInfo.next_second_rename_time then
    return self.PlayerInfo.next_second_rename_time
  end
  return self.roleBaseInfo and self.roleBaseInfo.next_second_rename_time or 0
end

function NetWorkManager:RegisterLoginDoneDelegate(obj, func)
  if self.LoginDoneCallBack then
    return self.LoginDoneCallBack:Register(obj, func)
  end
end

function NetWorkManager:UnRegisterLoginDoneDelegate(bindId)
  if self.LoginDoneCallBack then
    return self.LoginDoneCallBack:UnRegister(bindId)
  end
end

function NetWorkManager:RegisterCreateRoleDoneDelegate(obj, func)
  if self.CreateRoleDoneCallBack then
    return self.CreateRoleDoneCallBack:Bind(obj, func)
  end
end

function NetWorkManager:UnegisterCreateRoleDoneDelegate()
  if self.CreateRoleDoneCallBack then
    return self.CreateRoleDoneCallBack:UnBind()
  end
end

NetWorkManager.PlayerAttrType = {
  ENM_PLAYER_ATTR_INVALID = 0,
  ENM_PLAYER_ATTR_COIN = 1,
  ENM_PLAYER_ATTR_SATIETY = 2,
  ENM_PLAYER_ATTR_STAMINA_CUR = 3,
  ENM_PLAYER_ATTR_STAMINA_FULLTIME = 4
}

function NetWorkManager:PlayerAttr_OnInitialize()
  self.enterMapRspEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_ENTER_MAP.cmd, self, self.OnEnterMapRsp)
  self.enterMapFinishEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_FINISH_ENTER_MAP.cmd, self, self.OnEnterMapFinishRsp)
  self.ServerGlobalConfig = {}
  self.PlayerATTRUpdateRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PLAYER_ATTR_UPDATE_NTF.cmd, self, self.OnPlayerATTRUpdateRsp)
  self.OnSatietyValueChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStaminaCurChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStaminaFullTimeChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTemporaryLiquidPoolChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWorldLevelCurChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWorldLevelMaxChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTeamLevelChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWorldAndTeamLevelChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWorldAndTeamLevelErrorCodeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PlayerLevelDataRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PLAYER_LEVEL_DATA_NTF.cmd, self, self.OnPlayerLevelDataRsp)
  self.ChangeWorldLevelRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHANGE_WORLD_LEVEL.cmd, self, self.OnChangeWorldLevelRsp)
  self.MoneyUpdateRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MONEY_UPDATE.cmd, self, self.OnMoneyUpdateRsp)
  self.AccountInfoQueryRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ACCOUNT_INFO_QUERY_RSP.cmd, self, self._OnAccountInfoQueryRsp)
  self.roleBaseInfo = {}
  self.playerAttrData = {}
  self.moneyData = {}
  self:InitMoneyData()
  self.TargetMapID = nil
end

function NetWorkManager:PlayerAttr_OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self.enterMapRspEventId)
  self.enterMapRspEventId = nil
  _SP.NetWork:UnRegisterNetHandler(self.enterMapFinishEventID)
  self.enterMapFinishEventID = nil
  _SP.NetWork:UnRegisterNetHandler(self.PlayerATTRUpdateRspEventID)
  self.PlayerATTRUpdateRspEventID = nil
  _SP.NetWork:UnRegisterNetHandler(self.PlayerLevelDataRspEventID)
  self.PlayerLevelDataRspEventID = nil
  _SP.NetWork:UnRegisterNetHandler(self.ChangeWorldLevelRspEventID)
  self.ChangeWorldLevelRspEventID = nil
  _SP.NetWork:UnRegisterNetHandler(self.MoneyUpdateRspEventID)
  self.MoneyUpdateRspEventID = nil
  _SP.NetWork:UnRegisterNetHandler(self.AccountInfoQueryRspEventID)
  self.AccountInfoQueryRspEventID = nil
end

function NetWorkManager:GetSatietyValue()
  if self.roleBaseInfo == nil then
    _SP.Logger.LogWarn("NetWorkManager:GetSatietyValue roleInfo is nil")
  end
  return self:GetPlayerAttrValue(self.PlayerAttrType.ENM_PLAYER_ATTR_SATIETY) or 0
end

function NetWorkManager:GetCoinNum()
  if self.roleBaseInfo == nil then
    _SP.Logger.LogWarn("NetWorkManager:GetCoinNum roleInfo is nil")
  end
  return self:GetPlayerAttrValue(self.PlayerAttrType.ENM_PLAYER_ATTR_COIN) or 0
end

function NetWorkManager:GetStaminaCur()
  if self.roleBaseInfo == nil then
    _SP.Logger.LogWarn("NetWorkManager:GetStaminaCur roleInfo is nil")
  end
  return self:GetPlayerAttrValue(self.PlayerAttrType.ENM_PLAYER_ATTR_STAMINA_CUR) or 0
end

function NetWorkManager:GetStaminaFullTime()
  if self.roleBaseInfo == nil then
    _SP.Logger.LogWarn("NetWorkManager:GetStaminaFullTime roleInfo is nil")
  end
  return self:GetPlayerAttrValue(self.PlayerAttrType.ENM_PLAYER_ATTR_STAMINA_FULLTIME) or 0
end

function NetWorkManager:GetTemporaryLiquidPool()
  if self.roleBaseInfo == nil then
    _SP.Logger.LogWarn("NetWorkManager:GetTemporaryLiquidPool roleInfo is nil")
  end
  return self.roleBaseInfo.temporary_liquid or {}
end

function NetWorkManager:BuildLeaveBattleTemporaryLiquid(Snapshots, BattleResult)
  local bVictory = BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS
  local ProtoList = {}
  local MaxIndex = 0
  local MaxValue = -1
  for index = 1, Snapshots:Num() do
    local Snapshot = Snapshots[index]
    local Value = Snapshot.TemporaryLiquid
    if bVictory and Snapshot.HP <= 0 and Value >= 0 then
      Value = 0
    end
    if Value >= 0 then
      ProtoList[#ProtoList + 1] = {
        chara_uid = Snapshot.InstID,
        value = math.floor(Value * 10000)
      }
      if MaxValue < Value then
        MaxValue = Value
        MaxIndex = #ProtoList
      end
    end
  end
  if MaxIndex > 1 then
    table.insert(ProtoList, 1, table.remove(ProtoList, MaxIndex))
  end
  return ProtoList
end

function NetWorkManager:GetWorldLevelCur()
  if not self:IsNetMode() then
    return 0
  end
  if self.roleBaseInfo and self.roleBaseInfo.level_data then
    return self.roleBaseInfo.level_data.world_level_cur or 0
  else
    _SP.Logger.LogWarn("NetWorkManager:GetWorldLevelCur level_data is nil")
    return 0
  end
end

function NetWorkManager:GetWorldLevelMax()
  if self.roleBaseInfo and self.roleBaseInfo.level_data then
    return self.roleBaseInfo.level_data.world_level_max or 0
  else
    _SP.Logger.LogWarn("NetWorkManager:GetWorldLevelMax level_data is nil")
    return 0
  end
end

function NetWorkManager:GetPlayerTeamLevel(ignore_warn)
  if self.roleBaseInfo and self.roleBaseInfo.level_data then
    return self.roleBaseInfo.level_data.team_level or 0, self.roleBaseInfo.level_data.team_exp or 0
  else
    if not ignore_warn then
      _SP.Logger.LogWarn("NetWorkManager:GetPlayerTeamLevel level_data is nil")
    end
    return 0, 0
  end
end

function NetWorkManager:RegisterWorldLevelCurChangeDelegate(luaObj, func, ...)
  return self.OnWorldLevelCurChangeDelegate:Register(luaObj, func, ...)
end

function NetWorkManager:UnRegisterWorldLevelCurChangeDelegate(bindID)
  self.OnWorldLevelCurChangeDelegate:UnRegister(bindID)
end

function NetWorkManager:RegisterWorldLevelMaxChangeDelegate(luaObj, func, ...)
  return self.OnWorldLevelMaxChangeDelegate:Register(luaObj, func, ...)
end

function NetWorkManager:UnRegisterWorldLevelMaxChangeDelegate(bindID)
  self.OnWorldLevelMaxChangeDelegate:UnRegister(bindID)
end

function NetWorkManager:RegisterTeamLevelChangeDelegate(luaObj, func, ...)
  return self.OnTeamLevelChangeDelegate:Register(luaObj, func, ...)
end

function NetWorkManager:UnRegisterTeamLevelChangeDelegate(bindID)
  self.OnTeamLevelChangeDelegate:UnRegister(bindID)
end

function NetWorkManager:RegisterWorldAndTeamLevelChangeDelegate(luaObj, func, ...)
  return self.OnWorldAndTeamLevelChangeDelegate:Register(luaObj, func, ...)
end

function NetWorkManager:UnRegisterWorldAndTeamLevelChangeDelegate(bindID)
  self.OnWorldAndTeamLevelChangeDelegate:UnRegister(bindID)
end

function NetWorkManager:RegisterWorldAndTeamLevelErrorCodeDelegate(luaObj, func, ...)
  return self.OnWorldAndTeamLevelErrorCodeDelegate:Register(luaObj, func, ...)
end

function NetWorkManager:UnRegisterWorldAndTeamLevelErrorCodeDelegate(bindID)
  self.OnWorldAndTeamLevelErrorCodeDelegate:UnRegister(bindID)
end

function NetWorkManager:RegisterSatietyValueChangeDelegate(luaObj, func, ...)
  return self.OnSatietyValueChangeDelegate:Register(luaObj, func, ...)
end

function NetWorkManager:RegisterStaminaCurChangeDelegate(luaObj, func, ...)
  return self.OnStaminaCurChangeDelegate:Register(luaObj, func, ...)
end

function NetWorkManager:RegisterStaminaFullTimeChangeDelegate(luaObj, func, ...)
  return self.OnStaminaFullTimeChangeDelegate:Register(luaObj, func, ...)
end

function NetWorkManager:RegisterTemporaryLiquidPoolChangeDelegate(luaObj, func, ...)
  return self.OnTemporaryLiquidPoolChangeDelegate:Register(luaObj, func, ...)
end

function NetWorkManager:UnRegisterSatietyValueChangeDelegate(bindID)
  self.OnSatietyValueChangeDelegate:UnRegister(bindID)
end

function NetWorkManager:UnRegisterStaminaCurChangeDelegate(bindID)
  self.OnStaminaCurChangeDelegate:UnRegister(bindID)
end

function NetWorkManager:UnRegisterStaminaFullTimeChangeDelegate(bindID)
  self.OnStaminaFullTimeChangeDelegate:UnRegister(bindID)
end

function NetWorkManager:UnRegisterTemporaryLiquidPoolChangeDelegate(bindID)
  self.OnTemporaryLiquidPoolChangeDelegate:UnRegister(bindID)
end

function NetWorkManager:ChangeWorldLevel(worldLevel)
  local body = {world_level = worldLevel}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHANGE_WORLD_LEVEL, body)
end

function NetWorkManager:OnEnterMapRsp(msgInfo)
  if msgInfo and 0 == msgInfo.result then
    _SP.Logger.Log(string.format("NetWorkManager:OnEnterMapRsp"))
    _SP.Logger.LogFormat("NetWorkManager:OnEnterMapRsp: role_id: %q, map_id: %q", msgInfo.role_id, msgInfo.map_id)
  else
    _SP.Logger.LogWarn("NetWorkManager:OnEnterMapRsp: result: %q", msgInfo.result)
  end
end

function NetWorkManager:_UpdateRoleBaseInfo(baseInfo)
  if nil == baseInfo then
    _SP.Logger.LogWarn("NetWorkManager:_UpdateRoleBaseInfo baseInfo is nil")
    return false
  end
  if nil == self.roleBaseInfo then
    self.roleBaseInfo = {}
  end
  _SP.CopyTable(baseInfo, self.roleBaseInfo)
  if nil == self.PlayerInfo then
    self.PlayerInfo = {}
  end
  self.PlayerInfo.role_id = baseInfo.role_id
  self.PlayerInfo.gender = baseInfo.gender
  self.PlayerInfo.role_name = baseInfo.role_name
  self.PlayerInfo.second_role_name = baseInfo.second_role_name
  self.PlayerInfo.name_code = baseInfo.name_code
  self.PlayerInfo.next_rename_time = baseInfo.next_rename_time
  self.PlayerInfo.next_second_rename_time = baseInfo.next_second_rename_time
  self:HandlePlayerAttrUpdate(baseInfo.player_attr)
  self:HandleMoneyDataUpdate(baseInfo.money)
  return true
end

function NetWorkManager:OnEnterMapFinishRsp(msgInfo)
  _SP.Logger.Log(string.format("NetWorkManager:OnEnterMapFinishRsp"))
  if msgInfo and msgInfo.role_info then
    if msgInfo.role_info.global_conf then
      local rawConfig = {}
      for k, v in pairs(msgInfo.role_info.global_conf) do
        rawConfig[k] = v
      end
      if rawConfig.max_silver_creature_cost == nil then
        rawConfig.max_silver_creature_cost = 15
      end
      if nil == rawConfig.max_silver_creature_num then
        rawConfig.max_silver_creature_num = 6
      end
      self.ServerGlobalConfig = setmetatable({}, {
        __index = rawConfig,
        __newindex = function(_, key, value)
          _SP.Logger.LogWarn("NetWorkManager.ServerGlobalConfig global_conf is read-only")
        end,
        __metatable = false
      })
    else
      _SP.Logger.LogWarn("NetWorkManager:OnEnterMapFinishRsp global_conf is nil")
    end
    if msgInfo.role_info.base_info then
      self:_UpdateRoleBaseInfo(msgInfo.role_info.base_info)
      if nil ~= self.roleBaseInfo.temporary_liquid then
        for k, v in pairs(self.roleBaseInfo.temporary_liquid) do
          self.roleBaseInfo.temporary_liquid[k] = v * 1.0E-4
        end
        self.OnTemporaryLiquidPoolChangeDelegate:Broadcast(self.roleBaseInfo.temporary_liquid)
      else
        _SP.Logger.Log("NetWorkManager:OnEnterMapFinishRsp temporary_liquid is nil, does the server have the latest version?")
      end
      if self.roleBaseInfo.role_name_inited then
        _SP.AudioSystem:SetPlayerGender(self.roleBaseInfo.gender)
      end
      _SP.TrackSystem:UpdateUserInfo(UE.ESubmitType.levelUp)
    else
      _SP.Logger.LogWarn("NetWorkManager:OnEnterMapFinishRsp msgInfo.role_info.base_info is nil")
    end
  else
    _SP.Logger.LogFormat("NetWorkManager:OnEnterMapFinishRsp msgInfo or msgInfo.role_info is nil")
  end
end

function NetWorkManager:OnPlayerATTRUpdateRsp(msg)
  if msg and msg.update_attrs then
    self:HandlePlayerAttrUpdate(msg.update_attrs)
  else
    _SP.Logger.LogWarn("NetWorkManager:OnPlayerATTRUpdateRsp received nil or invalid msg")
  end
end

function NetWorkManager:GetPlayerAttrValue(inPlayerAttrType)
  if inPlayerAttrType == self.PlayerAttrType.ENM_PLAYER_ATTR_INVALID then
    _SP.Logger.LogWarn("NetWorkManager:GetPlayerAttrValue received invalid attr_type")
    return nil
  elseif inPlayerAttrType == self.PlayerAttrType.ENM_PLAYER_ATTR_COIN then
    if self.playerAttrData[inPlayerAttrType] ~= nil then
      return self.playerAttrData[inPlayerAttrType].value
    end
  elseif inPlayerAttrType == self.PlayerAttrType.ENM_PLAYER_ATTR_SATIETY then
    if self.playerAttrData[inPlayerAttrType] ~= nil then
      return self.playerAttrData[inPlayerAttrType].value
    end
  elseif inPlayerAttrType == self.PlayerAttrType.ENM_PLAYER_ATTR_STAMINA_CUR then
    if self.playerAttrData[inPlayerAttrType] ~= nil then
      return self.playerAttrData[inPlayerAttrType].value
    end
  elseif inPlayerAttrType == self.PlayerAttrType.ENM_PLAYER_ATTR_STAMINA_FULLTIME then
    if self.playerAttrData[inPlayerAttrType] ~= nil then
      return self.playerAttrData[inPlayerAttrType].value
    end
  else
    _SP.Logger.LogWarn("NetWorkManager:GetPlayerAttrValue received invalid attr_type")
    return nil
  end
  return nil
end

function NetWorkManager:HandlePlayerAttrUpdate(playerAttr)
  if playerAttr then
    if _SP.GameTimeClockSystem:IsServerTimeValid() then
      local formattedDate = _SP.GameTimeClockSystem:FormatDate("%Y-%m-%d %H:%M:%S")
      _SP.Logger.LogFormat("NetWorkManager:HandlePlayerAttrUpdate CurrentServerTime: %q", formattedDate)
    end
    for k, v in pairs(playerAttr) do
      if v.attr_type ~= self.PlayerAttrType.ENM_PLAYER_ATTR_INVALID then
        local old_value = 0
        local attr_data = self.playerAttrData[v.attr_type]
        if nil ~= attr_data then
          old_value = attr_data.value or 0
          _SP.SPUtil.ResetTable(attr_data)
        else
          attr_data = {}
          self.playerAttrData[v.attr_type] = attr_data
        end
        _SP.CopyTable(v, attr_data)
        local value = type(v.value) ~= "number" and v[v.value] or v.value
        attr_data.value = value
        if v.attr_type == self.PlayerAttrType.ENM_PLAYER_ATTR_COIN then
          _SP.Logger.LogFormat("NetWorkManager:HandlePlayerAttrUpdate: coin value change to: %q", value)
        elseif v.attr_type == self.PlayerAttrType.ENM_PLAYER_ATTR_SATIETY then
          self.OnSatietyValueChangeDelegate:Broadcast(value)
          _SP.Logger.LogFormat("NetWorkManager:HandlePlayerAttrUpdate: satiety value change to: %q", value)
        elseif v.attr_type == self.PlayerAttrType.ENM_PLAYER_ATTR_STAMINA_CUR then
          self.OnStaminaCurChangeDelegate:Broadcast(value, old_value)
          _SP.Logger.LogFormat("NetWorkManager:HandlePlayerAttrUpdate: stamina cur value change to: %q", value)
        elseif v.attr_type == self.PlayerAttrType.ENM_PLAYER_ATTR_STAMINA_FULLTIME then
          if _SP.GameTimeClockSystem:IsServerTimeValid() then
            local formattedDate = _SP.GameTimeClockSystem:FormatDate("%Y-%m-%d %H:%M:%S", math.floor(value / 1000))
            _SP.Logger.LogFormat("NetWorkManager:HandlePlayerAttrUpdate stamina full time change to: %q(%q)", value, formattedDate)
          else
            _SP.Logger.LogFormat("NetWorkManager:HandlePlayerAttrUpdate: stamina full time change to: %q", value)
          end
          self.OnStaminaFullTimeChangeDelegate:Broadcast(value)
        end
      else
        _SP.Logger.LogWarn("NetWorkManager:OnPlayerATTRUpdateRsp received invalid attr_type")
      end
    end
  else
    _SP.Logger.LogWarn("NetWorkManager:OnPlayerATTRUpdateRsp received nil or invalid msg")
  end
end

function NetWorkManager:InitMoneyData()
  for _, moneyType in pairs(_SP.DataManager.DataEnumTypeConfig.MoneyType) do
    self.moneyData[moneyType] = {
      type = moneyType,
      amount = 0,
      delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
    }
  end
end

function NetWorkManager:HandleMoneyDataUpdate(moneyDataList)
  if not moneyDataList then
    return
  end
  local UpdateMoneyList = {}
  for _, playerMoneyData in pairs(moneyDataList) do
    local moneyType = playerMoneyData.type
    local typeData = self.moneyData[moneyType]
    if not typeData then
      _SP.Logger.LogWarn("NetWorkManager:HandleMoneyDataUpdate: money type: %q not found", moneyType)
    else
      local oldValue = typeData.amount
      local newValue = playerMoneyData.amount
      typeData.amount = newValue
      _SP.Logger.LogFormat("NetWorkManager:HandleMoneyDataUpdate: money type: %q, amount: %q, oldValue: %q", moneyType, newValue, oldValue)
      UpdateMoneyList[#UpdateMoneyList + 1] = {
        type = moneyType,
        amount = newValue,
        oldValue = oldValue
      }
    end
  end
  for _, updateData in pairs(UpdateMoneyList) do
    self.moneyData[updateData.type].delegate:Broadcast(updateData.amount, updateData.oldValue, updateData.type)
  end
end

function NetWorkManager:GetMoneyDelegate(moneyType)
  if not self.moneyData[moneyType] then
    return nil
  end
  return self.moneyData[moneyType].delegate
end

function NetWorkManager:GetMoneyAmount(moneyType)
  if not self.moneyData[moneyType] then
    return 0
  end
  return self.moneyData[moneyType].amount
end

function NetWorkManager:OnTemporaryLiquidPoolChangeRsp(msg)
  if msg then
    self.roleBaseInfo.temporary_liquid = self.roleBaseInfo.temporary_liquid or {}
    _SP.CopyTable(msg.temporary_liquid, self.roleBaseInfo.temporary_liquid)
    for k, v in pairs(self.roleBaseInfo.temporary_liquid) do
      self.roleBaseInfo.temporary_liquid[k] = v * 1.0E-4
    end
    self.OnTemporaryLiquidPoolChangeDelegate:Broadcast(self.roleBaseInfo.temporary_liquid)
  end
end

function NetWorkManager:OnPlayerLevelDataRsp(msgInfo)
  if nil == msgInfo then
    _SP.Logger.LogWarn("NetWorkManager:OnPlayerLevelDataRsp received nil msgInfo")
    return
  end
  if 0 == msgInfo.result and nil == msgInfo.update_list then
    _SP.Logger.LogWarn("NetWorkManager:OnPlayerLevelDataRsp received nil update_list")
    return
  end
  if 0 == msgInfo.result and msgInfo.update_list then
    self.roleBaseInfo.level_data = self.roleBaseInfo.level_data or {}
    local previousLevelCur = msgInfo.before_list.world_level_cur
    local previousLevelMax = msgInfo.before_list.world_level_max
    local previousTeamLevel = msgInfo.before_list.team_level
    local previousTeamExp = msgInfo.before_list.team_exp
    _SP.CopyTable(msgInfo.update_list, self.roleBaseInfo.level_data)
    if previousLevelCur ~= self.roleBaseInfo.level_data.world_level_cur then
      self.OnWorldLevelCurChangeDelegate:Broadcast(previousLevelCur, self.roleBaseInfo.level_data.world_level_cur)
    end
    if previousLevelMax ~= self.roleBaseInfo.level_data.world_level_max then
      self.OnWorldLevelMaxChangeDelegate:Broadcast(previousLevelMax, self.roleBaseInfo.level_data.world_level_max)
    end
    if previousTeamLevel ~= self.roleBaseInfo.level_data.team_level or previousTeamExp ~= self.roleBaseInfo.level_data.team_exp then
      self.OnTeamLevelChangeDelegate:Broadcast(previousTeamLevel, self.roleBaseInfo.level_data.team_level, previousTeamExp, self.roleBaseInfo.level_data.team_exp)
    end
    local hasChange = previousLevelCur ~= self.roleBaseInfo.level_data.world_level_cur or previousLevelMax ~= self.roleBaseInfo.level_data.world_level_max or previousTeamLevel ~= self.roleBaseInfo.level_data.team_level or previousTeamExp ~= self.roleBaseInfo.level_data.team_exp
    if hasChange then
      self.OnWorldAndTeamLevelChangeDelegate:Broadcast(previousLevelCur, self.roleBaseInfo.level_data.world_level_cur, previousLevelMax, self.roleBaseInfo.level_data.world_level_max, previousTeamLevel, self.roleBaseInfo.level_data.team_level, previousTeamExp, self.roleBaseInfo.level_data.team_exp)
    end
    _SP.Logger.LogWithGFrameNumber("NetWorkManager:OnPlayerLevelDataRsp: world_level_cur: %q -> %q, world_level_max: %q -> %q, team_level: %q -> %q, team_exp: %q -> %q", previousLevelCur, self.roleBaseInfo.level_data.world_level_cur, previousLevelMax, self.roleBaseInfo.level_data.world_level_max, previousTeamLevel, self.roleBaseInfo.level_data.team_level, previousTeamExp, self.roleBaseInfo.level_data.team_exp)
  else
    local bCurrentMaxTeamLevel = false
    if self.roleBaseInfo and self.roleBaseInfo.level_data and self.roleBaseInfo.level_data.team_level then
      local NextTeamLevel = self.roleBaseInfo.level_data.team_level + 1
      local NextTeamLevelInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TeamLevelTable, NextTeamLevel)
      bCurrentMaxTeamLevel = nil == NextTeamLevelInfo
    end
    _SP.Logger.LogWithGFrameNumber("NetWorkManager:OnPlayerLevelDataRsp: %s bCurrentMaxTeamLevel:%s", _SP.NetWork.GetErrorMessage(msgInfo.result), tostring(bCurrentMaxTeamLevel))
    self.OnWorldAndTeamLevelErrorCodeDelegate:Broadcast(msgInfo.result, bCurrentMaxTeamLevel)
  end
end

function NetWorkManager:OnChangeWorldLevelRsp(msgInfo)
  if msgInfo then
    local previousLevelCur = self.roleBaseInfo.level_data.world_level_cur
    _SP.Logger.LogFormat("NetWorkManager:OnChangeWorldLevelRsp: result: %q, world_level: %q -> %q", msgInfo.result, previousLevelCur, msgInfo.world_level)
    if 0 == msgInfo.result then
      self.roleBaseInfo.level_data.world_level_cur = msgInfo.world_level
      if previousLevelCur ~= self.roleBaseInfo.level_data.world_level_cur then
        self.OnWorldLevelCurChangeDelegate:Broadcast(previousLevelCur, self.roleBaseInfo.level_data.world_level_cur)
      end
    else
      local errMsg = string.format("NetWorkManager:OnChangeWorldLevelRsp: %s", _SP.NetWork.GetErrorMessage(msgInfo.result))
      _SP.Logger.Log(errMsg)
      self.OnWorldAndTeamLevelErrorCodeDelegate:Broadcast(msgInfo.result)
    end
  end
end

function NetWorkManager:OnMoneyUpdateRsp(msgInfo)
  if not msgInfo then
    return
  end
  if 0 ~= msgInfo.result then
    _SP.Logger.LogError("NetWorkManager:OnMoneyUpdateRsp: result: %s", _SP.NetWork.GetErrorMessage(msgInfo.result))
    return
  end
  self:HandleMoneyDataUpdate({
    {
      type = msgInfo.type,
      amount = msgInfo.amount
    }
  })
end

function NetWorkManager:_OnAccountInfoQueryRsp(msgInfo)
  if not msgInfo then
    _SP.Logger.LogError("NetWorkManager:_OnAccountInfoQueryRsp: msgInfo is nil !")
    return
  end
  if 0 ~= msgInfo.result then
    _SP.Logger.LogError("NetWorkManager:_OnAccountInfoQueryRsp: result: %s", _SP.NetWork.GetErrorMessage(msgInfo.result))
    return
  end
  if msgInfo.base_info == nil then
    _SP.Logger.LogWarn("NetWorkManager:_OnAccountInfoQueryRsp: base_info is nil")
    return
  end
  self:_UpdateRoleBaseInfo(msgInfo.base_info)
end

function NetWorkManager:GetPlayerInfo()
  return self.PlayerInfo
end

function NetWorkManager:GetPlayerUID()
  return self.PlayerInfo and self.PlayerInfo.role_id or nil
end

function NetWorkManager:SetTargetMapID(targetMapID)
  self.TargetMapID = targetMapID
end

function NetWorkManager:RegisterSetDirCfgCallBackDelegate(obj, func, ...)
  if self.SetDirCfgCallBack then
    return self.SetDirCfgCallBack:Register(obj, func, ...)
  end
end

function NetWorkManager:UnRegisterSetDirCfgCallBackDelegate(bindID)
  self.SetDirCfgCallBack:UnRegister(bindID)
end

function NetWorkManager:BeginStuckEscape()
  self.StuckEscape = true
end

function NetWorkManager:EndStuckEscape()
  self.StuckEscape = false
end

function NetWorkManager:IsStuckEscape()
  return self.StuckEscape
end

function NetWorkManager:PauseGameAndDisableAllInput()
  local TimeDilation = _SP.ModuleManager.CurrentModule:GetSubModule("TimeDilation")
  if TimeDilation then
    TimeDilation:RequestGamePause(_SP.CommonDefine.PauseGameReason.Reconnecting)
  end
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if RoleManager then
    RoleManager:DisableAllInputAction(true)
  end
end

function NetWorkManager:MinutesToTime(InSeconds)
  InSeconds = math.max(0, math.floor(InSeconds or 0))
  local Days = math.floor(InSeconds / 86400)
  local Hours = math.floor(InSeconds % 86400 / 3600)
  local Minutes = math.floor(InSeconds % 3600 / 60)
  if 0 == Days and 0 == Hours and 0 == Minutes then
    Minutes = 1
  end
  local TimeStr = ""
  if Days > 0 then
    TimeStr = TimeStr .. self.GetTextUseID(1010310016, Days)
  end
  if Hours > 0 then
    TimeStr = TimeStr .. self.GetTextUseID(1010310017, Hours)
  end
  TimeStr = TimeStr .. self.GetTextUseID(1010310018, Minutes)
  return TimeStr
end

function NetWorkManager.GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index .. "}", tostring(value or ""))
  end
  return Text
end

return NetWorkManager
