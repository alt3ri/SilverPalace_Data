local UserProfileWebApi = {}
local NpWebApi = require("Global/GlobalSystem/PSApiSystem/NpWebApi/NpWebApi")
local MaxInt32 = 2147483647
local FriendUpdateFilterParamsJson = "[{\"dataType\":\"np:service:friendlist:friend\",\"extdDataKeys\":[\"additionalTrigger\"]}]"
local BlockListUpdateFilterParamsJson = "[{\"dataType\":\"np:service:blocklist\",\"extdDataKeys\":[]}]"

local function AssertCallback(Callback)
  if type(Callback) ~= "function" then
    _SP.Logger.LogWarn("UserProfileWebApi: Callback must be a function, got %s", type(Callback))
    return false
  end
  return true
end

local function AssertPage(Offset, Limit)
  if type(Offset) ~= "number" or 0 ~= Offset % 1 or Offset < 0 then
    _SP.Logger.LogWarn("UserProfileWebApi: Offset must be a non-negative integer, got %s", tostring(Offset))
    return false
  end
  if type(Limit) ~= "number" or 0 ~= Limit % 1 or Limit <= 0 then
    _SP.Logger.LogWarn("UserProfileWebApi: Limit must be a positive integer, got %s", tostring(Limit))
    return false
  end
  if Offset > MaxInt32 or Limit > MaxInt32 then
    _SP.Logger.LogWarn("UserProfileWebApi: Offset and Limit exceed int32 range, offset=%s, limit=%s", tostring(Offset), tostring(Limit))
    return false
  end
  return true
end

function UserProfileWebApi.PSNGetFriends(Offset, Limit, Callback)
  if not AssertPage(Offset, Limit) then
    return nil
  end
  return NpWebApi.Request("userProfile", string.format("/v1/users/me/friends?offset=%d&limit=%d", Offset, Limit), "GET", nil, Callback)
end

function UserProfileWebApi.PSNGetBlockingUsers(Offset, Limit, Callback)
  if not AssertPage(Offset, Limit) then
    return nil
  end
  return NpWebApi.Request("userProfile", string.format("/v1/users/me/blocks?offset=%d&limit=%d", Offset, Limit), "GET", nil, Callback)
end

function UserProfileWebApi.RegisterFriendUpdateEvent(Callback)
  if not AssertCallback(Callback) then
    return nil
  end
  return NpWebApi.RegisterPushNotification("", -1, FriendUpdateFilterParamsJson, function(_, RegistrationId)
    Callback(RegistrationId)
  end)
end

function UserProfileWebApi.RegisterBlockListUpdateEvent(Callback)
  if not AssertCallback(Callback) then
    return nil
  end
  return NpWebApi.RegisterPushNotification("", -1, BlockListUpdateFilterParamsJson, function(_, RegistrationId)
    Callback(RegistrationId)
  end)
end

return UserProfileWebApi
