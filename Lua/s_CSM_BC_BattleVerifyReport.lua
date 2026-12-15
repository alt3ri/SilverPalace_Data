local s_CSM_BC_BattleVerifyReport = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local mapObserver
local observedTransitions = setmetatable({}, {__mode = "k"})
local LEAVE_VERIFY_FIRST_RETRY_DELAY = 0.2
local LEAVE_VERIFY_MISSING_RETRY_INTERVAL = 3.0
local LEAVE_VERIFY_MISSING_MAX_RETRIES = 20
local LEAVE_VERIFY_ACK_FAST_RETRY_DELAY = 0.05
local LEAVE_LOG_FLUSH_TIMEOUT = 10.0

local function IsBattleVerifyLogMissingRet(ret)
  local enumCode = _SP.MsgEnum and _SP.MsgEnum.EnmTextCode and _SP.MsgEnum.EnmTextCode.ENM_TEXT_BATTLE_VERIFY_LOG_MISSING
  return nil ~= ret and nil ~= enumCode and ret == enumCode
end

local function IsVerifySocketReady(msgInfo, bAllowEstablishPending)
  local net = _SP.NetWork
  if not (nil ~= net and net:IsNetMode()) or net.Established and net.IsStandAlone then
    return false, "NetUnavailable"
  end
  local connectObj = net.ConnectObj
  local msgType = connectObj and msgInfo and connectObj.GetMsgSendType and connectObj:GetMsgSendType(msgInfo.cmd) or connectObj and connectObj.Config and connectObj.Config.ConnectType and connectObj.Config.ConnectType.ECONNECT_TYPE_TCP or 5
  local bAllowPendingSend = true == bAllowEstablishPending and nil ~= connectObj and nil ~= connectObj.CurrentEstablishPendingInfo
  local bSocketReady = nil ~= connectObj and nil ~= connectObj.NetConnector and connectObj:IsConnect_CPP(msgType) and (true == connectObj.ConnectState or bAllowPendingSend) and not connectObj.ReConnecting
  if not bSocketReady then
    return false, "SocketNotConnected"
  end
  return true, nil
end

local function IsFinalSegmentBody(body)
  local events = body and body.events
  local count = events and #events or 0
  local lastEvent = count > 0 and events[count] or nil
  return type(lastEvent) == "table" and lastEvent.battle_end ~= nil
end

local function IsLogFlushComplete(state)
  return nil ~= state and state.finalSeg > 0 and state.ackedContig >= state.finalSeg
end

local connectionEpoch = 0
local epochConnectObj

local function BumpConnectionEpoch()
  connectionEpoch = connectionEpoch + 1
end

local function CurrentConnectionEpoch()
  local net = _SP.NetWork
  local connectObj = net and net.ConnectObj
  if connectObj ~= epochConnectObj then
    epochConnectObj = connectObj
    connectionEpoch = connectionEpoch + 1
  end
  return connectionEpoch
end

local function SyncSendCursor(state)
  local epoch = CurrentConnectionEpoch()
  if state.sendEpoch ~= epoch then
    state.sendEpoch = epoch
    state.sendCursor = state.ackedContig
  elseif state.sendCursor < state.ackedContig then
    state.sendCursor = state.ackedContig
  end
  while state.acked[state.sendCursor + 1] do
    state.sendCursor = state.sendCursor + 1
  end
end

local function GetCurrentReporter()
  local instance = _SP.OwningGameInstance
  if UE.UObject.IsValid(instance) then
    local manager = UE.USPGameSystemManager.Get(instance)
    if UE.UObject.IsValid(manager) then
      local reporter = manager:GetGameSystem(UE.USPBattleVerifyReporter.StaticClass())
      if UE.UObject.IsValid(reporter) then
        return reporter
      end
    end
  end
end

local function CountWaiting(waitingReady)
  local total = 0
  for _, count in pairs(waitingReady) do
    total = total + count
  end
  return total
end

local function SyncMapPause(state, event, mapID, reporter)
  local waitingMap = next(state.waitingReady)
  local pending = state.loadingMap or waitingMap
  reporter = reporter or GetCurrentReporter()
  _SP.Logger.LogFormat("[VerifyReport] map event=%s map_id=%s loading_map=%s waiting_map=%s waiting_total=%d pending_map=%s reporter=%s", event, tostring(mapID), tostring(state.loadingMap), tostring(waitingMap), CountWaiting(state.waitingReady), tostring(pending), tostring(nil ~= reporter))
  if not reporter then
    return
  end
  if pending then
    if state.appliedMap ~= pending or not reporter:IsMapEntryReportPaused() then
      reporter:SetMapEntryReportPaused(true, pending)
      state.appliedMap = pending
    end
  elseif state.appliedMap then
    reporter:SetMapEntryReportPaused(false, state.appliedMap)
    state.appliedMap = nil
  end
end

local function SyncNetDisconnectPause(state, event, bRecoverOnResume, reporter)
  if not state then
    return
  end
  local net = _SP.NetWork
  local bNetMode = nil ~= net and net:IsNetMode() == true
  if not bNetMode then
    state.netDisconnected = false
  end
  if not reporter or not UE.UObject.IsValid(reporter) then
    reporter = GetCurrentReporter()
  end
  if not reporter then
    return
  end
  local bPause = true == state.netDisconnected
  if reporter:IsNetDisconnectReportPaused() == bPause then
    return
  end
  local bRecover = not bPause and bNetMode and true == bRecoverOnResume
  _SP.Logger.LogFormat("[VerifyReport] net disconnect pause event=%s paused=%s recover=%s net_mode=%s", tostring(event), tostring(bPause), tostring(bRecover), tostring(bNetMode))
  reporter:SetNetDisconnectReportPaused(bPause, bRecover)
end

