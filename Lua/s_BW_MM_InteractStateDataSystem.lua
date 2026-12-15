local s_BW_MM_InteractStateDataSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

local function MakeInteractKey(interactive_type, interactive_inst_id)
  return string.format("%s_%s", tostring(interactive_type), tostring(interactive_inst_id))
end

function s_BW_MM_InteractStateDataSystem:OnConstruct()
  self.InteractStateDataMap = {}
  self.IsDisConnected = false
  self.OnInteractStateUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._PendingUpdateMap = {}
  self.InteractStateDataMapEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_INTERACTSTATE_ALL_DATA_RSP.cmd, self, self.OnRequestAllInteractStateRsp)
  self.UpdateInteractStateDataEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_INTERACTSTATE_UPDATE_RSP.cmd, self, self.OnUpdateInteractStateRsp)
  self:RegisterDisConnected()
end

function s_BW_MM_InteractStateDataSystem:OnInitialize()
end

function s_BW_MM_InteractStateDataSystem:OnUnInitialize()
  if self.InteractStateDataMapEventId then
    _SP.NetWork:UnRegisterNetHandler(self.InteractStateDataMapEventId)
    self.InteractStateDataMapEventId = nil
  end
  if self.UpdateInteractStateDataEventId then
    _SP.NetWork:UnRegisterNetHandler(self.UpdateInteractStateDataEventId)
    self.UpdateInteractStateDataEventId = nil
  end
  if self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
  self.OnInteractStateUpdateDelegate = nil
  self._PendingUpdateMap = {}
end

function s_BW_MM_InteractStateDataSystem:OnInitializeNetworkData(waitingList)
  local netMode = _SP.NetWork:IsNetMode()
  if netMode then
    self.NetDataWaitingHandle = waitingList:RegisterWaitingList("s_BW_MM_InteractStateDataSystem")
    self:Send_RequestAllInteractState()
  end
end

function s_BW_MM_InteractStateDataSystem:SetInteractStateData(interactive_type, interactive_inst_id, interact_state)
  local interactiveData = {
    type = interactive_type,
    inst_id = interactive_inst_id,
    state = interact_state
  }
  self:AddInteractStateData(interactiveData)
  self._PendingUpdateMap[MakeInteractKey(interactive_type, interactive_inst_id)] = interactiveData
  self:Send_UpdateInteractState(interactiveData)
end

function s_BW_MM_InteractStateDataSystem:RegisterOnInteractStateUpdate(luaobject, callback, ...)
  if not self.OnInteractStateUpdateDelegate then
    _SP.Logger.LogWarn("s_BW_MM_InteractStateDataSystem:RegisterOnInteractStateUpdate delegate is nil")
    return nil
  end
  local bindID = self.OnInteractStateUpdateDelegate:Register(luaobject, callback, ...)
  _SP.Logger.LogFormat("s_BW_MM_InteractStateDataSystem:RegisterOnInteractStateUpdate bindID[%s]", tostring(bindID))
  return bindID
end

function s_BW_MM_InteractStateDataSystem:UnRegisterOnInteractStateUpdate(bindID)
  if self.OnInteractStateUpdateDelegate then
    _SP.Logger.LogFormat("s_BW_MM_InteractStateDataSystem:UnRegisterOnInteractStateUpdate bindID[%s]", tostring(bindID))
    self.OnInteractStateUpdateDelegate:UnRegister(bindID)
  end
end

function s_BW_MM_InteractStateDataSystem:_BroadcastInteractStateUpdate(interactiveData)
  self._PendingUpdateMap[MakeInteractKey(interactiveData.type or 0, interactiveData.inst_id or 0)] = nil
  if self.OnInteractStateUpdateDelegate then
    self.OnInteractStateUpdateDelegate:Broadcast(interactiveData)
  end
end

function s_BW_MM_InteractStateDataSystem:_ResendPendingUpdates()
  for key, interactiveData in pairs(self._PendingUpdateMap) do
    _SP.Logger.LogFormat("s_BW_MM_InteractStateDataSystem:_ResendPendingUpdates resend key[%s]", tostring(key))
    self:Send_UpdateInteractState(interactiveData)
  end
end

function s_BW_MM_InteractStateDataSystem:AddInteractStateData(interactiveData)
  local interactive_type = interactiveData.type or 0
  local interactive_inst_id = interactiveData.inst_id or 0
  local interact_state = interactiveData.state or 0
  if not self.InteractStateDataMap[interactive_type] then
    self.InteractStateDataMap[interactive_type] = {}
  end
  self.InteractStateDataMap[interactive_type][interactive_inst_id] = interact_state
