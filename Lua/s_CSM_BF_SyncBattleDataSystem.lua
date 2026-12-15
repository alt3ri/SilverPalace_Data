local s_CSM_BF_SyncBattleDataSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
local BATTLE_DATA_TIMEOUT = 30
local BATTLE_DATA_MAX_TICK_DELTA = 1.0
local BattleTypeNameMap

local function GetBattleTypeName(battleType)
  if nil == battleType then
    return "nil"
  end
  return tostring(battleType)
end

local function FormatIDs(ids)
  if nil == ids then
    return ""
  end
  local list = {}
  if type(ids) == "table" then
    for i = 1, #ids do
      table.insert(list, tostring(ids[i]))
    end
    if 0 == #list then
      for _, id in pairs(ids) do
        table.insert(list, tostring(id))
      end
    end
    return table.concat(list, ", ")
  end
  local success, len = pcall(function()
    if ids.Length then
      return ids:Length()
    elseif ids.Num then
      return ids:Num()
    end
    return nil
  end)
  if success and type(len) == "number" then
    for i = 1, len do
      table.insert(list, tostring(ids:Get(i) or ids[i]))
    end
    return table.concat(list, ", ")
  end
  return tostring(ids)
end

function s_CSM_BF_SyncBattleDataSystem:OnConstruct(waitingList)
  self.DisConnectedID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisconnected)
  self.ReconnectingID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.OnReconnecting)
  self.OnEstablishID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnReestablished)
  self.ReconnectAckID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.OnReconnectAck)
  self.bNetworkDisconnected = false
  self.PendingBattleDataReqMap = {}
  self.PendingStartBattleFieldHandle = nil
  self.BattleDataTimerMap = {}
  self.BattleDataTimedOutMap = {}
  self.RequestedBattleDataMap = {}
  self.OnBattleDataTimeoutDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_BF_SyncBattleDataSystem:OnInitialize(waitingList)
  self.OnRecvServerMsgHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_GET_BATTLE_DATA_RSP.cmd, self, self.OnReceiveServerMsg)
  self.OnRecvServerMsgHandle_CBDR = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CLEAR_BATTLE_DATA_RSP.cmd, self, self.OnClearBattleDataRsp)
  self.OnRecvServerMsgHandle_ABDR = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ALL_BATTLE_DATA_RSP.cmd, self, self.OnAllBattleDataRsp)
  self:UpdateCipherContent()
end

function s_CSM_BF_SyncBattleDataSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_BF_SyncBattleDataSystem:OnActive()
end

function s_CSM_BF_SyncBattleDataSystem:OnClear(waitingList)
  self.PendingStartBattleFieldHandle = nil
  self.BattleDataTimerMap = {}
  self.BattleDataTimedOutMap = {}
  self.RequestedBattleDataMap = {}
  self.PendingBattleDataReqMap = {}
end

function s_CSM_BF_SyncBattleDataSystem:OnUnInitialize()
  if self.DisConnectedID ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.DisConnectedID)
    self.DisConnectedID = nil
  end
  if nil ~= self.ReconnectingID then
    _SP.NetWork:UnRegisterNetHandler(self.ReconnectingID)
    self.ReconnectingID = nil
  end
  if nil ~= self.OnEstablishID then
    _SP.NetWork:UnRegisterNetHandler(self.OnEstablishID)
    self.OnEstablishID = nil
  end
  if nil ~= self.ReconnectAckID then
    _SP.NetWork:UnRegisterNetHandler(self.ReconnectAckID)
    self.ReconnectAckID = nil
  end
  if nil ~= self.OnRecvServerMsgHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnRecvServerMsgHandle)
    self.OnRecvServerMsgHandle = nil
  end
  if nil ~= self.OnRecvServerMsgHandle_CBDR then
    _SP.NetWork:UnRegisterNetHandler(self.OnRecvServerMsgHandle_CBDR)
    self.OnRecvServerMsgHandle_CBDR = nil
  end
  if nil ~= self.OnRecvServerMsgHandle_ABDR then
    _SP.NetWork:UnRegisterNetHandler(self.OnRecvServerMsgHandle_ABDR)
    self.OnRecvServerMsgHandle_ABDR = nil
  end
  self.BattleDataTimerMap = {}
  self.BattleDataTimedOutMap = {}
  self.RequestedBattleDataMap = {}
  self.PendingBattleDataReqMap = {}
  self.bNetworkDisconnected = false