local function CurrentMapSession(dispatcher)
  local net = _SP.NetWork
  if not (net and net.EventDispatcher == dispatcher and mapObserver) or mapObserver.dispatcher ~= dispatcher then
    return
  end
  if mapObserver.connection ~= net.ConnectObj then
    mapObserver.connection = net.ConnectObj
    mapObserver.waitingReady = {}
    mapObserver.loadingMap = nil
    SyncMapPause(mapObserver, "ConnectionChanged")
  end
  return mapObserver
end

local function CurrentTransition()
  local region = _SP.ModuleManager and _SP.ModuleManager:GetSubModule("WorldRegionModule")
  local transition = region and region.SubSystems and region:GetSubModuleSystem("RegionTransition")
  return transition, region
end

local function OnTravelConfirmed(transition, mapID)
  local net = _SP.NetWork
  if not net or not net:IsNetMode() then
    return
  end
  local state = CurrentMapSession(net.EventDispatcher)
  if state then
    local core = transition.EnterMapCore
    state.loadedRequest = core and core.CachedRequestEnterMapParam
    state.loadingMap = mapID
    SyncMapPause(state, "TravelConfirmed", mapID)
  end
end

local function ObserveTravel()
  local transition, region = CurrentTransition()
  if transition and not observedTransitions[transition] then
    observedTransitions[transition] = region:RegisterOnTravelToMapConfirm(transition, OnTravelConfirmed)
  end
end

local function KeepPauseWhileHeld(state, mapID)
  local transition = CurrentTransition()
  local core = transition and transition.EnterMapCore
  local request = core and core.CachedRequestEnterMapParam
  if transition and transition.bNeedHold and request and request[1] == mapID and request ~= state.loadedRequest then
    state.loadingMap = mapID
  end
end

local function IsOwnSuccess(msg)
  local player = _SP.NetWork.PlayerInfo
  return msg and 0 == msg.result and msg.map_id and msg.map_id > 0 and player and player.role_id and player.role_id == msg.role_id
end

local function OnEnterMap(dispatcher, msg)
  local state = CurrentMapSession(dispatcher)
  if not (state and IsOwnSuccess(msg)) or not _SP.NetWork:IsNetMode() then
    return
  end
  local mapID = msg.map_id
  ObserveTravel()
  state.waitingReady[mapID] = (state.waitingReady[mapID] or 0) + 1
  SyncMapPause(state, "Enter10014", mapID)
end

local function OnMapReady(dispatcher, msg)
  local state = CurrentMapSession(dispatcher)
  local mapID = msg and msg.map_id
  if not (state and mapID) or mapID <= 0 or not _SP.NetWork:IsNetMode() then
    return
  end
  ObserveTravel()
  local waiting = state.waitingReady[mapID]
  if not waiting then
    SyncMapPause(state, "Ready10017Unpaired", mapID)
    return
  end
  state.waitingReady[mapID] = waiting > 1 and waiting - 1 or nil
  KeepPauseWhileHeld(state, mapID)
  SyncMapPause(state, "Ready10017", mapID)
end

local function OnFinishEnterMap(dispatcher, msg)
  local state = CurrentMapSession(dispatcher)
  if not state or not IsOwnSuccess(msg) then
    return
  end
  local cleared = CountWaiting(state.waitingReady)
  if cleared > 0 then
    _SP.Logger.LogFormat("[VerifyReport] map waiting cleared by finish map_id=%s cleared=%d", tostring(msg.map_id), cleared)
  end
  state.waitingReady = {}
  state.loadingMap = nil
  SyncMapPause(state, "Finish10016", msg.map_id)
end

local function OnObserverNetEstablished(dispatcher)
  BumpConnectionEpoch()
  local state = CurrentMapSession(dispatcher)
  if state then
    state.netDisconnected = false
    SyncNetDisconnectPause(state, "OnEstablish", true)
  end
end

local function OnObserverNetDisconnected(dispatcher)
  BumpConnectionEpoch()
  local state = CurrentMapSession(dispatcher)
  local net = _SP.NetWork
  if state and net and net:IsNetMode() then
    state.netDisconnected = true
    SyncNetDisconnectPause(state, "DisConnected", false)
  end
end

local function OnObserverNetReconnecting(dispatcher)
  BumpConnectionEpoch()
  local state = CurrentMapSession(dispatcher)
  local net = _SP.NetWork
  if state and net and net:IsNetMode() then
    state.netDisconnected = true
    SyncNetDisconnectPause(state, "Reconnecting", false)
  end
end

local function OnObserverNetReconnectFailed(dispatcher)
  BumpConnectionEpoch()
  local state = CurrentMapSession(dispatcher)
  if state then
    state.netDisconnected = false
    SyncNetDisconnectPause(state, "ReconnectAck", false)
  end
end

local function RegisterMapObserver(reporter)
  local net = _SP.NetWork
  local dispatcher = net and net.EventDispatcher
  if not dispatcher then
    if reporter then
      _SP.Logger.LogError("BattleVerifyMapEntryObserverMissing Reason=NoDispatcher")
    end
    return
  end
  if not mapObserver or mapObserver.dispatcher ~= dispatcher then
    mapObserver = {
      dispatcher = dispatcher,
      connection = net.ConnectObj,
      appliedMap = mapObserver and mapObserver.appliedMap,
      netDisconnected = mapObserver and mapObserver.netDisconnected or false,
      waitingReady = {}
    }
    net:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_ENTER_MAP.cmd, dispatcher, OnEnterMap)
    net:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MAP_READY_NTF.cmd, dispatcher, OnMapReady)
    net:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_FINISH_ENTER_MAP.cmd, dispatcher, OnFinishEnterMap)
    local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
    net:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, dispatcher, OnObserverNetEstablished)
    net:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, dispatcher, OnObserverNetDisconnected)
    net:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, dispatcher, OnObserverNetReconnecting)
    net:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, dispatcher, OnObserverNetReconnectFailed)
    _SP.Logger.Log("[VerifyReport] map entry observer registered")
  else
    CurrentMapSession(dispatcher)
  end
  ObserveTravel()
  if net:IsNetMode() and net.ConnectObj ~= nil and net.ConnectObj.ReConnecting == true then
    mapObserver.netDisconnected = true
  end
  SyncMapPause(mapObserver, reporter and "ReporterReady" or "ObserverReady", nil, reporter)
  SyncNetDisconnectPause(mapObserver, reporter and "ReporterReady" or "ObserverReady", false, reporter)
