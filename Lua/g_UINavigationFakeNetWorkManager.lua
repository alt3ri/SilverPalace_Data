local FakeNetWorkManager = _SP.MakeClass("Global/GlobalSystem/NetWorkManager/Mgr/g_NetWorkManager")

function FakeNetWorkManager:OnInitialize(oldNetWork)
  self.holdKeyMap = {}
  self.fakeNetHandler = {}
  self.runtimeCmdMap = {}
  self._NextEventID = 1
  self:IntHoldKeyMap(oldNetWork)
  self.waitingResponseList = {}
  self.waitingNotifyList = {}
  self.PingPongWaitList = {}
  self.roleBaseInfo = {}
  self.PlayerInfo = {}
  self.playerAttrData = {}
  self.ServerGlobalConfig = {}
  self.moneyData = {}
  self:PlayerAttr_OnInitialize()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.OnWorldLevelMaxChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSatietyValueChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStaminaCurChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStaminaFullTimeChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTemporaryLiquidPoolChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWorldLevelCurChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWorldAndTeamLevelChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWorldAndTeamLevelErrorCodeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.LockStateCallBack = _SP.DeclarationUtil.LuaDelegate()
  self.MoneyUpdateRspEventID = self:RegisterNetHandler("msg.SC_MONEY_UPDATE", self, self.SC_MONEY_UPDATE)
  self.GateInfo = ""
  self.ServerName = ""
  self.WorldId = ""
  self:InitFakeRoleBaseInfo()
  self:InitFakePlayerInfo()
  self:InitFakePlayerAttr()
  self:InitFakeServerGlobalConfig()
end

function FakeNetWorkManager:OnUnInitialize()
  self.holdKeyMap = nil
  self.fakeNetHandler = nil
  self.runtimeCmdMap = nil
  self._NextEventID = nil
  self.waitingResponseList = nil
  self.waitingNotifyList = nil
  self.PingPongWaitList = nil
  self.moneyData = nil
  self.CoreTickHandle = nil
  self.OnWorldAndTeamLevelChangeDelegate = nil
  self.OnWorldAndTeamLevelErrorCodeDelegate = nil
  self.LockStateCallBack = nil
  self.MoneyUpdateRspEventID = nil
end

function FakeNetWorkManager:IntHoldKeyMap(oldNetWork)
  if not oldNetWork or not oldNetWork.EventDispatcher then
    return
  end
  local EventListenerTable = oldNetWork.EventDispatcher.EventListenerTable
  if not EventListenerTable then
    return
  end
  for eventKey, listenerMap in pairs(EventListenerTable) do
    for _, callHandle in pairs(listenerMap) do
      self:RegisterNetHandler(eventKey, callHandle.luaobject, callHandle.callback)
    end
  end
end

function FakeNetWorkManager:IsNetMode()
  return false
end

function FakeNetWorkManager:RegisterNetHandler(eventkey, luaobject, callback)
  if not self.holdKeyMap then
    self.holdKeyMap = {}
  end
  if not self._NextEventID then
    self._NextEventID = 1
  end
  local newID = self._NextEventID
  self._NextEventID = newID + 1
  local entries = self.holdKeyMap[eventkey]
  if not entries then
    entries = {}
    self.holdKeyMap[eventkey] = entries
  end
  entries[#entries + 1] = {
    eventID = newID,
    luaobject = luaobject,
    callback = callback
  }
  return newID
end

function FakeNetWorkManager:UnRegisterNetHandler(eventID)
  if nil == eventID or not self.holdKeyMap then
    return
  end
  for eventkey, entries in pairs(self.holdKeyMap) do
    for i, entry in ipairs(entries) do
      if entry.eventID == eventID then
        table.remove(entries, i)
        if 0 == #entries then
          self.holdKeyMap[eventkey] = nil
        end
        return
      end
    end
  end
  _SP.Logger.LogWarn(string.format("FakeNetWorkManager:UnRegisterNetHandler eventID %s not found", tostring(eventID)))
end

function FakeNetWorkManager:RegisterFakeNetHandler(cmd, luaobject, callback)
  if not self.fakeNetHandler then
    self.fakeNetHandler = {}
  end
  self.fakeNetHandler[cmd] = {luaobject = luaobject, callback = callback}
end

function FakeNetWorkManager:UnRegisterFakeNetHandler(cmd)
  if not self.fakeNetHandler then
    self.fakeNetHandler = {}
  end
  self.fakeNetHandler[cmd] = nil
