local PlayerGameEventApi = {}

local function NormalizeScalar(Value, FieldName)
  local ValueType = type(Value)
  if "string" == ValueType then
    return Value
  elseif "number" == ValueType then
    return tostring(Value)
  elseif "boolean" == ValueType then
    return Value and "true" or "false"
  end
  return nil, string.format("%s must be a string, number, or boolean", FieldName)
end

local function BuildStringMap(Data, Context)
  if type(Data) ~= "table" then
    return nil, Context .. " must be a table"
  end
  if UE == nil or nil == UE.TMap then
    return nil, Context .. " is unavailable"
  end
  local StringMap = UE.TMap("", "")
  for Key, Value in pairs(Data) do
    if type(Key) ~= "string" then
      return nil, Context .. " keys must be strings"
    end
    if "eventName" ~= Key then
      local NormalizedValue, ErrorMessage = NormalizeScalar(Value, Context .. "." .. Key)
      if nil == NormalizedValue then
        return nil, ErrorMessage
      end
      StringMap:Add(Key, NormalizedValue)
    end
  end
  return StringMap
end

local function IsAvailable(IsBatch)
  if UE == nil or nil == UE.UPlayerGameEventExtension or nil == UE.TMap then
    return false
  end
  if IsBatch then
    return nil ~= UE.UPlayerGameEventExtension.PlayerGameEventList and nil ~= UE.TArray and nil ~= UE.FPlayerGameEventData
  end
  return nil ~= UE.UPlayerGameEventExtension.PlayerGameEvent
end

function PlayerGameEventApi.PlayerGameEvent(EventData)
  if type(EventData) ~= "table" then
    local ErrorMessage = "PlayerGameEvent EventData must be a table"
    _SP.Logger.LogWarn("[HESDKExt] " .. ErrorMessage)
    return false, ErrorMessage
  end
  local EventName = EventData.eventName
  if type(EventName) ~= "string" or "" == EventName then
    local ErrorMessage = "PlayerGameEvent EventData.eventName must be a non-empty string"
    _SP.Logger.LogWarn("[HESDKExt] " .. ErrorMessage)
    return false, ErrorMessage
  end
  if not IsAvailable(false) then
    local ErrorMessage = "PlayerGameEvent is unavailable"
    _SP.Logger.LogWarn("[HESDKExt] " .. ErrorMessage)
    return false, ErrorMessage
  end
  local Data, ErrorMessage = BuildStringMap(EventData, "PlayerGameEvent EventData")
  if nil == Data then
    _SP.Logger.LogWarn("[HESDKExt] " .. ErrorMessage)
    return false, ErrorMessage
  end
  UE.UPlayerGameEventExtension.PlayerGameEvent(EventName, Data)
  return true
end

function PlayerGameEventApi.PlayerGameEventList(EventList)
  if type(EventList) ~= "table" then
    local ErrorMessage = "PlayerGameEventList EventList must be a table"
    _SP.Logger.LogWarn("[HESDKExt] " .. ErrorMessage)
    return false, ErrorMessage
  end
  local EventCount = #EventList
  if 0 == EventCount then
    local ErrorMessage = "PlayerGameEventList EventList must not be empty"
    _SP.Logger.LogWarn("[HESDKExt] " .. ErrorMessage)
    return false, ErrorMessage
  end
  for Key, _ in pairs(EventList) do
    if type(Key) ~= "number" or 0 ~= Key % 1 or Key < 1 or Key > EventCount then
      local ErrorMessage = "PlayerGameEventList EventList must be a contiguous array"
      _SP.Logger.LogWarn("[HESDKExt] " .. ErrorMessage)
      return false, ErrorMessage
    end
  end
  if not IsAvailable(true) then
    local ErrorMessage = "PlayerGameEventList is unavailable"
    _SP.Logger.LogWarn("[HESDKExt] " .. ErrorMessage)
    return false, ErrorMessage
  end
  if UE == nil or nil == UE.TArray or nil == UE.FPlayerGameEventData then
    local ErrorMessage = "PlayerGameEventList native container is unavailable"
    _SP.Logger.LogWarn("[HESDKExt] " .. ErrorMessage)
    return false, ErrorMessage
  end
  local NativeEventList = UE.TArray(UE.FPlayerGameEventData)
  for Index = 1, EventCount do
    local EventData = EventList[Index]
    if type(EventData) ~= "table" then
      local ErrorMessage = string.format("PlayerGameEventList EventList[%d] must be a table", Index)
      _SP.Logger.LogWarn("[HESDKExt] " .. ErrorMessage)
      return false, ErrorMessage
    end
    if "string" ~= type(EventData.eventName) or EventData.eventName == "" then
      local ErrorMessage = string.format("PlayerGameEventList EventList[%d].eventName must be a non-empty string", Index)
      _SP.Logger.LogWarn("[HESDKExt] " .. ErrorMessage)
      return false, ErrorMessage
    end
    local Data, ErrorMessage = BuildStringMap(EventData, string.format("PlayerGameEventList EventList[%d]", Index))
    if nil == Data then
      _SP.Logger.LogWarn("[HESDKExt] " .. ErrorMessage)
      return false, ErrorMessage
    end
    local NativeEvent = UE.FPlayerGameEventData()
    NativeEvent.EventName = EventData.eventName
    NativeEvent.Data = Data
    NativeEventList:Add(NativeEvent)
  end
  UE.UPlayerGameEventExtension.PlayerGameEventList(NativeEventList)
  return true
end

return PlayerGameEventApi