end

function s_CSM_BC_BattleVerifyReport:OnConstruct()
  RegisterMapObserver()
end

function s_CSM_BC_BattleVerifyReport:RegisterBattleVerifyReport()
  self.Reporter = GetCurrentReporter()
  if self.Reporter == nil then
    _SP.Logger.LogError("s_CSM_BC_BattleVerifyReport:RegisterBattleVerifyReport() USPBattleVerifyReporter is nil")
    return
  end
  self.Recorder = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleRecorder.StaticClass())
  self.AttackSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAttackSystem.StaticClass())
  self.HandleID_OnSegmentReady = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnBattleVerifySegmentReady, self, self.OnSegmentReady)
  self.OnAckNetHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BATTLE_LOG_REPORT.cmd, self, self.OnReportAck)
  self.SwitchQueryRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BATTLE_VERIFY_SWITCH_QUERY_RSP.cmd, self, self.OnSwitchQueryRsp)
  self.SwitchNtfHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BATTLE_VERIFY_SWITCH_NTF.cmd, self, self.OnSwitchNtf)
  self.OnEnterBattleNetHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ENTER_BATTLE.cmd, self, self.OnEnterBattle)
  self.CachedLeaveBattleUID = 0
  self.CachedLeaveBattleBody = nil
  self.LeaveVerifyRetryUID = 0
  self.LeaveVerifyRetryRemaining = 0
  self.LeaveVerifyRetryCount = 0
  self.LogFlushStates = {}
  self.PendingLeaveFlush = nil
  self.OnLeaveBattleNetHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LEAVE_BATTLE.cmd, self, self.OnLeaveBattle)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.OnNetEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnNetEstablished)
  self.OnNetDisconnectHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnNetDisconnected)
  RegisterMapObserver(self.Reporter)
  local Net = _SP.NetWork
  local bConnected = nil ~= Net and Net.Established == true and not Net.IsStandAlone
  self.Reporter:SetNetConnected(bConnected)
  _SP.Logger.LogFormat("[VerifyReport] registered (reporter=%s recorder=%s netConnected=%s)", tostring(self.Reporter ~= nil), tostring(nil ~= self.Recorder), tostring(bConnected))
  local AttrEnum = _SP.DataManager.DataEnumTypeConfig and _SP.DataManager.DataEnumTypeConfig.Attr_Enum
  if AttrEnum then
    UE.USPBattleVerifyReporter.SetAttributeBusinessIDs_Batch_CPP(_SP.GetWorld(), AttrEnum)
  else
    _SP.Logger.LogError("s_CSM_BC_BattleVerifyReport:RegisterBattleVerifyReport() DataEnumTypeConfig.Attr_Enum is nil")
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BATTLE_VERIFY_SWITCH_QUERY_REQ, {}, false)
end

function s_CSM_BC_BattleVerifyReport:UnRegisterBattleVerifyReport()
  if self.HandleID_OnSegmentReady then
    _SP.CppEventCenter:UnRegisterCppEvent(self.HandleID_OnSegmentReady)
    self.HandleID_OnSegmentReady = nil
  end
  if self.OnAckNetHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnAckNetHandle)
    self.OnAckNetHandle = nil
  end
  if self.SwitchQueryRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.SwitchQueryRspHandle)
    self.SwitchQueryRspHandle = nil
  end
  if self.SwitchNtfHandle then
    _SP.NetWork:UnRegisterNetHandler(self.SwitchNtfHandle)
    self.SwitchNtfHandle = nil
  end
  if self.OnEnterBattleNetHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnEnterBattleNetHandle)
    self.OnEnterBattleNetHandle = nil
  end
  if self.OnLeaveBattleNetHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnLeaveBattleNetHandle)
    self.OnLeaveBattleNetHandle = nil
  end
  self:ResetLeaveVerifyRetry()
  self:ClearCachedLeaveBattleReq()
  self:DropPendingLeaveFlush("UnRegister")
  self.LogFlushStates = nil
  if self.OnNetEstablishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnNetEstablishHandle)
    self.OnNetEstablishHandle = nil
  end
  if self.OnNetDisconnectHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnNetDisconnectHandle)
    self.OnNetDisconnectHandle = nil
  end
  local reporter = self:GetValidReporter()
  if reporter then
    reporter:SetNetConnected(false)
  end
  self.Reporter = nil
  self.Recorder = nil
  self.AttackSystem = nil
end

function s_CSM_BC_BattleVerifyReport:GetValidReporter()
  local reporter = self.Reporter
  if nil ~= reporter and UE.UObject.IsValid(reporter) then
    return reporter
  end
  self.Reporter = nil
  return nil
end

function s_CSM_BC_BattleVerifyReport:EnsureLeaveVerifyRetryTicker()
  if self.LeaveVerifyRetryTickHandle == nil and nil ~= _SP.LuaCoreTicker then
    self.LeaveVerifyRetryTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnLeaveVerifyRetryTick)
  end
  return self.LeaveVerifyRetryTickHandle ~= nil
end

function s_CSM_BC_BattleVerifyReport:StopLeaveVerifyRetryTicker()
  if self.LeaveVerifyRetryTickHandle ~= nil then
    if nil ~= _SP.LuaCoreTicker then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.LeaveVerifyRetryTickHandle)
    end
    self.LeaveVerifyRetryTickHandle = nil
  end
end

function s_CSM_BC_BattleVerifyReport:ClearCachedLeaveBattleReq()
  self.CachedLeaveBattleUID = 0
  self.CachedLeaveBattleBody = nil
end

