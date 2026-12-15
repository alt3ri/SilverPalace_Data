local s_CSM_NIR_Manager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local InteractState = _SP.MsgEnum.EnmNpcInteractRecordState
local StartedState = InteractState.ENM_NPC_INTERACT_RECORD_STATE_STARTED
local FinishedState = InteractState.ENM_NPC_INTERACT_RECORD_STATE_FINISHED

function s_CSM_NIR_Manager:OnConstruct(waitingList)
  self.NPCInteractStateMap = {}
  self.PendingInteractStateMap = {}
  self.RequestingStateMap = {}
  self.bInteractRecordDataReady = false
  self.InteractRecordGetDataHandler = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_NPC_INTERACT_RECORD_GET_DATA.cmd, self, self._OnGetDataResponse)
  self.InteractRecordTriggerHandler = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_NPC_INTERACT_RECORD_TRIGGER.cmd, self, self._OnTriggerResponse)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetDisconnectedHandler = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self._OnDisconnected)
  self.NetEstablishedHandler = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnEstablished)
end

function s_CSM_NIR_Manager:OnInitialize(waitingList)
  self.NPCInteractDispatchTableType = _SP.DataManager.DBConfig.TableType.P_NPCInteractDispatchTable
  local FunctionalNPC = self:GetOtherSubModule("FunctionalNPCModule")
  if not FunctionalNPC then
    _SP.Logger.LogWarn("s_CSM_NIR_Manager: FunctionalNPCModule is unavailable")
    return
  end
  self.FunctionalNPCModule = FunctionalNPC
  self.FunctionalNPCEventBindID = FunctionalNPC:RegisterInteractiveStateChange(self, self._OnInteractiveStateChange)
end

function s_CSM_NIR_Manager:OnInitializeNetworkData(waitingList)
  self:_RequestGetData()
end

function s_CSM_NIR_Manager:OnClear(waitingList)
  self.RequestingStateMap = {}
end

function s_CSM_NIR_Manager:OnUnInitialize()
  if self.FunctionalNPCEventBindID ~= nil and self.FunctionalNPCModule then
    self.FunctionalNPCModule:UnregisterInteractiveStateChange(self.FunctionalNPCEventBindID)
  end
  self.FunctionalNPCEventBindID = nil
  self.FunctionalNPCModule = nil
  if self.InteractRecordGetDataHandler then
    _SP.NetWork:UnRegisterNetHandler(self.InteractRecordGetDataHandler)
    self.InteractRecordGetDataHandler = nil
  end
  if self.InteractRecordTriggerHandler then
    _SP.NetWork:UnRegisterNetHandler(self.InteractRecordTriggerHandler)
    self.InteractRecordTriggerHandler = nil
  end
  if self.NetDisconnectedHandler then
    _SP.NetWork:UnRegisterNetHandler(self.NetDisconnectedHandler)
    self.NetDisconnectedHandler = nil
  end
  if self.NetEstablishedHandler then
    _SP.NetWork:UnRegisterNetHandler(self.NetEstablishedHandler)
    self.NetEstablishedHandler = nil
  end
end

function s_CSM_NIR_Manager:_OnInteractiveStateChange(bIsEnter, NPCID)
  if bIsEnter then
    self:_ReportInteractState(NPCID, StartedState)
  else
    self:_ReportInteractState(NPCID, FinishedState)
  end
end

function s_CSM_NIR_Manager:_SendInteractState(NPCID, InteractStateValue)
  local RequestingStates = self.RequestingStateMap[NPCID]
  if not RequestingStates then
    RequestingStates = {}
    self.RequestingStateMap[NPCID] = RequestingStates
  end
  RequestingStates[InteractStateValue] = true
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_NPC_INTERACT_RECORD_TRIGGER, {
    record = {npc_id = NPCID, interact_state = InteractStateValue}
  }, false)
end

function s_CSM_NIR_Manager:_ReportInteractState(NPCID, InteractStateValue)
  if not self:_HasNPCInteractConfig(NPCID) then
    return false
  end
  if not self.bInteractRecordDataReady then
    self.PendingInteractStateMap[NPCID] = InteractStateValue
    return true
  end
  local CurrentState = self.NPCInteractStateMap[NPCID]
  if CurrentState == InteractStateValue then
    return false
  end
  local RequestingStates = self.RequestingStateMap[NPCID]
  if RequestingStates and RequestingStates[InteractStateValue] then
    return false
  end
  self:_SendInteractState(NPCID, InteractStateValue)
  return true
end

function s_CSM_NIR_Manager:_RequestGetData()
  self.bInteractRecordDataReady = false
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_NPC_INTERACT_RECORD_GET_DATA, {}, false)
end

function s_CSM_NIR_Manager:_HasNPCInteractConfig(NPCID)
  return _SP.DataManager:GetTableRowByID(self.NPCInteractDispatchTableType, NPCID) ~= nil
end

function s_CSM_NIR_Manager:_OnGetDataResponse(MsgInfo)
  local Records = MsgInfo.records or {}
  if 0 ~= MsgInfo.result then
    Records = {}
  end
  local NewStateMap = {}
  for _, Record in ipairs(Records) do
    local NPCID = Record.npc_id
    local State = Record.interact_state
    if (State == StartedState or State == FinishedState) and self:_HasNPCInteractConfig(NPCID) then
      NewStateMap[NPCID] = State
    end
  end
  self.NPCInteractStateMap = NewStateMap
  self.bInteractRecordDataReady = true
  local Pending = self.PendingInteractStateMap
  self.PendingInteractStateMap = {}
  for NPCID, State in pairs(Pending) do
    self:_ReportInteractState(NPCID, State)
  end
end

function s_CSM_NIR_Manager:_OnTriggerResponse(MsgInfo)
  local Record = MsgInfo.record
  if not Record then
    _SP.Logger.LogWarn("s_CSM_NIR_Manager:_OnTriggerResponse received response without record, result=%s", tostring(MsgInfo.result))
    return
  end
  if 0 == MsgInfo.result then
    self.NPCInteractStateMap[Record.npc_id] = Record.interact_state
  end
  local RequestingStates = self.RequestingStateMap[Record.npc_id]
  if RequestingStates then
    RequestingStates[Record.interact_state] = nil
    if not next(RequestingStates) then
      self.RequestingStateMap[Record.npc_id] = nil
    end
  end
end

function s_CSM_NIR_Manager:_ResendPendingInteractStates()
  local Requesting = self.RequestingStateMap
  self.RequestingStateMap = {}
  for NPCID, RequestingStates in pairs(Requesting) do
    if RequestingStates[StartedState] then
      self:_SendInteractState(NPCID, StartedState)
    end
    if RequestingStates[FinishedState] then
      self:_SendInteractState(NPCID, FinishedState)
    end
  end
  local Pending = self.PendingInteractStateMap
  self.PendingInteractStateMap = {}
  for NPCID, State in pairs(Pending) do
    self:_ReportInteractState(NPCID, State)
  end
end

function s_CSM_NIR_Manager:_OnDisconnected()
  self.bInteractRecordDataReady = false
end

function s_CSM_NIR_Manager:_OnEstablished()
  if not self.bInteractRecordDataReady then
    self.bInteractRecordDataReady = true
    self:_ResendPendingInteractStates()
  end
end

return s_CSM_NIR_Manager
