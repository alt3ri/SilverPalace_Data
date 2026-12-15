local It_StateGroup = {}
local DefaultMaxLockTime = 10

function It_StateGroup:OnConstruct(name, logTag)
  self.name = name
  self.logTag = logTag or ""
  self.initialState = nil
  self.currentState = nil
  self.previousState = nil
  self.stateTime = 0
  self.states = {}
  self.stateOrder = {}
  self.transitions = {}
  self.lock = nil
end

function It_StateGroup:OnDestruct()
end

function It_StateGroup:SetLogTag(inLogTag)
  self.logTag = inLogTag or ""
end

function It_StateGroup:GetLogPrefix()
  if self.logTag ~= "" then
    return string.format("[It_StateGroup:%s:%s]", self.logTag, self.name)
  end
  return string.format("[It_StateGroup:%s]", self.name)
end

function It_StateGroup:Log(category, fmt, ...)
  local text = string.format(fmt, ...)
  _SP.Logger.Log(string.format("%s[%s] %s", self:GetLogPrefix(), category, text))
end

function It_StateGroup:LogError(category, fmt, ...)
  local text = string.format(fmt, ...)
  _SP.Logger.LogError(string.format("%s[%s] %s", self:GetLogPrefix(), category, text))
end

function It_StateGroup:SetGroupInitialState(initialState)
  self.initialState = initialState
end

function It_StateGroup:RegisterStates(stateList)
  for _, entry in ipairs(stateList) do
    local stateName = entry[1]
    local cbs = entry[2] or {}
    if self.states[stateName] then
      self:LogError("Register", "\231\138\182\230\128\129\233\135\141\229\164\141: %s", stateName)
    else
      self.states[stateName] = {
        name = stateName,
        OnEnter = cbs.OnEnter,
        EnterObj = cbs.EnterObj,
        OnUpdate = cbs.OnUpdate,
        UpdateObj = cbs.UpdateObj,
        OnExit = cbs.OnExit,
        ExitObj = cbs.ExitObj,
        transient = cbs.transient,
        outTransitions = {}
      }
      table.insert(self.stateOrder, stateName)
    end
  end
end

function It_StateGroup:RegisterStateTransitions(transitionList)
  for _, t in ipairs(transitionList) do
    local from = t.from
    local to = t.to
    if not self.states[from] then
      self:LogError("Register", "\232\189\172\230\141\162 from \228\184\141\229\173\152\229\156\168: %s", tostring(from))
    elseif not self.states[to] then
      self:LogError("Register", "\232\189\172\230\141\162 to \228\184\141\229\173\152\229\156\168: %s", tostring(to))
    else
      local trans = {
        from = from,
        to = to,
        condition = t.condition,
        conditionObj = t.conditionObj,
        delay = t.delay or 0,
        lockOnForce = t.lockOnForce ~= false,
        reason = t.reason,
        transient = t.transient
      }
      table.insert(self.states[from].outTransitions, trans)
      table.insert(self.transitions, trans)
    end
  end
end

local function FormatLogInfo(logInfo)
  if not logInfo then
    return "<unknown>"
  end
  local phase = logInfo.phase or "?"
  local from = logInfo.from and tostring(logInfo.from) or "nil"
  local to = logInfo.to and tostring(logInfo.to) or "nil"
  if "OnUpdate" == phase then
    return string.format("[OnUpdate] %s", from)
  end
  return string.format("[%s] %s \226\134\146 %s", phase, from, to)
end

local function SafeCall(self, fn, luaObject, logInfo, ...)
  if not fn then
    return
  end
  local ok, err = pcall(fn, luaObject, ...)
  if not ok then
    self:LogError("Callback", "%s \229\155\158\232\176\131\229\135\186\233\148\153: %s", FormatLogInfo(logInfo), tostring(err))
  end
end

local function SafeCondition(self, Transition, luaObject, ...)
  if not Transition or not Transition.condition then
    return false
  end
  local target = Transition.conditionObj or luaObject
  local ok, result = pcall(Transition.condition, target, ...)
  if not ok then
    local context = ""
    if Transition.from and Transition.to then
      context = string.format("%s \226\134\146 %s", tostring(Transition.from), tostring(Transition.to))
    end
    if Transition.reason then
      context = context .. string.format(" (reason=%s)", tostring(Transition.reason))
    end
    self:LogError("Condition", "\230\157\161\228\187\182\229\135\186\233\148\153 [%s]: %s", context, tostring(result))
    return false
  end
  return result and true or false
end

function It_StateGroup:EnterInitial(luaObject, force, ...)
  if not self.initialState then
    self:LogError("Enter", "\229\136\157\229\167\139\231\138\182\230\128\129\230\156\170\232\174\190\231\189\174")
    return
  end
  local state = self.states[self.initialState]
  if not state then
    self:LogError("Enter", "\229\136\157\229\167\139\231\138\182\230\128\129\228\184\141\229\173\152\229\156\168: %s", tostring(self.initialState))
    return
  end
  self.currentState = self.initialState
  self.previousState = nil
  self.stateTime = 0
  self.lock = nil
  local obj = state.EnterObj or luaObject
  SafeCall(self, state.OnEnter, obj, {
    phase = "OnEnter",
    from = nil,
    to = self.initialState
  }, nil, force, ...)
