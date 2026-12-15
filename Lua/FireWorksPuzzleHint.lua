local Hint = {}
local Session = {}
Session.__index = Session

local function finite(N)
  return type(N) == "number" and N == N and N ~= math.huge and N ~= -math.huge
end

local function copy(Value)
  if type(Value) ~= "table" then
    return Value
  end
  local Result = {}
  for K, V in pairs(Value) do
    Result[K] = copy(V)
  end
  return Result
end

local function fail(Code)
  return nil, {Code = Code}
end

function Hint.New(Model)
  local Config = Model:GetConfig()
  local Valid, Error = Model:ValidateRoute(Config.FallbackPath, true)
  if not Valid then
    return nil, {
      Code = "FallbackPath",
      Details = Error.Code
    }
  end
  local Options = Config.Fallback
  if not (type(Options) == "table" and finite(Options.DelaySeconds)) or Options.DelaySeconds < 0 then
    return fail("FallbackDelay")
  end
  for _, Name in ipairs({
    "PauseOnModal",
    "PauseInBackground",
    "ResetTimerOnRedo"
  }) do
    if type(Options[Name]) ~= "boolean" then
      return fail("FallbackPolicy:" .. Name)
    end
  end
  if Options.Rechallenge ~= "Fresh" and Options.Rechallenge ~= "Retain" then
    return fail("FallbackPolicy:Rechallenge")
  end
  local Self = setmetatable({
    Options = copy(Options),
    Route = copy(Config.FallbackPath)
  }, Session)
  Self:Enter()
  return Self
end

function Session:Enter()
  self.Elapsed, self.Available, self.Viewed, self.RouteVisible = 0, false, false, false
  self.AttentionAcknowledged, self.Active = false, true
end

function Session:Exit()
  self:Enter()
  self.Active = false
end

function Session:ObserveReady(Ready)
  if self.Active and Ready then
    self.AttentionAcknowledged = true
  end
end

function Session:Advance(DeltaTime, Context)
  if not finite(DeltaTime) or DeltaTime < 0 then
    return fail("HintDelta")
  end
  if type(Context) ~= "table" then
    return fail("HintContext")
  end
  for _, Name in ipairs({
    "Visible",
    "Modal",
    "Foreground",
    "Ready",
    "Settled"
  }) do
    if type(Context[Name]) ~= "boolean" then
      return fail("HintContext:" .. Name)
    end
  end
  self:ObserveReady(Context.Ready)
  if not (self.Active and Context.Visible) or Context.Ready or Context.Settled or self.Options.PauseOnModal and Context.Modal or self.Options.PauseInBackground and not Context.Foreground then
    return false
  end
  if self.Available then
    return false
  end
  self.Elapsed = math.min(self.Options.DelaySeconds, self.Elapsed + DeltaTime)
  if self.Elapsed >= self.Options.DelaySeconds then
    self.Available = true
    return true
  end
  return false
end

function Session:View()
  if not self.Active or not self.Available then
    return fail("HintUnavailable")
  end
  local FirstView = not self.Viewed
  self.Viewed, self.RouteVisible, self.AttentionAcknowledged = true, true, true
  return true, FirstView
end

function Session:Redo()
  if self.Active and self.Options.ResetTimerOnRedo and not self.Available then
    self.Elapsed = 0
  end
end

function Session:Rechallenge()
  if self.Options.Rechallenge == "Fresh" then
    self:Enter()
  end
end

function Session:GetRoute()
  return copy(self.Route)
end

function Session:GetState()
  return {
    Elapsed = self.Elapsed,
    Available = self.Available,
    Viewed = self.Viewed,
    RouteVisible = self.RouteVisible,
    Flashing = self.Active and self.Available and not self.AttentionAcknowledged,
    Active = self.Active
  }
end

return Hint