end

function s_CSM_BF_SyncBattleDataSystem:StartBattleDataTimer(AssetLoadHandle)
  if nil == AssetLoadHandle then
    return
  end
  if nil == self.BattleDataTimerMap then
    self.BattleDataTimerMap = {}
  end
  if nil ~= self.BattleDataTimedOutMap then
    self.BattleDataTimedOutMap[AssetLoadHandle] = nil
  end
  self.BattleDataTimerMap[AssetLoadHandle] = BATTLE_DATA_TIMEOUT
  _SP.Logger.LogFormat("s_CSM_BF_SyncBattleDataSystem:StartBattleDataTimer AssetLoadHandle=%s, timeout=%ss", tostring(AssetLoadHandle), tostring(BATTLE_DATA_TIMEOUT))
end

function s_CSM_BF_SyncBattleDataSystem:StopBattleDataTimer(AssetLoadHandle)
  if nil == AssetLoadHandle or nil == self.BattleDataTimerMap then
    return
  end
  if nil ~= self.BattleDataTimerMap[AssetLoadHandle] then
    self.BattleDataTimerMap[AssetLoadHandle] = nil
    _SP.Logger.LogFormat("s_CSM_BF_SyncBattleDataSystem:StopBattleDataTimer stopped timer for AssetLoadHandle=%s", tostring(AssetLoadHandle))
  end
end

function s_CSM_BF_SyncBattleDataSystem:IsBattleDataTimerActive(AssetLoadHandle)
  return self.BattleDataTimerMap ~= nil and self.BattleDataTimerMap[AssetLoadHandle] ~= nil
end

function s_CSM_BF_SyncBattleDataSystem:IsBattleDataTimedOut(AssetLoadHandle)
  return self.BattleDataTimedOutMap ~= nil and self.BattleDataTimedOutMap[AssetLoadHandle] == true
end

function s_CSM_BF_SyncBattleDataSystem:OnBattleDataTimeout(AssetLoadHandle, Reason)
  Reason = Reason or "SyncBattleDataTimeout"
  self:StopBattleDataTimer(AssetLoadHandle)
  _SP.Logger.LogWarn(string.format("s_CSM_BF_SyncBattleDataSystem:OnBattleDataTimeout AssetLoadHandle=%s timed out (>%ss). Reason=%s", tostring(AssetLoadHandle), tostring(BATTLE_DATA_TIMEOUT), tostring(Reason)))
  if self.PendingBattleDataReqMap ~= nil then
    self.PendingBattleDataReqMap[AssetLoadHandle] = nil
  end
  if nil ~= self.PendingStartBattleFieldHandle and self.PendingStartBattleFieldHandle == AssetLoadHandle then
    _SP.Logger.LogWarn(string.format("s_CSM_BF_SyncBattleDataSystem:OnBattleDataTimeout PendingStartBattleFieldHandle=%s timed out, reset and force exit battle. Reason=%s", tostring(AssetLoadHandle), tostring(Reason)))
    self.OnBattleDataTimeoutDelegate:Broadcast(self.BattleFieldID, AssetLoadHandle)
    self.PendingStartBattleFieldHandle = nil
    self.BattleFieldID = nil
    self.BattleAssetLoadHandle = nil
    local NPCEnterBattle = self:GetOtherSubModule("NPCEnterBattle")
    if not NPCEnterBattle and nil ~= _SP.ModuleManager then
      NPCEnterBattle = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
    end
    if nil ~= NPCEnterBattle then
      NPCEnterBattle:ForceExitBattleImmediate(Reason)
    else
      _SP.Logger.LogError("s_CSM_BF_SyncBattleDataSystem:OnBattleDataTimeout NPCEnterBattle submodule not found, cannot ForceExitBattleImmediate!")
    end
  end