function s_CSM_BC_BattleVerifyReport:HasPendingCachedLeaveBattleReq(battleUid)
  return nil ~= battleUid and 0 ~= battleUid and self.CachedLeaveBattleUID == battleUid and type(self.CachedLeaveBattleBody) == "table" and (self.CachedLeaveBattleBody.battle_uid or 0) == battleUid
end

function s_CSM_BC_BattleVerifyReport:WillRetryLeaveBattleForVerify(msg)
  if type(msg) ~= "table" then
    return false
  end
  if not IsBattleVerifyLogMissingRet(msg.ret) then
    return false
  end
  local extraInfo = msg.extra_info
  local rebornMapId = extraInfo and tonumber(extraInfo.reborn_map_id) or 0
  local rebornSavePoint = extraInfo and tonumber(extraInfo.reborn_savepoint) or 0
  if rebornMapId > 0 and rebornSavePoint > 0 then
    return false
  end
  local uid = msg.battle_uid or 0
  if not self:HasPendingCachedLeaveBattleReq(uid) then
    return false
  end
  if self:GetValidReporter() == nil then
    return false
  end
  if nil == self.LeaveVerifyRetryTickHandle and nil == _SP.LuaCoreTicker then
    return false
  end
  if self.LeaveVerifyRetryUID == uid and (self.LeaveVerifyRetryCount or 0) >= LEAVE_VERIFY_MISSING_MAX_RETRIES then
    return false
  end
  return true
end

function s_CSM_BC_BattleVerifyReport:ResetLeaveVerifyRetry()
  self.LeaveVerifyRetryUID = 0
  self.LeaveVerifyRetryRemaining = 0
  self.LeaveVerifyRetryCount = 0
  self:StopLeaveVerifyRetryTicker()
  local reporter = self:GetValidReporter()
  if reporter then
    reporter:SetLeaveVerifyHoldBattleUid(0)
  end
end

function s_CSM_BC_BattleVerifyReport:CacheLeaveBattleReq(body)
  local net = _SP.NetWork
  if not (nil ~= net and net:IsNetMode()) or net.Established and net.IsStandAlone then
    return
  end
  if type(body) ~= "table" then
    return
  end
  local uid = body.battle_uid or 0
  if 0 == uid then
    return
  end
  if 0 ~= self.LeaveVerifyRetryUID and self.LeaveVerifyRetryUID ~= uid then
    self:ResetLeaveVerifyRetry()
  end
  self.CachedLeaveBattleUID = uid
  self.CachedLeaveBattleBody = _SP.DeepCopyTable(body, {})
end

function s_CSM_BC_BattleVerifyReport:ScheduleLeaveVerifyRetry(battleUid, retCode)
  local uid = battleUid or 0
  if not self:HasPendingCachedLeaveBattleReq(uid) then
    if self.LeaveVerifyRetryUID == uid then
      self:ResetLeaveVerifyRetry()
    end
    return
  end
  if self.LeaveVerifyRetryUID ~= uid then
    self.LeaveVerifyRetryUID = uid
    self.LeaveVerifyRetryCount = 0
  end
  if (self.LeaveVerifyRetryCount or 0) < LEAVE_VERIFY_MISSING_MAX_RETRIES then
    local reporter = self:GetValidReporter()
    if nil == reporter then
      local retries = self.LeaveVerifyRetryCount or 0
      self:ResetLeaveVerifyRetry()
      self:ClearCachedLeaveBattleReq()
      _SP.Logger.LogError("[VerifyReport] OnLeaveBattle battle_uid=%s ret=%s action=AbortLeaveRetry retries=%d/%d reason=ReporterUnavailable", tostring(uid), tostring(retCode), retries, LEAVE_VERIFY_MISSING_MAX_RETRIES)
      return
    end
    local delay = 0 == (self.LeaveVerifyRetryCount or 0) and LEAVE_VERIFY_FIRST_RETRY_DELAY or LEAVE_VERIFY_MISSING_RETRY_INTERVAL
    self.LeaveVerifyRetryRemaining = delay
    if not self:EnsureLeaveVerifyRetryTicker() then
      local retries = self.LeaveVerifyRetryCount or 0
      self:ResetLeaveVerifyRetry()
      self:ClearCachedLeaveBattleReq()
      _SP.Logger.LogError("[VerifyReport] OnLeaveBattle battle_uid=%s ret=%s action=AbortLeaveRetry retries=%d/%d reason=RetryTickerUnavailable", tostring(uid), tostring(retCode), retries, LEAVE_VERIFY_MISSING_MAX_RETRIES)
      return
    end
    reporter:SetLeaveVerifyHoldBattleUid(uid)
    _SP.Logger.LogWarn("[VerifyReport] OnLeaveBattle battle_uid=%s ret=%s action=ScheduleLeaveRetry nextAttempt=%d/%d delay=%.2fs", tostring(uid), tostring(retCode), (self.LeaveVerifyRetryCount or 0) + 1, LEAVE_VERIFY_MISSING_MAX_RETRIES, delay)
  else
    local retries = self.LeaveVerifyRetryCount or 0
    self:ResetLeaveVerifyRetry()
    self:ClearCachedLeaveBattleReq()
    _SP.Logger.LogWarn("[VerifyReport] OnLeaveBattle battle_uid=%s ret=%s action=ExhaustedLeaveRetry retries=%d/%d", tostring(uid), tostring(retCode), retries, LEAVE_VERIFY_MISSING_MAX_RETRIES)
  end
end