end

function FakeNetWorkManager:RegisterRuntimeCmdMapping(csCmd, scCmd)
  if not self.runtimeCmdMap then
    self.runtimeCmdMap = {}
  end
  self.runtimeCmdMap[csCmd] = scCmd
end

function FakeNetWorkManager:UnRegisterRuntimeCmdMapping(csCmd)
  if not self.runtimeCmdMap then
    return
  end
  self.runtimeCmdMap[csCmd] = nil
end

function FakeNetWorkManager:NotifyPak(MsgTypeInfo, body)
  self.waitingNotifyList[#self.waitingNotifyList + 1] = {
    responseCmd = MsgTypeInfo.cmd,
    body = body
  }
end

function FakeNetWorkManager:SendPak(MsgTypeInfo, body, lockSend, LocalMode, ResPonse)
  if not self.holdKeyMap then
    self.holdKeyMap = {}
  end
  if LocalMode then
    if nil ~= ResPonse then
      self.PingPongWaitList[#self.PingPongWaitList + 1] = ResPonse
      return
    else
      _SP.Logger.LogError("send pak for LocalMode , but ResPonse is nil")
    end
  end
  local requestCmd = MsgTypeInfo.cmd
  local responseCmd = nil ~= _SP.MsgInfo.MsgC2S and _SP.MsgInfo.MsgC2S[requestCmd] or nil
  if nil == responseCmd and nil ~= _SP.MsgInfo.MsgMap then
    for _, value in pairs(_SP.MsgInfo.MsgMap) do
      if value.cmd == requestCmd then
        responseCmd = value.res
        break
      end
    end
  end
  if nil == responseCmd and nil ~= self.runtimeCmdMap then
    responseCmd = self.runtimeCmdMap[requestCmd]
  end
  if nil == responseCmd then
    _SP.Logger.LogWarn("FakeNetWorkManager:SendPak response cmd not found by request cmd = %s", tostring(requestCmd))
    return
  end
  self.waitingResponseList[#self.waitingResponseList + 1] = {responseCmd = responseCmd, body = body}
end

function FakeNetWorkManager:OnCoreTick()
  if not self.holdKeyMap then
    return
  end
  for _, v in ipairs(self.waitingNotifyList) do
    self:NotifyCallback(v.responseCmd, v.body)
  end
  for _, v in ipairs(self.waitingResponseList) do
    self:CallFakeNetHandler(v.responseCmd, v.body)
  end
  self.waitingNotifyList = {}
  self.waitingResponseList = {}
  for _, resBody in ipairs(self.PingPongWaitList) do
    local function errorFunc(errorinfo)
      _SP.Logger.LogWarn("FakeNetWorkManager:SendPak " .. tostring(errorinfo))
    end
    
    local resID = resBody.id
    local entries = self.holdKeyMap[resID]
    if nil == entries then
      _SP.Logger.LogWarn("FakeNetWorkManager:OnCoreTick PingPong no hook info for resID " .. tostring(resID))
    else
      for _, entry in ipairs(entries) do
        xpcall(entry.callback, errorFunc, entry.luaobject, resBody.msg)
      end
    end
  end
  self.PingPongWaitList = {}
end

function FakeNetWorkManager:InitMoneyData()
  print("FakeNetWorkManager : InitMoneyData")
  for _, moneyType in pairs(_SP.DataManager.DataEnumTypeConfig.MoneyType) do
    self.moneyData[moneyType] = {
      type = moneyType,
      amount = 100000000,
      delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
    }
  end
end

function FakeNetWorkManager:SC_MONEY_UPDATE()
  local UpdateMoneyList = {}
  for _, playerMoneyData in pairs(self.moneyData) do
    local moneyType = playerMoneyData.type
    local typeData = self.moneyData[moneyType]
    if not typeData then
      _SP.Logger.LogWarn("NetWorkManager:HandleMoneyDataUpdate: money type: %q not found", moneyType)
    else
      local oldValue = typeData.amount
      local newValue = playerMoneyData.amount + 100000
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

function FakeNetWorkManager:CallFakeNetHandler(cmd, body)
  local function errorFunc(errorinfo)
    _SP.Logger.LogWarn("FakeNetWorkManager:CallFakeNetHandler " .. tostring(errorinfo))
  end
  
  local fakeHandler = self.fakeNetHandler[cmd]
  local entries = self.holdKeyMap[cmd]
  if nil == fakeHandler or nil == entries then
    _SP.Logger.LogWarn("FakeNetWorkManager:CallFakeNetHandler no hook info or fake handler for cmd " .. tostring(cmd))
    return
  end
  for _, hookInfo in ipairs(entries) do
    local bodyCopy = _SP.DeepCopyTable(body, {})
    xpcall(fakeHandler.callback, errorFunc, fakeHandler.luaobject, hookInfo.luaobject, hookInfo.callback, bodyCopy)
  end
end

function FakeNetWorkManager:NotifyCallback(cmd, body)
  local function errorFunc(errorinfo)
    _SP.Logger.LogWarn("FakeNetWorkManager:NotifyCallback " .. tostring(errorinfo))
  end
  
  local entries = self.holdKeyMap[cmd]
  if nil == entries then
    _SP.Logger.LogWarn("FakeNetWorkManager:NotifyCallback no hook info for cmd " .. tostring(cmd))
    return
  end
  for _, entry in ipairs(entries) do
    local bodyCopy = _SP.DeepCopyTable(body, {})
    xpcall(entry.callback, errorFunc, entry.luaobject, bodyCopy)
  end
end

function FakeNetWorkManager:ModifyMoney(moneyType, amount)
  if self.moneyData[moneyType] then
    local typeData = self.moneyData[moneyType]
    local oldValue = typeData.amount
    local newValue = oldValue + amount
    typeData.amount = newValue
    _SP.Logger.LogFormat("FakeNetWorkManager:ModifyMoney: money type: %q, amount: %q, oldValue: %q", moneyType, newValue, oldValue)
    self.moneyData[moneyType].amount = newValue
    self.moneyData[moneyType].delegate:Broadcast(newValue, oldValue, typeData.type)
  else
    _SP.Logger.LogWarn("FakeNetWorkManager:ModifyMoney: money type: %q not found", moneyType)
  end
end

function FakeNetWorkManager:OnChangeWorldLevelRsp(msgInfo)
  if msgInfo then
    if 0 == msgInfo.result then
      self.OnWorldAndTeamLevelChangeDelegate:Broadcast(1, msgInfo.world_level, 10, 20, 1, msgInfo.world_level, 10, 20)
    else
      local errMsg = string.format("NetWorkManager:OnChangeWorldLevelRsp: %s", _SP.NetWork.GetErrorMessage(msgInfo.result))
      _SP.Logger.Log(errMsg)
      self.OnWorldAndTeamLevelErrorCodeDelegate:Broadcast(msgInfo.result)
    end
  end
end

function FakeNetWorkManager:InitFakeRoleBaseInfo()
  self.roleBaseInfo.gender = _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE
  self.roleBaseInfo.role_name = "Munin"
  self.roleBaseInfo.second_role_name = "Hugin"
  self.roleBaseInfo.level_data = {
    world_level_max = 7,
    world_level_cur = 7,
    team_level = 80,
    team_exp = 0
  }
end

function FakeNetWorkManager:InitFakePlayerInfo()
  self.PlayerInfo.role_id = 100000000
  self.PlayerInfo.gender = _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE
  self.PlayerInfo.role_name = "Munin"
  self.PlayerInfo.second_role_name = "Hugin"
end

function FakeNetWorkManager:InitFakePlayerAttr()
  self.playerAttrData[self.PlayerAttrType.ENM_PLAYER_ATTR_COIN] = {
    attr_type = self.PlayerAttrType.ENM_PLAYER_ATTR_COIN,
    value = 100000000
  }
  self.playerAttrData[self.PlayerAttrType.ENM_PLAYER_ATTR_SATIETY] = {
    attr_type = self.PlayerAttrType.ENM_PLAYER_ATTR_SATIETY,
    value = 1000
  }
  self.playerAttrData[self.PlayerAttrType.ENM_PLAYER_ATTR_STAMINA_CUR] = {
    attr_type = self.PlayerAttrType.ENM_PLAYER_ATTR_STAMINA_CUR,
    value = 1000
  }
  self.playerAttrData[self.PlayerAttrType.ENM_PLAYER_ATTR_STAMINA_FULLTIME] = {
    attr_type = self.PlayerAttrType.ENM_PLAYER_ATTR_STAMINA_FULLTIME,
    value = 0
  }
end

function FakeNetWorkManager:InitFakeServerGlobalConfig()
  self.ServerGlobalConfig.stamina_regen_max = 240
  self.ServerGlobalConfig.max_stamina = 9999
  self.ServerGlobalConfig.stamina_regen_interval = 360
end

return FakeNetWorkManager