end

function It_StateGroup:FlushUpdateBeforeExit(luaObject, ...)
  local state = self.states[self.currentState]
  if not state or state.transient or not state.OnUpdate then
    return
  end
  local obj = state.UpdateObj or luaObject
  SafeCall(self, state.OnUpdate, obj, {
    phase = "OnUpdate",
    from = self.currentState
  }, self.frameDt or 0, ...)
end

function It_StateGroup:ExitAll(luaObject, force, ...)
  self:FlushUpdateBeforeExit(luaObject, ...)
  local state = self.states[self.currentState]
  if state then
    local obj = state.ExitObj or luaObject
    SafeCall(self, state.OnExit, obj, {
      phase = "OnExit",
      from = state.name,
      to = nil
    }, ...)
  end
  self.currentState = nil
  self.previousState = nil
  self.stateTime = 0
  self.lock = nil
end

function It_StateGroup:SwitchState(luaObject, newStateName, isForce, ...)
  if self.currentState == newStateName then
    return
  end
  local oldStateName = self.currentState
  local oldState = self.states[oldStateName]
  local newState = self.states[newStateName]
  if not newState then
    self:LogError("Switch", "\231\155\174\230\160\135\231\138\182\230\128\129\228\184\141\229\173\152\229\156\168: %s", tostring(newStateName))
    return
  end
  self:FlushUpdateBeforeExit(luaObject, ...)
  if oldState then
    local exitObj = oldState.ExitObj or luaObject
    SafeCall(self, oldState.OnExit, exitObj, {
      phase = "OnExit",
      from = oldStateName,
      to = newStateName
    }, ...)
  end
  self.previousState = oldStateName
  self.currentState = newStateName
  self.stateTime = 0
  self.lock = nil
  local enterObj = newState.EnterObj or luaObject
  SafeCall(self, newState.OnEnter, enterObj, {
    phase = "OnEnter",
    from = oldStateName,
    to = newStateName
  }, oldStateName, isForce, ...)
  self:Log("Switch", "%s \226\134\146 %s (force=%s)", tostring(oldStateName), tostring(newStateName), tostring(isForce))
end

local MaxTransitionChain = 8

function It_StateGroup:Update(luaObject, dt, ...)
  dt = dt or 0
  self.stateTime = self.stateTime + dt
  self.frameDt = dt
  if self.lock then
    if SafeCondition(self, self.lock, luaObject, ...) then
      self:Log("Unlock", "%s \226\134\146 %s", self.lock.from, self.lock.to)
      self.lock = nil
    else
      self.lock.elapsed = (self.lock.elapsed or 0) + dt
      self:CheckLockTimeout()
    end
  end
  local chain = 0
  while chain < MaxTransitionChain do
    chain = chain + 1
    local state = self.states[self.currentState]
    if not state then
      self.frameDt = nil
      return
    end
    local switched = false
    for _, t in ipairs(state.outTransitions) do
      if self.lock and self.lock.from == t.from and self.lock.to == t.to then
      elseif SafeCondition(self, t, luaObject, ...) then
        self:SwitchState(luaObject, t.to, false, ...)
        switched = true
        break
      end
    end
    if not switched then
      break
    end
    local newState = self.states[self.currentState]
    if not (newState and newState.transient) then
      break
    end
  end
  if chain >= MaxTransitionChain then
    self:LogError("Update", "\231\138\182\230\128\129\232\189\172\230\141\162\233\147\190\232\182\133\232\191\135\228\184\138\233\153\144 %d\239\188\140\231\150\145\228\188\188\229\190\170\231\142\175\239\188\140\229\189\147\229\137\141\231\138\182\230\128\129: %s", MaxTransitionChain, tostring(self.currentState))
  end
  local state = self.states[self.currentState]
  if state and not state.transient then
    local obj = state.UpdateObj or luaObject
    SafeCall(self, state.OnUpdate, obj, {
      phase = "OnUpdate",
      from = self.currentState
    }, dt, ...)
  end
  self.frameDt = nil
end

function It_StateGroup:CheckLockTimeout()
  if not self.lock then
    return
  end
  if self.lock.logTime then
    return
  end
  if (self.lock.elapsed or 0) < DefaultMaxLockTime then
    return
  end
  self:Log("Timeout", "\233\148\129\232\182\133\230\151\182 %s \226\134\146 %s\239\188\140\230\140\129\231\187\173 %.1f \231\167\146", self.lock.from, self.lock.to, self.lock.elapsed)
  self.lock.logTime = true
end

return It_StateGroup