end

function s_CSM_BF_SyncBattleDataSystem:_FormatBattleDataTimerRemaining()
  if self.BattleDataTimerMap == nil then
    return ""
  end
  local parts = {}
  for handle, remainingTime in pairs(self.BattleDataTimerMap) do
    table.insert(parts, string.format("%s=%.1fs", tostring(handle), remainingTime))
  end
  table.sort(parts)
  return table.concat(parts, ", ")
end

function s_CSM_BF_SyncBattleDataSystem:OnCoreTick(DeltaTime)
  local bPaused = self:IsNetworkDisconnected()
  if not bPaused and self.BattleDataTimerMap ~= nil and nil ~= next(self.BattleDataTimerMap) then
    local TickDelta = DeltaTime or 0
    if TickDelta < 0 then
      TickDelta = 0
    elseif TickDelta > BATTLE_DATA_MAX_TICK_DELTA then
      TickDelta = BATTLE_DATA_MAX_TICK_DELTA
    end
    local expiredHandles = {}
    for handle, remainingTime in pairs(self.BattleDataTimerMap) do
      local newRemainingTime = remainingTime - TickDelta
      if newRemainingTime <= 0 then
        table.insert(expiredHandles, handle)
      else
        self.BattleDataTimerMap[handle] = newRemainingTime
      end
    end
    for _, handle in ipairs(expiredHandles) do
      self.BattleDataTimerMap[handle] = nil
      if nil == self.BattleDataTimedOutMap then
        self.BattleDataTimedOutMap = {}
      end
      self.BattleDataTimedOutMap[handle] = true
      self:OnBattleDataTimeout(handle)
    end
  end
  if nil ~= self.PendingStartBattleFieldHandle and UE.USPBattleFieldSystem.IsBattleCoreDataPrepared_CPP(_SP.GetWorld(), self.PendingStartBattleFieldHandle) then
    self:OnStartBattleField()
    self.PendingStartBattleFieldHandle = nil
  end
end

function s_CSM_BF_SyncBattleDataSystem:UpdateCipherContent()
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  local RoleID = PlayerInfo and PlayerInfo.role_id or 0
  local WorldID = _SP.NetWork:GetServerID() or "0"
  UE.USPBattleFieldSystem.SetCipherContent_CPP(_SP.GetWorld(), RoleID, WorldID)
end

function s_CSM_BF_SyncBattleDataSystem:IsNetworkDisconnected()
  if self.bNetworkDisconnected then
    return true
  end
  if _SP.NetWork.GetConnectionState ~= nil then
    local state = _SP.NetWork:GetConnectionState()
    if state == TypeConfig.ConnectionState.Disconnected or state == TypeConfig.ConnectionState.Reconnecting then
      return true
    end
  end
  return false
end

function s_CSM_BF_SyncBattleDataSystem:OnDisconnected(info)
  self.bNetworkDisconnected = true
end

function s_CSM_BF_SyncBattleDataSystem:OnReconnecting(info)
  self.bNetworkDisconnected = true
end

function s_CSM_BF_SyncBattleDataSystem:OnReestablished(info)
  self.bNetworkDisconnected = false
  self:FlushPendingBattleDataRequests()
end

function s_CSM_BF_SyncBattleDataSystem:OnReconnectAck(info)
  self.bNetworkDisconnected = true
end

