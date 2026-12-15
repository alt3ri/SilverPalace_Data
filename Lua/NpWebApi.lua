local NpWebApi = {}
NpWebApi.NotImplementedCode = -10003
local MaxInt32 = 2147483647
local MaxUInt32 = 4294967295
local SupportedMethods = {
  GET = true,
  POST = true,
  PUT = true,
  DELETE = true,
  PATCH = true
}
local BridgeStateKey = "__SP_NP_WEB_API_BRIDGE_STATE"
local BridgeState = rawget(_G, BridgeStateKey)
if type(BridgeState) ~= "table" then
  BridgeState = {
    NextOperationId = 0,
    RequestCallbacks = {},
    PushCallbacks = {},
    ResponseEventId = nil,
    PushEventId = nil
  }
  rawset(_G, BridgeStateKey, BridgeState)
end
BridgeState.NextOperationId = tonumber(BridgeState.NextOperationId) or 0
BridgeState.RequestCallbacks = "table" == type(BridgeState.RequestCallbacks) and BridgeState.RequestCallbacks or {}
BridgeState.PushCallbacks = "table" == type(BridgeState.PushCallbacks) and BridgeState.PushCallbacks or {}

local function AllocateOperationId()
  repeat
    BridgeState.NextOperationId = BridgeState.NextOperationId + 1
    if BridgeState.NextOperationId > MaxInt32 then
      BridgeState.NextOperationId = 1
    end
  until BridgeState.RequestCallbacks[BridgeState.NextOperationId] == nil and nil == BridgeState.PushCallbacks[BridgeState.NextOperationId]
  return BridgeState.NextOperationId
end

local function AssertCallback(Callback)
  if type(Callback) ~= "function" then
    _SP.Logger.LogWarn("NpWebApi: Callback must be a function, got %s", type(Callback))
    return false
  end
  return true
end

local function NormalizeRequest(ApiGroup, Path, Method, Body)
  if type(ApiGroup) ~= "string" or "" == ApiGroup then
    _SP.Logger.LogWarn("NpWebApi: ApiGroup must be a non-empty string, got %s", tostring(ApiGroup))
    return nil
  end
  if type(Path) ~= "string" or "" == Path then
    _SP.Logger.LogWarn("NpWebApi: Path must be a non-empty string, got %s", tostring(Path))
    return nil
  end
  if type(Method) ~= "string" then
    _SP.Logger.LogWarn("NpWebApi: Method must be a string, got %s", type(Method))
    return nil
  end
  local NormalizedMethod = string.upper(Method)
  if not SupportedMethods[NormalizedMethod] then
    _SP.Logger.LogWarn("NpWebApi: Unsupported HTTP method %s", tostring(Method))
    return nil
  end
  if nil == Body then
    Body = ""
  elseif type(Body) ~= "string" then
    _SP.Logger.LogWarn("NpWebApi: Body must be a string or nil, got %s", type(Body))
    return nil
  end
  return NormalizedMethod, Body
end

local function GetNativeBridge()
  if UE == nil or nil == UE.UPSNpWebApiBridge then
    return nil
  end
  return UE.UPSNpWebApiBridge
end

function NpWebApi:OnNativeResponse(RequestId, Code, Json)
  local Callback = BridgeState.RequestCallbacks[RequestId]
  if nil == Callback then
    return
  end
  BridgeState.RequestCallbacks[RequestId] = nil
  Callback(Code, Json, RequestId)
end

function NpWebApi:OnNativePush(RegistrationId, Json)
  local Callback = BridgeState.PushCallbacks[RegistrationId]
  if nil ~= Callback then
    Callback(Json, RegistrationId)
  end
end

local function EnsureEventBindings()
  if BridgeState.ResponseEventId ~= nil and nil ~= BridgeState.PushEventId then
    return true
  end
  local EventCenter = _SP.ThirdPartyCppEventCenter
  local EventEnum = UE and UE.EThirdPartyLuaEvent
  if nil == EventCenter or nil == EventEnum or nil == EventEnum.OnNpWebApiResponded or nil == EventEnum.OnNpWebApiPush then
    _SP.Logger.LogWarn("NpWebApi: native event bridge is unavailable")
    return false
  end
  local NewResponseEventId = EventCenter:RegisterCppEvent(EventEnum.OnNpWebApiResponded, NpWebApi, NpWebApi.OnNativeResponse)
  local NewPushEventId = EventCenter:RegisterCppEvent(EventEnum.OnNpWebApiPush, NpWebApi, NpWebApi.OnNativePush)
  if nil == NewResponseEventId or NewResponseEventId <= 0 or nil == NewPushEventId or NewPushEventId <= 0 then
    if nil ~= NewResponseEventId and NewResponseEventId > 0 then
      EventCenter:UnRegisterCppEvent(NewResponseEventId)
    end
    if nil ~= NewPushEventId and NewPushEventId > 0 then
      EventCenter:UnRegisterCppEvent(NewPushEventId)
    end
    _SP.Logger.LogWarn("NpWebApi: failed to bind native events")
    return false
  end
  BridgeState.ResponseEventId = NewResponseEventId
  BridgeState.PushEventId = NewPushEventId
  return true