function s_CSM_BC_BattleVerifyReport:OnLeaveVerifyRetryTick(deltaSeconds)
  if (self.LeaveVerifyRetryRemaining or 0) <= 0 then
    self:StopLeaveVerifyRetryTicker()
    return
  end
  local uid = self.LeaveVerifyRetryUID or 0
  if not self:HasPendingCachedLeaveBattleReq(uid) then
    self:ResetLeaveVerifyRetry()
    return
  end
  local reporter = self:GetValidReporter()
  if nil == reporter then
    self:ResetLeaveVerifyRetry()
    return
  end
  if reporter:IsMapEntryReportPaused() or reporter:IsNetDisconnectReportPaused() then
    return
  end
  local reportMsgInfo = _SP.MsgInfo and _SP.MsgInfo.MsgType and _SP.MsgInfo.MsgType.CS_BATTLE_LOG_REPORT
  local leaveMsgInfo = _SP.MsgInfo and _SP.MsgInfo.MsgType and _SP.MsgInfo.MsgType.CS_LEAVE_BATTLE
  if not IsVerifySocketReady(reportMsgInfo, false) or not IsVerifySocketReady(leaveMsgInfo, false) then
    return
  end
  self.LeaveVerifyRetryRemaining = self.LeaveVerifyRetryRemaining - (deltaSeconds or 0)
  if self.LeaveVerifyRetryRemaining > 0 then
    return
  end
  self.LeaveVerifyRetryRemaining = 0
  self:StopLeaveVerifyRetryTicker()
  self.LeaveVerifyRetryCount = (self.LeaveVerifyRetryCount or 0) + 1
  local bSentFirstVerifySeg = false
  if reporter:IsReportEnabled() then
    local seg1Body, seg1Token = UE.USPBattleVerifyReporter.AcquireFirstSegmentForLeaveRetry_CPP(_SP.GetWorld(), uid)
    if nil ~= seg1Body and nil ~= seg1Token and 0 ~= seg1Token then
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BATTLE_LOG_REPORT, seg1Body, false)
      UE.USPBattleVerifyReporter.CompleteSegmentSend_CPP(_SP.GetWorld(), seg1Token, true)
      self:RecordSegmentSent(seg1Body)
      bSentFirstVerifySeg = true
    end
  end
  reporter:SetLeaveVerifyHoldBattleUid(0)
  local leaveBody = self.CachedLeaveBattleBody
  _SP.Logger.LogWarn("[VerifyReport] RetryLeaveBattle battle_uid=%s attempt=%d/%d sentFirstVerifySeg=%s battleType=%s", tostring(uid), self.LeaveVerifyRetryCount, LEAVE_VERIFY_MISSING_MAX_RETRIES, tostring(bSentFirstVerifySeg), tostring(leaveBody and leaveBody.battle_type))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LEAVE_BATTLE, leaveBody, false)
end

function s_CSM_BC_BattleVerifyReport:OnLeaveBattle(msg)
  if nil == msg then
    return
  end
  local uid = msg.battle_uid or 0
  local ret = msg.ret
  local extraInfo = msg.extra_info
  local rebornMapId = extraInfo and tonumber(extraInfo.reborn_map_id) or 0
  local rebornSavePoint = extraInfo and tonumber(extraInfo.reborn_savepoint) or 0
  local bHasRebornInfo = rebornMapId > 0 and rebornSavePoint > 0
  if not IsBattleVerifyLogMissingRet(ret) or bHasRebornInfo then
    if 0 == uid or self.LeaveVerifyRetryUID == uid then
      self:ResetLeaveVerifyRetry()
    end
    if 0 == uid or self.CachedLeaveBattleUID == uid then
      self:ClearCachedLeaveBattleReq()
    end
    return
  end
  self:ScheduleLeaveVerifyRetry(uid, ret)
end

function s_CSM_BC_BattleVerifyReport:GetLogFlushState(battleUid, bCreate)
  if nil == battleUid or 0 == battleUid then
    return nil
  end
  local states = self.LogFlushStates
  if nil == states then
    return nil
  end
  local state = states[battleUid]
  if nil == state and bCreate then
    state = {
      acked = {},
      ackedContig = 0,
      finalSeg = 0,
      brokenRet = nil,
      sendEpoch = 0,
      sendCursor = 0,
      leaveSentReason = nil
    }
    states[battleUid] = state
  end
  return state
end

function s_CSM_BC_BattleVerifyReport:PruneLogFlushStates(keepUid)
  local states = self.LogFlushStates
  if nil == states then
    return
  end
  local pendingUid = self.PendingLeaveFlush and self.PendingLeaveFlush.uid
  for uid in pairs(states) do
    if uid ~= keepUid and uid ~= pendingUid then
      states[uid] = nil
    end
  end
end

function s_CSM_BC_BattleVerifyReport:RecordSegmentSent(body)
  local segmentId = body and body.segment_id or 0
  local battleUid = body and body.battle_uid or 0
  local state = self:GetLogFlushState(battleUid, true)
  if nil == state or 0 == segmentId then
    return
  end
  SyncSendCursor(state)
  if segmentId == state.sendCursor + 1 then
    state.sendCursor = segmentId
    SyncSendCursor(state)
  end
  if IsFinalSegmentBody(body) and state.finalSeg ~= segmentId then
    state.finalSeg = segmentId
    _SP.Logger.LogFormat("[VerifyReport] LeaveFlush final segment sent battle_uid=%s segment=%d acked_contig=%d send_cursor=%d", tostring(battleUid), segmentId, state.ackedContig, state.sendCursor)
  end
  local pending = self.PendingLeaveFlush
  if nil ~= pending and pending.uid == battleUid then
    self:TryFlushPendingLeaveBattle()
  end
end

function s_CSM_BC_BattleVerifyReport:OnLeaveFlushSegmentAck(battleUid, segmentId, bAcked, ret)
  local state = self:GetLogFlushState(battleUid, true)
  if nil == state or 0 == segmentId then
    return
  end
  if bAcked then
    if segmentId > state.ackedContig then
      state.acked[segmentId] = true
      local contig = state.ackedContig
      while state.acked[contig + 1] do
        contig = contig + 1
        state.acked[contig] = nil
      end
      state.ackedContig = contig
    end
  elseif nil == state.brokenRet then
    state.brokenRet = ret
  end
  local pending = self.PendingLeaveFlush
  if nil ~= pending and pending.uid == battleUid then
    self:TryFlushPendingLeaveBattle()
  end
end