function s_CSM_BF_SyncBattleDataSystem:FlushPendingBattleDataRequests()
  if self.PendingBattleDataReqMap == nil or nil == next(self.PendingBattleDataReqMap) then
    return
  end
  _SP.Logger.LogFormat("s_CSM_BF_SyncBattleDataSystem:FlushPendingBattleDataRequests flushing pending requests...")
  for assetLoadHandle, reqList in pairs(self.PendingBattleDataReqMap) do
    if nil ~= self.RequestedBattleDataMap and self.RequestedBattleDataMap[assetLoadHandle] then
      if not self:IsBattleDataTimerActive(assetLoadHandle) and not self:IsBattleDataTimedOut(assetLoadHandle) then
        self:StartBattleDataTimer(assetLoadHandle)
      end
      for _, reqBody in ipairs(reqList) do
        _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_GET_BATTLE_DATA_REQ, reqBody, false)
        local batchIDs = reqBody.play_data and reqBody.play_data.attr_ids
        local battleType = reqBody.play_data and reqBody.play_data.type
        local battlePlayID = reqBody.play_data and reqBody.play_data.id
        _SP.Logger.LogFormat("s_CSM_BF_SyncBattleDataSystem:FlushPendingBattleDataRequests Resend ReqBody: battle_key=%s, ids=[%s], BattleType=%s, BattlePlayID=%s", tostring(reqBody.battle_key), batchIDs and table.concat(batchIDs, ", ") or "", GetBattleTypeName(battleType), tostring(battlePlayID))
      end
    else
      _SP.Logger.LogWarn("s_CSM_BF_SyncBattleDataSystem:FlushPendingBattleDataRequests skip invalid/released assetLoadHandle=" .. tostring(assetLoadHandle))
    end
  end
end

function s_CSM_BF_SyncBattleDataSystem:OnReceiveServerMsg(Msg)
  if nil == Msg then
    _SP.Logger.LogError("s_CSM_BF_SyncBattleDataSystem:OnReceiveServerMsg Msg is nil")
    return
  end
  local BattleKey = Msg.battle_key
  if nil == BattleKey then
    _SP.Logger.LogError("s_CSM_BF_SyncBattleDataSystem:OnReceiveServerMsg battle_key is nil")
    return
  end
  if nil == self.RequestedBattleDataMap or not self.RequestedBattleDataMap[BattleKey] then
    _SP.Logger.LogWarn("s_CSM_BF_SyncBattleDataSystem:OnReceiveServerMsg AssetLoadHandle(" .. tostring(BattleKey) .. ") is not active or already released, discard packet.")
    return
  end
  if self:IsBattleDataTimedOut(BattleKey) then
    _SP.Logger.Log("s_CSM_BF_SyncBattleDataSystem:OnReceiveServerMsg AssetLoadHandle(" .. tostring(BattleKey) .. ") timed out but not released, caching late response.")
    self.BattleDataTimedOutMap[BattleKey] = nil
  end
  if self:IsBattleDataTimerActive(BattleKey) then
    self:StopBattleDataTimer(BattleKey)
  end
  if 0 ~= Msg.result then
    if nil ~= self.PendingBattleDataReqMap then
      self.PendingBattleDataReqMap[BattleKey] = nil
    end
    UE.USPBattleFieldSystem.SetExpectedBattleDataCount_CPP(_SP.GetWorld(), BattleKey, 0)
    _SP.Logger.LogError("s_CSM_BF_SyncBattleDataSystem:OnReceiveServerMsg result=%q,BattleKey=%s,BattleType=%s,BattlePlayID=%s", _SP.NetWork:GetErrorMessage(Msg.result), tostring(Msg.battle_key), GetBattleTypeName(Msg.play_data and Msg.play_data.type), tostring(Msg.play_data and Msg.play_data.id))
    return
  end
  if #Msg.data <= 0 then
    _SP.Logger.LogError("s_CSM_BF_SyncBattleDataSystem:OnReceiveServerMsg Msg do not contains data.")
    return
  end
  local recvAttrIdMap = {}
  local successAttrIDs = {}
  for i = 1, #Msg.data do
    if nil ~= Msg.data[i] then
      if nil ~= Msg.data[i].attr_id then
        recvAttrIdMap[Msg.data[i].attr_id] = true
      end
      if 0 ~= Msg.data[i].result then
        _SP.Logger.LogWarn("s_CSM_BF_SyncBattleDataSystem:OnReceiveServerMsg FightAttributeID(" .. tostring(Msg.data[i].attr_id) .. ") data result(" .. tostring(_SP.NetWork:GetErrorMessage(Msg.data[i].result)) .. ").")
      else
        UE.USPBattleFieldSystem.CachedRequestBattleData_CPP(_SP.GetWorld(), Msg.battle_key, Msg.data[i].attr_id, Msg.data[i].data)
        table.insert(successAttrIDs, tostring(Msg.data[i].attr_id))
      end
    end
  end
  if nil ~= self.PendingBattleDataReqMap and nil ~= self.PendingBattleDataReqMap[BattleKey] then
    local remainingReqList = {}
    for _, reqBody in ipairs(self.PendingBattleDataReqMap[BattleKey]) do
      local batchIDs = reqBody.play_data and reqBody.play_data.attr_ids
      local bAllReceived = true
      if batchIDs and #batchIDs > 0 then
        for _, attrId in ipairs(batchIDs) do
          if not recvAttrIdMap[attrId] then
            bAllReceived = false
            break
          end
        end
      end
      if not bAllReceived then
        table.insert(remainingReqList, reqBody)
      end
    end
    if #remainingReqList > 0 then
      self.PendingBattleDataReqMap[BattleKey] = remainingReqList
    else
      self.PendingBattleDataReqMap[BattleKey] = nil
    end
  end
  if #successAttrIDs > 0 then
    _SP.Logger.LogFormat("s_CSM_BF_SyncBattleDataSystem:OnReceiveServerMsg battle_key=%s,BattleType=%s,BattlePlayID=%s,attr_ids=[%s]", tostring(Msg.battle_key), GetBattleTypeName(Msg.play_data and Msg.play_data.type), tostring(Msg.play_data and Msg.play_data.id), table.concat(successAttrIDs, ", "))
  end
