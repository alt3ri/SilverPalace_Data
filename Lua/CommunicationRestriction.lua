local CommunicationRestriction = {}
CommunicationRestriction.NotImplementedCode = -10003
local MaxInt32 = 2147483647
local BridgeStateKey = "__SP_PS5_COMMUNICATION_RESTRICTION_STATE"
local BridgeState = rawget(_G, BridgeStateKey)
if type(BridgeState) ~= "table" then
  BridgeState = {
    NextRequestId = 0,
    RequestCallbacks = {},
    EventId = nil
  }
  rawset(_G, BridgeStateKey, BridgeState)
end
BridgeState.NextRequestId = tonumber(BridgeState.NextRequestId) or 0
BridgeState.RequestCallbacks = "table" == type(BridgeState.RequestCallbacks) and BridgeState.RequestCallbacks or {}

local function AllocateRequestId()
  repeat
    BridgeState.NextRequestId = BridgeState.NextRequestId + 1
    if BridgeState.NextRequestId > MaxInt32 then
      BridgeState.NextRequestId = 1
    end
  until BridgeState.RequestCallbacks[BridgeState.NextRequestId] == nil
  return BridgeState.NextRequestId
end

local function AssertCallback(Callback)
  if type(Callback) ~= "function" then
    _SP.Logger.LogWarn("CommunicationRestriction: Callback must be a function, got %s", type(Callback))
    return false
  end
  return true
end

local function GetNativeBridge()
  if UE == nil or nil == UE.UPSNpWebApiBridge then
    return nil
  end
  return UE.UPSNpWebApiBridge
end

function CommunicationRestriction:OnNativeResponse(RequestId, Status, bRestricted, ErrorCode)
  local Callback = BridgeState.RequestCallbacks[RequestId]
  if nil == Callback then
    return
  end
  BridgeState.RequestCallbacks[RequestId] = nil
  Callback(Status, bRestricted, ErrorCode, RequestId)
end

local function EnsureEventBinding()
  if BridgeState.EventId ~= nil then
    return true
  end
  local EventCenter = _SP.ThirdPartyCppEventCenter
  local EventEnum = UE and UE.EThirdPartyLuaEvent
  if nil == EventCenter or nil == EventEnum or nil == EventEnum.OnCommunicationRestrictionStatusResponded then
    _SP.Logger.LogWarn("CommunicationRestriction: native event bridge is unavailable")
    return false
  end
  local EventId = EventCenter:RegisterCppEvent(EventEnum.OnCommunicationRestrictionStatusResponded, CommunicationRestriction, CommunicationRestriction.OnNativeResponse)
  if nil == EventId or EventId <= 0 then
    _SP.Logger.LogWarn("CommunicationRestriction: failed to bind native event")
    return false
  end
  BridgeState.EventId = EventId
  return true
end

function CommunicationRestriction.Initialize()
  return EnsureEventBinding()
end

function CommunicationRestriction.Shutdown()
  local EventCenter = _SP.ThirdPartyCppEventCenter
  if nil ~= EventCenter and nil ~= BridgeState.EventId then
    EventCenter:UnRegisterCppEvent(BridgeState.EventId)
  end
  BridgeState.EventId = nil
  BridgeState.RequestCallbacks = {}
end

function CommunicationRestriction.Query(Callback, bShowRestrictionDialog)
  if nil == bShowRestrictionDialog then
    bShowRestrictionDialog = false
  end
  if type(bShowRestrictionDialog) ~= "boolean" then
    _SP.Logger.LogWarn("CommunicationRestriction: bShowRestrictionDialog must be a boolean, got %s", type(bShowRestrictionDialog))
    return nil
  end
  if not AssertCallback(Callback) then
    return nil
  end
  local RequestId = AllocateRequestId()
  if not EnsureEventBinding() then
    Callback(CommunicationRestriction.NotImplementedCode, false, CommunicationRestriction.NotImplementedCode, RequestId)
    return RequestId
  end
  local Bridge = GetNativeBridge()
  if nil == Bridge or nil == Bridge.QueryCommunicationRestrictionStatus then
    Callback(CommunicationRestriction.NotImplementedCode, false, CommunicationRestriction.NotImplementedCode, RequestId)
    return RequestId
  end
  BridgeState.RequestCallbacks[RequestId] = Callback
  local Started = Bridge.QueryCommunicationRestrictionStatus(RequestId, bShowRestrictionDialog)
  if not Started then
    BridgeState.RequestCallbacks[RequestId] = nil
    Callback(CommunicationRestriction.NotImplementedCode, false, CommunicationRestriction.NotImplementedCode, RequestId)
  end
  return RequestId
end

return CommunicationRestriction