function s_CSM_BC_BattleVerifyReport:OnLeaveFlushSegmentRejected(battleUid, segmentId, ret)
  local state = self:GetLogFlushState(battleUid, false)
  if nil == state or segmentId <= state.ackedContig then
    return
  end
  SyncSendCursor(state)
  if segmentId <= state.sendCursor then
    state.sendCursor = segmentId - 1
  end
  if nil ~= state.leaveSentReason then
    _SP.Logger.LogWarn("[VerifyReport] LeaveFlush segment rejected after leave sent battle_uid=%s segment=%d ret=%d leave_reason=%s final_seg=%d acked_contig=%d", tostring(battleUid), segmentId, ret, state.leaveSentReason, state.finalSeg, state.ackedContig)
  end
end

function s_CSM_BC_BattleVerifyReport:GetLogFlushReadyReason(state)
  if nil == state then
    return nil
  end
  if IsLogFlushComplete(state) then
    return "Complete"
  end
  if nil ~= state.brokenRet then
    return "LogBroken"
  end
  if state.finalSeg <= 0 then
    return nil
  end
  SyncSendCursor(state)
  if state.sendCursor < state.finalSeg then
    return nil
  end
  local reporter = self:GetValidReporter()
  if nil == reporter or reporter:IsNetDisconnectReportPaused() then
    return nil
  end
  local leaveMsgInfo = _SP.MsgInfo and _SP.MsgInfo.MsgType and _SP.MsgInfo.MsgType.CS_LEAVE_BATTLE
  if not IsVerifySocketReady(leaveMsgInfo, false) then
    return nil
  end
  return "SentInOrder"
end

function s_CSM_BC_BattleVerifyReport:TryFlushPendingLeaveBattle()
  local pending = self.PendingLeaveFlush
  if nil == pending then
    return false
  end
  local reason = self:GetLogFlushReadyReason(self:GetLogFlushState(pending.uid, false))
  if nil == reason then
    return false
  end
  self:FlushPendingLeaveBattle(reason)
  return true
end

function s_CSM_BC_BattleVerifyReport:EnsureLeaveLogFlushTicker()
  if self.LeaveLogFlushTickHandle == nil and nil ~= _SP.LuaCoreTicker then
    self.LeaveLogFlushTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnLeaveLogFlushTick)
  end
  return self.LeaveLogFlushTickHandle ~= nil
end

function s_CSM_BC_BattleVerifyReport:StopLeaveLogFlushTicker()
  if self.LeaveLogFlushTickHandle ~= nil then
    if nil ~= _SP.LuaCoreTicker then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.LeaveLogFlushTickHandle)
    end
    self.LeaveLogFlushTickHandle = nil
  end
end

function s_CSM_BC_BattleVerifyReport:SendLeaveBattleNow(body, reason, waited)
  local uid = body.battle_uid or 0
  local state = self:GetLogFlushState(uid, false)
  local format = "[VerifyReport] LeaveFlush send battle_uid=%s reason=%s final_seg=%d acked_contig=%d send_cursor=%d broken_ret=%s waited=%.2fs battleType=%s"
  local finalSeg = state and state.finalSeg or 0
  local ackedContig = state and state.ackedContig or 0
  local sendCursor = state and state.sendCursor or 0
  local brokenRet = tostring(state and state.brokenRet)
  if "Complete" == reason or "SentInOrder" == reason or "ReportDisabled" == reason then
    _SP.Logger.LogFormat(format, tostring(uid), reason, finalSeg, ackedContig, sendCursor, brokenRet, waited or 0, tostring(body.battle_type))
  else
    _SP.Logger.LogWarn(format, tostring(uid), reason, finalSeg, ackedContig, sendCursor, brokenRet, waited or 0, tostring(body.battle_type))
  end
  if nil ~= state then
    state.leaveSentReason = reason
  end
  self:CacheLeaveBattleReq(body)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LEAVE_BATTLE, body, false)
end

function s_CSM_BC_BattleVerifyReport:FlushPendingLeaveBattle(reason)
  local pending = self.PendingLeaveFlush
  if nil == pending then
    return
  end
  self.PendingLeaveFlush = nil
  self:StopLeaveLogFlushTicker()
  self:SendLeaveBattleNow(pending.body, reason, pending.waited)
end

function s_CSM_BC_BattleVerifyReport:DropPendingLeaveFlush(reason)
  local pending = self.PendingLeaveFlush
  self.PendingLeaveFlush = nil
  self:StopLeaveLogFlushTicker()
  if nil ~= pending and nil ~= reason then
    _SP.Logger.LogWarn("[VerifyReport] LeaveFlush drop battle_uid=%s reason=%s waited=%.2fs", tostring(pending.uid), tostring(reason), pending.waited or 0)
  end
end

function s_CSM_BC_BattleVerifyReport:SendLeaveBattleAfterLogFlush(body)
  if type(body) ~= "table" then
    return false
  end
  local uid = body.battle_uid or 0
  local pending = self.PendingLeaveFlush
  if nil ~= pending and pending.uid ~= uid then
    self:DropPendingLeaveFlush("SupersededByBattle_" .. tostring(uid))
    pending = nil
  end
  local reporter = self:GetValidReporter()
  local state = self:GetLogFlushState(uid, false)
  local sendReason
  if 0 == uid then
    sendReason = "NoBattleUid"
  elseif nil == reporter then
    sendReason = "ReporterUnavailable"
  elseif not reporter:IsReportEnabled() then
    sendReason = "ReportDisabled"
  else
    sendReason = self:GetLogFlushReadyReason(state)
  end
  if nil ~= sendReason then
    local waited = pending and pending.waited or 0
    self:DropPendingLeaveFlush(nil)
    self:SendLeaveBattleNow(body, sendReason, waited)
    return true
  end
  if nil ~= pending then
    pending.body = body
    _SP.Logger.LogFormat("[VerifyReport] LeaveFlush wait refreshed battle_uid=%s waited=%.2fs", tostring(uid), pending.waited)
    return true
  end
  if not self:EnsureLeaveLogFlushTicker() then
    self:SendLeaveBattleNow(body, "TickerUnavailable", 0)
    return true
  end
  self.PendingLeaveFlush = {
    uid = uid,
    body = body,
    waited = 0
  }
  _SP.Logger.LogFormat("[VerifyReport] LeaveFlush wait battle_uid=%s final_seg=%d acked_contig=%d send_cursor=%d timeout=%.1fs battleType=%s", tostring(uid), state and state.finalSeg or 0, state and state.ackedContig or 0, state and state.sendCursor or 0, LEAVE_LOG_FLUSH_TIMEOUT, tostring(body.battle_type))
  return true