end

function s_CSM_BF_SyncBattleDataSystem:OnClearBattleDataRsp(Msg)
end

function s_CSM_BF_SyncBattleDataSystem:OnAllBattleDataRsp(Msg)
end

function s_CSM_BF_SyncBattleDataSystem:DoStartBattleField(InBattleFieldID, InAssetLoadHandle)
  _SP.Logger.LogWithGFrameNumber("s_CSM_BF_SyncBattleDataSystem:DoStartBattleField BattleFieldID=" .. tostring(InBattleFieldID) .. ", AssetLoadHandle=" .. tostring(InAssetLoadHandle))
  self.BattleFieldID = InBattleFieldID
  self.BattleAssetLoadHandle = InAssetLoadHandle
  if self:IsUnitTestModule() then
    UE.USPBattleFieldSystem.SetDisableBattleData_CPP(_SP.GetWorld(), 1)
  else
    UE.USPBattleFieldSystem.SetDisableBattleData_CPP(_SP.GetWorld(), 0)
  end
  if UE.USPBattleFieldSystem.IsBattleCoreDataPrepared_CPP(_SP.GetWorld(), InAssetLoadHandle) then
    self:OnStartBattleField()
    self.PendingStartBattleFieldHandle = nil
  else
    self.PendingStartBattleFieldHandle = InAssetLoadHandle
  end
end