end

function NpWebApi.Initialize()
  return EnsureEventBindings()
end

function NpWebApi.Shutdown()
  local EventCenter = _SP.ThirdPartyCppEventCenter
  if nil ~= EventCenter then
    if nil ~= BridgeState.ResponseEventId then
      EventCenter:UnRegisterCppEvent(BridgeState.ResponseEventId)
    end
    if nil ~= BridgeState.PushEventId then
      EventCenter:UnRegisterCppEvent(BridgeState.PushEventId)
    end
  end
  BridgeState.ResponseEventId = nil
  BridgeState.PushEventId = nil
  BridgeState.RequestCallbacks = {}
  BridgeState.PushCallbacks = {}
end

function NpWebApi.Request(ApiGroup, Path, Method, Body, Callback)
  if not AssertCallback(Callback) then
    return nil
  end
  local NormalizedMethod, NormalizedBody = NormalizeRequest(ApiGroup, Path, Method, Body)
  if nil == NormalizedMethod then
    return nil
  end
  local RequestId = AllocateOperationId()
  if not EnsureEventBindings() then
    Callback(NpWebApi.NotImplementedCode, "", RequestId)
    return RequestId
  end
  local Bridge = GetNativeBridge()
  if nil == Bridge or nil == Bridge.HeSDKNpWebApi then
    Callback(NpWebApi.NotImplementedCode, "", RequestId)
    return RequestId
  end
  BridgeState.RequestCallbacks[RequestId] = Callback
  local Started = Bridge.HeSDKNpWebApi(RequestId, ApiGroup, Path, NormalizedMethod, NormalizedBody)
  if not Started then
    BridgeState.RequestCallbacks[RequestId] = nil
    Callback(NpWebApi.NotImplementedCode, "", RequestId)
  end
  return RequestId
end

function NpWebApi.Cancel(RequestId)
  if type(RequestId) ~= "number" or 0 ~= RequestId % 1 then
    _SP.Logger.LogWarn("NpWebApi: RequestId must be an integer, got %s", tostring(RequestId))
    return false
  end
  if BridgeState.RequestCallbacks[RequestId] == nil then
    return false
  end
  BridgeState.RequestCallbacks[RequestId] = nil
  return true
end

function NpWebApi.RegisterPushNotification(NpServiceName, NpServiceLabel, FilterParamsJson, Callback)
  if type(NpServiceName) ~= "string" then
    _SP.Logger.LogWarn("NpWebApi: NpServiceName must be a string, got %s", type(NpServiceName))
    return nil
  end
  if type(NpServiceLabel) ~= "number" or 0 ~= NpServiceLabel % 1 or -1 ~= NpServiceLabel and (NpServiceLabel < 0 or NpServiceLabel > MaxUInt32) then
    _SP.Logger.LogWarn("NpWebApi: NpServiceLabel must be -1 or an unsigned int32, got %s", tostring(NpServiceLabel))
    return nil
  end
  if type(FilterParamsJson) ~= "string" or "" == FilterParamsJson then
    _SP.Logger.LogWarn("NpWebApi: FilterParamsJson must be a non-empty string, got %s", tostring(FilterParamsJson))
    return nil
  end
  if not AssertCallback(Callback) or not EnsureEventBindings() then
    return nil
  end
  local Bridge = GetNativeBridge()
  if nil == Bridge or nil == Bridge.RegisterPushNotification then
    _SP.Logger.LogWarn("NpWebApi: push notification bridge is unavailable")
    return nil
  end
  local RegistrationId = AllocateOperationId()
  BridgeState.PushCallbacks[RegistrationId] = Callback
  local Submitted = Bridge.RegisterPushNotification(RegistrationId, NpServiceName, NpServiceLabel, FilterParamsJson)
  if not Submitted then
    BridgeState.PushCallbacks[RegistrationId] = nil
    return nil
  end
  return RegistrationId
end

return NpWebApi