end

function s_BW_MM_InteractStateDataSystem:GetInteractStateDataByID(interactive_type, interactive_inst_id)
  if not self.InteractStateDataMap[interactive_type] then
    return nil
  end
  if not self.InteractStateDataMap[interactive_type][interactive_inst_id] then
    return nil
  end
  return self.InteractStateDataMap[interactive_type][interactive_inst_id]
end

function s_BW_MM_InteractStateDataSystem:ClearInteractStateDataByID(interactive_type, interactive_inst_id)
  local InteractiveStateMap = self.InteractStateDataMap[interactive_type]
  if InteractiveStateMap then
    InteractiveStateMap[interactive_inst_id] = nil
  end
  local reqMsg = {type = interactive_type, inst_id = interactive_inst_id}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_INTERACTSTATE_DEL_REQ, reqMsg, false)
end

function s_BW_MM_InteractStateDataSystem:GetAllInteractStateData()
  return self.InteractStateDataMap or {}
end

function s_BW_MM_InteractStateDataSystem:Send_UpdateInteractState(interactiveData)
  local reqMsg = {interact_state = interactiveData}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_INTERACTSTATE_UPDATE_REQ, reqMsg, false)
  _SP.Logger.LogFormat("s_BW_MM_InteractStateDataSystem:Send_UpdateInteractState, interactive_type = %d, interactive_inst_id = %d, interact_state = %d", interactiveData.type, interactiveData.inst_id, interactiveData.state)
end

function s_BW_MM_InteractStateDataSystem:Send_RequestAllInteractState()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_INTERACTSTATE_ALL_DATA_REQ, {}, false)
  _SP.Logger.Log("s_BW_MM_InteractStateDataSystem:Send_RequestAllInteractState")
end

function s_BW_MM_InteractStateDataSystem:OnRequestAllInteractStateRsp(msg)
  _SP.Logger.Log("s_BW_MEM_InteractStateDataSystem:OnRequestAllInteractStateRsp")
  if self.NetDataWaitingHandle then
    self.NetDataWaitingHandle:OnWaitingOver()
  end
  if not msg then
    return
  end
  for _, interactiveData in pairs(msg.interact_states) do
    self:AddInteractStateData(interactiveData)
  end
end

function s_BW_MM_InteractStateDataSystem:OnUpdateInteractStateRsp(msg)
  _SP.Logger.LogFormat("s_BW_MEM_InteractStateDataSystem:OnUpdateInteractStateRsp, result = %d", msg.result)
  if not msg or 0 ~= msg.result then
    return
  end
  if not msg.interact_state then
    return
  end
  local interactiveData = msg.interact_state or {}
  self:AddInteractStateData(interactiveData)
  self:_BroadcastInteractStateUpdate(interactiveData)
end

function s_BW_MM_InteractStateDataSystem:RegisterDisConnected()
  self.IsDisConnected = false
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisConnected)
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablished)
end

function s_BW_MM_InteractStateDataSystem:OnDisConnected()
  self.IsDisConnected = true
  _SP.Logger.Log("s_BW_MM_InteractStateDataSystem:OnDisConnected: IsDisConnected = true.")
end

function s_BW_MM_InteractStateDataSystem:OnEstablished()
  if self.IsDisConnected then
    _SP.Logger.Log("s_BW_MM_InteractStateDataSystem:OnEstablished: ReqInteractState.")
    self.IsDisConnected = false
    self:_ResendPendingUpdates()
  end
end

function s_BW_MM_InteractStateDataSystem:DumpPendingUpdates()
  _SP.Logger.Log("[InteractState] ===== \230\140\130\232\181\183\232\175\183\230\177\130\229\191\171\231\133\167 =====")
  local count = 0
  for key, interactiveData in pairs(self._PendingUpdateMap) do
    count = count + 1
    _SP.Logger.LogFormat("[InteractState]   key=%s | type=%s inst_id=%s state=%s", tostring(key), tostring(interactiveData.type), tostring(interactiveData.inst_id), tostring(interactiveData.state))
  end
  _SP.Logger.LogFormat("[InteractState] ===== \229\133\177 %d \230\157\161\230\140\130\232\181\183 =====", count)
end

function s_BW_MM_InteractStateDataSystem:ResendPendingUpdatesForDebug()
  _SP.Logger.Log("[InteractState] ResendPendingUpdatesForDebug - \230\137\139\229\138\168\233\135\141\229\143\145\230\137\128\230\156\137\230\140\130\232\181\183\232\175\183\230\177\130")
  self:_ResendPendingUpdates()
end

return s_BW_MM_InteractStateDataSystem