function s_CSM_BF_SyncBattleDataSystem:RequestBattleData(AssetLoadHandle, BattleType, BattlePlayID, ExtraMonsterIDs, Tag)
  if self:IsUnitTestModule() then
    return
  end
  if nil == AssetLoadHandle then
    _SP.Logger.LogWarn("s_CSM_BF_SyncBattleDataSystem:RequestBattleData AssetLoadHandle is nil")
    return
  end
  if self:IsUnitTestModule() then
    return
  end
  local BattleFightAttributeID = UE.USPBattleFieldSystem.GetRequestBattleData_CPP(_SP.GetWorld(), AssetLoadHandle)
  local TotalCount = BattleFightAttributeID and #BattleFightAttributeID or 0
  UE.USPBattleFieldSystem.SetExpectedBattleDataCount_CPP(_SP.GetWorld(), AssetLoadHandle, TotalCount)
  if 0 == TotalCount or nil == BattleType or nil == BattlePlayID then
    self:StopBattleDataTimer(AssetLoadHandle)
    if nil ~= self.BattleDataTimedOutMap then
      self.BattleDataTimedOutMap[AssetLoadHandle] = nil
    end
    _SP.Logger.LogWarn("s_CSM_BF_SyncBattleDataSystem:RequestBattleData failed with " .. "AssetLoadHandle(" .. tostring(AssetLoadHandle) .. ") " .. "TotalCount(" .. tostring(TotalCount) .. ") " .. "BattleType(" .. GetBattleTypeName(BattleType) .. ") " .. "BattlePlayID(" .. tostring(BattlePlayID) .. ") with Tag(" .. tostring(Tag) .. ")")
    return
  end
  local BattleFieldID = UE.USPBattleFieldSystem.GetBattleFieldIDByAssetLoadHandle_CPP(_SP.GetWorld(), AssetLoadHandle)
  local AllMonsters = UE.USPBattleFieldSystem.CollectMonsterInstanceIDs_CPP(_SP.GetWorld(), BattleFieldID, ExtraMonsterIDs)
  if nil == self.RequestedBattleDataMap then
    self.RequestedBattleDataMap = {}
  end
  self.RequestedBattleDataMap[AssetLoadHandle] = true
  self:StartBattleDataTimer(AssetLoadHandle)
  local PendingList = {}
  local Limit_Cut_Off = 20
  for i = 1, TotalCount, Limit_Cut_Off do
    local BatchIDs = {}
    local EndIndex = math.min(i + Limit_Cut_Off - 1, TotalCount)
    for j = i, EndIndex do
      table.insert(BatchIDs, BattleFightAttributeID[j])
    end
    local PlayData = {
      type = BattleType,
      id = BattlePlayID,
      monsters = AllMonsters,
      attr_ids = BatchIDs
    }
    local ReqBody = {}
    ReqBody.battle_key = AssetLoadHandle
    ReqBody.play_data = PlayData
    table.insert(PendingList, ReqBody)
    if not self:IsNetworkDisconnected() then
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_GET_BATTLE_DATA_REQ, ReqBody, false)
      _SP.Logger.LogFormat("s_CSM_BF_SyncBattleDataSystem:RequestBattleData ReqBody: battle_key=%s, ids=[%s], BattleType=%s, BattlePlayID=%s, ExtraMonsterIDs=[%s]", tostring(ReqBody.battle_key), table.concat(BatchIDs, ", "), GetBattleTypeName(BattleType), tostring(BattlePlayID), FormatIDs(ExtraMonsterIDs))
    else
      _SP.Logger.LogWarn("s_CSM_BF_SyncBattleDataSystem:RequestBattleData network is disconnected, queueing request: battle_key=" .. tostring(ReqBody.battle_key) .. ", ids=[" .. table.concat(BatchIDs, ", ") .. "], BattleType=" .. GetBattleTypeName(BattleType) .. ", BattlePlayID=" .. tostring(BattlePlayID))
    end
  end
  if nil == self.PendingBattleDataReqMap then
    self.PendingBattleDataReqMap = {}
  end
  self.PendingBattleDataReqMap[AssetLoadHandle] = PendingList
end

