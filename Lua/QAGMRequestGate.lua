local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Gate = {}
Gate.__index = Gate

local function Encode(value, seen)
  local kind = type(value)
  if "nil" == kind then
    return "nil"
  end
  if "boolean" == kind then
    return value and "true" or "false"
  end
  if "number" == kind then
    assert(value == value and value ~= math.huge and value ~= -math.huge, "Non-finite parameter")
    return "n:" .. string.format("%.17g", value)
  end
  if "string" == kind then
    return "s:" .. #value .. ":" .. value
  end
  assert("table" == kind, "Unsupported parameter type: " .. kind)
  seen = seen or {}
  assert(not seen[value], "Cyclic parameters")
  seen[value] = true
  local parts = {}
  for key, child in pairs(value) do
    parts[#parts + 1] = Encode(key, seen) .. "=" .. Encode(child, seen)
  end
  table.sort(parts)
  seen[value] = nil
  return "{" .. table.concat(parts, ";") .. "}"
end

function Gate.New(onResult)
  return setmetatable({
    Requests = {},
    Serial = 0,
    OnResult = onResult,
    Active = true
  }, Gate)
end

function Gate:_StopTicker()
  local handle = self.TickerHandle
  if nil == handle then
    return true
  end
  local ticker = _SP.LuaCoreTicker
  if nil == ticker or type(ticker.UnRegisterLuaCoreTick) ~= "function" then
    return false
  end
  local ok, result = pcall(function()
    local unregistered = ticker:UnRegisterLuaCoreTick(handle)
    return unregistered
  end)
  if ok and false ~= result then
    self.TickerHandle = nil
  end
  return ok and false ~= result
end

function Gate:_StartTicker()
  if self.TickerHandle ~= nil then
    return true
  end
  local ticker = _SP.LuaCoreTicker
  if nil == ticker or type(ticker.RegisterLuaCoreTick) ~= "function" then
    return false
  end
  local ok, handle = pcall(function()
    local registered = ticker:RegisterLuaCoreTick(self, self.OnTick)
    return registered
  end)
  if not ok then
    return false
  end
  self.TickerHandle = handle
  return self.TickerHandle ~= nil
end

function Gate:_Finish(request, result)
  if not self.Active or self.Requests[request.Key] ~= request then
    return false
  end
  self.Requests[request.Key] = nil
  if nil == next(self.Requests) then
    self:_StopTicker()
  end
  result = type(result) == "table" and Support.Copy(result) or Support.Result(false, "InvocationError", "QAGM action returned no result")
  result.Status = result.Accepted == true and "completed" or "failed"
  result.Completed = result.Accepted == true
  result.CompletionSignal = true
  result.RequestId = request.Id
  result.CommandKey = request.CommandKey
  result.ActionPath = request.ActionPath
  result.Source = request.Source
  result.UIOwnerToken, result.StateGeneration = request.UIOwnerToken, request.StateGeneration
  request.FinalResult = result
  if nil ~= self.OnResult and not request.Invoking then
    request.ResultNotified = true
    self.OnResult(result, request.Source)
  end
  return true
end

function Gate:OnTick(deltaTime)
  if not self.Active then
    self:_StopTicker()
    return
  end
  local expired = {}
  for _, request in pairs(self.Requests) do
    if not request.Invoking then
      request.Remaining = request.Remaining - math.max(tonumber(deltaTime) or 0, 0)
      if request.Remaining <= 0 then
        expired[#expired + 1] = request
      end
    end
  end
  for _, request in ipairs(expired) do
    if request.Async then
      self:_Finish(request, Support.Result(false, "Timeout", "QAGM request timed out"))
    elseif self.Requests[request.Key] == request then
      self.Requests[request.Key] = nil
    end
  end
  if nil == next(self.Requests) then
    self:_StopTicker()
  end
end

function Gate:Execute(commandKey, actionPath, values, invoke, options)
  if not self.Active then
    return Support.Result(false, "Unavailable", "QAGM request owner is closed")
  end
  options = options or {}
  local encoded, key = pcall(Encode, {
    commandKey,
    actionPath,
    values
  })
  if not encoded then
    return Support.Result(false, "InvalidParameter", key)
  end
  local existing = self.Requests[key]
  if nil ~= existing then
    return {
      Accepted = false,
      Code = "Pending",
      Status = "pending",
      Message = "QAGM request is already pending",
      RequestId = existing.Id
    }
  end
  local durationValue = options.LegacyDebounceSeconds
  if options.Async then
    durationValue = options.TimeoutSeconds
  end
  local duration = tonumber(durationValue)
  duration = duration or options.Async and 10 or 0.25
  if duration < 0 or duration ~= duration or duration == math.huge or options.Async and 0 == duration then
    return Support.Result(false, "InvalidDeclaration", "QAGM request duration is invalid")
  end
  if duration > 0 and not self:_StartTicker() then
    return Support.Result(false, "Unavailable", "QAGM request timer is unavailable")
  end
  self.Serial = self.Serial + 1
  local request = {
    Id = self.Serial,
    Key = key,
    CommandKey = commandKey,
    ActionPath = actionPath,
    Source = options.Source,
    Async = options.Async == true,
    UIOwnerToken = options.UIOwnerToken,
    StateGeneration = options.StateGeneration,
    RequestOwnerToken = options.RequestOwnerToken,
    Remaining = duration,
    Invoking = true
  }
  self.Requests[key] = request
  
  local function Complete(result)
    if not request.Async then
      return false
    end
    return self:_Finish(request, result)
  end
  
  local ok, result = xpcall(invoke, debug.traceback, Complete)
  request.Invoking = false
  if not ok and _SP.Logger and type(_SP.Logger.LogError) == "function" then
    _SP.Logger.LogError("[QAGMRequestGate] callback failed command=" .. tostring(commandKey) .. " actionPath=" .. tostring(actionPath) .. ": " .. tostring(result))
  end
  if nil ~= request.FinalResult then
    if nil ~= self.OnResult and not request.ResultNotified then
      request.ResultNotified = true
      self.OnResult(request.FinalResult, request.Source)
    end
    return request.FinalResult
  end
  if not ok then
    result = Support.Result(false, "InvocationError", "QAGM\230\137\167\232\161\140\229\164\177\232\180\165")
  end
  result = type(result) == "table" and Support.Copy(result) or Support.Result(false, "InvocationError", "QAGM action returned no result")
  result.CommandKey = commandKey
  result.ActionPath = actionPath
  result.RequestId = request.Id
  result.Source = options.Source
  result.UIOwnerToken, result.StateGeneration = options.UIOwnerToken, options.StateGeneration
  if result.Accepted ~= true then
    self.Requests[key] = nil
    result.Status = (result.Code == "PermissionDenied" or result.Code == "Forbidden" or result.Code == "Unauthorized") and "rejected" or "failed"
  elseif request.Async then
    result.Status = "pending"
    result.CompletionSignal = false
  else
    result.Status = true == result.Completed and "completed" or "submitted"
    result.CompletionSignal = true == result.Completed
    if 0 == duration then
      self.Requests[key] = nil
    end
  end
  if nil == next(self.Requests) then
    self:_StopTicker()
  end
  return result
end

function Gate:Destroy()
  self.Active = false
  local stopped = self:_StopTicker()
  if stopped then
    self.Requests = {}
    self.OnResult = nil
  end
  return stopped
end

function Gate:RemoveCommand(commandKey)
  for key, request in pairs(self.Requests) do
    if request.CommandKey == commandKey then
      self.Requests[key] = nil
    end
  end
  if nil == next(self.Requests) then
    self:_StopTicker()
  end
end

function Gate:RemoveOwner(ownerToken)
  if nil == ownerToken then
    return
  end
  for key, request in pairs(self.Requests) do
    if request.UIOwnerToken == ownerToken then
      self.Requests[key] = nil
    end
  end
  if nil == next(self.Requests) then
    self:_StopTicker()
  end
end

function Gate:RemoveRequestOwner(ownerToken)
  if nil == ownerToken then
    return
  end
  for key, request in pairs(self.Requests) do
    if request.RequestOwnerToken == ownerToken then
      self.Requests[key] = nil
    end
  end
  if nil == next(self.Requests) then
    self:_StopTicker()
  end
end

return Gate