end

function s_CSM_BC_BattleVerifyReport:OnLeaveLogFlushTick(deltaSeconds)
  local pending = self.PendingLeaveFlush
  if nil == pending then
    self:StopLeaveLogFlushTicker()
    return
  end
  if self:TryFlushPendingLeaveBattle() then
    return
  end
  local reporter = self:GetValidReporter()
  if nil == reporter then
    self:FlushPendingLeaveBattle("ReporterUnavailable")
    return
  end
  if not reporter:IsReportEnabled() then
    self:FlushPendingLeaveBattle("ReportDisabled")
    return
  end
  if reporter:IsMapEntryReportPaused() or reporter:IsNetDisconnectReportPaused() then
    return
  end
  pending.waited = pending.waited + (deltaSeconds or 0)
  if pending.waited >= LEAVE_LOG_FLUSH_TIMEOUT then
    self:FlushPendingLeaveBattle("Timeout")
  end
end

function s_CSM_BC_BattleVerifyReport:OnNetEstablished()
  BumpConnectionEpoch()
  local reporter = self:GetValidReporter()
  if reporter then
    reporter:SetLeaveVerifyHoldBattleUid(0)
  end
  if 0 ~= self.LeaveVerifyRetryUID and self:HasPendingCachedLeaveBattleReq(self.LeaveVerifyRetryUID) then
    self.LeaveVerifyRetryRemaining = LEAVE_VERIFY_MISSING_RETRY_INTERVAL
    self:EnsureLeaveVerifyRetryTicker()
  elseif 0 ~= self.LeaveVerifyRetryUID then
    self:ResetLeaveVerifyRetry()
  end
  if reporter then
    reporter:SetNetConnected(true)
    if mapObserver then
      mapObserver.netDisconnected = false
      SyncNetDisconnectPause(mapObserver, "SubModuleOnEstablish", true, reporter)
    end
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BATTLE_VERIFY_SWITCH_QUERY_REQ, {}, false)
end

function s_CSM_BC_BattleVerifyReport:OnSwitchQueryRsp(msg)
  if nil == msg then
    return
  end
  _SP.Logger.LogFormat("[VerifyReport] OnSwitchQueryRsp: report_enabled=%s", tostring(msg.report_enabled))
  local reporter = self:GetValidReporter()
  if reporter then
    reporter:SetServerReportEnabled(msg.report_enabled == true)
  end
end

function s_CSM_BC_BattleVerifyReport:OnSwitchNtf(msg)
  if nil == msg then
    return
  end
  _SP.Logger.LogFormat("[VerifyReport] OnSwitchNtf: report_enabled=%s", tostring(msg.report_enabled))
  local reporter = self:GetValidReporter()
  if reporter then
    reporter:SetServerReportEnabled(msg.report_enabled == true)
  end
end

function s_CSM_BC_BattleVerifyReport:OnNetDisconnected()
  BumpConnectionEpoch()
  local reporter = self:GetValidReporter()
  if reporter then
    reporter:SetNetConnected(false)
    local net = _SP.NetWork
    if mapObserver and net and net:IsNetMode() then
      mapObserver.netDisconnected = true
      SyncNetDisconnectPause(mapObserver, "SubModuleDisConnected", false, reporter)
    end
  end
end

function s_CSM_BC_BattleVerifyReport:OnEnterBattle(msg)
  if nil == msg or 0 ~= msg.ret then
    return
  end
  local battleUid = msg.battle_uid
  if nil ~= battleUid and 0 ~= battleUid then
    if 0 ~= self.CachedLeaveBattleUID and self.CachedLeaveBattleUID ~= battleUid then
      self:ClearCachedLeaveBattleReq()
    end
    if 0 ~= self.LeaveVerifyRetryUID and self.LeaveVerifyRetryUID ~= battleUid then
      self:ResetLeaveVerifyRetry()
    end
    if nil ~= self.PendingLeaveFlush and self.PendingLeaveFlush.uid ~= battleUid then
      self:DropPendingLeaveFlush("NewBattleEntered_" .. tostring(battleUid))
    end
    self:PruneLogFlushStates(battleUid)
    if nil == self.Recorder then
      self.Recorder = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleRecorder.StaticClass())
    end
    if nil ~= self.Recorder then
      _SP.Logger.LogFormat("[VerifyReport] OnEnterBattle: server battle_uid=%s -> Recorder:SetServerBattleUID", tostring(battleUid))
      self.Recorder:SetServerBattleUID(battleUid)
    else
      _SP.Logger.LogError("[VerifyReport] OnEnterBattle: Recorder is nil, battle_uid injection failed")
    end
  end
  local randomSeed = msg.random_seed
  if nil ~= randomSeed then
    if nil == self.AttackSystem then
      self.AttackSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAttackSystem.StaticClass())
    end
    if nil ~= self.AttackSystem then
      _SP.Logger.LogFormat("[VerifyReport] OnEnterBattle: server random_seed=%s -> AttackSystem:SetServerBattleRandomSeed", tostring(randomSeed))
      self.AttackSystem:SetServerBattleRandomSeed(randomSeed)
    else
      _SP.Logger.LogError("[VerifyReport] OnEnterBattle: AttackSystem is nil, random_seed injection failed")
    end
  end
end

function s_CSM_BC_BattleVerifyReport:OnSegmentReady(DispatchToken)
  self:SendSegment(DispatchToken)