function s_CSM_BF_SyncBattleDataSystem:ReleaseBattleData(InAssetLoadHandle)
  if nil ~= InAssetLoadHandle then
    self:StopBattleDataTimer(InAssetLoadHandle)
    if nil ~= self.BattleDataTimedOutMap then
      self.BattleDataTimedOutMap[InAssetLoadHandle] = nil
    end
    if nil ~= self.RequestedBattleDataMap then
      self.RequestedBattleDataMap[InAssetLoadHandle] = nil
    end
    if nil ~= self.PendingBattleDataReqMap then
      self.PendingBattleDataReqMap[InAssetLoadHandle] = nil
    end
    if InAssetLoadHandle == self.PendingStartBattleFieldHandle then
      self.PendingStartBattleFieldHandle = nil
      _SP.Logger.LogWarn("s_CSM_BF_SyncBattleDataSystem:ReleaseBattleData Battle pending start but trigger release.")
    end
    UE.USPBattleFieldSystem.ReleaseBattleData_CPP(_SP.GetWorld(), InAssetLoadHandle)
    local ReqBody = {}
    ReqBody.clear_all = false
    ReqBody.battle_keys = {}
    table.insert(ReqBody.battle_keys, InAssetLoadHandle)
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CLEAR_BATTLE_DATA_REQ, ReqBody, false)
  end
end

function s_CSM_BF_SyncBattleDataSystem:ReleaseAllBattleData()
  if self.PendingBattleDataReqMap ~= nil then
    self.PendingBattleDataReqMap = {}
  end
  local ReqBody = {}
  ReqBody.clear_all = true
  ReqBody.battle_keys = {}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CLEAR_BATTLE_DATA_REQ, ReqBody, false)
end

function s_CSM_BF_SyncBattleDataSystem:OnStartBattleField()
  if self.ParentSubModule == nil then
    return
  end
  local BattleFieldSystem = self.ParentSubModule:GetSubModuleSystem("BattleFieldSystem")
  if nil ~= BattleFieldSystem then
    BattleFieldSystem:DoStartBattleField(self.BattleFieldID, self.BattleAssetLoadHandle)
  end
  self.BattleFieldID = nil
  self.BattleAssetLoadHandle = nil
end

function s_CSM_BF_SyncBattleDataSystem:IsUnitTestModule()
  if self.ParentSubModule ~= nil and nil ~= self.ParentSubModule.MainModule and (self.ParentSubModule.MainModule.ModuleType == _SP.CommonDefine.ModuleType.MonsterTraining or self.ParentSubModule.MainModule.ModuleType == _SP.CommonDefine.ModuleType.CommonBattleTest or self.ParentSubModule.MainModule.ModuleType == _SP.CommonDefine.ModuleType.BattleTest or self.ParentSubModule.MainModule.ModuleType == _SP.CommonDefine.ModuleType.BossWarTest or self.ParentSubModule.MainModule.ModuleType == _SP.CommonDefine.ModuleType.WP_FightTest or self.ParentSubModule.MainModule.ModuleType == _SP.CommonDefine.ModuleType.GuideUnitTest or self.ParentSubModule.MainModule.ModuleType == _SP.CommonDefine.ModuleType.PlayerTutorialTest or self.ParentSubModule.MainModule.ModuleType == _SP.CommonDefine.ModuleType.AutoFightGym or self.ParentSubModule.MainModule.ModuleType == _SP.CommonDefine.ModuleType.NPCFlow or self.ParentSubModule.MainModule.ModuleType == _SP.CommonDefine.ModuleType.BattleSandbox or self.ParentSubModule.MainModule.ModuleType == _SP.CommonDefine.ModuleType.DungeonTest) then
    return true
  end
  return false
end

function s_CSM_BF_SyncBattleDataSystem:GetPendingStartBattleFieldHandle()
  return self.PendingStartBattleFieldHandle
end

function s_CSM_BF_SyncBattleDataSystem:RegisterOnBattleDataTimeout(luaobj, callback)
  if self.OnBattleDataTimeoutDelegate == nil then
    self.OnBattleDataTimeoutDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  end
  return self.OnBattleDataTimeoutDelegate:Register(luaobj, callback)
end

function s_CSM_BF_SyncBattleDataSystem:UnregisterOnBattleDataTimeout(InEventID)
  if nil == InEventID or nil == self.OnBattleDataTimeoutDelegate then
    return
  end
  self.OnBattleDataTimeoutDelegate:UnRegister(InEventID)
end

return s_CSM_BF_SyncBattleDataSystem
