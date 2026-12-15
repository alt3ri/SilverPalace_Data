local Match3Failure = {}
local ActiveScopes = setmetatable({}, {__mode = "k"})
local ExposedFunctions = setmetatable({}, {__mode = "k"})
local RejectionMarker = {}
local InitialLogger = _SP and _SP.Logger

function Match3Failure.Log(Message)
  local Reason = tostring(Message or "\230\160\161\233\170\140\229\164\177\232\180\165")
  local Logger = _SP and _SP.Logger or InitialLogger
  if Logger and Logger.LogError then
    Logger.LogError("[Match3GameTest] %s", Reason)
  end
  return Reason
end

function Match3Failure.Reject(Message)
  local Reason = Match3Failure.Log(Message)
  local Thread = coroutine.running()
  local Scope = Thread and ActiveScopes[Thread]
  if Scope then
    Scope.Reason = Scope.Reason or Reason
    if coroutine.isyieldable() then
      return coroutine.yield(RejectionMarker, Reason)
    end
  end
  return nil, Reason
end

function Match3Failure.Try(Callback, ...)
  if type(Callback) ~= "function" then
    return false, Match3Failure.Log("\229\164\177\232\180\165\232\190\185\231\149\140\233\156\128\232\166\129\229\135\189\230\149\176\229\143\130\230\149\176")
  end
  local Thread = coroutine.create(Callback)
  local Scope = {}
  ActiveScopes[Thread] = Scope
  local Results = table.pack(coroutine.resume(Thread, ...))
  ActiveScopes[Thread] = nil
  if Scope.Reason then
    if coroutine.status(Thread) ~= "dead" and coroutine.close then
      coroutine.close(Thread)
    end
    return false, Scope.Reason
  end
  if not Results[1] then
    return false, Match3Failure.Log(Results[2])
  end
  if coroutine.status(Thread) ~= "dead" then
    local bRejected = Results[2] == RejectionMarker
    local Reason = bRejected and Results[3] or Match3Failure.Log("\229\144\140\230\173\165\230\160\161\233\170\140\228\189\156\231\148\168\229\159\159\228\184\141\229\133\129\232\174\184\229\188\130\230\173\165\230\140\130\232\181\183")
    if coroutine.close then
      coroutine.close(Thread)
    end
    return false, Reason
  end
  return true, table.unpack(Results, 2, Results.n)
end

function Match3Failure.TryWithReason(Callback, FormatReason, ...)
  local Results = table.pack(Match3Failure.Try(Callback, ...))
  if not Results[1] and FormatReason then
    local bFormatted, Reason = Match3Failure.Try(FormatReason, Results[2])
    return false, bFormatted and Reason or Results[2]
  end
  return table.unpack(Results, 1, Results.n)
end

function Match3Failure.Expose(PublicObject)
  for Name, Callback in pairs(PublicObject) do
    if type(Callback) == "function" and not ExposedFunctions[Callback] then
      local function PublicEntry(...)
        local Thread = coroutine.running()
        
        if Thread and ActiveScopes[Thread] then
          return Callback(...)
        end
        local Results = table.pack(Match3Failure.Try(Callback, ...))
        if not Results[1] then
          return nil, Results[2]
        end
        return table.unpack(Results, 2, Results.n)
      end
      
      ExposedFunctions[PublicEntry] = true
      PublicObject[Name] = PublicEntry
    end
  end
  return PublicObject
end

return Match3Failure