end

function s_CSM_BC_BattleVerifyReport:LogSendTrace(Format, ...)
end

function s_CSM_BC_BattleVerifyReport:SendSegment(DispatchToken)
  local reporter = self:GetValidReporter()
  if nil == reporter then
    UE.USPBattleVerifyReporter.CompleteSegmentSend_CPP(_SP.GetWorld(), DispatchToken, false)
    return
  end
  if not reporter:IsReportEnabled() then
    UE.USPBattleVerifyReporter.CompleteSegmentSend_CPP(_SP.GetWorld(), DispatchToken, false)
    return
  end
  if reporter:IsMapEntryReportPaused() then
    UE.USPBattleVerifyReporter.CompleteSegmentSend_CPP(_SP.GetWorld(), DispatchToken, false)
    return
  end
  if reporter:IsNetDisconnectReportPaused() then
    UE.USPBattleVerifyReporter.CompleteSegmentSend_CPP(_SP.GetWorld(), DispatchToken, false)
    return
  end
  local msgInfo = _SP.MsgInfo and _SP.MsgInfo.MsgType and _SP.MsgInfo.MsgType.CS_BATTLE_LOG_REPORT
  local bSocketReady, skipReason = IsVerifySocketReady(msgInfo, true)
  if not bSocketReady then
    UE.USPBattleVerifyReporter.CompleteSegmentSend_CPP(_SP.GetWorld(), DispatchToken, false)
    return
  end
  local body = UE.USPBattleVerifyReporter.BuildSegmentBody_CPP(_SP.GetWorld(), DispatchToken)
  if nil == body or nil == body.segment_id or 0 == body.segment_id then
    UE.USPBattleVerifyReporter.CompleteSegmentSend_CPP(_SP.GetWorld(), DispatchToken, false)
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BATTLE_LOG_REPORT, body, false)
  UE.USPBattleVerifyReporter.CompleteSegmentSend_CPP(_SP.GetWorld(), DispatchToken, true)
  self:RecordSegmentSent(body)
end

local VERIFY_ERROR_CODES = {
  [6100] = "NOT_RUNNING",
  [6101] = "BATTLE_UID_MISMATCH",
  [6102] = "SEGMENT_ID_INVALID",
  [6103] = "SEGMENT_OUT_OF_ORDER",
  [6104] = "FRAME_RANGE_INVALID",
  [6105] = "EVENT_TYPE_INVALID",
  [6106] = "EVENTS_OVERSIZE",
  [6107] = "DB_WRITE_FAILED",
  [6108] = "SEGMENT_DUPLICATE",
  [6109] = "EVENT_PAYLOAD_OVERSIZE",
  [6110] = "STATE_ACTOR_OVERSIZE",
  [6111] = "STATE_ATTRIB_OVERSIZE",
  [6112] = "REPORT_DISABLED",
  [6113] = "LOG_MISSING"
}

function s_CSM_BC_BattleVerifyReport:OnReportAck(msg)
  if nil == msg then
    return
  end
  local battleUid = msg.battle_uid or 0
  local segmentId = msg.segment_id or 0
  local ret = msg.ret or -1
  if 0 == battleUid then
    _SP.Logger.LogWarn("[VerifyReport] OnReportAck battle_uid=0 segment=%d ret=%d action=KeepPending reason=MissingBattleUID", segmentId, ret)
    return
  end
  local textCode = _SP.MsgEnum and _SP.MsgEnum.EnmTextCode
  local bAckedOk = 0 == ret or nil ~= textCode and ret == textCode.ENM_TEXT_BATTLE_VERIFY_SEGMENT_DUPLICATE
  if bAckedOk and self.LeaveVerifyRetryUID == battleUid and (self.LeaveVerifyRetryRemaining or 0) > LEAVE_VERIFY_ACK_FAST_RETRY_DELAY and self:HasPendingCachedLeaveBattleReq(battleUid) then
    self.LeaveVerifyRetryRemaining = LEAVE_VERIFY_ACK_FAST_RETRY_DELAY
    self:EnsureLeaveVerifyRetryTicker()
    _SP.Logger.LogFormat("[VerifyReport] OnReportAck fast-track pending CS_LEAVE_BATTLE retry battle_uid=%s segment=%d ret=%d", tostring(battleUid), segmentId, ret)
  end
  local reporter = self:GetValidReporter()
  if 0 == ret then
    _SP.Logger.LogFormat("[VerifyReport] OnReportAck battle_uid=%s segment=%d ret=0 action=AckAndRemove", tostring(battleUid), segmentId)
  else
    local desc = VERIFY_ERROR_CODES[ret] or "UNKNOWN"
    local bKeepPending = nil ~= textCode and (ret == textCode.ENM_TEXT_BATTLE_VERIFY_SEGMENT_OUT_OF_ORDER or ret == textCode.ENM_TEXT_BATTLE_VERIFY_DB_WRITE_FAILED)
    local bReportDisabled = nil ~= textCode and ret == textCode.ENM_TEXT_BATTLE_VERIFY_REPORT_DISABLED
    local action = "AckAndRemove"
    if bKeepPending then
      action = "KeepPendingForRetry"
    elseif bReportDisabled then
      action = "DisableTransportThenAck"
    end
    _SP.Logger.LogWarn("[VerifyReport] OnReportAck battle_uid=%s segment=%d ret=%d error=%s action=%s", tostring(battleUid), segmentId, ret, desc, action)
    if bKeepPending then
      self:OnLeaveFlushSegmentRejected(battleUid, segmentId, ret)
      return
    end
    if bReportDisabled and reporter then
      reporter:SetServerReportEnabled(false)
    end
  end
  if reporter and 0 ~= battleUid then
    reporter:AckSegment(battleUid, segmentId)
  end
  self:OnLeaveFlushSegmentAck(battleUid, segmentId, bAckedOk, ret)
end

return s_CSM_BC_BattleVerifyReport
